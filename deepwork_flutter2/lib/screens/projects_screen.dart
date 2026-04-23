import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';
import 'forms.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});
  @override State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  late ConfettiController _confetti;
  bool _archiveOpen = false;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(milliseconds: 800));
  }
  @override
  void dispose() { _confetti.dispose(); super.dispose(); }

  void _boom() { _confetti.play(); }

  @override
  Widget build(BuildContext context) {
    final prov   = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tx     = isDark ? AppColors.textDark  : AppColors.textLight;
    final tx3    = isDark ? AppColors.text3Dark : AppColors.text3Light;
    final surf2  = isDark ? AppColors.surface2Dark : AppColors.surface2Light;
    final bord   = isDark ? AppColors.borderDark   : AppColors.borderLight;

    return Stack(children: [
      // ── Main list ──────────────────────────────────────────────────
      ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
        children: [
          // Header
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Projects', style: GoogleFonts.spaceGrotesk(
                  fontSize: 22, fontWeight: FontWeight.w700, color: tx)),
              Text(
                '${prov.activeProjects.length} aktif'
                '${prov.archivedProjects.isNotEmpty ? ' · ${prov.archivedProjects.length} diarsip' : ''}',
                style: GoogleFonts.plusJakartaSans(fontSize: 11, color: tx3),
              ),
            ])),
            GestureDetector(
              onTap: () => showAppSheet(context, const AddProjectSheet()),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: AppColors.gradientPrimary),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: AppColors.accent.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
                ),
                child: Text('+ Project', style: GoogleFonts.plusJakartaSans(
                    color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
              ),
            ),
          ]),
          const SizedBox(height: 16),

          // Active projects
          if (prov.activeProjects.isEmpty)
            const EmptyState(emoji: '📂', text: 'Belum ada project.\nTap "+ Project" untuk mulai.')
          else
            for (final proj in prov.activeProjects)
              _ProjectCard(proj: proj, onBoom: _boom, isDark: isDark)
                  .animate().fadeIn(duration: 280.ms).slideY(begin: 0.05, end: 0),

          // Archive toggle
          if (prov.archivedProjects.isNotEmpty) ...[
            GestureDetector(
              onTap: () => setState(() => _archiveOpen = !_archiveOpen),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: surf2,
                  border: Border.all(color: bord),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(children: [
                  const Text('🗄', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Text('Arsip Project',
                      style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: tx3)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                      border: Border.all(color: bord),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${prov.archivedProjects.length}',
                        style: GoogleFonts.jetBrainsMono(fontSize: 10, fontWeight: FontWeight.w700, color: tx3)),
                  ),
                  const Spacer(),
                  AnimatedRotation(
                    turns: _archiveOpen ? 0.25 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.chevron_right_rounded, color: tx3, size: 18),
                  ),
                ]),
              ),
            ),
            if (_archiveOpen)
              for (final proj in prov.archivedProjects)
                _ArchivedProjectCard(proj: proj, isDark: isDark),
          ],
        ],
      ),

      // ── Quick Capture FAB ──────────────────────────────────────────
      Positioned(
        right: 16, bottom: 24,
        child: _QuickCaptureFab(isDark: isDark),
      ),

      // ── Confetti ───────────────────────────────────────────────────
      Align(
        alignment: Alignment.topCenter,
        child: ConfettiWidget(
          confettiController: _confetti,
          blastDirectionality: BlastDirectionality.explosive,
          numberOfParticles: 22,
          colors: const [AppColors.magic, AppColors.accent, AppColors.green, AppColors.accent5, AppColors.purple],
        ),
      ),
    ]);
  }
}

// ════════════════════════════════════════════════════════════════════════════
// ⭐ QUICK CAPTURE FAB — fitur killer: catat task instan dalam 2 detik
// ════════════════════════════════════════════════════════════════════════════
class _QuickCaptureFab extends StatefulWidget {
  final bool isDark;
  const _QuickCaptureFab({required this.isDark});
  @override State<_QuickCaptureFab> createState() => _QuickCaptureFabState();
}

