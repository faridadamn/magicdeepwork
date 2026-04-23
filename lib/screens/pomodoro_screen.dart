import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'package:deepwork_magic/models/models.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});
  @override State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  static const _presets = [15, 25, 45, 60, 90];

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  // ── Task picker bottom sheet ────────────────────────────────────────────
  void _showTaskPicker(BuildContext context) {
    final prov    = context.read<AppProvider>();
    final targets = prov.pomodoroTargets;
    final isDark  = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => ChangeNotifierProvider.value(
        value: prov,
        child: _TaskPickerSheet(targets: targets),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov    = context.watch<AppProvider>();
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final active  = prov.pomodoroActive;
    final isBreak = prov.pomodoroIsBreak;
    final target  = prov.currentPomodoroTarget;

    final totalSecs = (isBreak ? prov.breakMinutes : prov.pomodoroMinutes) * 60;
    final progress  = totalSecs > 0
        ? 1.0 - (prov.pomodoroSecondsLeft / totalSecs)
        : 0.0;

    final ringColors = isBreak
        ? AppColors.gradientSuccess
        : (target != null
            ? AppColors.categoryGradient(target.category.name)
            : AppColors.gradientPrimary);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [

        // ── Header ───────────────────────────────────────────────────────
        Row(children: [
          Expanded(
            child: Text('Focus Timer', style: Theme.of(context).textTheme.headlineLarge),
          ),
          // Streak badge
          _StreakBadge(streak: prov.currentStreak),
        ]).animate().fadeIn(duration: 300.ms),
        const SizedBox(height: 4),
        Text(
          isBreak
              ? '☕ Waktu istirahat — lepas sebentar'
              : target != null
                  ? 'Sedang mengerjakan: ${target.displayName}'
                  : 'Pilih task atau mulai timer bebas',
          style: GoogleFonts.plusJakartaSans(
              fontSize: 12, color: isDark ? AppColors.text2Dark : AppColors.text2Light),
          maxLines: 1, overflow: TextOverflow.ellipsis,
        ).animate().fadeIn(delay: 100.ms),
        const SizedBox(height: 28),

        // ── Ring timer ───────────────────────────────────────────────────
        Center(
          child: AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => _RingTimer(
              progress: progress,
              label: prov.pomodoroLabel,
              active: active,
              isBreak: isBreak,
              round: prov.pomodoroRound,
              ringColors: ringColors,
              pulseValue: _pulseCtrl.value,
              isDark: isDark,
            ),
          ),
        ),
        const SizedBox(height: 32),

        // ── Task selector card ───────────────────────────────────────────
        if (!active) ...[
          _TaskSelectorCard(
            target: target,
            isDark: isDark,
            onTap: () => _showTaskPicker(context),
          ).animate().fadeIn(delay: 150.ms),
          const SizedBox(height: 14),

          // ── Duration presets ───────────────────────────────────────────
          if (target == null) ...[
            Text('DURASI',
                style: AppTypography.caption(isDark)),
            const SizedBox(height: 8),
            _PresetRow(
              presets: _presets,
              selected: prov.pomodoroMinutes,
              onSelect: (m) {
                prov.pomodoroMinutes = m;
                (context as Element).markNeedsBuild();
              },
              isDark: isDark,
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 16),
          ] else ...[
            // Show task planned duration info
            _TaskDurationInfo(target: target, isDark: isDark)
                .animate().fadeIn(delay: 160.ms),
            const SizedBox(height: 16),
          ],
        ],

        // ── Start / Stop button ──────────────────────────────────────────
        _ControlButton(
          active: active,
          isBreak: isBreak,
          onStart: () => context.read<AppProvider>().startPomodoro(),
          onStop:  () => context.read<AppProvider>().stopPomodoro(),
          ringColors: ringColors,
        ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.3, end: 0),
        const SizedBox(height: 24),

        // ── Round tracker ────────────────────────────────────────────────
        _RoundTracker(round: prov.pomodoroRound)
            .animate().fadeIn(delay: 300.ms),
        const SizedBox(height: 20),

        // ── Tip card ─────────────────────────────────────────────────────
        _TipCard(isBreak: isBreak, isDark: isDark)
            .animate().fadeIn(delay: 350.ms),
      ],
    );
  }
}

