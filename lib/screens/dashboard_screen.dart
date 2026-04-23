import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p      = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final th     = Theme.of(context).textTheme;
    final tx     = isDark ? AppColors.textDark     : AppColors.textLight;
    final tx2    = isDark ? AppColors.text2Dark    : AppColors.text2Light;
    final tx3    = isDark ? AppColors.text3Dark    : AppColors.text3Light;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
      children: [

        // ── Page header ──────────────────────────────────────────────────
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Overview', style: th.headlineLarge!.copyWith(color: tx)),
            const SizedBox(height: 2),
            Text(
              _todayLabel(),
              style: GoogleFonts.plusJakartaSans(fontSize: 12, color: tx3, fontWeight: FontWeight.w500),
            ),
          ])),
          // Daily Score badge
          _DailyScoreBadge(score: _calcDailyScore(p), isDark: isDark),
        ]).animate().fadeIn(duration: 280.ms),
        const SizedBox(height: 18),

        // ── Quick-stats 2×2 ──────────────────────────────────────────────
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12, mainAxisSpacing: 12,
          childAspectRatio: 1.45,
          children: [
            StatTile(label: 'Hari Ini', value: _fmt(p.todayMinutes), unit: 'menit', emoji: '☀️',
                startColor: const Color(0xFF0F3460), endColor: const Color(0xFF16213E),
                lightStartColor: const Color(0xFF1D56C8), lightEndColor: const Color(0xFF1040A0)),
            StatTile(label: '7 Hari', value: _fmt(p.weekMinutes), unit: 'menit', emoji: '📅',
                startColor: const Color(0xFF1B1040), endColor: const Color(0xFF0F1A38),
                lightStartColor: const Color(0xFF3448A8), lightEndColor: const Color(0xFF223090)),
            StatTile(label: '30 Hari', value: _fmt(p.monthMinutes), unit: 'menit', emoji: '🗓',
                startColor: const Color(0xFF2D1B69), endColor: const Color(0xFF1A0A4C),
                lightStartColor: const Color(0xFF6030CC), lightEndColor: const Color(0xFF4418A8)),
            StatTile(label: 'Total', value: _fmt(p.totalMinutes), unit: 'menit', emoji: '🏆',
                startColor: const Color(0xFF3A1020), endColor: const Color(0xFF200010),
                lightStartColor: const Color(0xFFB01848), lightEndColor: const Color(0xFF8A0C30)),
          ],
        ),
        const SizedBox(height: 16),

        // ── Insight / motivational strip ─────────────────────────────────
        _InsightStrip(provider: p, isDark: isDark, tx: tx, tx2: tx2)
            .animate().fadeIn(delay: 180.ms).slideX(begin: -0.08, end: 0),

        // ── Streak + focus score row ─────────────────────────────────────
        Row(children: [
          Expanded(child: _MiniStatCard(
            icon: Icons.local_fire_department_rounded,
            iconGradient: AppColors.gradientWarm,
            value: '${p.currentStreak}',
            label: 'Hari Streak',
            sub: p.currentStreak >= 7 ? '🏅 Top form!' : 'Jangan putus!',
            isDark: isDark,
          )),
          const SizedBox(width: 10),
          Expanded(child: _MiniStatCard(
            icon: Icons.bolt_rounded,
            iconGradient: AppColors.gradientPrimary,
            value: '${p.activeProjects.length}',
            label: 'Project Aktif',
            sub: '${p.archivedProjects.length} diarsip',
            isDark: isDark,
          )),
          const SizedBox(width: 10),
          Expanded(child: _MiniStatCard(
            icon: Icons.check_circle_rounded,
            iconGradient: AppColors.gradientSuccess,
            value: () {
              final done  = p.projects.fold<int>(0, (s, pr) => s + pr.tasks.where((t) => t.isDone).length);
              final total = p.projects.fold<int>(0, (s, pr) => s + pr.tasks.length);
              return total == 0 ? '-' : '${(done / total * 100).round()}%';
            }(),
            label: 'Task Done',
            sub: 'completion rate',
            isDark: isDark,
          )),
        ]).animate().fadeIn(delay: 220.ms).slideY(begin: 0.12, end: 0),
        const SizedBox(height: 16),

        // ── Focus donut chart ────────────────────────────────────────────
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _CardHeader(
              badge: '🍩 DISTRIBUSI FOKUS',
              badgeColor: AppColors.accent,
              subtitle: 'Berdasarkan kategori',
              isDark: isDark,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: _DonutChart(dist: p.categoryDistribution, isDark: isDark),
            ),
            const SizedBox(height: 14),
            _CategoryLegend(dist: p.categoryDistribution, isDark: isDark),
          ]),
        ).animate().fadeIn(delay: 280.ms),

        // ── 7-day trend line ─────────────────────────────────────────────
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _CardHeader(
              badge: '📈 TREN 7 HARI',
              badgeColor: AppColors.accentCyan,
              subtitle: 'Estimasi vs realisasi',
              isDark: isDark,
            ),
            const SizedBox(height: 16),
            SizedBox(height: 180, child: _TrendChart(provider: p, isDark: isDark)),
            const SizedBox(height: 8),
            _TrendLegend(isDark: isDark),
          ]),
        ).animate().fadeIn(delay: 340.ms),

        // ── Category guide ───────────────────────────────────────────────
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _CardHeader(
              badge: '🗂 PANDUAN KATEGORI',
              badgeColor: AppColors.accent5,
              isDark: isDark,
            ),
            const SizedBox(height: 12),
            for (final cat in TaskCategory.values)
              _CatGuideRow(cat: cat, isDark: isDark),
          ]),
        ).animate().fadeIn(delay: 400.ms),
      ],
    );
  }

  String _fmt(double m) => m.round().toString();
  String _todayLabel() {
    const months = ['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Ags','Sep','Okt','Nov','Des'];
    final d = DateTime.now();
    return '${d.day} ${months[d.month-1]} ${d.year}';
  }

  int _calcDailyScore(AppProvider p) {
    if (p.todayMinutes == 0) return 0;
    final goal   = 120.0; // 2 jam = 100 poin
    final raw    = (p.todayMinutes / goal * 100).clamp(0.0, 100.0);
    return raw.round();
  }
}

