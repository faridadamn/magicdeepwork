import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../services/groq_service.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';

class MagicScreen extends StatefulWidget {
  const MagicScreen({super.key});
  @override State<MagicScreen> createState() => _MagicScreenState();
}

class _MagicScreenState extends State<MagicScreen> {
  final _input = TextEditingController();
  bool _loading = false;
  String _loadingMsg = '🧠 Coach sedang membaca masalahmu...';
  String? _error;
  MagicResult? _result;
  final Set<int> _done = {};
  final Map<int, bool> _subOpen = {};
  final Map<String, bool> _subDone = {};

  static const _pills = [
    ('📱 Fokus WFH', 'Aku susah fokus kerja dari rumah, sering banget scroll medsos'),
    ('⏰ Prokrastinasi', 'Prokrastinasi terus, deadline numpuk'),
    ('🛍️ Mulai Bisnis', 'Pengen mulai bisnis online tapi bingung mulai dari mana'),
    ('💻 Overwhelmed', 'Mau belajar coding tapi sering merasa overwhelmed'),
  ];

  static const _loaderMsgs = [
    '🧠 Coach sedang membaca masalahmu...',
    '🎯 Mendefinisikan ulang masalah...',
    '🧩 Menyusun strategi...',
    '⚡ Menyiapkan quick win...',
    '🚀 Groq LPU memproses...',
  ];

  @override
  void dispose() { _input.dispose(); super.dispose(); }

  Future<void> _doMagic() async {
    final problem = _input.text.trim();
    final prov = context.read<AppProvider>();
    if (problem.isEmpty) { setState(() => _error = '⚠ Ceritakan masalahmu dulu ya!'); return; }
    if (prov.groqApiKey.trim().isEmpty) {
      setState(() => _error = '⚠ Groq API Key belum diisi. Isi di tab Settings.'); return;
    }
    setState(() { _loading = true; _error = null; _result = null; _done.clear(); _subOpen.clear(); _subDone.clear(); });
    int mi = 0;
    final ticker = Stream.periodic(const Duration(seconds: 1)).listen((_) {
      if (mounted) setState(() => _loadingMsg = _loaderMsgs[mi++ % _loaderMsgs.length]);
    });
    try {
      final result = await GroqService(prov.groqApiKey).analyze(problem);
      ticker.cancel();
      if (mounted) setState(() { _loading = false; _result = result; });
    } catch (e) {
      ticker.cancel();
      if (mounted) setState(() { _loading = false; _error = '✕ ${e.toString().replaceAll('Exception: ', '')}'; });
    }
  }

  void _reset() => setState(() { _result = null; _error = null; _input.clear(); _done.clear(); _subOpen.clear(); _subDone.clear(); });