class _QuickCaptureFabState extends State<_QuickCaptureFab>
    with SingleTickerProviderStateMixin {
  final _ctrl = TextEditingController();
  bool _open = false;
  late AnimationController _anim;
  late Animation<double> _scale;

  // Smart category hints
  static const _catKeywords = {
    TaskCategory.deep:     ['coding', 'develop', 'riset', 'design', 'write', 'analisis', 'buat', 'revisi'],
    TaskCategory.tinggi:   ['meeting', 'review', 'rapat', 'diskusi', 'presentasi', 'laporan'],
    TaskCategory.menengah: ['reply', 'email', 'cek', 'update', 'kirim', 'baca'],
    TaskCategory.ringan:   ['panggil', 'telpon', 'beli', 'bayar', 'daftar', 'info'],
  };

  TaskCategory _detectCategory(String text) {
    final lower = text.toLowerCase();
    for (final entry in _catKeywords.entries) {
      if (entry.value.any((k) => lower.contains(k))) return entry.key;
    }
    return TaskCategory.menengah;
  }

  @override
  void initState() {
    super.initState();
    _anim  = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
    _scale = CurvedAnimation(parent: _anim, curve: Curves.easeOutBack);
  }

  @override
  void dispose() { _ctrl.dispose(); _anim.dispose(); super.dispose(); }

  void _toggle() {
    setState(() => _open = !_open);
    if (_open) _anim.forward(); else _anim.reverse();
  }

  void _submit(BuildContext context) {
    final text = _ctrl.text.trim();
    if (text.isEmpty) { _toggle(); return; }
    final prov = context.read<AppProvider>();
    if (prov.activeProjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('⚠ Buat project dulu sebelum menambah task!'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      _toggle(); return;
    }
    final cat = _detectCategory(text);
    // Use first active project
    final proj = prov.activeProjects.first;
    prov.addTask(proj.id, Task(
      name: text, category: cat,
      plannedDuration: cat == TaskCategory.deep ? 90 : cat == TaskCategory.tinggi ? 45 : cat == TaskCategory.menengah ? 30 : 15,
    ));
    _ctrl.clear();
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Text('⚡ '),
        Expanded(child: Text('"$text" → ${proj.name}',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
            maxLines: 1, overflow: TextOverflow.ellipsis)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.categoryColor(cat.name).withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(cat.emoji, style: const TextStyle(fontSize: 11)),
        ),
      ]),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: const Duration(seconds: 2),
    ));
    _toggle();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final surf   = isDark ? AppColors.surfaceDark  : AppColors.surfaceLight;
    final bord   = isDark ? AppColors.borderDark   : AppColors.borderLight;
    final tx     = isDark ? AppColors.textDark     : AppColors.textLight;
    final tx3    = isDark ? AppColors.text3Dark    : AppColors.text3Light;

    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
      // Expanded input panel
      ScaleTransition(
        scale: _scale,
        alignment: Alignment.bottomRight,
        child: _open ? Container(
          width: 280,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: surf,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: bord),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black.withOpacity(0.4) : const Color(0xFF8C7B6A).withOpacity(0.18),
                blurRadius: 24, offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 0),
              child: Row(children: [
                Expanded(child: Text('⚡ Quick Capture',
                    style: GoogleFonts.spaceGrotesk(
                        fontSize: 14, fontWeight: FontWeight.w700, color: tx))),
                GestureDetector(
                  onTap: _toggle,
                  child: Icon(Icons.close_rounded, size: 18, color: tx3),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Text('Ketik task → Enter. Auto-detect kategori.',
                  style: GoogleFonts.plusJakartaSans(fontSize: 10, color: tx3)),
            ),
            // Text field
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
              child: TextField(
                controller: _ctrl,
                autofocus: true,
                style: GoogleFonts.plusJakartaSans(fontSize: 14, color: tx),
                decoration: InputDecoration(
                  hintText: 'Nama task baru...',
                  hintStyle: GoogleFonts.plusJakartaSans(fontSize: 14, color: tx3),
                  filled: true,
                  fillColor: isDark ? AppColors.bg2Dark : AppColors.bg2Light,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: bord),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: bord),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  suffixIcon: GestureDetector(
                    onTap: () => _submit(context),
                    child: Container(
                      margin: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: AppColors.gradientPrimary),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.send_rounded, color: Colors.white, size: 16),
                    ),
                  ),
                ),
                onSubmitted: (_) => _submit(context),
              ),
            ),
            // Category hint chips
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: _CategoryHints(
                ctrl: _ctrl, isDark: isDark,
                onDetect: (cat) => setState(() {}),
              ),
            ),
          ]),
        ) : const SizedBox.shrink(),
      ),

      // FAB button
      GestureDetector(
        onTap: _toggle,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 56, height: 56,
          decoration: BoxDecoration(
            gradient: _open
                ? const LinearGradient(colors: [AppColors.accent4, AppColors.accent4])
                : const LinearGradient(colors: AppColors.gradientPrimary),
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(
              color: (_open ? AppColors.accent4 : AppColors.accent).withOpacity(0.4),
              blurRadius: 16, offset: const Offset(0, 5),
            )],
          ),
          child: AnimatedRotation(
            turns: _open ? 0.125 : 0,
            duration: const Duration(milliseconds: 200),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
          ),
        ),
      ),
    ]);
  }
}