// ── Daily score badge ─────────────────────────────────────────────────────────
class _DailyScoreBadge extends StatelessWidget {
  final int score;
  final bool isDark;
  const _DailyScoreBadge({required this.score, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final colors = score >= 80
        ? AppColors.gradientMagic
        : score >= 50
            ? AppColors.gradientPrimary
            : score >= 20
                ? [AppColors.orange, AppColors.accent4]
                : [isDark ? AppColors.text3Dark : AppColors.text3Light, isDark ? AppColors.text3Dark : AppColors.text3Light];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(14),
        boxShadow: score > 0
            ? [BoxShadow(color: colors.first.withOpacity(0.35), blurRadius: 10, offset: const Offset(0, 3))]
            : [],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(
          '$score',
          style: AppTypography.monoTimer(Colors.white, 20),
        ),
        Text(
          'SCORE',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 8, fontWeight: FontWeight.w800, color: Colors.white70, letterSpacing: 1.2),
        ),
      ]),
    );
  }
}

// ── Mini stat card ────────────────────────────────────────────────────────────
class _MiniStatCard extends StatelessWidget {
  final IconData icon;
  final List<Color> iconGradient;
  final String value, label, sub;
  final bool isDark;
  const _MiniStatCard({
    required this.icon, required this.iconGradient,
    required this.value, required this.label, required this.sub,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bg     = isDark ? AppColors.surfaceDark  : AppColors.surfaceLight;
    final border = isDark ? AppColors.borderDark   : AppColors.borderLight;
    final tx     = isDark ? AppColors.textDark     : AppColors.textLight;
    final tx2    = isDark ? AppColors.text2Dark    : AppColors.text2Light;
    final tx3    = isDark ? AppColors.text3Dark    : AppColors.text3Light;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
        boxShadow: isDark
            ? [BoxShadow(color: Colors.black.withOpacity(0.22), blurRadius: 10, offset: const Offset(0, 3))]
            : [BoxShadow(color: const Color(0xFF8C7B6A).withOpacity(0.10), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: iconGradient),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        const SizedBox(height: 8),
        Text(value, style: AppTypography.monoTimer(tx, 18)),
        Text(label, style: GoogleFonts.plusJakartaSans(
            fontSize: 10, fontWeight: FontWeight.w600, color: tx2)),
        Text(sub, style: GoogleFonts.plusJakartaSans(fontSize: 9, color: tx3)),
      ]),
    );
  }
}

