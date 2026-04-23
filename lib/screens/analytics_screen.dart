import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov  = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final th    = Theme.of(context).textTheme;
    final tx    = isDark ? AppColors.textDark  : AppColors.textLight;
    final tx2   = isDark ? AppColors.text2Dark : AppColors.text2Light;
    final tx3   = isDark ? AppColors.text3Dark : AppColors.text3Light;

    final streak    = prov.currentStreak;
    final bestDay   = _bestDay(prov);
    final doneTasks = prov.projects.fold<int>(0, (s, p) => s + p.tasks.where((t) => t.isDone).length);
    final totalTasks= prov.projects.fold<int>(0, (s, p) => s + p.tasks.length);
    final compRate  = totalTasks > 0 ? doneTasks / totalTasks : 0.0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
      children: [

        // ── Header ──────────────────────────────────────────────────────
        Text('Analytics', style: th.headlineLarge!.copyWith(color: tx))
            .animate().fadeIn(duration: 280.ms),
        Text('Performa & kebiasaan fokusmu',
            style: GoogleFonts.plusJakartaSans(fontSize: 12, color: tx3, fontWeight: FontWeight.w500))
            .animate().fadeIn(delay: 80.ms),
        const SizedBox(height: 18),

        // ── Hero metric cards ────────────────────────────────────────────
        Row(children: [
          Expanded(child: _HeroCard(
            gradient: AppColors.gradientWarm,
            icon: Icons.local_fire_department_rounded,
            value: '$streak',
            label: 'Hari Streak',
            sub: streak >= 14 ? '🏆 Luar biasa!' : streak >= 7 ? '🔥 Top form!' : 'Jangan berhenti!',
            isDark: isDark,
          )),
          const SizedBox(width: 10),
          Expanded(child: _HeroCard(
            gradient: AppColors.gradientPrimary,
            icon: Icons.timer_rounded,
            value: bestDay == 0 ? '-' : '${bestDay.round()}m',
            label: 'Best Day',
            sub: 'Rekord pribadi',
            isDark: isDark,
          )),
        ]).animate().fadeIn(delay: 130.ms).slideY(begin: 0.15, end: 0),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _HeroCard(
            gradient: AppColors.gradientSuccess,
            icon: Icons.check_circle_outline_rounded,
            value: '$doneTasks',
            label: 'Task Selesai',
            sub: '${(compRate * 100).round()}% completion',
            isDark: isDark,
          )),
          const SizedBox(width: 10),
          Expanded(child: _HeroCard(
            gradient: [AppColors.purple, AppColors.accent2],
            icon: Icons.folder_copy_rounded,
            value: '${prov.projects.length}',
            label: 'Total Project',
            sub: '${prov.activeProjects.length} aktif',
            isDark: isDark,
          )),
        ]).animate().fadeIn(delay: 170.ms).slideY(begin: 0.15, end: 0),
        const SizedBox(height: 16),

        // ── Completion ring ──────────────────────────────────────────────
        AppCard(
          child: Row(children: [
            CircularProgress(
              percent: compRate * 100,
              size: 80,
              colors: AppColors.gradientSuccess,
              strokeWidth: 7,
            ),
            const SizedBox(width: 18),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Task Completion Rate',
                  style: GoogleFonts.spaceGrotesk(fontSize: 15, fontWeight: FontWeight.w700, color: tx)),
              const SizedBox(height: 4),
              Text('$doneTasks dari $totalTasks task sudah selesai',
                  style: GoogleFonts.plusJakartaSans(fontSize: 12, color: tx2)),
              const SizedBox(height: 8),
              AppProgressBar(
                percent: compRate * 100,
                colors: AppColors.gradientSuccess,
                height: 6,
              ),
            ])),
          ]),
        ).animate().fadeIn(delay: 200.ms),

        // ── Activity heatmap ─────────────────────────────────────────────
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              NeonBadge(text: '🗓 AKTIVITAS 12 MINGGU', color: AppColors.accent),
              const Spacer(),
              Text('gelap = fokus lebih lama',
                  style: GoogleFonts.plusJakartaSans(fontSize: 9, color: tx3)),
            ]),
            const SizedBox(height: 16),
            _HeatMap(history: prov.dailyHistory, isDark: isDark),
          ]),
        ).animate().fadeIn(delay: 260.ms),

        // ── Weekly bars ──────────────────────────────────────────────────
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              NeonBadge(text: '📊 7 HARI TERAKHIR', color: AppColors.accentCyan),
              const Spacer(),
              Text('${prov.weekMinutes.round()}m minggu ini',
                  style: GoogleFonts.plusJakartaSans(fontSize: 10, color: tx2, fontWeight: FontWeight.w600)),
            ]),
            const SizedBox(height: 18),
            _WeeklyBars(history: prov.dailyHistory, isDark: isDark),
          ]),
        ).animate().fadeIn(delay: 310.ms),

        // ── Category breakdown ───────────────────────────────────────────
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            NeonBadge(text: '🎯 BREAKDOWN KATEGORI', color: AppColors.accent5),
            const SizedBox(height: 16),
            _CategoryBreakdown(dist: prov.categoryDistribution, isDark: isDark),
          ]),
        ).animate().fadeIn(delay: 360.ms),

        // ── ⭐ WEEKLY REPORT CARD — premium feature ───────────────────────
        _WeeklyReportCard(provider: prov, isDark: isDark)
            .animate().fadeIn(delay: 420.ms).slideY(begin: 0.1, end: 0),
      ],
    );
  }

  double _bestDay(AppProvider p) =>
      p.dailyHistory.isEmpty ? 0 : p.dailyHistory.values.fold(0.0, (m, v) => v > m ? v : m);
}