// ── Category hint chips under quick capture input ─────────────────────────────
class _CategoryHints extends StatefulWidget {
  final TextEditingController ctrl;
  final bool isDark;
  final ValueChanged<TaskCategory> onDetect;
  const _CategoryHints({required this.ctrl, required this.isDark, required this.onDetect});
  @override State<_CategoryHints> createState() => _CategoryHintsState();
}

class _CategoryHintsState extends State<_CategoryHints> {
  static const _catKeywords = {
    TaskCategory.deep:     ['coding', 'develop', 'riset', 'design', 'write', 'analisis', 'buat', 'revisi'],
    TaskCategory.tinggi:   ['meeting', 'review', 'rapat', 'diskusi', 'presentasi', 'laporan'],
    TaskCategory.menengah: ['reply', 'email', 'cek', 'update', 'kirim', 'baca'],
    TaskCategory.ringan:   ['panggil', 'telpon', 'beli', 'bayar', 'daftar', 'info'],
  };

  TaskCategory? _detected;

  @override
  void initState() {
    super.initState();
    widget.ctrl.addListener(_detect);
  }
  @override void dispose() { widget.ctrl.removeListener(_detect); super.dispose(); }

  void _detect() {
    final lower = widget.ctrl.text.toLowerCase();
    TaskCategory? found;
    for (final entry in _catKeywords.entries) {
      if (entry.value.any((k) => lower.contains(k))) { found = entry.key; break; }
    }
    if (found != _detected) {
      setState(() => _detected = found);
      if (found != null) widget.onDetect(found);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tx3 = widget.isDark ? AppColors.text3Dark : AppColors.text3Light;
    return Row(children: [
      if (_detected != null) ...[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.categoryColor(_detected!.name).withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.categoryColor(_detected!.name).withOpacity(0.35)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.auto_awesome_rounded, size: 10, color: AppColors.accent),
            const SizedBox(width: 4),
            Text('Auto: ${_detected!.emoji} ${_detected!.label}',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 10, fontWeight: FontWeight.w700,
                    color: AppColors.categoryColor(_detected!.name))),
          ]),
        ),
      ] else ...[
        Text('Auto-detect kategori dari teks',
            style: GoogleFonts.plusJakartaSans(fontSize: 10, color: tx3)),
      ],
    ]);
  }
}

