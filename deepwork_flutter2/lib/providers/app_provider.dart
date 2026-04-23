import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class AppProvider extends ChangeNotifier {
  // ── Data ──────────────────────────────────────────────────────────────────
  List<Project> projects = [];
  List<MasterActivity> activities = [];
  Map<String, double> dailyHistory = {}; // 'yyyy-MM-dd' -> minutes

  // ── Theme ─────────────────────────────────────────────────────────────────
  bool isDark = true;
  ThemeMode get themeMode => isDark ? ThemeMode.dark : ThemeMode.light;

  // ── Sound ─────────────────────────────────────────────────────────────────
  bool soundEnabled = true;

  // ── Active Timer ──────────────────────────────────────────────────────────
  String? runningProjId;
  String? runningTaskId;
  String? runningSubId; // null = task-level timer
  Timer? _ticker;
  DateTime? _timerStart;

  // ── Groq API Key ──────────────────────────────────────────────────────────
  String groqApiKey = '';

  // ── Getters ───────────────────────────────────────────────────────────────
  List<Project> get activeProjects => projects.where((p) => !p.archived).toList();
  List<Project> get archivedProjects => projects.where((p) => p.archived).toList();

  bool get isTimerRunning =>
      runningProjId != null && runningTaskId != null;

  Duration get currentElapsed {
    if (!isTimerRunning || _timerStart == null) return Duration.zero;
    return DateTime.now().difference(_timerStart!);
  }

  String get currentTimerLabel {
    if (!isTimerRunning) return '00:00';
    final target = _getTarget();
    if (target == null) return '00:00';
    final baseSeconds = (target.actualDuration * 60).round();
    final elapsed = currentElapsed.inSeconds;
    final total = baseSeconds + elapsed;
    final m = total ~/ 60;
    final s = total % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Init / Persist
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    isDark = prefs.getBool('dw_dark') ?? true;
    soundEnabled = prefs.getBool('dw_sound') ?? true;
    groqApiKey = prefs.getString('dw_groq_key') ?? '';

    final projStr = prefs.getString('dw_projects');
    if (projStr != null) {
      try {
        final raw = jsonDecode(projStr);
        final list = raw is List ? raw : (raw['projects'] as List? ?? []);
        projects = list.map((j) => Project.fromJson(j)).toList();
      } catch (_) {}
    }

    final actStr = prefs.getString('dw_activities');
    if (actStr != null) {
      try {
        activities = (jsonDecode(actStr) as List)
            .map((j) => MasterActivity.fromJson(j))
            .toList();
      } catch (_) {}
    }
    if (activities.isEmpty) _seedActivities();

    final histStr = prefs.getString('dw_history');
    if (histStr != null) {
      try {
        final raw = jsonDecode(histStr) as Map<String, dynamic>;
        dailyHistory = raw.map((k, v) => MapEntry(k, (v as num).toDouble()));
      } catch (_) {}
    }

    // Restore pomodoro state (tetap jalan meski layar mati)
    await _loadPomodoroState(prefs);

    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'dw_projects', jsonEncode(projects.map((p) => p.toJson()).toList()));
    await prefs.setString(
        'dw_activities', jsonEncode(activities.map((a) => a.toJson()).toList()));
    await prefs.setString('dw_history', jsonEncode(dailyHistory));
  }

  Future<void> saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dw_dark', isDark);
    await prefs.setBool('dw_sound', soundEnabled);
    await prefs.setString('dw_groq_key', groqApiKey);
  }

  void _seedActivities() {
    activities = [
      MasterActivity(name: 'Coding', category: TaskCategory.deep, duration: 90, color: '#4f8dff'),
      MasterActivity(name: 'Review', category: TaskCategory.menengah, duration: 30, color: '#00c896'),
      MasterActivity(name: 'Meeting', category: TaskCategory.ringan, duration: 60, color: '#ffd166'),
      MasterActivity(name: 'Riset', category: TaskCategory.tinggi, duration: 45, color: '#a78bfa'),
      MasterActivity(name: 'Dokumentasi', category: TaskCategory.menengah, duration: 30, color: '#ff8c42'),
    ];
    _save();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Theme / Settings
  // ─────────────────────────────────────────────────────────────────────────
  void toggleTheme() {
    isDark = !isDark;
    saveSettings();
    notifyListeners();
  }

  void toggleSound() {
    soundEnabled = !soundEnabled;
    saveSettings();
    notifyListeners();
  }

  void setGroqKey(String key) {
    groqApiKey = key;
    saveSettings();
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Projects
  // ─────────────────────────────────────────────────────────────────────────
  void addProject(Project p) {
    projects.add(p);
    _save();
    notifyListeners();
  }

  void updateProject(Project p) {
    final i = projects.indexWhere((x) => x.id == p.id);
    if (i >= 0) { projects[i] = p; _save(); notifyListeners(); }
  }

  void deleteProject(String id) {
    if (runningProjId == id) stopTimer();
    projects.removeWhere((p) => p.id == id);
    _save();
    notifyListeners();
  }

  void archiveProject(String id) {
    final p = _findProject(id); if (p == null) return;
    if (runningProjId == id) stopTimer();
    p.archived = true;
    p.archivedAt = DateTime.now();
    _save();
    notifyListeners();
  }

  void unarchiveProject(String id) {
    final p = _findProject(id); if (p == null) return;
    p.archived = false;
    p.archivedAt = null;
    _save();
    notifyListeners();
  }

  void reorderTasks(String projId, int oldIndex, int newIndex) {
    final p = _findProject(projId); if (p == null) return;
    if (newIndex > oldIndex) newIndex--;
    final t = p.tasks.removeAt(oldIndex);
    p.tasks.insert(newIndex, t);
    _save();
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Tasks
  // ─────────────────────────────────────────────────────────────────────────
  void addTask(String projId, Task task) {
    final p = _findProject(projId); if (p == null) return;
    p.tasks.add(task);
    _save();
    notifyListeners();
  }

  void updateTask(String projId, Task task) {
    final p = _findProject(projId); if (p == null) return;
    final i = p.tasks.indexWhere((t) => t.id == task.id);
    if (i >= 0) { p.tasks[i] = task; _save(); notifyListeners(); }
  }

  void deleteTask(String projId, String taskId) {
    if (runningProjId == projId && runningTaskId == taskId) stopTimer();
    final p = _findProject(projId); if (p == null) return;
    p.tasks.removeWhere((t) => t.id == taskId);
    _save();
    notifyListeners();
  }

  void toggleTaskDone(String projId, String taskId) {
    final task = _findTask(projId, taskId); if (task == null) return;
    task.isDone = !task.isDone;
    _save();
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SubTasks
  // ─────────────────────────────────────────────────────────────────────────
  void addSubTask(String projId, String taskId, SubTask sub) {
    final t = _findTask(projId, taskId); if (t == null) return;
    t.subtasks.add(sub);
    _save();
    notifyListeners();
  }

  void updateSubTask(String projId, String taskId, SubTask sub) {
    final t = _findTask(projId, taskId); if (t == null) return;
    final i = t.subtasks.indexWhere((s) => s.id == sub.id);
    if (i >= 0) { t.subtasks[i] = sub; _save(); notifyListeners(); }
  }

  void deleteSubTask(String projId, String taskId, String subId) {
    if (runningProjId == projId && runningTaskId == taskId && runningSubId == subId) stopTimer();
    final t = _findTask(projId, taskId); if (t == null) return;
    t.subtasks.removeWhere((s) => s.id == subId);
    _save();
    notifyListeners();
  }

  void toggleSubDone(String projId, String taskId, String subId) {
    final t = _findTask(projId, taskId); if (t == null) return;
    final s = t.subtasks.firstWhere((s) => s.id == subId, orElse: () => SubTask(name: ''));
    s.isDone = !s.isDone;
    // Auto-check parent if all subs done
    if (t.subtasks.isNotEmpty && t.subtasks.every((s) => s.isDone)) {
      t.isDone = true;
    }
    _save();
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Notes
  // ─────────────────────────────────────────────────────────────────────────
  void addNote(String projId, String taskId, String? subId, Note note) {
    if (subId != null) {
      final s = _findSub(projId, taskId, subId); s?.notes.add(note);
    } else {
      final t = _findTask(projId, taskId); t?.notes.add(note);
    }
    _save(); notifyListeners();
  }

  void editNote(String projId, String taskId, String? subId, String noteId, String text) {
    final notes = subId != null
        ? _findSub(projId, taskId, subId)?.notes
        : _findTask(projId, taskId)?.notes;
    if (notes == null) return;
    final n = notes.firstWhere((n) => n.id == noteId, orElse: () => Note(text: ''));
    n.text = text; n.editedAt = DateTime.now();
    _save(); notifyListeners();
  }

  void deleteNote(String projId, String taskId, String? subId, String noteId) {
    if (subId != null) {
      _findSub(projId, taskId, subId)?.notes.removeWhere((n) => n.id == noteId);
    } else {
      _findTask(projId, taskId)?.notes.removeWhere((n) => n.id == noteId);
    }
    _save(); notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Timer
  // ─────────────────────────────────────────────────────────────────────────
  void startTimer(String projId, String taskId, {String? subId}) {
    stopTimer(); // stop any existing
    runningProjId = projId;
    runningTaskId = taskId;
    runningSubId = subId;
    _timerStart = DateTime.now();

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      notifyListeners(); // drives the UI clock
      // Every 30s persist
      if (DateTime.now().second % 30 == 0) _flushTimer();
    });
    notifyListeners();
  }

  void stopTimer() {
    _flushTimer();
    _ticker?.cancel();
    _ticker = null;
    runningProjId = null;
    runningTaskId = null;
    runningSubId = null;
    _timerStart = null;
    _saveHistorySnapshot();
    _save();
    notifyListeners();
  }

  void _flushTimer() {
    if (_timerStart == null) return;
    final elapsed = DateTime.now().difference(_timerStart!).inSeconds / 60.0;
    _timerStart = DateTime.now(); // reset base
    final target = _getTarget();
    if (target != null) target.actualDuration += elapsed;
  }

  dynamic _getTarget() {
    if (runningProjId == null || runningTaskId == null) return null;
    final t = _findTask(runningProjId!, runningTaskId!);
    if (runningSubId != null) return t?.subtasks.firstWhere((s) => s.id == runningSubId, orElse: () => SubTask(name: ''));
    return t;
  }

  bool isTaskRunning(String taskId, {String? subId}) =>
      runningTaskId == taskId && runningSubId == subId;

  // ─────────────────────────────────────────────────────────────────────────
  // Dashboard stats
  // ─────────────────────────────────────────────────────────────────────────
  void _saveHistorySnapshot() {
    final key = _dateKey(DateTime.now());
    double total = 0;
    for (final p in projects) {
      for (final t in p.tasks) { total += t.leafActual; }
    }
    dailyHistory[key] = total;
  }

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  double get todayMinutes => dailyHistory[_dateKey(DateTime.now())] ?? 0;

  double get weekMinutes {
    double sum = 0;
    final now = DateTime.now();
    for (int i = 0; i < 7; i++) {
      final d = now.subtract(Duration(days: i));
      sum += dailyHistory[_dateKey(d)] ?? 0;
    }
    return sum;
  }

  double get monthMinutes {
    double sum = 0;
    final now = DateTime.now();
    for (int i = 0; i < 30; i++) {
      final d = now.subtract(Duration(days: i));
      sum += dailyHistory[_dateKey(d)] ?? 0;
    }
    return sum;
  }

  double get totalMinutes =>
      projects.fold(0, (s, p) => s + p.tasks.fold(0, (s2, t) => s2 + t.leafActual));

  Map<TaskCategory, double> get categoryDistribution {
    final map = {
      TaskCategory.ringan: 0.0,
      TaskCategory.menengah: 0.0,
      TaskCategory.tinggi: 0.0,
      TaskCategory.deep: 0.0,
    };
    for (final p in projects) {
      for (final t in p.tasks) {
        map[t.category] = (map[t.category] ?? 0) + t.leafActual;
      }
    }
    return map;
  }

  List<MapEntry<String, double>> get last7Days {
    final result = <MapEntry<String, double>>[];
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      final k = _dateKey(d);
      result.add(MapEntry(k, dailyHistory[k] ?? 0));
    }
    return result;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Activities
  // ─────────────────────────────────────────────────────────────────────────
  void addActivity(MasterActivity a) {
    activities.add(a);
    _save();
    notifyListeners();
  }

  void deleteActivity(String id) {
    activities.removeWhere((a) => a.id == id);
    _save();
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Backup / Restore
  // ─────────────────────────────────────────────────────────────────────────
  Map<String, dynamic> exportJson() => {
        'version': '5.0',
        'projects': projects.map((p) => p.toJson()).toList(),
        'activities': activities.map((a) => a.toJson()).toList(),
        'dailyHistory': dailyHistory,
      };

  void importJson(Map<String, dynamic> data) {
    if (data['projects'] != null) {
      projects = (data['projects'] as List).map((j) => Project.fromJson(j)).toList();
    }
    if (data['activities'] != null) {
      activities = (data['activities'] as List).map((j) => MasterActivity.fromJson(j)).toList();
    }
    if (data['dailyHistory'] != null) {
      dailyHistory = (data['dailyHistory'] as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, (v as num).toDouble()));
    }
    _save();
    notifyListeners();
  }

  void resetAll() {
    projects.clear();
    dailyHistory.clear();
    activities.clear();
    _seedActivities();
    stopTimer();
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────────────────────────────────
  Project? _findProject(String id) =>
      projects.firstWhere((p) => p.id == id, orElse: () => Project(name: ''));

  Task? _findTask(String projId, String taskId) {
    final p = _findProject(projId);
    try { return p?.tasks.firstWhere((t) => t.id == taskId); } catch (_) { return null; }
  }

  SubTask? _findSub(String projId, String taskId, String subId) {
    final t = _findTask(projId, taskId);
    try { return t?.subtasks.firstWhere((s) => s.id == subId); } catch (_) { return null; }
  }

  MasterActivity? findActivity(String? id) {
    if (id == null) return null;
    try { return activities.firstWhere((a) => a.id == id); } catch (_) { return null; }
  }
// ─────────────────────────────────────────────────────────────────────────────
// Pomodoro — background-safe timer menggunakan wall-clock DateTime
//
// Cara kerja:
//   - Saat start: simpan _pomodoroDeadline = DateTime.now() + durasi
//   - Saat resume: hitung ulang secondsLeft = deadline.difference(now)
//   - Timer.periodic hanya untuk refresh UI setiap 1 detik
//   - Tidak terpengaruh layar mati / app background
// ─────────────────────────────────────────────────────────────────────────────
  int  pomodoroMinutes  = 25;
  int  breakMinutes     = 5;
  bool pomodoroActive   = false;
  bool pomodoroIsBreak  = false;
  int  pomodoroRound    = 0;
  Timer? _pomodoroTicker;

  // Wall-clock deadline — ini yang membuat timer tetap jalan saat layar mati
  DateTime? _pomodoroDeadline;

  // Linked target
  String? pomodoroLinkedProjId;
  String? pomodoroLinkedTaskId;
  String? pomodoroLinkedSubId;

  // ── Computed seconds left dari wall-clock ────────────────────────────────
  int get pomodoroSecondsLeft {
    if (!pomodoroActive || _pomodoroDeadline == null) return 0;
    final diff = _pomodoroDeadline!.difference(DateTime.now()).inSeconds;
    return diff.clamp(0, 99999);
  }

  /// All undone leaf work items across active projects.
  List<PomodoroTarget> get pomodoroTargets {
    final list = <PomodoroTarget>[];
    for (final p in activeProjects) {
      for (final t in p.tasks) {
        if (t.isDone) continue;
        if (t.subtasks.isNotEmpty) {
          for (final s in t.subtasks) {
            if (s.isDone) continue;
            list.add(PomodoroTarget(
              projId: p.id, taskId: t.id, subId: s.id,
              projectName: p.name, taskName: t.name, subName: s.name,
              category: s.category, plannedMinutes: s.plannedDuration.round(),
            ));
          }
        } else {
          list.add(PomodoroTarget(
            projId: p.id, taskId: t.id, subId: null,
            projectName: p.name, taskName: t.name, subName: null,
            category: t.category, plannedMinutes: t.plannedDuration.round(),
          ));
        }
      }
    }
    return list;
  }

  PomodoroTarget? get currentPomodoroTarget {
    if (pomodoroLinkedTaskId == null) return null;
    try {
      return pomodoroTargets.firstWhere((t) =>
          t.taskId == pomodoroLinkedTaskId && t.subId == pomodoroLinkedSubId);
    } catch (_) { return null; }
  }

  void setPomodoroTarget(PomodoroTarget? target) {
    pomodoroLinkedProjId = target?.projId;
    pomodoroLinkedTaskId = target?.taskId;
    pomodoroLinkedSubId  = target?.subId;
    if (target != null) {
      pomodoroMinutes = target.plannedMinutes.clamp(5, 120);
    }
    notifyListeners();
  }

  void startPomodoro({int? minutes, PomodoroTarget? target}) {
    if (target != null) setPomodoroTarget(target);
    pomodoroMinutes   = minutes ?? pomodoroMinutes;
    pomodoroIsBreak   = false;
    pomodoroActive    = true;

    // Set deadline sebagai wall-clock time → tidak mati saat layar off
    _pomodoroDeadline = DateTime.now().add(Duration(minutes: pomodoroMinutes));

    // Persist deadline ke SharedPreferences supaya survive app kill
    _savePomodoroState();

    _startTicker();
    notifyListeners();
  }

  void _startTicker() {
    _pomodoroTicker?.cancel();
    _pomodoroTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!pomodoroActive || _pomodoroDeadline == null) return;

      final left = _pomodoroDeadline!.difference(DateTime.now()).inSeconds;

      if (left <= 0) {
        // Sesi selesai
        if (!pomodoroIsBreak) {
          _creditPomodoroTime();
          pomodoroRound++;
          pomodoroIsBreak   = true;
          _pomodoroDeadline = DateTime.now().add(Duration(minutes: breakMinutes));
        } else {
          pomodoroIsBreak   = false;
          _pomodoroDeadline = DateTime.now().add(Duration(minutes: pomodoroMinutes));
        }
        _savePomodoroState();
      }

      notifyListeners();
    });
  }

  /// Dipanggil saat app resume dari background — recalculate dari wall-clock
  void resumePomodoro() {
    if (!pomodoroActive || _pomodoroDeadline == null) return;

    final left = _pomodoroDeadline!.difference(DateTime.now()).inSeconds;
    if (left <= 0) {
      // Timer sudah habis saat di background
      if (!pomodoroIsBreak) {
        _creditPomodoroTime();
        pomodoroRound++;
        pomodoroIsBreak   = true;
        _pomodoroDeadline = DateTime.now().add(Duration(minutes: breakMinutes));
      } else {
        pomodoroIsBreak   = false;
        _pomodoroDeadline = DateTime.now().add(Duration(minutes: pomodoroMinutes));
      }
      _savePomodoroState();
    }

    // Restart ticker UI
    _startTicker();
    notifyListeners();
  }

  // Persist pomodoro state — survive app kill & screen off
  Future<void> _savePomodoroState() async {
    final prefs = await SharedPreferences.getInstance();
    if (pomodoroActive && _pomodoroDeadline != null) {
      await prefs.setBool('pom_active',   pomodoroActive);
      await prefs.setBool('pom_break',    pomodoroIsBreak);
      await prefs.setInt ('pom_round',    pomodoroRound);
      await prefs.setInt ('pom_minutes',  pomodoroMinutes);
      await prefs.setInt ('pom_break_m',  breakMinutes);
      await prefs.setString('pom_deadline', _pomodoroDeadline!.toIso8601String());
      await prefs.setString('pom_proj',   pomodoroLinkedProjId ?? '');
      await prefs.setString('pom_task',   pomodoroLinkedTaskId ?? '');
      await prefs.setString('pom_sub',    pomodoroLinkedSubId  ?? '');
    } else {
      await _clearPomodoroState(prefs);
    }
  }

  Future<void> _clearPomodoroState(SharedPreferences prefs) async {
    await prefs.remove('pom_active');
    await prefs.remove('pom_break');
    await prefs.remove('pom_round');
    await prefs.remove('pom_minutes');
    await prefs.remove('pom_break_m');
    await prefs.remove('pom_deadline');
    await prefs.remove('pom_proj');
    await prefs.remove('pom_task');
    await prefs.remove('pom_sub');
  }

  // Load pomodoro state — dipanggil saat app dibuka kembali
  Future<void> _loadPomodoroState(SharedPreferences prefs) async {
    final active = prefs.getBool('pom_active') ?? false;
    if (!active) return;

    final deadlineStr = prefs.getString('pom_deadline');
    if (deadlineStr == null) return;

    final deadline = DateTime.tryParse(deadlineStr);
    if (deadline == null) return;

    pomodoroActive    = true;
    pomodoroIsBreak   = prefs.getBool('pom_break')   ?? false;
    pomodoroRound     = prefs.getInt ('pom_round')   ?? 0;
    pomodoroMinutes   = prefs.getInt ('pom_minutes') ?? 25;
    breakMinutes      = prefs.getInt ('pom_break_m') ?? 5;
    _pomodoroDeadline = deadline;

    final proj = prefs.getString('pom_proj') ?? '';
    final task = prefs.getString('pom_task') ?? '';
    final sub  = prefs.getString('pom_sub')  ?? '';
    pomodoroLinkedProjId = proj.isNotEmpty ? proj : null;
    pomodoroLinkedTaskId = task.isNotEmpty ? task : null;
    pomodoroLinkedSubId  = sub.isNotEmpty  ? sub  : null;

    // Kalau timer sudah habis saat app mati, credit dan set break
    final left = deadline.difference(DateTime.now()).inSeconds;
    if (left <= 0 && !pomodoroIsBreak) {
      _creditPomodoroTime();
      pomodoroRound++;
      pomodoroIsBreak   = true;
      _pomodoroDeadline = DateTime.now().add(Duration(minutes: breakMinutes));
      await _savePomodoroState();
    }

    _startTicker();
  }

  void _creditPomodoroTime() {
    if (pomodoroLinkedProjId == null || pomodoroLinkedTaskId == null) return;
    if (pomodoroLinkedSubId != null) {
      final s = _findSub(pomodoroLinkedProjId!, pomodoroLinkedTaskId!, pomodoroLinkedSubId!);
      if (s != null) { s.actualDuration += pomodoroMinutes; _save(); }
    } else {
      final t = _findTask(pomodoroLinkedProjId!, pomodoroLinkedTaskId!);
      if (t != null) { t.actualDuration += pomodoroMinutes; _save(); }
    }
    _saveHistorySnapshot();
  }

  void stopPomodoro() {
    // Credit partial time
    if (!pomodoroIsBreak && pomodoroActive && _pomodoroDeadline != null) {
      final totalSecs  = pomodoroMinutes * 60;
      final leftSecs   = _pomodoroDeadline!.difference(DateTime.now()).inSeconds.clamp(0, totalSecs);
      final elapsed    = (totalSecs - leftSecs) / 60.0;
      if (elapsed > 0.5 && pomodoroLinkedTaskId != null) {
        if (pomodoroLinkedSubId != null) {
          final s = _findSub(pomodoroLinkedProjId!, pomodoroLinkedTaskId!, pomodoroLinkedSubId!);
          if (s != null) { s.actualDuration += elapsed; _save(); }
        } else {
          final t = _findTask(pomodoroLinkedProjId!, pomodoroLinkedTaskId!);
          if (t != null) { t.actualDuration += elapsed; _save(); }
        }
        _saveHistorySnapshot();
      }
    }
    _pomodoroTicker?.cancel();
    pomodoroActive    = false;
    _pomodoroDeadline = null;
    pomodoroIsBreak   = false;
    SharedPreferences.getInstance().then(_clearPomodoroState);
    notifyListeners();
  }

  String get pomodoroLabel {
    final left = pomodoroSecondsLeft;
    final m = left ~/ 60;
    final s = left % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  // ── Focus streak ────────────────────────────────────────────────────────────
  int get currentStreak {
    int streak = 0;
    final now = DateTime.now();
    for (int i = 0; i < 365; i++) {
      final d   = now.subtract(Duration(days: i));
      final key = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      if ((dailyHistory[key] ?? 0) > 0) streak++;
      else if (i > 0) break;
    }
    return streak;
  }
} // end AppProvider

// ── PomodoroTarget data class ─────────────────────────────────────────────────
class PomodoroTarget {
  final String projId, taskId;
  final String? subId;
  final String projectName, taskName;
  final String? subName;
  final TaskCategory category;
  final int plannedMinutes;

  const PomodoroTarget({
    required this.projId, required this.taskId, this.subId,
    required this.projectName, required this.taskName, this.subName,
    required this.category, required this.plannedMinutes,
  });

  String get displayName => subName ?? taskName;
  String get breadcrumb  => subName != null ? '$taskName › $subName' : taskName;
  String get fullPath    => '$projectName › $breadcrumb';
}