// ── Hero card ─────────────────────────────────────────────────────────────────
class _HeroCard extends StatelessWidget {
  final List<Color> gradient;
  final IconData icon;
  final String value, label, sub;
  final bool isDark;
  const _HeroCard({required this.gradient, required this.icon,
    required this.value, required this.label, required this.sub, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final bg     = isDark ? AppColors.surfaceDark  : AppColors.surfaceLight;
    final border = isDark ? AppColors.borderDark   : AppColors.borderLight;
    final tx     = isDark ? AppColors.textDark     : AppColors.textLight;
    final tx2    = isDark ? AppColors.text2Dark    : AppColors.text2Light;
    final tx3    = isDark ? AppColors.text3Dark    : AppColors.text3Light;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
        boxShadow: isDark
            ? [BoxShadow(color: Colors.black.withOpacity(0.22), blurRadius: 12, offset: const Offset(0, 4))]
            : [BoxShadow(color: const Color(0xFF8C7B6A).withOpacity(0.11), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Row(children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: gradient),
            borderRadius: BorderRadius.circular(13),
            boxShadow: [BoxShadow(color: gradient.first.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: AppTypography.monoTimer(tx, 20)),
          Text(label, style: GoogleFonts.plusJakartaSans(
              fontSize: 11, fontWeight: FontWeight.w600, color: tx2)),
          Text(sub, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: tx3)),
        ])),
      ]),
    );
  }
}

// ── Activity heatmap — theme-aware ────────────────────────────────────────────
class _HeatMap extends StatelessWidget {
  final Map<String, double> history;
  final bool isDark;
  const _HeatMap({required this.history, required this.isDark});