// ── Active project card ───────────────────────────────────────────────────────
class _ProjectCard extends StatefulWidget {
  final Project proj;
  final VoidCallback onBoom;
  final bool isDark;
  const _ProjectCard({required this.proj, required this.onBoom, required this.isDark});
  @override State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  @override
  Widget build(BuildContext context) {
    final proj   = widget.proj;
    final prov   = context.read<AppProvider>();
    final isDark = widget.isDark;
    final surf   = isDark ? AppColors.surfaceDark  : AppColors.surfaceLight;
    final bord   = isDark ? AppColors.borderDark   : AppColors.borderLight;
    final tx     = isDark ? AppColors.textDark     : AppColors.textLight;
    final tx3    = isDark ? AppColors.text3Dark    : AppColors.text3Light;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: surf,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: bord),
        boxShadow: isDark
            ? [BoxShadow(color: Colors.black.withOpacity(0.22), blurRadius: 14, offset: const Offset(0, 4))]
            : [BoxShadow(color: const Color(0xFF8C7B6A).withOpacity(0.10), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 10, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 4, height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: AppColors.gradientPrimary,
                    begin: Alignment.topCenter, end: Alignment.bottomCenter),
                  borderRadius: BorderRadius.circular(4),
                )),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(proj.name, style: GoogleFonts.spaceGrotesk(
                    fontSize: 15, fontWeight: FontWeight.w700, color: tx)),
                const SizedBox(height: 2),
                Text(
                  '${proj.tasks.length} tasks · ${proj.totalPlanned.round()}m plan · ${proj.totalActual.round()}m real',
                  style: GoogleFonts.plusJakartaSans(fontSize: 10, color: tx3),
                ),
                if (proj.startDate != null || proj.endDate != null)
                  Text(
                    [if (proj.startDate != null) '📅 ${proj.startDate}',
                     if (proj.endDate != null) '🎯 ${proj.endDate}'].join('  '),
                    style: GoogleFonts.plusJakartaSans(fontSize: 10, color: tx3),
                  ),
              ])),
              // Action icons — compact
              Row(mainAxisSize: MainAxisSize.min, children: [
                _IconBtn(icon: Icons.edit_outlined, color: AppColors.accent, size: 17,
                    onTap: () => showAppSheet(context, EditProjectSheet(proj: proj))),
                _IconBtn(icon: Icons.archive_outlined, color: tx3, size: 17,
                    onTap: () {
                      prov.archiveProject(proj.id);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('🗄 "${proj.name}" diarsipkan'),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        duration: const Duration(seconds: 2),
                      ));
                    }),
                _IconBtn(icon: Icons.delete_outline_rounded, color: AppColors.accent4, size: 17,
                    onTap: () => showDialog(context: context, builder: (_) => AlertDialog(
                      title: const Text('Hapus project?'),
                      content: Text('Semua task akan ikut terhapus.', style: GoogleFonts.plusJakartaSans(fontSize: 13)),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                        TextButton(onPressed: () { Navigator.pop(context); prov.deleteProject(proj.id); },
                            child: const Text('Hapus', style: TextStyle(color: AppColors.accent4))),
                      ],
                    ))),
              ]),
            ]),
            const SizedBox(height: 10),
            AppProgressBar(percent: proj.progress),
            const SizedBox(height: 4),
            Text('${proj.progress.toStringAsFixed(1)}% selesai',
                style: GoogleFonts.plusJakartaSans(fontSize: 10, color: tx3)),
          ]),
        ),

        // Tasks
        if (proj.tasks.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Text('Belum ada task.',
                style: GoogleFonts.plusJakartaSans(fontSize: 13, color: tx3)),
          )
        else
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            onReorder: (o, n) => context.read<AppProvider>().reorderTasks(proj.id, o, n),
            children: proj.tasks.map((task) =>
              _TaskItem(key: ValueKey(task.id), proj: proj, task: task,
                  onBoom: widget.onBoom, isDark: isDark),
            ).toList(),
          ),
      ]),
    );
  }
}

// ── Task item ─────────────────────────────────────────────────────────────────
class _TaskItem extends StatefulWidget {
  final Project proj;
  final Task task;
  final VoidCallback onBoom;
  final bool isDark;
  const _TaskItem({super.key, required this.proj, required this.task,
    required this.onBoom, required this.isDark});
  @override State<_TaskItem> createState() => _TaskItemState();
}