  void _sendOne(int idx, BuildContext ctx) {
    final task = _result!.quickwinTasks[idx];
    showAppSheet(ctx, _SendToDeepWorkSheet(task: task, onSent: () {
      setState(() => _done.add(idx));
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
        content: Text('✅ "${task.task.substring(0, task.task.length.clamp(0, 30))}" terkirim!'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    }));
  }

  void _sendAll(BuildContext ctx) {
    final prov = ctx.read<AppProvider>();
    final result = _result!;
    final projName = _input.text.length > 80 ? '${_input.text.substring(0, 80)}…' : _input.text;
    var proj = prov.activeProjects.firstWhere((p) => p.name == projName, orElse: () => Project(name: ''));
    if (proj.name.isEmpty) {
      proj = Project(name: projName, description: 'AI Coach:\n${result.definisiMasalah}');
      prov.addProject(proj);
    }
    int sent = 0, totalSubs = 0;
    for (int i = 0; i < result.quickwinTasks.length; i++) {
      final item = result.quickwinTasks[i];
      if (proj.tasks.any((t) => t.name == item.task)) continue;
      final subs = item.subtasks.map((s) => SubTask(
        name: s.name, plannedDuration: s.durationMinutes.toDouble(),
        category: _catFromDuration(s.durationMinutes),
      )).toList();
      prov.addTask(proj.id, Task(
        name: item.task, plannedDuration: item.durationMinutes.toDouble(),
        category: _catFromDuration(item.durationMinutes), subtasks: subs, fromMagic: true,
      ));
      setState(() => _done.add(i));
      sent++; totalSubs += subs.length;
    }
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: Text('🚀 $sent task + $totalSubs subtask terkirim!'),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  TaskCategory _catFromDuration(int d) {
    if (d <= 15) return TaskCategory.ringan;
    if (d <= 30) return TaskCategory.menengah;
    if (d <= 60) return TaskCategory.tinggi;
    return TaskCategory.deep;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tx     = isDark ? AppColors.textDark  : AppColors.textLight;
    final tx2    = isDark ? AppColors.text2Dark : AppColors.text2Light;
    final tx3    = isDark ? AppColors.text3Dark : AppColors.text3Light;
    final surf   = isDark ? AppColors.surfaceDark  : AppColors.surfaceLight;
    final surf2  = isDark ? AppColors.surface2Dark : AppColors.surface2Light;
    final bord   = isDark ? AppColors.borderDark   : AppColors.borderLight;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
      children: [

        // ── Badge ──────────────────────────────────────────────────────
        Row(children: [
          NeonBadge(text: '✨ AI Productivity Coach', color: AppColors.magic),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(color: AppColors.purple, borderRadius: BorderRadius.circular(10)),
            child: const Text('⚡ by Groq', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white)),
          ),
        ]).animate().fadeIn(duration: 250.ms),
        const SizedBox(height: 14),

        // ── Title ──────────────────────────────────────────────────────
        Text('Magic\nTodo', style: GoogleFonts.spaceGrotesk(
          fontSize: 38, fontWeight: FontWeight.w800, letterSpacing: -1.5,
          height: 1.05, color: AppColors.magic,
        )).animate().fadeIn(delay: 60.ms),
        const SizedBox(height: 6),
        Text(
          'Ceritakan masalahmu. AI coach akan mendefinisikan, menyusun strategi, dan kasih quick win.',
          style: GoogleFonts.plusJakartaSans(fontSize: 13, color: tx2, fontWeight: FontWeight.w400, height: 1.5),
        ).animate().fadeIn(delay: 100.ms),
        const SizedBox(height: 20),

        // ── Input card ─────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          decoration: BoxDecoration(
            color: surf,
            border: Border.all(color: bord),
            borderRadius: BorderRadius.circular(20),
            boxShadow: isDark
                ? [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 12, offset: const Offset(0, 3))]
                : [BoxShadow(color: const Color(0xFF8C7B6A).withOpacity(0.10), blurRadius: 10, offset: const Offset(0, 3))],
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(child: TextField(
              controller: _input,
              maxLines: null,
              minLines: 1,
              style: GoogleFonts.plusJakartaSans(fontSize: 14, color: tx),
              decoration: InputDecoration(
                hintText: 'Ceritakan masalahmu...',
                hintStyle: GoogleFonts.plusJakartaSans(fontSize: 14, color: tx3),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
              onSubmitted: (_) => _doMagic(),
            )),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: MagicButton(label: '✨ Bantu!', onTap: _loading ? null : _doMagic),
            ),
          ]),
        ).animate().fadeIn(delay: 130.ms),
        const SizedBox(height: 12),

        // ── Suggestion pills ───────────────────────────────────────────
        Wrap(
          spacing: 8, 
          runSpacing: 8, 
          alignment: WrapAlignment.start,
          children: _pills.map((p) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () { _input.text = p.$2; _doMagic(); },
            child: Container(
              constraints: const BoxConstraints(minHeight: 32),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
              decoration: BoxDecoration(
                color: surf2,
                border: Border.all(color: bord),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(p.$1, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: tx2, fontWeight: FontWeight.w500)),
            ),
          )).toList()
        ).animate().fadeIn(delay: 160.ms),
        const SizedBox(height: 20),

        // ── Loader ─────────────────────────────────────────────────────
        if (_loading) ...[
          const Center(child: CircularProgressIndicator(color: AppColors.magic, strokeWidth: 2)),
          const SizedBox(height: 14),
          Center(child: Text(_loadingMsg,
              style: GoogleFonts.plusJakartaSans(fontSize: 13, color: tx2))),
          const SizedBox(height: 8),
          Center(child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(color: surf2, borderRadius: BorderRadius.circular(20)),
            child: Text('⚡ Groq LPU · Kecepatan kilat',
                style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.purple)),
          )),
        ],

        // ── Error ──────────────────────────────────────────────────────
        if (_error != null)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.accent4.withOpacity(0.08),
              border: Border.all(color: AppColors.accent4.withOpacity(0.25)),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(_error!, style: GoogleFonts.plusJakartaSans(color: AppColors.accent4, fontSize: 13)),
          ),

        // ── Result ─────────────────────────────────────────────────────
        if (_result != null) ..._buildResult(context, isDark, tx, tx2, tx3, surf, surf2, bord),
      ],
    );
  }

  List<Widget> _buildResult(BuildContext ctx, bool isDark, Color tx, Color tx2, Color tx3, Color surf, Color surf2, Color bord) {
    final r = _result!;
    return [
      // Definition
      _CoachCard(icon: '🎯', title: 'DEFINISI MASALAH', body: r.definisiMasalah, isDark: isDark, tx: tx, tx2: tx2),
      // Strategy
      _CoachCard(icon: '🧠', title: 'STRATEGI & GAP ANALYSIS', body: r.strategiGap, isDark: isDark, tx: tx, tx2: tx2),
      // Goals
      AppCard(child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start, 
        children: [
          _CoachHeader(icon: '🎪', title: 'TUJUAN UTAMA', isDark: isDark),
          const SizedBox(height: 12),
          ...r.tujuanUtama.asMap().entries.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 24, height: 24,
                decoration: BoxDecoration(
                  color: AppColors.magic.withOpacity(isDark ? 0.12 : 0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(child: Text('${e.key+1}',
                    style: GoogleFonts.spaceGrotesk(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.magic))),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(e.value, style: GoogleFonts.plusJakartaSans(fontSize: 13, height: 1.55, color: tx))),
            ]),
          )),
        ],
      )),

      // Quick win tasks
      AppCard(child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start, 
        children: [
          Row(children: [
            _CoachHeader(icon: '⚡', title: 'QUICK WIN', isDark: isDark),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.magic.withOpacity(0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('tap → kirim ke DeepWork',
                  style: GoogleFonts.plusJakartaSans(fontSize: 9, color: AppColors.magic, fontWeight: FontWeight.w600)),
            ),
          ]),
          const SizedBox(height: 12),
          ...r.quickwinTasks.asMap().entries.map((e) => _MagicTaskCard(
            idx: e.key, item: e.value,
            done: _done.contains(e.key),
            subOpen: _subOpen[e.key] ?? false,
            subDoneMap: _subDone,
            isDark: isDark, tx: tx, tx2: tx2, tx3: tx3, surf2: surf2, bord: bord,
            onToggle: () => setState(() { if (_done.contains(e.key)) _done.remove(e.key); else _done.add(e.key); }),
            onToggleSub: () => setState(() => _subOpen[e.key] = !(_subOpen[e.key] ?? false)),
            onSend: () => _sendOne(e.key, ctx),
            onSubCheck: (k) => setState(() => _subDone[k] = !(_subDone[k] ?? false)),
          )),
        ],
      )),

      // Stats row
      Row(children: [
          Expanded(child: _MagicStat(num: r.quickwinTasks.length.toString(), label: 'total task', isDark: isDark, tx: tx, tx2: tx2, bord: bord)),
          const SizedBox(width: 8),
          Expanded(child: _MagicStat(num: _done.length.toString(), label: 'selesai', isDark: isDark, tx: tx, tx2: tx2, bord: bord)),
          const SizedBox(width: 8),
          Expanded(child: _MagicStat(num: (r.quickwinTasks.length - _done.length).toString(), label: 'tersisa', isDark: isDark, tx: tx, tx2: tx2, bord: bord)),
        ]),
      
      const SizedBox(height: 14),

      // Footer buttons
      Wrap(spacing: 10, runSpacing: 8, children: [
        GhostButton(label: '↩ Masalah baru', onTap: _reset),
        GhostButton(label: '✕ Reset centang',
            onTap: () => setState(() { _done.clear(); _subDone.clear(); })),
        GestureDetector(behavior: HitTestBehavior.opaque,
          onTap: () => _sendAll(ctx),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppColors.gradientPrimary),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: AppColors.accent.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Text('🚀 Kirim Semua ke DeepWork',
                style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
          ),
        ),
      ]),
      const SizedBox(height: 16),
    ];
  }
}