  static const _dayLabels = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];

  @override
  Widget build(BuildContext context) {
    final now     = DateTime.now();
    final maxVal  = history.values.fold(0.0, (m, v) => v > m ? v : m);
    final emptyC  = isDark ? AppColors.surface2Dark : AppColors.surface2Light;
    final tx3     = isDark ? AppColors.text3Dark    : AppColors.text3Light;

    final cells = <DateTime>[];
    for (int i = 83; i >= 0; i--) cells.add(now.subtract(Duration(days: i)));

    Color _cellColor(double intensity) {
      if (intensity == 0) return emptyC;
      // Gradient from muted→vivid based on intensity
      if (intensity < 0.2)  return AppColors.accent.withOpacity(isDark ? 0.2 : 0.25);
      if (intensity < 0.45) return AppColors.accent.withOpacity(isDark ? 0.45 : 0.5);
      if (intensity < 0.7)  return AppColors.accent.withOpacity(isDark ? 0.7 : 0.75);
      return isDark ? AppColors.accentCyan : AppColors.accentOnLight;
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        // Day labels
        Column(crossAxisAlignment: CrossAxisAlignment.center, children: _dayLabels.map((d) =>
            SizedBox(height: 14, child: Text(d, style: GoogleFonts.jetBrainsMono(fontSize: 7.5, color: tx3)))
        ).toList()),
        const SizedBox(width: 5),
        Expanded(
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 12, mainAxisSpacing: 3, crossAxisSpacing: 3,
            ),
            itemCount: 84,
            itemBuilder: (_, i) {
              final d   = cells[i];
              final key = '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
              final val       = history[key] ?? 0;
              final intensity = maxVal > 0 ? (val / maxVal).clamp(0.0, 1.0) : 0.0;
              final c         = _cellColor(intensity);
              final isToday   = d.day == now.day && d.month == now.month && d.year == now.year;

              return Tooltip(
                message: val > 0 ? '${d.day}/${d.month}: ${val.round()}m' : '${d.day}/${d.month}: –',
                child: Container(
                  decoration: BoxDecoration(
                    color: c,
                    borderRadius: BorderRadius.circular(3),
                    border: isToday ? Border.all(color: AppColors.magic, width: 1) : null,
                    boxShadow: intensity > 0.6 && isDark
                        ? [BoxShadow(color: AppColors.accent.withOpacity(0.28 * intensity), blurRadius: 4)]
                        : [],
                  ),
                ),
              );
            },
          ),
        ),
      ]),
      const SizedBox(height: 10),
      // Legend
      Row(children: [
        Text('Sedikit', style: GoogleFonts.plusJakartaSans(fontSize: 9, color: tx3)),
        const SizedBox(width: 6),
        ...List.generate(5, (i) => Container(
          width: 11, height: 11, margin: const EdgeInsets.only(right: 3),
          decoration: BoxDecoration(
            color: i == 0 ? emptyC : AppColors.accent.withOpacity(0.2 + i * 0.18),
            borderRadius: BorderRadius.circular(2),
          ),
        )),
        Text('Banyak', style: GoogleFonts.plusJakartaSans(fontSize: 9, color: tx3)),
        const Spacer(),
        Container(width: 9, height: 9, decoration: BoxDecoration(
          border: Border.all(color: AppColors.magic, width: 1),
          borderRadius: BorderRadius.circular(2),
        )),
        const SizedBox(width: 4),
        Text('Hari ini', style: GoogleFonts.plusJakartaSans(fontSize: 9, color: tx3)),
      ]),
    ]);
  }
}

// ── Weekly bar chart — theme-aware ────────────────────────────────────────────
class _WeeklyBars extends StatelessWidget {
  final Map<String, double> history;
  final bool isDark;
  const _WeeklyBars({required this.history, required this.isDark});

  static const _days = ['Min','Sen','Sel','Rab','Kam','Jum','Sab'];

  @override
  Widget build(BuildContext context) {
    final now   = DateTime.now();
    final vals  = List.generate(7, (i) {
      final d   = now.subtract(Duration(days: 6 - i));
      final key = '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
      return history[key] ?? 0.0;
    });
    final dates = List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));
    final maxV  = vals.fold(0.0, (m, v) => v > m ? v : m);
    final tx3   = isDark ? AppColors.text3Dark : AppColors.text3Light;
    final magicText = isDark ? AppColors.magic : AppColors.magicOnLight;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(7, (i) {
        final isToday = dates[i].day == now.day && dates[i].month == now.month;
        final height  = maxV > 0 ? (vals[i] / maxV * 120).clamp(4.0, 120.0) : 4.0;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (vals[i] > 0)
                Text('${vals[i].round()}',
                    style: GoogleFonts.jetBrainsMono(fontSize: 8, color: isToday ? magicText : tx3)),
              const SizedBox(height: 3),
              AnimatedContainer(
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                height: height,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter, end: Alignment.topCenter,
                    colors: isToday
                        ? AppColors.gradientMagic
                        : AppColors.gradientPrimary,
                  ),
                  borderRadius: BorderRadius.circular(7),
                  boxShadow: vals[i] > 0 ? [BoxShadow(
                    color: (isToday ? AppColors.magic : AppColors.accent).withOpacity(isDark ? 0.35 : 0.20),
                    blurRadius: 8, offset: const Offset(0, -2),
                  )] : [],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isToday ? 'Hari\nini' : _days[dates[i].weekday % 7],
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 9,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                  color: isToday ? magicText : tx3,
                ),
              ),
            ]),
          ),
        );
      }),
    );
  }
}