class _TaskItemState extends State<_TaskItem> {
  bool _subsOpen = false;
  bool _notesOpen = false;

  @override
  Widget build(BuildContext context) {
    final prov    = context.watch<AppProvider>();
    final task    = widget.task;
    final proj    = widget.proj;
    final isDark  = widget.isDark;
    final running = prov.isTaskRunning(task.id);
    final act     = prov.findActivity(task.activityId);
    final tx      = isDark ? AppColors.textDark  : AppColors.textLight;
    final tx2     = isDark ? AppColors.text2Dark : AppColors.text2Light;
    final tx3     = isDark ? AppColors.text3Dark : AppColors.text3Light;
    final taskBg  = isDark ? AppColors.bg2Dark : AppColors.bg2Light;
    final bord    = isDark ? AppColors.borderDark : AppColors.borderLight;
    final catColor = AppColors.categoryColor(task.category.name, light: !isDark);

    final timerStr = running
        ? prov.currentTimerLabel
        : formatSeconds((task.actualDuration * 60).round());

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: task.isDone ? AppColors.green.withOpacity(isDark ? 0.06 : 0.05) : taskBg,
        border: Border.all(
          color: running ? AppColors.accent
              : task.isDone ? AppColors.green.withOpacity(0.25)
              : bord,
          width: running ? 1.5 : 1,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // Category stripe
            Container(width: 3, decoration: BoxDecoration(
              color: catColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14), bottomLeft: Radius.circular(14)),
            )),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // Name row
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    GestureDetector(
                      onTap: () {
                        prov.toggleTaskDone(proj.id, task.id);
                        if (!task.isDone) widget.onBoom();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 22, height: 22, margin: const EdgeInsets.only(top: 1),
                        decoration: BoxDecoration(
                          color: task.isDone ? AppColors.green : Colors.transparent,
                          border: Border.all(
                            color: task.isDone ? AppColors.green
                                : (isDark ? AppColors.border2Dark : AppColors.border2Light),
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: task.isDone
                            ? const Icon(Icons.check, size: 14, color: Colors.black)
                            : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(
                      task.name + (task.fromMagic ? ' ✨' : ''),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13, fontWeight: FontWeight.w600,
                        decoration: task.isDone ? TextDecoration.lineThrough : null,
                        color: task.isDone ? tx3 : tx,
                        height: 1.4,
                      ),
                    )),
                    ReorderableDragStartListener(
                      index: proj.tasks.indexOf(task),
                      child: Icon(Icons.drag_handle_rounded, color: tx3, size: 18),
                    ),
                  ]),
                  const SizedBox(height: 5),
                  // Dates
                  if (task.startDate != null || task.endDate != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text(
                        [if (task.startDate != null) '📅 ${task.startDate}',
                         if (task.endDate != null) '🎯 ${task.endDate}'].join('  '),
                        style: GoogleFonts.plusJakartaSans(fontSize: 10, color: tx3),
                      ),
                    ),
                  // Meta chips
                  Wrap(spacing: 6, runSpacing: 4, children: [
                    CategoryChip(task.category),
                    if (act != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.hexToColor(act.color).withOpacity(0.14),
                          border: Border.all(color: AppColors.hexToColor(act.color).withOpacity(0.35)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('🎯 ${act.name}', style: GoogleFonts.plusJakartaSans(
                            fontSize: 10, color: AppColors.hexToColor(act.color), fontWeight: FontWeight.w600)),
                      ),
                    TimerChip(time: timerStr, running: running),
                    Text('${task.plannedDuration.round()}m',
                        style: GoogleFonts.plusJakartaSans(fontSize: 10, color: tx3)),
                  ]),
                  const SizedBox(height: 7),
                  // Action buttons
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    ActionBtn(
                      label: running ? '⏹ Stop' : '▶ Start',
                      color: running ? AppColors.accent4 : AppColors.green,
                      onTap: () => running ? prov.stopTimer() : prov.startTimer(proj.id, task.id),
                    ),
                    ActionBtn(label: '📝', color: AppColors.accent5,
                        onTap: () => showAppSheet(context, NoteSheet(projId: proj.id, taskId: task.id))),
                    ActionBtn(label: '✏️', color: AppColors.accent,
                        onTap: () => showAppSheet(context, EditTaskSheet(proj: proj, task: task))),
                    ActionBtn(label: '✕', color: AppColors.accent4, onTap: () =>
                        showDialog(context: context, builder: (_) => AlertDialog(
                          title: const Text('Hapus task?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                            TextButton(onPressed: () { Navigator.pop(context); prov.deleteTask(proj.id, task.id); },
                                child: const Text('Hapus', style: TextStyle(color: AppColors.accent4))),
                          ],
                        ))),
                  ]),
                ]),
              ),
            ),
          ]),
        ),

        // Notes toggle
        if (task.notes.isNotEmpty) ...[
          GestureDetector(
            onTap: () => setState(() => _notesOpen = !_notesOpen),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 2, 14, 4),
              child: Row(children: [
                AnimatedRotation(turns: _notesOpen ? 0.25 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(Icons.chevron_right_rounded, size: 14, color: tx3)),
                const SizedBox(width: 4),
                Text('📝 ${task.notes.length} catatan',
                    style: GoogleFonts.plusJakartaSans(fontSize: 11, color: tx3, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
          if (_notesOpen)
            for (final n in task.notes)
              _NoteItem(note: n, projId: proj.id, taskId: task.id, isDark: isDark),
        ],

        // Subtasks toggle
        if (task.subtasks.isNotEmpty) ...[
          GestureDetector(
            onTap: () => setState(() => _subsOpen = !_subsOpen),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 2, 14, 6),
              child: Row(children: [
                AnimatedRotation(turns: _subsOpen ? 0.25 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(Icons.chevron_right_rounded, size: 14, color: tx3)),
                const SizedBox(width: 4),
                Text('🔹 ${task.subtasks.length} subtask',
                    style: GoogleFonts.plusJakartaSans(fontSize: 11, color: tx3, fontWeight: FontWeight.w600)),
                const SizedBox(width: 6),
                Builder(builder: (_) {
                  final done = task.subtasks.where((s) => s.isDone).length;
                  if (done == 0) return const SizedBox();
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppColors.green.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('$done/${task.subtasks.length} done',
                        style: GoogleFonts.plusJakartaSans(fontSize: 9, color: AppColors.green, fontWeight: FontWeight.w700)),
                  );
                }),
              ]),
            ),
          ),
          if (_subsOpen)
            for (final sub in task.subtasks)
              _SubTaskItem(proj: proj, task: task, sub: sub, onBoom: widget.onBoom, isDark: isDark),
        ],
      ]),
    );
  }
}