// ── Reusable card header ──────────────────────────────────────────────────────
class _CardHeader extends StatelessWidget {
  final String badge;
  final Color badgeColor;
  final String? subtitle;
  final bool isDark;
  const _CardHeader({required this.badge, required this.badgeColor,
    this.subtitle, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final tx3 = isDark ? AppColors.text3Dark : AppColors.text3Light;
    return Row(children: [
      NeonBadge(text: badge, color: badgeColor),
      if (subtitle != null) ...[
        const Spacer(),
        Text(subtitle!, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: tx3)),
      ],
    ]);
  }
}

// ── Insight strip ─────────────────────────────────────────────────────────────
class _InsightStrip extends StatelessWidget {
  final AppProvider provider;
  final bool isDark;
  final Color tx, tx2;
  const _InsightStrip({required this.provider, required this.isDark, required this.tx, required this.tx2});

  @override
  Widget build(BuildContext context) {
    final today = provider.todayMinutes;
    final yesterday = provider.dailyHistory.entries.where((e) {
      final d = DateTime.tryParse(e.key); if (d == null) return false;
      final y = DateTime.now().subtract(const Duration(days: 1));
      return d.year == y.year && d.month == y.month && d.day == y.day;
    }).fold(0.0, (s, e) => s + e.value);

    final diff = today - yesterday;
    String text; Color accentColor; IconData icon;
    if (diff > 0)      { text = '+${diff.round()} menit dari kemarin! Pertahankan! 🔥'; accentColor = AppColors.green;   icon = Icons.trending_up_rounded; }
    else if (diff < 0) { text = '${diff.abs().round()} menit kurang. Kamu bisa lebih baik! 💪'; accentColor = AppColors.orange; icon = Icons.trending_down_rounded; }
    else               { text = 'Konsisten setiap hari — itu kunci kebiasaan hebat ✨'; accentColor = AppColors.accent; icon = Icons.trending_flat_rounded; }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(isDark ? 0.07 : 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(isDark ? 0.22 : 0.28)),
      ),
      child: Row(children: [
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
            color: accentColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: accentColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: GoogleFonts.plusJakartaSans(
            fontSize: 12, fontWeight: FontWeight.w500, color: tx2, height: 1.45))),
      ]),
    );
  }
}

// ── Donut chart — theme-aware ─────────────────────────────────────────────────
class _DonutChart extends StatefulWidget {
  final Map<TaskCategory, double> dist;
  final bool isDark;
  const _DonutChart({required this.dist, required this.isDark});
  @override State<_DonutChart> createState() => _DonutChartState();
}

class _DonutChartState extends State<_DonutChart> {
  int? _touched;

