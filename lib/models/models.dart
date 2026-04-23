import 'package:uuid/uuid.dart';

const _uuid = Uuid();
String genId() => _uuid.v4();

// ─── Category ────────────────────────────────────────────────────────────────
enum TaskCategory { ringan, menengah, tinggi, deep }

extension TaskCategoryX on TaskCategory {
  String get label {
    switch (this) {
      case TaskCategory.ringan:   return 'Ringan';
      case TaskCategory.menengah: return 'Menengah';
      case TaskCategory.tinggi:   return 'Tinggi';
      case TaskCategory.deep:     return 'Deep Work';
    }
  }
  String get emoji {
    switch (this) {
      case TaskCategory.ringan:   return '🟢';
      case TaskCategory.menengah: return '🟡';
      case TaskCategory.tinggi:   return '🟠';
      case TaskCategory.deep:     return '🔮';
    }
  }
  static TaskCategory fromString(String s) {
    switch (s) {
      case 'menengah': return TaskCategory.menengah;
      case 'tinggi':   return TaskCategory.tinggi;
      case 'deep':     return TaskCategory.deep;
      default:         return TaskCategory.ringan;
    }
  }
}

// ─── Note ────────────────────────────────────────────────────────────────────
class Note {
  String id;
  String text;
  DateTime timestamp;
  DateTime? editedAt;

  Note({String? id, required this.text, DateTime? timestamp, this.editedAt})
      : id = id ?? genId(),
        timestamp = timestamp ?? DateTime.now();

  factory Note.fromJson(Map<String, dynamic> j) => Note(
        id: j['id'],
        text: j['text'],
        timestamp: DateTime.fromMillisecondsSinceEpoch(j['timestamp']),
        editedAt: j['editedAt'] != null
            ? DateTime.fromMillisecondsSinceEpoch(j['editedAt'])
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'timestamp': timestamp.millisecondsSinceEpoch,
        if (editedAt != null) 'editedAt': editedAt!.millisecondsSinceEpoch,
      };
}

// ─── SubTask ─────────────────────────────────────────────────────────────────
class SubTask {
  String id;
  String name;
  TaskCategory category;
  double plannedDuration; // minutes
  double actualDuration;  // minutes
  String? activityId;
  List<Note> notes;
  bool isDone;

  SubTask({
    String? id,
    required this.name,
    this.category = TaskCategory.ringan,
    this.plannedDuration = 15,
    this.actualDuration = 0,
    this.activityId,
    List<Note>? notes,
    this.isDone = false,
  })  : id = id ?? genId(),
        notes = notes ?? [];

  double get progress => plannedDuration == 0
      ? (actualDuration > 0 ? 100 : 0)
      : (actualDuration / plannedDuration * 100).clamp(0, 100);

  factory SubTask.fromJson(Map<String, dynamic> j) => SubTask(
        id: j['id'],
        name: j['name'],
        category: TaskCategoryX.fromString(j['category'] ?? 'ringan'),
        plannedDuration: (j['plannedDuration'] ?? 15).toDouble(),
        actualDuration: (j['actualDuration'] ?? 0).toDouble(),
        activityId: j['activityId'],
        notes: (j['notes'] as List<dynamic>? ?? [])
            .map((n) => Note.fromJson(n))
            .toList(),
        isDone: j['isDone'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.name,
        'plannedDuration': plannedDuration,
        'actualDuration': actualDuration,
        'activityId': activityId,
        'notes': notes.map((n) => n.toJson()).toList(),
        'isDone': isDone,
      };

  SubTask copyWith({
    String? name,
    TaskCategory? category,
    double? plannedDuration,
    double? actualDuration,
    String? activityId,
    List<Note>? notes,
    bool? isDone,
  }) =>
      SubTask(
        id: id,
        name: name ?? this.name,
        category: category ?? this.category,
        plannedDuration: plannedDuration ?? this.plannedDuration,
        actualDuration: actualDuration ?? this.actualDuration,
        activityId: activityId ?? this.activityId,
        notes: notes ?? this.notes,
        isDone: isDone ?? this.isDone,
      );
}

// ─── Task ────────────────────────────────────────────────────────────────────
class Task {
  String id;
  String name;
  TaskCategory category;
  double plannedDuration;
  double actualDuration;
  String? activityId;
  List<Note> notes;
  List<SubTask> subtasks;
  bool isDone;
  bool fromMagic;
  String? magicProblem;
  String? startDate;
  String? endDate;

  Task({
    String? id,
    required this.name,
    this.category = TaskCategory.menengah,
    this.plannedDuration = 30,
    this.actualDuration = 0,
    this.activityId,
    List<Note>? notes,
    List<SubTask>? subtasks,
    this.isDone = false,
    this.fromMagic = false,
    this.magicProblem,
    this.startDate,
    this.endDate,
  })  : id = id ?? genId(),
        notes = notes ?? [],
        subtasks = subtasks ?? [];

  double get leafActual =>
      subtasks.isNotEmpty ? subtasks.fold(0, (s, t) => s + t.actualDuration) : actualDuration;

  double get leafPlanned =>
      subtasks.isNotEmpty ? subtasks.fold(0, (s, t) => s + t.plannedDuration) : plannedDuration;