// ── Task selector card ────────────────────────────────────────────────────────
class _TaskSelectorCard extends StatelessWidget {
  final PomodoroTarget? target;
  final bool isDark;
  final VoidCallback onTap;
  const _TaskSelectorCard({required this.target, required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasTarget = target != null;
    final catColor  = hasTarget
        ? AppColors.categoryColor(target!.category.name, light: !isDark)
        : (isDark ? AppColors.text3Dark : AppColors.text3Light);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: hasTarget ? catColor.withOpacity(0.4) : (isDark ? AppColors.borderDark : AppColors.borderLight),
            width: hasTarget ? 1.5 : 1,
          ),
          boxShadow: isDark && hasTarget
              ? [BoxShadow(color: catColor.withOpacity(0.12), blurRadius: 12)]
              : [],
        ),
        child: Row(children: [
          // Category dot / icon
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 44, height: 44,
            decoration: BoxDecoration(
              gradient: hasTarget
                  ? LinearGradient(colors: AppColors.categoryGradient(target!.category.name))
                  : null,
              color: hasTarget ? null : (isDark ? AppColors.surface2Dark : AppColors.surface2Light),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              hasTarget ? Icons.task_alt_rounded : Icons.add_task_rounded,
              color: hasTarget ? Colors.white : (isDark ? AppColors.text3Dark : AppColors.text3Light),
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              hasTarget ? target!.displayName : 'Pilih Task / Subtask',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14, fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textDark : AppColors.textLight,
              ),
              maxLines: 1, overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              hasTarget ? target!.fullPath : 'Ketuk untuk memilih dari daftar task',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: isDark ? AppColors.text2Dark : AppColors.text2Light,
              ),
              maxLines: 1, overflow: TextOverflow.ellipsis,
            ),
          ])),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right_rounded,
              color: isDark ? AppColors.text3Dark : AppColors.text3Light),
        ]),
      ),
    );
  }
}

// ── Task picker bottom sheet ──────────────────────────────────────────────────
class _TaskPickerSheet extends StatefulWidget {
  final List<PomodoroTarget> targets;
  const _TaskPickerSheet({required this.targets});
  @override State<_TaskPickerSheet> createState() => _TaskPickerSheetState();
}

class _TaskPickerSheetState extends State<_TaskPickerSheet> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final prov   = context.read<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final current = prov.currentPomodoroTarget;

    final filtered = _search.isEmpty
        ? widget.targets
        : widget.targets
            .where((t) =>
                t.displayName.toLowerCase().contains(_search.toLowerCase()) ||
                t.projectName.toLowerCase().contains(_search.toLowerCase()))
            .toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      maxChildSize: 0.92,
      minChildSize: 0.4,
      builder: (_, sc) => Column(children: [
        // Handle
        Center(
          child: Container(
            margin: const EdgeInsets.only(top: 12, bottom: 10),
            width: 36, height: 4,
            decoration: BoxDecoration(
              color: isDark ? AppColors.border2Dark : AppColors.borderLight,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Row(children: [
            Text('Pilih Task untuk Fokus',
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 17, fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.textDark : AppColors.textLight)),
            const Spacer(),
            // "Free timer" option
            GestureDetector(
              onTap: () {
                prov.setPomodoroTarget(null);
                Navigator.pop(context);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surface2Dark : AppColors.surface2Light,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                ),
                child: Text('Timer bebas',
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 11, fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.text2Dark : AppColors.text2Light)),
              ),
            ),
          ]),
        ),
        // Search field
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: InputDecoration(
              hintText: 'Cari task...',
              prefixIcon: Icon(Icons.search_rounded,
                  size: 18, color: isDark ? AppColors.text3Dark : AppColors.text3Light),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            style: GoogleFonts.plusJakartaSans(fontSize: 14,
                color: isDark ? AppColors.textDark : AppColors.textLight),
          ),
        ),
        // List
        if (filtered.isEmpty)
          Expanded(
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('🎉', style: TextStyle(fontSize: 36)),
                const SizedBox(height: 10),
                Text(widget.targets.isEmpty
                    ? 'Belum ada task aktif.\nBuat project & task dulu!'
                    : 'Tidak ada task yang cocok.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: isDark ? AppColors.text2Dark : AppColors.text2Light)),
              ]),
            ),
          )
        else
          Expanded(
            child: ListView.builder(
              controller: sc,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final t      = filtered[i];
                final sel    = current?.taskId == t.taskId && current?.subId == t.subId;
                final color  = AppColors.categoryColor(t.category.name, light: !isDark);
                return GestureDetector(
                  onTap: () {
                    prov.setPomodoroTarget(t);
                    Navigator.pop(context);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: sel
                          ? color.withOpacity(0.1)
                          : (isDark ? AppColors.surface2Dark : AppColors.surfaceLight),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: sel ? color.withOpacity(0.45) : (isDark ? AppColors.borderDark : AppColors.borderLight),
                        width: sel ? 1.5 : 1,
                      ),
                    ),
                    child: Row(children: [
                      // Category stripe
                      Container(
                        width: 4, height: 44,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                              colors: AppColors.categoryGradient(t.category.name),
                              begin: Alignment.topCenter, end: Alignment.bottomCenter),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        // Task/subtask name
                        Row(children: [
                          if (t.subId != null) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                color: AppColors.purple.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text('SUB',
                                  style: GoogleFonts.jetBrainsMono(
                                      fontSize: 8, fontWeight: FontWeight.w700, color: AppColors.purple)),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Expanded(
                            child: Text(t.displayName,
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14, fontWeight: FontWeight.w600,
                                    color: isDark ? AppColors.textDark : AppColors.textLight),
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                        ]),
                        const SizedBox(height: 3),
                        // Breadcrumb
                        Text('${t.projectName} › ${t.taskName}',
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: isDark ? AppColors.text2Dark : AppColors.text2Light),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ])),
                      const SizedBox(width: 10),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        // Duration badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('${t.plannedMinutes}m',
                              style: AppTypography.monoTimer(color, 11)),
                        ),
                        const SizedBox(height: 4),
                        // Category chip
                        Text(t.category.emoji,
                            style: const TextStyle(fontSize: 14)),
                      ]),
                      if (sel) ...[
                        const SizedBox(width: 8),
                        Icon(Icons.check_circle_rounded, color: color, size: 20),
                      ],
                    ]),
                  ),
                );
              },
            ),
          ),
      ]),
    );
  }
}