  @override
  Widget build(BuildContext context) {
    const colors = [AppColors.green, AppColors.accent5, AppColors.orange, AppColors.purple];
    final cats   = TaskCategory.values;
    final total  = widget.dist.values.fold(0.0, (s, v) => s + v);

    final sections = <PieChartSectionData>[];
    for (int i = 0; i < cats.length; i++) {
      final val = widget.dist[cats[i]] ?? 0;
      if (val <= 0) continue;
      final isTouched = _touched == i;
      sections.add(PieChartSectionData(
        value: val,
        color: colors[i],
        radius: isTouched ? 62 : 54,
        title: isTouched ? '${(val / total * 100).round()}%' : '',
        titleStyle: GoogleFonts.jetBrainsMono(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
        borderSide: isTouched
            ? BorderSide(color: colors[i].withOpacity(0.6), width: 2)
            : const BorderSide(color: Colors.transparent),
      ));
    }
    if (sections.isEmpty) {
      sections.add(PieChartSectionData(
        value: 1,
        color: widget.isDark ? AppColors.borderDark : AppColors.borderLight,
        radius: 54, title: '',
      ));
    }

    return Stack(alignment: Alignment.center, children: [
      PieChart(
        PieChartData(
          sections: sections,
          centerSpaceRadius: 54,
          sectionsSpace: 3,
          pieTouchData: PieTouchData(
            touchCallback: (e, r) {
              setState(() {
                            final index = r?.touchedSection?.touchedSectionIndex;
                            _touched = (index != null && index >= 0) ? index : null;
                          });
            },
          ),
        ),
        swapAnimationDuration: const Duration(milliseconds: 250),
      ),
      // Center label
      Column(mainAxisSize: MainAxisSize.min, children: [
        Text(
          _touched != null
              ? (widget.dist[TaskCategory.values[_touched!]] ?? 0).round().toString()
              : total.round().toString(),
          style: AppTypography.monoTimer(
            widget.isDark ? AppColors.textDark : AppColors.textLight, 22),
        ),
        Text(
          _touched != null ? TaskCategory.values[_touched!].label : 'total menit',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 9, color: widget.isDark ? AppColors.text3Dark : AppColors.text3Light),
        ),
      ]),
    ]);
  }
}

// ── Category legend — theme-aware ─────────────────────────────────────────────
class _CategoryLegend extends StatelessWidget {
  final Map<TaskCategory, double> dist;
  final bool isDark;
  const _CategoryLegend({required this.dist, required this.isDark});

  @override
  Widget build(BuildContext context) {
    const colors = [AppColors.green, AppColors.accent5, AppColors.orange, AppColors.purple];
    final tx2 = isDark ? AppColors.text2Dark : AppColors.text2Light;
    return Wrap(spacing: 14, runSpacing: 8, children: [
      for (int i = 0; i < TaskCategory.values.length; i++)
        Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 9, height: 9, decoration: BoxDecoration(
            color: colors[i], shape: BoxShape.circle,
            boxShadow: isDark ? [BoxShadow(color: colors[i].withOpacity(0.5), blurRadius: 4)] : [],
          )),
          const SizedBox(width: 5),
          Text(
            '${TaskCategory.values[i].label} · ${(dist[TaskCategory.values[i]] ?? 0).round()}m',
            style: GoogleFonts.plusJakartaSans(fontSize: 11, color: tx2, fontWeight: FontWeight.w500),
          ),
        ]),
    ]);
  }
}