// ── SubTask item ──────────────────────────────────────────────────────────────
class _SubTaskItem extends StatefulWidget {
  final Project proj;
  final Task task;
  final SubTask sub;
  final VoidCallback onBoom;
  final bool isDark;
  const _SubTaskItem({required this.proj, required this.task, required this.sub,
    required this.onBoom, required this.isDark});
  @override State<_SubTaskItem> createState() => _SubTaskItemState();
}

class _SubTaskItemState extends State<_SubTaskItem> {
  bool _notesOpen = false;

  @override
  Widget build(BuildContext context) {
    final prov    = context.watch<AppProvider>();
    final sub     = widget.sub;
    final isDark  = widget.isDark;
    final running = prov.isTaskRunning(widget.task.id, subId: sub.id);
    final act     = prov.findActivity(sub.activityId);
    final tx2     = isDark ? AppColors.text2Dark : AppColors.text2Light;
    final tx3     = isDark ? AppColors.text3Dark : AppColors.text3Light;
    final tx      = isDark ? AppColors.textDark  : AppColors.textLight;
    final subBg   = isDark ? AppColors.bg3Dark   : AppColors.bg3Light;

    final timerStr = running ? prov.currentTimerLabel
        : formatSeconds((sub.actualDuration * 60).round());

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 10, 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: sub.isDone ? AppColors.purple.withOpacity(0.05) : subBg,
        border: Border(left: BorderSide(color: AppColors.purple.withOpacity(0.6), width: 3)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Name + check
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          GestureDetector(
            onTap: () {
              prov.toggleSubDone(widget.proj.id, widget.task.id, sub.id);
              if (!sub.isDone) widget.onBoom();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 18, height: 18, margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                color: sub.isDone ? AppColors.purple : Colors.transparent,
                border: Border.all(
                  color: sub.isDone ? AppColors.purple
                      : (isDark ? AppColors.border2Dark : AppColors.border2Light),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(5),
              ),
              child: sub.isDone ? const Icon(Icons.check, size: 11, color: Colors.white) : null,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(
            sub.name,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12, fontWeight: FontWeight.w500,
              decoration: sub.isDone ? TextDecoration.lineThrough : null,
              color: sub.isDone ? tx3 : tx2, height: 1.4,
            ),
          )),
        ]),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 4, children: [
          CategoryChip(sub.category),
          if (act != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.hexToColor(act.color).withOpacity(0.14),
                border: Border.all(color: AppColors.hexToColor(act.color).withOpacity(0.35)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('🎯 ${act.name}', style: GoogleFonts.plusJakartaSans(
                  fontSize: 10, color: AppColors.hexToColor(act.color), fontWeight: FontWeight.w600)),
            ),
          TimerChip(time: timerStr, running: running),
          Text('${sub.plannedDuration.round()}m',
              style: GoogleFonts.plusJakartaSans(fontSize: 10, color: tx3)),
        ]),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          ActionBtn(
            label: running ? '⏹ Stop' : '▶ Start',
            color: running ? AppColors.accent4 : AppColors.green,
            onTap: () => running
                ? prov.stopTimer()
                : prov.startTimer(widget.proj.id, widget.task.id, subId: sub.id),
          ),
          ActionBtn(label: '📝', color: AppColors.accent5,
              onTap: () => showAppSheet(context, NoteSheet(
                  projId: widget.proj.id, taskId: widget.task.id, subId: sub.id))),
          ActionBtn(label: '✏️', color: AppColors.accent,
              onTap: () => showAppSheet(context, EditSubSheet(
                  proj: widget.proj, task: widget.task, sub: sub))),
          ActionBtn(label: '✕', color: AppColors.accent4, onTap: () =>
              showDialog(context: context, builder: (_) => AlertDialog(
                title: const Text('Hapus subtask?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                  TextButton(onPressed: () { Navigator.pop(context); prov.deleteSubTask(widget.proj.id, widget.task.id, sub.id); },
                      child: const Text('Hapus', style: TextStyle(color: AppColors.accent4))),
                ],
              ))),
        ]),
        // Sub-notes
        if (sub.notes.isNotEmpty) ...[
          GestureDetector(
            onTap: () => setState(() => _notesOpen = !_notesOpen),
            child: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Row(children: [
                AnimatedRotation(turns: _notesOpen ? 0.25 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(Icons.chevron_right_rounded, size: 12, color: tx3)),
                const SizedBox(width: 3),
                Text('📝 ${sub.notes.length} catatan',
                    style: GoogleFonts.plusJakartaSans(fontSize: 10, color: tx3, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
          if (_notesOpen)
            for (final n in sub.notes)
              _NoteItem(note: n, projId: widget.proj.id, taskId: widget.task.id, subId: sub.id, isDark: isDark),
        ],
      ]),
    );
  }
}