// ── Task duration info card ───────────────────────────────────────────────────
class _TaskDurationInfo extends StatelessWidget {
  final PomodoroTarget target;
  final bool isDark;
  const _TaskDurationInfo({required this.target, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final prov  = context.watch<AppProvider>();
    final color = AppColors.categoryColor(target.category.name, light: !isDark);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.bg2Dark : AppColors.bg2Light,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Row(children: [
        // Duration presets (compact)
        Expanded(
          child: Wrap(spacing: 8, children: [15, 25, 45].map((m) => GestureDetector(
            onTap: () {
              prov.pomodoroMinutes = m;
              (context as Element).markNeedsBuild();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: prov.pomodoroMinutes == m
                    ? color.withOpacity(0.15)
                    : Colors.transparent,
                border: Border.all(
                  color: prov.pomodoroMinutes == m ? color : (isDark ? AppColors.borderDark : AppColors.borderLight),
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('${m}m',
                  style: AppTypography.monoTimer(
                      prov.pomodoroMinutes == m ? color : (isDark ? AppColors.text2Dark : AppColors.text2Light), 12)),
            ),
          )).toList()),
        ),
        const SizedBox(width: 8),
        Text('Target ${target.plannedMinutes}m',
            style: GoogleFonts.plusJakartaSans(
                fontSize: 11, color: isDark ? AppColors.text3Dark : AppColors.text3Light)),
      ]),
    );
  }
}

// ── Start/Stop control button ─────────────────────────────────────────────────
class _ControlButton extends StatefulWidget {
  final bool active, isBreak;
  final VoidCallback onStart, onStop;
  final List<Color> ringColors;
  const _ControlButton({required this.active, required this.isBreak,
    required this.onStart, required this.onStop, required this.ringColors});
  @override State<_ControlButton> createState() => _ControlButtonState();
}

class _ControlButtonState extends State<_ControlButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        if (widget.active) widget.onStop(); else widget.onStart();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            gradient: widget.active
                ? const LinearGradient(colors: AppColors.gradientDanger)
                : LinearGradient(colors: widget.ringColors),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: (widget.active ? AppColors.accent4 : widget.ringColors.first).withOpacity(0.35),
                blurRadius: 16, offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(widget.active ? Icons.stop_rounded : Icons.play_arrow_rounded,
                color: Colors.white, size: 26),
            const SizedBox(width: 8),
            Text(
              widget.active
                  ? (widget.isBreak ? 'Skip Istirahat' : 'Stop Sesi')
                  : 'Mulai Fokus',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
            ),
          ]),
        ),
      ),
    );
  }
}