// ── Magic task card ───────────────────────────────────────────────────────────
class _MagicTaskCard extends StatelessWidget {
  final int idx;
  final MagicTask item;
  final bool done, subOpen;
  final Map<String, bool> subDoneMap;
  final bool isDark;
  final Color tx, tx2, tx3, surf2, bord;
  final VoidCallback onToggle, onToggleSub, onSend;
  final ValueChanged<String> onSubCheck;

  const _MagicTaskCard({
    required this.idx, required this.item, required this.done, required this.subOpen,
    required this.subDoneMap, required this.isDark, required this.tx, required this.tx2,
    required this.tx3, required this.surf2, required this.bord,
    required this.onToggle, required this.onToggleSub, required this.onSend, required this.onSubCheck,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 50),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: done ? AppColors.magic.withOpacity(0.06) : surf2,
        border: Border.all(color: done ? AppColors.magic.withOpacity(0.2) : bord),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start, 
        children: [
        // Main row
        GestureDetector(behavior: HitTestBehavior.opaque,
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Check circle
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 24, height: 24,
                decoration: BoxDecoration(
                  color: done ? AppColors.magic : Colors.transparent,
                  border: Border.all(
                    color: done ? AppColors.magic : bord, width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: done
                    ? const Icon(Icons.check, size: 14, color: Colors.black)
                    : Center(child: Text('${idx+1}',
                        style: GoogleFonts.jetBrainsMono(fontSize: 10, color: tx3))),
              ),
              const SizedBox(width: 10),
              // Task text — flexible
              Expanded(child: Text(
                item.task,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13, color: done ? tx3 : tx,
                  decoration: done ? TextDecoration.lineThrough : null,
                  height: 1.45,
                ),
              )),
              const SizedBox(width: 8),
              // Duration badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.magic.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('⏱ ${item.durationMinutes}m',
                    style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.magic, fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
        ),

        // Send + subtask toggle row
        if (!done)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Row(children: [
              if (item.subtasks.isNotEmpty) ...[
                GestureDetector(behavior: HitTestBehavior.opaque,
                  onTap: onToggleSub,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    AnimatedRotation(
                      turns: subOpen ? 0.25 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(Icons.chevron_right_rounded, size: 14, color: tx3),
                    ),
                    const SizedBox(width: 3),
                    Text('${item.subtasks.length} langkah mikro',
                        style: GoogleFonts.plusJakartaSans(fontSize: 11, color: tx3, fontWeight: FontWeight.w600)),
                    if (item.subtasks.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(left: 5),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.purple.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('AI', style: GoogleFonts.plusJakartaSans(fontSize: 9, color: AppColors.purple, fontWeight: FontWeight.w700)),
                      ),
                  ]),
                ),
              ],
              const Spacer(),
              GestureDetector(behavior: HitTestBehavior.opaque,
                onTap: onSend,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: AppColors.gradientPrimary),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('→ DeepWork',
                      style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ]),
          ),