// ── Category breakdown — theme-aware ─────────────────────────────────────────
class _CategoryBreakdown extends StatelessWidget {
  final Map<TaskCategory, double> dist;
  final bool isDark;
  const _CategoryBreakdown({required this.dist, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final total = dist.values.fold(0.0, (s, v) => s + v);
    if (total == 0) return const EmptyState(emoji: '📊', text: 'Belum ada data fokus.\nMulai sesi timer untuk mencatat.');

    return Column(children: TaskCategory.values.map((cat) {
      final val   = dist[cat] ?? 0;
      final pct   = total > 0 ? val / total : 0.0;
      final color = AppColors.categoryColor(cat.name, light: !isDark);
      final track = isDark ? AppColors.borderDark : AppColors.borderLight;
      final tx2   = isDark ? AppColors.text2Dark  : AppColors.text2Light;

      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(children: [
          Row(children: [
            CategoryChip(cat),
            const Spacer(),
            Text(
              '${val.round()}m · ${(pct * 100).round()}%',
              style: AppTypography.monoTimer(color, 12),
            ),
          ]),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(children: [
              Container(height: 9, color: track),
              FractionallySizedBox(
                widthFactor: pct,
                child: Container(
                  height: 9,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: AppColors.categoryGradient(cat.name)),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: isDark
                        ? [BoxShadow(color: color.withOpacity(0.4), blurRadius: 6)]
                        : [BoxShadow(color: color.withOpacity(0.22), blurRadius: 4)],
                  ),
                ),
              ),
            ]),
          ),
        ]),
      );
    }).toList());
  }
}

// ════════════════════════════════════════════════════════════════════════════
// ⭐ WEEKLY REPORT — fitur premium layak jual
// Generate laporan mingguan yang bisa di-share ke media sosial / tim
// ════════════════════════════════════════════════════════════════════════════
class _WeeklyReportCard extends StatefulWidget {
  final AppProvider provider;
  final bool isDark;
  const _WeeklyReportCard({required this.provider, required this.isDark});
  @override State<_WeeklyReportCard> createState() => _WeeklyReportCardState();
}