// ── Note item ─────────────────────────────────────────────────────────────────
class _NoteItem extends StatelessWidget {
  final Note note;
  final String projId, taskId;
  final String? subId;
  final bool isDark;
  const _NoteItem({required this.note, required this.projId, required this.taskId,
    this.subId, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final prov = context.read<AppProvider>();
    final tx2  = isDark ? AppColors.text2Dark : AppColors.text2Light;
    final tx3  = isDark ? AppColors.text3Dark : AppColors.text3Light;

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.accent5.withOpacity(isDark ? 0.06 : 0.07),
        border: Border.all(color: AppColors.accent5.withOpacity(0.20)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(
            _fmtTs(note.timestamp),
            style: GoogleFonts.jetBrainsMono(fontSize: 9, color: tx3),
          )),
          GestureDetector(
            onTap: () => showAppSheet(context, NoteSheet(
                projId: projId, taskId: taskId, subId: subId, existingNote: note)),
            child: Icon(Icons.edit_outlined, size: 14, color: tx3),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => prov.deleteNote(projId, taskId, subId, note.id),
            child: const Icon(Icons.close_rounded, size: 14, color: AppColors.accent4),
          ),
        ]),
        const SizedBox(height: 5),
        Text(note.text, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: tx2, height: 1.45)),
      ]),
    );
  }

  String _fmtTs(DateTime d) {
    const m = ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Ags','Sep','Okt','Nov','Des'];
    return '${d.day} ${m[d.month-1]} · ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';
  }
}