        // Subtasks expanded
        if (subOpen && item.subtasks.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: item.subtasks.asMap().entries.map((e) {
              final key     = '$idx-${e.key}';
              final subDone = subDoneMap[key] ?? false;
              return Container(
                margin: const EdgeInsets.only(bottom: 5),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.bg3Dark : AppColors.bg3Light,
                  border: const Border(left: BorderSide(color: AppColors.purple, width: 3)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  GestureDetector(behavior: HitTestBehavior.opaque,
                    onTap: () => onSubCheck(key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 16, height: 16, margin: const EdgeInsets.only(top: 1),
                      decoration: BoxDecoration(
                        color: subDone ? AppColors.purple : Colors.transparent,
                        border: Border.all(
                          color: subDone ? AppColors.purple
                              : (isDark ? AppColors.border2Dark : AppColors.border2Light),
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: subDone ? const Icon(Icons.check, size: 10, color: Colors.white) : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(e.value.name,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12, height: 1.4,
                        color: subDone ? tx3 : tx2,
                        decoration: subDone ? TextDecoration.lineThrough : null,
                      ))),
                  const SizedBox(width: 8),
                  Text('${e.value.durationMinutes}m',
                      style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.purple, fontWeight: FontWeight.w600)),
                ]),
              );
            }).toList()),
          ),
      ]),
    );
  }
}

// ── Coach card ────────────────────────────────────────────────────────────────
class _CoachCard extends StatelessWidget {
  final String icon, title, body;
  final bool isDark;
  final Color tx, tx2;
  const _CoachCard({required this.icon, required this.title, required this.body,
    required this.isDark, required this.tx, required this.tx2});

  @override
  Widget build(BuildContext context) => AppCard(child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start, 
    children: [
      _CoachHeader(icon: icon, title: title, isDark: isDark),
      const SizedBox(height: 12),
      Text(body, style: GoogleFonts.plusJakartaSans(fontSize: 13, height: 1.65, color: tx)),
    ],
  ));
}

class _CoachHeader extends StatelessWidget {
  final String icon, title;
  final bool isDark;
  const _CoachHeader({required this.icon, required this.title, required this.isDark});

  @override
  Widget build(BuildContext context) => Row(children: [
    Text(icon, style: const TextStyle(fontSize: 18)),
    const SizedBox(width: 10),
    Flexible(child: Text(title, style: GoogleFonts.plusJakartaSans(
      fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.7, color: AppColors.magic))),
  ]);
}

class _MagicStat extends StatelessWidget {
  final String num, label;
  final bool isDark;
  final Color tx, tx2, bord;
  const _MagicStat({required this.num, required this.label,
    required this.isDark, required this.tx, required this.tx2, required this.bord});

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 80),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      border: Border.all(color: bord),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(num, style: AppTypography.monoTimer(tx, 22)),
        const SizedBox(height: 3),
        Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: tx2)),
      ],
    ),
  );
}