class _WeeklyReportCardState extends State<_WeeklyReportCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final p      = widget.provider;
    final isDark = widget.isDark;
    final tx     = isDark ? AppColors.textDark  : AppColors.textLight;
    final tx2    = isDark ? AppColors.text2Dark : AppColors.text2Light;
    final tx3    = isDark ? AppColors.text3Dark : AppColors.text3Light;
    final bg     = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final border = isDark ? AppColors.borderDark  : AppColors.borderLight;

    // Compute this week's data
    final now   = DateTime.now();
    final week  = List.generate(7, (i) {
      final d   = now.subtract(Duration(days: 6 - i));
      final key = '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
      return p.dailyHistory[key] ?? 0.0;
    });
    final weekTotal   = week.fold(0.0, (s, v) => s + v);
    final activeDays  = week.where((v) => v > 0).length;
    final bestDay     = week.fold(0.0, (m, v) => v > m ? v : m);
    final avgPerDay   = activeDays > 0 ? weekTotal / activeDays : 0.0;
    final doneTasks   = p.projects.fold<int>(0, (s, pr) => s + pr.tasks.where((t) => t.isDone).length);
    final totalTasks  = p.projects.fold<int>(0, (s, pr) => s + pr.tasks.length);
    final compRate    = totalTasks > 0 ? (doneTasks / totalTasks * 100).round() : 0;
    final streak      = p.currentStreak;
    final score       = _weekScore(weekTotal, activeDays, streak);
    final grade       = _grade(score);
    final gradeColor  = _gradeColor(grade);
    final insight     = _insight(weekTotal, activeDays, streak, compRate);

    return Container(
      decoration: BoxDecoration(
        // Gradient border — premium feel
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: AppColors.gradientPrimary,
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withOpacity(isDark ? 0.25 : 0.15),
            blurRadius: 20, offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(1.5), // border thickness
      child: Container(
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(21)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // ── Header row ─────────────────────────────────────────────────
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
              child: Row(children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: AppColors.gradientPrimary),
                    borderRadius: BorderRadius.circular(13),
                    boxShadow: [BoxShadow(color: AppColors.accent.withOpacity(0.35), blurRadius: 8)],
                  ),
                  child: const Icon(Icons.auto_graph_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Weekly Report',
                      style: GoogleFonts.spaceGrotesk(
                          fontSize: 16, fontWeight: FontWeight.w700, color: tx)),
                  Text('Tap untuk lihat laporan minggu ini',
                      style: GoogleFonts.plusJakartaSans(fontSize: 11, color: tx3)),
                ])),
                // Grade badge
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [gradeColor, gradeColor.withOpacity(0.6)]),
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: gradeColor.withOpacity(0.4), blurRadius: 8)],
                  ),
                  child: Center(child: Text(grade,
                      style: GoogleFonts.spaceGrotesk(
                          fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white))),
                ),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 250),
                  child: Icon(Icons.keyboard_arrow_down_rounded,
                      color: tx3, size: 22),
                ),
              ]),
            ),
          ),

          // ── Expanded content ────────────────────────────────────────────
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 280),
            crossFadeState: _expanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
            firstChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                // Divider
                Container(height: 0.5, color: border, margin: const EdgeInsets.only(bottom: 16)),

                // Week score bar
                Row(children: [
                  Text('Skor Minggu Ini',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 12, fontWeight: FontWeight.w700, color: tx)),
                  const Spacer(),
                  Text('$score / 100',
                      style: AppTypography.monoTimer(gradeColor, 13)),
                ]),
                const SizedBox(height: 8),
                AppProgressBar(
                  percent: score.toDouble(),
                  colors: [gradeColor, gradeColor.withOpacity(0.5)],
                  height: 8,
                ),
                const SizedBox(height: 16),

                // Stats grid 2×2
                GridView.count(
                  crossAxisCount: 2, shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10, mainAxisSpacing: 10,
                  childAspectRatio: 2.4,
                  children: [
                    _ReportStat(icon: Icons.schedule_rounded, color: AppColors.accent,
                        value: '${weekTotal.round()}m', label: 'Total Fokus', isDark: isDark),
                    _ReportStat(icon: Icons.calendar_today_rounded, color: AppColors.green,
                        value: '$activeDays/7', label: 'Hari Aktif', isDark: isDark),
                    _ReportStat(icon: Icons.trending_up_rounded, color: AppColors.orange,
                        value: '${bestDay.round()}m', label: 'Best Day', isDark: isDark),
                    _ReportStat(icon: Icons.local_fire_department_rounded, color: AppColors.accent4,
                        value: '$streak', label: 'Hari Streak', isDark: isDark),
                  ],
                ),
                const SizedBox(height: 14),

                // AI insight box
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(isDark ? 0.07 : 0.06),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.accent.withOpacity(isDark ? 0.2 : 0.25)),
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('💡', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 10),
                    Expanded(child: Text(insight,
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 12, color: tx2, height: 1.5, fontWeight: FontWeight.w500))),
                  ]),
                ),
                const SizedBox(height: 14),

                // Share button
                GestureDetector(
                  onTap: () => _shareReport(
                    weekTotal: weekTotal, activeDays: activeDays,
                    bestDay: bestDay, avgPerDay: avgPerDay,
                    streak: streak, compRate: compRate,
                    score: score, grade: grade, insight: insight,
                  ),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: AppColors.gradientPrimary),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(
                        color: AppColors.accent.withOpacity(0.32), blurRadius: 12, offset: const Offset(0, 4))],
                    ),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Icon(Icons.share_rounded, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text('Bagikan Laporan Minggu Ini',
                          style: GoogleFonts.plusJakartaSans(
                              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                    ]),
                  ),
                ),
                const SizedBox(height: 6),

                // Copy text button
                GestureDetector(
                  onTap: () {
                    final text = _buildReportText(
                      weekTotal: weekTotal, activeDays: activeDays, bestDay: bestDay,
                      avgPerDay: avgPerDay, streak: streak, compRate: compRate,
                      score: score, grade: grade, insight: insight,
                    );
                    Clipboard.setData(ClipboardData(text: text));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('📋 Laporan disalin!',
                            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
                        duration: const Duration(seconds: 2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  child: Container(
                    height: 42,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surface2Dark : AppColors.surface2Light,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: border),
                    ),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.content_copy_rounded, size: 15,
                          color: isDark ? AppColors.text2Dark : AppColors.text2Light),
                      const SizedBox(width: 7),
                      Text('Salin Teks Laporan',
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 13, fontWeight: FontWeight.w600,
                              color: isDark ? AppColors.text2Dark : AppColors.text2Light)),
                    ]),
                  ),
                ),
              ]),
            ),
            secondChild: const SizedBox(height: 4),
          ),
        ]),
      ),
    );
  }

  int _weekScore(double weekTotal, int activeDays, int streak) {
    // Weighted: time (50%) + consistency (30%) + streak (20%)
    final timeScore  = (weekTotal / 840 * 50).clamp(0, 50); // 840m = 14h/week = 100%
    final consScore  = activeDays / 7 * 30;
    final strkScore  = (streak / 21 * 20).clamp(0, 20);
    return (timeScore + consScore + strkScore).round().clamp(0, 100);
  }

  String _grade(int score) {
    if (score >= 90) return 'S';
    if (score >= 75) return 'A';
    if (score >= 60) return 'B';
    if (score >= 40) return 'C';
    if (score >= 20) return 'D';
    return 'E';
  }

  Color _gradeColor(String g) {
    switch (g) {
      case 'S': return AppColors.magic;
      case 'A': return AppColors.green;
      case 'B': return AppColors.accent;
      case 'C': return AppColors.accent5;
      case 'D': return AppColors.orange;
      default:  return AppColors.accent4;
    }
  }

  String _insight(double weekTotal, int activeDays, int streak, int compRate) {
    if (weekTotal == 0) {
      return 'Belum ada sesi fokus minggu ini. Mulai dari 15 menit hari ini — konsistensi kecil lebih baik dari sprint besar.';
    }
    if (activeDays == 7) {
      return 'Sempurna! 7 hari aktif minggu ini 🔥 Kamu membuktikan bahwa konsistensi adalah senjata paling ampuh.';
    }
    if (weekTotal >= 600) {
      return 'Minggu produktif! ${weekTotal.round()}m fokus minggu ini. Fokusmu setara dengan ~${(weekTotal / 60).toStringAsFixed(1)} jam kerja mendalam.';
    }
    if (activeDays >= 5) {
      return 'Konsistensi bagus — $activeDays hari aktif. Coba tambah 10–15 menit per sesi untuk naik ke level berikutnya.';
    }
    if (streak >= 7) {
      return '$streak hari streak! Otak butuh 66 hari untuk membentuk kebiasaan. Kamu sudah ${(streak/66*100).round()}% dari jalan itu.';
    }
    return 'Mulai bangun ritme. Target: 5 hari aktif per minggu. Bahkan 20 menit sehari bisa mengubah produktivitas kamu secara signifikan.';
  }

  String _buildReportText({
    required double weekTotal, required int activeDays,
    required double bestDay, required double avgPerDay,
    required int streak, required int compRate,
    required int score, required String grade, required String insight,
  }) {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    return '''📊 WEEKLY FOCUS REPORT
Minggu ${weekStart.day}/${weekStart.month} – ${now.day}/${now.month}/${now.year}

Grade: $grade  |  Skor: $score/100

⏱  Total fokus   : ${weekTotal.round()} menit
📅  Hari aktif    : $activeDays/7 hari  
🔥  Streak        : $streak hari
⚡  Best day      : ${bestDay.round()} menit
📈  Rata-rata/hari: ${avgPerDay.round()} menit
✅  Task selesai  : $compRate%

💡 Insight: $insight

— Dibuat dengan Magic DeepWork''';
  }

  Future<void> _shareReport({
    required double weekTotal, required int activeDays,
    required double bestDay, required double avgPerDay,
    required int streak, required int compRate,
    required int score, required String grade, required String insight,
  }) async {
    final text = _buildReportText(
      weekTotal: weekTotal, activeDays: activeDays, bestDay: bestDay,
      avgPerDay: avgPerDay, streak: streak, compRate: compRate,
      score: score, grade: grade, insight: insight,
    );
    await Share.share(text, subject: 'Weekly Focus Report – Magic DeepWork');
  }
}

// ── Report stat mini cell ─────────────────────────────────────────────────────
class _ReportStat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value, label;
  final bool isDark;
  const _ReportStat({required this.icon, required this.color,
    required this.value, required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final bg     = isDark ? AppColors.surface2Dark : AppColors.surface2Light;
    final border = isDark ? AppColors.borderDark   : AppColors.borderLight;
    final tx     = isDark ? AppColors.textDark     : AppColors.textLight;
    final tx3    = isDark ? AppColors.text3Dark    : AppColors.text3Light;
    final c      = isDark ? color : _deepen(color);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(children: [
        Icon(icon, color: c, size: 16),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: AppTypography.monoTimer(tx, 14)),
          Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 9, color: tx3)),
        ])),
      ]),
    );
  }

  Color _deepen(Color c) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness - 0.15).clamp(0.0, 1.0)).toColor();
  }
}