// ── Archived project card ─────────────────────────────────────────────────────
class _ArchivedProjectCard extends StatelessWidget {
  final Project proj;
  final bool isDark;
  const _ArchivedProjectCard({required this.proj, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final prov = context.read<AppProvider>();
    final tx   = isDark ? AppColors.text2Dark : AppColors.text2Light;
    final tx3  = isDark ? AppColors.text3Dark : AppColors.text3Light;
    final surf = isDark ? AppColors.surfaceDark.withOpacity(0.6) : AppColors.surfaceLight.withOpacity(0.75);
    final bord = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: surf,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: bord, style: BorderStyle.solid),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(proj.name,
                    style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w700, color: tx))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surface2Dark : AppColors.surface2Light,
                    border: Border.all(color: bord),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('🗄 Diarsip',
                      style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w700, color: tx3)),
                ),
              ]),
              Text('${proj.tasks.length} tasks · ${proj.totalActual.round()}m real',
                  style: GoogleFonts.plusJakartaSans(fontSize: 10, color: tx3)),
            ])),
            IconButton(
              icon: const Icon(Icons.restore_rounded, size: 18, color: AppColors.accent),
              tooltip: 'Pulihkan',
              onPressed: () {
                prov.unarchiveProject(proj.id);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('↩ "${proj.name}" dipulihkan'),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  duration: const Duration(seconds: 2),
                ));
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.accent4),
              onPressed: () => showDialog(context: context, builder: (_) => AlertDialog(
                title: const Text('Hapus project?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                  TextButton(onPressed: () { Navigator.pop(context); prov.deleteProject(proj.id); },
                      child: const Text('Hapus', style: TextStyle(color: AppColors.accent4))),
                ],
              )),
            ),
          ]),
        ),
        AppProgressBar(percent: proj.progress),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
          child: Column(children: proj.tasks.map((t) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(children: [
              Icon(t.isDone ? Icons.check_circle_outline : Icons.radio_button_unchecked,
                  size: 13, color: t.isDone ? AppColors.green : tx3),
              const SizedBox(width: 7),
              Expanded(child: Text(t.name, style: GoogleFonts.plusJakartaSans(
                fontSize: 12, color: t.isDone ? tx3 : tx,
                decoration: t.isDone ? TextDecoration.lineThrough : null,
              ))),
              if (t.subtasks.isNotEmpty)
                Text('${t.subtasks.where((s) => s.isDone).length}/${t.subtasks.length} sub',
                    style: GoogleFonts.plusJakartaSans(fontSize: 9, color: tx3)),
              const SizedBox(width: 4),
              Text('${t.actualDuration.round()}m',
                  style: GoogleFonts.plusJakartaSans(fontSize: 9, color: tx3)),
            ]),
          )).toList()),
        ),
      ]),
    );
  }
}

// ── Tiny icon button ──────────────────────────────────────────────────────────
class _IconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.color, required this.size, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.all(6),
      child: Icon(icon, color: color, size: size),
    ),
  );
}