// ── Ring timer widget ─────────────────────────────────────────────────────────
class _RingTimer extends StatelessWidget {
  final double progress, pulseValue;
  final String label;
  final bool active, isBreak, isDark;
  final int round;
  final List<Color> ringColors;

  const _RingTimer({
    required this.progress, required this.label,
    required this.active, required this.isBreak,
    required this.round, required this.ringColors,
    required this.pulseValue, required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final size = 240.0;
    return SizedBox(
      width: size, height: size,
      child: Stack(alignment: Alignment.center, children: [
        // Outer glow when active
        if (active)
          Container(
            width: size + 20 + pulseValue * 18,
            height: size + 20 + pulseValue * 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(
                color: ringColors.first.withOpacity(0.08 + pulseValue * 0.07),
                blurRadius: 40 + pulseValue * 20,
                spreadRadius: 4,
              )],
            ),
          ),
        // Ring
        CustomPaint(
          size: Size(size, size),
          painter: _RingPainter(
            progress: progress,
            trackColor: isDark ? AppColors.borderDark : AppColors.borderLight,
            progressColors: ringColors,
            strokeWidth: 10,
          ),
        ),
        // Center
        Column(mainAxisSize: MainAxisSize.min, children: [
          if (active)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: ringColors.first.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: ringColors.first.withOpacity(0.3)),
              ),
              child: Text(
                isBreak ? '☕ ISTIRAHAT' : '🍅 SESI #${round + 1}',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 10, fontWeight: FontWeight.w700, color: ringColors.first),
              ),
            ),
          Text(label, style: AppTypography.monoTimer(
              isDark ? AppColors.textDark : AppColors.textLight, 46)),
          Text(
            isBreak ? 'waktu istirahat' : 'waktu fokus',
            style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: isDark ? AppColors.text2Dark : AppColors.text2Light),
          ),
        ]),
      ]),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final List<Color> progressColors;
  final double strokeWidth;
  const _RingPainter({required this.progress, required this.trackColor,
    required this.progressColors, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2;
    final r  = (size.width - strokeWidth) / 2;
    canvas.drawCircle(Offset(cx, cy), r, Paint()
      ..color = trackColor ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth ..strokeCap = StrokeCap.round);
    if (progress <= 0) return;
    final rect    = Rect.fromCircle(center: Offset(cx, cy), radius: r);
    final sweep   = 2 * pi * progress;
    const startA  = -pi / 2;
    canvas.drawArc(rect, startA, sweep, false, Paint()
      ..shader = SweepGradient(
          startAngle: startA, endAngle: startA + sweep,
          colors: progressColors,
          transform: const GradientRotation(-pi / 2))
          .createShader(rect)
      ..style = PaintingStyle.stroke ..strokeWidth = strokeWidth ..strokeCap = StrokeCap.round);
    // End dot
    final ex = cx + r * cos(startA + sweep), ey = cy + r * sin(startA + sweep);
    canvas.drawCircle(Offset(ex, ey), strokeWidth / 2 + 1.5, Paint()
      ..color = progressColors.last
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.trackColor != trackColor;
}

// ── Streak badge ──────────────────────────────────────────────────────────────
class _StreakBadge extends StatelessWidget {
  final int streak;
  const _StreakBadge({required this.streak});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          AppColors.accent5.withOpacity(0.18),
          AppColors.orange.withOpacity(0.1),
        ]),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accent5.withOpacity(0.3)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Text('🔥', style: TextStyle(fontSize: 14)),
        const SizedBox(width: 5),
        Text('$streak',
            style: AppTypography.monoTimer(AppColors.accent5, 16)),
        const SizedBox(width: 4),
        Text('hari', style: GoogleFonts.plusJakartaSans(
            fontSize: 10, color: isDark ? AppColors.accent5 : AppColors.orangeOnLight,
            fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

// ── Round dots ────────────────────────────────────────────────────────────────
class _RoundTracker extends StatelessWidget {
  final int round;
  const _RoundTracker({required this.round});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(children: [
      Text('SESI SELESAI', style: AppTypography.caption(isDark)),
      const SizedBox(height: 10),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(8, (i) {
        final done = i < round;
        final isLong = (i + 1) % 4 == 0;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: done ? 13 : 10, height: done ? 13 : 10,
          decoration: BoxDecoration(
            gradient: done
                ? LinearGradient(colors: isLong ? AppColors.gradientMagic : AppColors.gradientPrimary)
                : null,
            color: done ? null : (isDark ? AppColors.surface2Dark : AppColors.surface2Light),
            shape: BoxShape.circle,
            border: Border.all(color: done ? Colors.transparent
                : (isDark ? AppColors.borderDark : AppColors.borderLight)),
            boxShadow: done ? [BoxShadow(
              color: (isLong ? AppColors.magic : AppColors.accent).withOpacity(0.4),
              blurRadius: 8,
            )] : [],
          ),
        );
      })),
      if (round >= 4)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: NeonBadge(text: '🏆 ${round ~/ 4}x sesi panjang!', color: AppColors.magic),
        ),
    ]);
  }
}