  double get progress {
    if (subtasks.isNotEmpty) {
      final sum = subtasks.fold<double>(0, (s, t) => s + t.progress);
      return sum / subtasks.length;
    }
    if (plannedDuration == 0) return actualDuration > 0 ? 100 : 0;
    return (actualDuration / plannedDuration * 100).clamp(0, 100);
  }

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'],
        name: j['name'],
        category: TaskCategoryX.fromString(j['category'] ?? 'menengah'),
        plannedDuration: (j['plannedDuration'] ?? 30).toDouble(),
        actualDuration: (j['actualDuration'] ?? 0).toDouble(),
        activityId: j['activityId'],
        notes: (j['notes'] as List<dynamic>? ?? [])
            .map((n) => Note.fromJson(n))
            .toList(),
        subtasks: (j['subtasks'] as List<dynamic>? ?? [])
            .map((s) => SubTask.fromJson(s))
            .toList(),
        isDone: j['isDone'] ?? false,
        fromMagic: j['fromMagic'] ?? false,
        magicProblem: j['magicProblem'],
        startDate: j['startDate'],
        endDate: j['endDate'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.name,
        'plannedDuration': plannedDuration,
        'actualDuration': actualDuration,
        'activityId': activityId,
        'notes': notes.map((n) => n.toJson()).toList(),
        'subtasks': subtasks.map((s) => s.toJson()).toList(),
        'isDone': isDone,
        'fromMagic': fromMagic,
        'magicProblem': magicProblem,
        'startDate': startDate,
        'endDate': endDate,
      };
}

// ─── Project ─────────────────────────────────────────────────────────────────
class Project {
  String id;
  String name;
  String? description;
  String? startDate;
  String? endDate;
  List<Task> tasks;
  bool archived;
  DateTime? archivedAt;

  Project({
    String? id,
    required this.name,
    this.description,
    this.startDate,
    this.endDate,
    List<Task>? tasks,
    this.archived = false,
    this.archivedAt,
  })  : id = id ?? genId(),
        tasks = tasks ?? [];

  double get progress => tasks.isEmpty
      ? 0
      : tasks.fold<double>(0, (s, t) => s + t.progress) / tasks.length;

  double get totalActual => tasks.fold(0, (s, t) => s + t.leafActual);
  double get totalPlanned => tasks.fold(0, (s, t) => s + t.leafPlanned);

  factory Project.fromJson(Map<String, dynamic> j) => Project(
        id: j['id'],
        name: j['name'],
        description: j['description'],
        startDate: j['startDate'],
        endDate: j['endDate'],
        tasks: (j['tasks'] as List<dynamic>? ?? [])
            .map((t) => Task.fromJson(t))
            .toList(),
        archived: j['archived'] ?? false,
        archivedAt: j['archivedAt'] != null
            ? DateTime.parse(j['archivedAt'])
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'startDate': startDate,
        'endDate': endDate,
        'tasks': tasks.map((t) => t.toJson()).toList(),
        'archived': archived,
        if (archivedAt != null) 'archivedAt': archivedAt!.toIso8601String(),
      };
}

// ─── MasterActivity ──────────────────────────────────────────────────────────
class MasterActivity {
  String id;
  String name;
  TaskCategory category;
  int duration; // minutes
  String color; // hex

  MasterActivity({
    String? id,
    required this.name,
    this.category = TaskCategory.menengah,
    this.duration = 30,
    this.color = '#4f8dff',
  }) : id = id ?? genId();

  factory MasterActivity.fromJson(Map<String, dynamic> j) => MasterActivity(
        id: j['id'],
        name: j['name'],
        category: TaskCategoryX.fromString(j['category'] ?? 'menengah'),
        duration: j['duration'] ?? 30,
        color: j['color'] ?? '#4f8dff',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.name,
        'duration': duration,
        'color': color,
      };
}

// ─── MagicTask (AI result, not persisted as project) ─────────────────────────
class MagicSubItem {
  final String name;
  final int durationMinutes;
  MagicSubItem({required this.name, required this.durationMinutes});
  factory MagicSubItem.fromJson(Map<String, dynamic> j) =>
      MagicSubItem(name: j['name'] ?? '', durationMinutes: j['duration_minutes'] ?? 10);
}

class MagicTask {
  final String task;
  final int durationMinutes;
  final List<MagicSubItem> subtasks;
  MagicTask({required this.task, required this.durationMinutes, required this.subtasks});
  factory MagicTask.fromJson(Map<String, dynamic> j) => MagicTask(
        task: j['task'] ?? '',
        durationMinutes: j['duration_minutes'] ?? 30,
        subtasks: (j['subtasks'] as List<dynamic>? ?? [])
            .map((s) => MagicSubItem.fromJson(s))
            .toList(),
      );
}

class MagicResult {
  final String definisiMasalah;
  final String strategiGap;
  final List<String> tujuanUtama;
  final List<MagicTask> quickwinTasks;

  MagicResult({
    required this.definisiMasalah,
    required this.strategiGap,
    required this.tujuanUtama,
    required this.quickwinTasks,
  });

  factory MagicResult.fromJson(Map<String, dynamic> j) => MagicResult(
        definisiMasalah: j['definisi_masalah'] ?? '',
        strategiGap: j['strategi_gap'] ?? '',
        tujuanUtama: List<String>.from(j['tujuan_utama'] ?? []),
        quickwinTasks: (j['quickwin_tasks'] as List<dynamic>? ?? [])
            .map((t) => MagicTask.fromJson(t))
            .toList(),
      );
}