// ── Trend line chart — theme-aware ────────────────────────────────────────────
class _TrendChart extends StatelessWidget {
  final AppProvider provider;
  final bool isDark;
  const _TrendChart({required this.provider, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final days = provider.last7Days;
    final totalPlanned = provider.projects.fold<double>(
        0, (s, p) => s + p.tasks.fold(0.0, (s2, t) => s2 + t.leafPlanned));
    final dailyPlan = totalPlanned / 7;
    final spots1 = <FlSpot>[], spots2 = <FlSpot>[];
    for (int i = 0; i < days.length; i++) {
      spots1.add(FlSpot(i.toDouble(), dailyPlan));
      spots2.add(FlSpot(i.toDouble(), days[i].value));
    }
    final gridColor = (isDark ? AppColors.borderDark : AppColors.borderLight).withOpacity(0.5);
    final labelColor = isDark ? AppColors.text3Dark : AppColors.text3Light;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          getDrawingHorizontalLine: (_) => FlLine(color: gridColor, strokeWidth: 0.5),
          getDrawingVerticalLine: (_) => FlLine(color: Colors.transparent),
        ),
        titlesData: FlTitlesData(
          leftTitles:  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:   const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(
            showTitles: true, reservedSize: 20,
            getTitlesWidget: (v, _) {
              final i = v.toInt();
              if (i < 0 || i >= days.length) return const SizedBox();
              return Text(days[i].key.substring(5),
                  style: GoogleFonts.jetBrainsMono(fontSize: 9, color: labelColor));
            },
          )),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => isDark ? AppColors.surface2Dark : AppColors.surfaceLight,
            getTooltipItems: (spots) => spots.map((s) => LineTooltipItem(
              '${s.y.round()}m',
              GoogleFonts.jetBrainsMono(fontSize: 11, fontWeight: FontWeight.w700,
                  color: s.barIndex == 0 ? AppColors.accent : AppColors.green),
            )).toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots1,
            color: AppColors.accent.withOpacity(0.6),
            isCurved: true, barWidth: 1.5,
            dashArray: [4, 4],
            dotData: const FlDotData(show: false),
          ),
          LineChartBarData(
            spots: spots2,
            color: AppColors.green,
            isCurved: true, barWidth: 2.5,
            dotData: FlDotData(
              show: true,
              getDotPainter: (s, _, __, ___) => FlDotCirclePainter(
                radius: 3.5, color: AppColors.green,
                strokeWidth: 1.5, strokeColor: Colors.white,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [AppColors.green.withOpacity(0.18), AppColors.green.withOpacity(0.0)],
              ),
            ),
          ),
        ],
      ),
      duration: const Duration(milliseconds: 300),
    );
  }
}

class _TrendLegend extends StatelessWidget {
  final bool isDark;
  const _TrendLegend({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final tx3 = isDark ? AppColors.text3Dark : AppColors.text3Light;
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      _dot(AppColors.accent.withOpacity(0.6)), const SizedBox(width: 5),
      Text('Estimasi', style: GoogleFonts.plusJakartaSans(fontSize: 10, color: tx3)),
      const SizedBox(width: 16),
      _dot(AppColors.green), const SizedBox(width: 5),
      Text('Realisasi', style: GoogleFonts.plusJakartaSans(fontSize: 10, color: tx3)),
    ]);
  }

  Widget _dot(Color c) => Container(
    width: 8, height: 8,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
  );
}

// ── Category guide row — theme-aware ──────────────────────────────────────────
class _CatGuideRow extends StatelessWidget {
  final TaskCategory cat;
  final bool isDark;
  const _CatGuideRow({required this.cat, required this.isDark});

  String get _desc {
    switch (cat) {
      case TaskCategory.ringan:   return '10–25 menit · tugas mudah & rutin';
      case TaskCategory.menengah: return '25–45 menit · butuh konsentrasi';
      case TaskCategory.tinggi:   return '45–90 menit · tugas kompleks';
      case TaskCategory.deep:     return '90–120 menit · fokus mendalam';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg  = isDark ? AppColors.surface2Dark : AppColors.surface2Light;
    final tx2 = isDark ? AppColors.text2Dark    : AppColors.text2Light;
    final c   = AppColors.categoryColor(cat.name, light: !isDark);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: c, width: 3)),
      ),
      child: Row(children: [
        CategoryChip(cat),
        const SizedBox(width: 12),
        Expanded(child: Text(_desc,
            style: GoogleFonts.plusJakartaSans(fontSize: 11, color: tx2, height: 1.4))),
      ]),
    );
  }
}