// ── Tip card ──────────────────────────────────────────────────────────────────
class _TipCard extends StatelessWidget {
  final bool isBreak, isDark;
  const _TipCard({required this.isBreak, required this.isDark});

  static const _focus = [
    '📵 Matikan notifikasi HP selama sesi berlangsung',
    '🎧 Musik instrumental atau white noise bisa bantu fokus',
    '🌊 Satu task besar per sesi — tidak multitasking',
    '📐 Siapkan meja rapi sebelum mulai sesi',
  ];
  static const _rest = [
    '🚶 Berdiri dan gerak ringan selama 5 menit',
    '👁 Aturan 20-20-20: tatap objek jauh selama 20 detik',
    '💧 Minum air putih — dehidrasi = fokus menurun',
    '🌿 Lihat ke luar jendela, istirahatkan mata dari layar',
  ];

  @override
  Widget build(BuildContext context) {
    final tips = isBreak ? _rest : _focus;
    final tip  = tips[DateTime.now().minute % tips.length];
    final color = isBreak ? AppColors.green : AppColors.accent;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isBreak ? AppColors.gradientSuccess : AppColors.gradientPrimary),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            isBreak ? Icons.self_improvement_rounded : Icons.tips_and_updates_rounded,
            color: Colors.white, size: 20,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(isBreak ? 'Tips Istirahat' : 'Tips Fokus',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 13, fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.textDark : AppColors.textLight)),
          const SizedBox(height: 4),
          Text(tip, style: GoogleFonts.plusJakartaSans(
              fontSize: 12, color: isDark ? AppColors.text2Dark : AppColors.text2Light,
              height: 1.5)),
        ])),
      ]),
    );
  }
}

// ── Preset row ────────────────────────────────────────────────────────────────
class _PresetRow extends StatelessWidget {
  final List<int> presets;
  final int selected;
  final ValueChanged<int> onSelect;
  final bool isDark;
  const _PresetRow({required this.presets, required this.selected,
    required this.onSelect, required this.isDark});

  @override
  Widget build(BuildContext context) => Row(
    children: presets.map((m) => Expanded(
      child: GestureDetector(
        onTap: () => onSelect(m),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: selected == m
                ? const LinearGradient(colors: AppColors.gradientPrimary)
                : null,
            color: selected == m ? null : (isDark ? AppColors.surface2Dark : AppColors.surface2Light),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected == m
                  ? Colors.transparent
                  : (isDark ? AppColors.borderDark : AppColors.borderLight),
            ),
            boxShadow: selected == m
                ? [BoxShadow(color: AppColors.accent.withOpacity(0.3), blurRadius: 10)]
                : [],
          ),
          child: Column(children: [
            Text('$m', style: AppTypography.monoTimer(
                selected == m ? Colors.white : (isDark ? AppColors.text2Dark : AppColors.text2Light), 18)),
            Text('min', style: GoogleFonts.plusJakartaSans(
                fontSize: 9,
                color: selected == m ? Colors.white70 : (isDark ? AppColors.text3Dark : AppColors.text3Light))),
          ]),
        ),
      ),
    )).toList(),
  );
}