// ── Send to DeepWork sheet ────────────────────────────────────────────────────
class _SendToDeepWorkSheet extends StatefulWidget {
  final MagicTask task;
  final VoidCallback onSent;
  const _SendToDeepWorkSheet({required this.task, required this.onSent});
  @override State<_SendToDeepWorkSheet> createState() => _SendToDeepWorkSheetState();
}

class _SendToDeepWorkSheetState extends State<_SendToDeepWorkSheet> {
  String? _projId;
  bool _newProj = true;
  TaskCategory _cat = TaskCategory.menengah;
  late int _duration;

  @override
  void initState() { super.initState(); _duration = widget.task.durationMinutes; }

  @override
  Widget build(BuildContext context) {
    final prov   = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tx     = isDark ? AppColors.textDark  : AppColors.textLight;
    final tx3    = isDark ? AppColors.text3Dark : AppColors.text3Light;
    final surf2  = isDark ? AppColors.surface2Dark : AppColors.surface2Light;
    final bord   = isDark ? AppColors.borderDark   : AppColors.borderLight;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min, 
        crossAxisAlignment: CrossAxisAlignment.start, 
        children: [
        const SheetHandle(),
        Text('🚀 Kirim ke DeepWork',
            style: GoogleFonts.spaceGrotesk(fontSize: 17, fontWeight: FontWeight.w700, color: tx)),
        const SizedBox(height: 12),
        // Task preview
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: surf2,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: bord),
          ),
          child: Text(widget.task.task,
              style: GoogleFonts.plusJakartaSans(fontSize: 13, color: tx, height: 1.4)),
        ),
        const SizedBox(height: 14),
        const SectionLabel('Masukkan ke Project'),
        DropdownButtonFormField<String>(
          value: _newProj ? '__new__' : _projId,
          isExpanded: true,
          items: [
            DropdownMenuItem(value: '__new__', child: Text('➕ Buat project baru',
                style: GoogleFonts.plusJakartaSans(fontSize: 13))),
            ...prov.activeProjects.map((p) => DropdownMenuItem(value: p.id,
                child: Text(p.name, overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(fontSize: 13)))),
          ],
          onChanged: (v) => setState(() { _newProj = v == '__new__'; _projId = _newProj ? null : v; }),
          decoration: const InputDecoration(),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionLabel('Kategori'),
            DropdownButtonFormField<TaskCategory>(
              value: _cat,
              isExpanded: true,
              items: TaskCategory.values.map((c) => DropdownMenuItem(value: c,
                  child: Text('${c.emoji} ${c.label}',
                      style: GoogleFonts.plusJakartaSans(fontSize: 12)))).toList(),
              onChanged: (v) => setState(() => _cat = v!),
              decoration: const InputDecoration(),
            ),
          ])),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionLabel('Durasi (menit)'),
            TextFormField(
              initialValue: _duration.toString(),
              keyboardType: TextInputType.number,
              style: GoogleFonts.plusJakartaSans(fontSize: 13),
              onChanged: (v) => _duration = int.tryParse(v) ?? _duration,
              decoration: const InputDecoration(),
            ),
          ])),
        ]),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: GestureDetector(behavior: HitTestBehavior.opaque,
            onTap: () {
              final prov = context.read<AppProvider>();
              Project proj;
              if (_newProj) {
                proj = Project(name: widget.task.task.length > 50
                    ? '${widget.task.task.substring(0, 50)}…' : widget.task.task);
                prov.addProject(proj);
              } else {
                proj = prov.activeProjects.firstWhere(
                    (p) => p.id == _projId, orElse: () => prov.activeProjects.first);
              }
              final subs = widget.task.subtasks.map((s) => SubTask(
                name: s.name, plannedDuration: s.durationMinutes.toDouble(),
                category: TaskCategory.ringan,
              )).toList();
              prov.addTask(proj.id, Task(
                name: widget.task.task, category: _cat,
                plannedDuration: _duration.toDouble(), subtasks: subs, fromMagic: true,
              ));
              Navigator.pop(context);
              widget.onSent();
            },
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.magic,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: AppColors.magic.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 3))],
              ),
              child: Center(child: Text('✅ Kirim ke DeepWork',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, color: const Color(0xFF0A0F1E)))),
            ),
          )),
          const SizedBox(width: 12),
          GhostButton(label: 'Batal', onTap: () => Navigator.pop(context)),
        ]),
      ]),
    );
  }
}