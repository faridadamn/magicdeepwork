import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../utils/theme.dart';

// ════════════════════════════════════════════════════════════════════════════
// CARDS
// ════════════════════════════════════════════════════════════════════════════

// ── AppCard — fully theme-aware ───────────────────────────────────────────────
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final Color? color;
  final VoidCallback? onTap;
  final bool elevated; // stronger shadow variant
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.onTap,
    this.elevated = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg     = color ?? (isDark ? AppColors.surfaceDark : AppColors.surfaceLight);
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    final shadows = isDark
        ? [
            BoxShadow(
              color: Colors.black.withOpacity(elevated ? 0.4 : 0.22),
              blurRadius: elevated ? 24 : 14,
              offset: const Offset(0, 4),
            ),
          ]
        // Light mode: warm soft shadow — makes card pop on warm parchment bg
        : [
            BoxShadow(
              color: const Color(0xFF8C7B6A).withOpacity(elevated ? 0.18 : 0.10),
              blurRadius: elevated ? 20 : 12,
              offset: const Offset(0, 3),
            ),
            BoxShadow(
              color: Colors.white.withOpacity(0.6),
              blurRadius: 1,
              offset: const Offset(0, -1),
            ),
          ];

    Widget card = Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: padding ?? const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border.withOpacity(isDark ? 0.8 : 1.0)),
        boxShadow: shadows,
      ),
      child: child,
    );

    if (onTap != null) {
      card = GestureDetector(
        onTap: onTap,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 1.0, end: 1.0),
          duration: const Duration(milliseconds: 120),
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: card,
        ),
      );
    }
    return card;
  }
}

// ── GradientBorderCard — accent gradient border, stunning ────────────────────
class GradientBorderCard extends StatelessWidget {
  final Widget child;
  final List<Color> borderColors;
  final EdgeInsets? padding;
  final double borderWidth;
  const GradientBorderCard({
    super.key,
    required this.child,
    this.borderColors = AppColors.gradientPrimary,
    this.padding,
    this.borderWidth = 1.5,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg     = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: EdgeInsets.all(borderWidth),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: borderColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(21),
        boxShadow: [
          BoxShadow(
            color: borderColors.first.withOpacity(isDark ? 0.2 : 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Container(
        padding: padding ?? const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: child,
      ),
    );
  }
}

// ── InfoCard — colored accent strip on left, for highlights ──────────────────
class InfoCard extends StatelessWidget {
  final Widget child;
  final Color accentColor;
  final EdgeInsets? padding;
  const InfoCard({
    super.key,
    required this.child,
    required this.accentColor,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg     = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
        boxShadow: isDark
            ? [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 3))]
            : [BoxShadow(color: const Color(0xFF8C7B6A).withOpacity(0.10), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Accent stripe
        Container(
          width: 4,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [accentColor, accentColor.withOpacity(0.4)],
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16), bottomLeft: Radius.circular(16),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: padding ?? const EdgeInsets.fromLTRB(14, 14, 14, 14),
            child: child,
          ),
        ),
      ]),
    );
  }
}

// ── GlassCard ─────────────────────────────────────────────────────────────────
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  const GlassCard({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: padding ?? const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.04)
            // Light: frosted warm glass
            : AppColors.surfaceLight.withOpacity(0.75),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.07)
              : AppColors.borderLight.withOpacity(0.8),
        ),
        boxShadow: isDark
            ? [const BoxShadow(color: Colors.black45, blurRadius: 20, offset: Offset(0, 6))]
            : [
                BoxShadow(color: const Color(0xFF8C7B6A).withOpacity(0.12), blurRadius: 18, offset: const Offset(0, 5)),
                const BoxShadow(color: Colors.white, blurRadius: 1, offset: Offset(0, -1)),
              ],
      ),
      child: child,
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// CHIPS & BADGES
// ════════════════════════════════════════════════════════════════════════════

// ── CategoryChip — theme-aware color ─────────────────────────────────────────
class CategoryChip extends StatelessWidget {
  final TaskCategory category;
  const CategoryChip(this.category, {super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Use deeper, more legible colors on light bg
    final color = AppColors.categoryColor(category.name, light: !isDark);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(isDark ? 0.13 : 0.11),
        border: Border.all(color: color.withOpacity(isDark ? 0.32 : 0.4)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '${category.emoji} ${category.label}',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

// ── NeonBadge — theme-aware ───────────────────────────────────────────────────
class NeonBadge extends StatelessWidget {
  final String text;
  final Color color;
  const NeonBadge({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // On light bg, use stronger opacity and darker text
    final textColor = isDark ? color : _darken(color, 0.25);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(isDark ? 0.12 : 0.10),
        border: Border.all(color: color.withOpacity(isDark ? 0.32 : 0.45)),
        borderRadius: BorderRadius.circular(20),
        boxShadow: isDark
            ? [BoxShadow(color: color.withOpacity(0.18), blurRadius: 6)]
            : [],
      ),
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }

  Color _darken(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }
}

// ── StatusPill — animated status indicator ────────────────────────────────────
class StatusPill extends StatelessWidget {
  final String text;
  final Color color;
  final bool pulse;
  const StatusPill({super.key, required this.text, required this.color, this.pulse = false});

  @override
  Widget build(BuildContext context) {
    Widget pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 6, height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(text, style: GoogleFonts.plusJakartaSans(
            fontSize: 10, fontWeight: FontWeight.w700, color: color)),
      ]),
    );
    if (pulse) {
      pill = pill
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .fade(begin: 0.7, end: 1.0, duration: 1200.ms);
    }
    return pill;
  }
}

// ── TimerChip — theme-aware ───────────────────────────────────────────────────
class TimerChip extends StatelessWidget {
  final String time;
  final bool running;
  const TimerChip({super.key, required this.time, this.running = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final idleColor  = isDark ? AppColors.text2Dark    : AppColors.text2Light;
    final idleBg     = isDark ? AppColors.surface2Dark : AppColors.surface2Light;
    final idleBorder = isDark ? AppColors.borderDark   : AppColors.borderLight;

    Widget chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: running ? AppColors.accent.withOpacity(0.14) : idleBg,
        border: Border.all(
          color: running
              ? AppColors.accent.withOpacity(0.5)
              : idleBorder.withOpacity(0.7),
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.timer_rounded, size: 10,
            color: running ? AppColors.accent : idleColor),
        const SizedBox(width: 3),
        Text(
          time,
          style: AppTypography.monoTimer(
              running ? AppColors.accent : idleColor, 10),
        ),
      ]),
    );

    if (running) {
      chip = chip
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .shimmer(duration: 1500.ms, color: AppColors.accent.withOpacity(0.25));
    }
    return chip;
  }
}

// ════════════════════════════════════════════════════════════════════════════
// BUTTONS
// ════════════════════════════════════════════════════════════════════════════

// ── GradientButton ────────────────────────────────────────────────────────────
class GradientButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final List<Color> colors;
  final double height;
  final Widget? icon;
  const GradientButton({
    super.key,
    required this.label,
    this.onTap,
    this.colors = AppColors.gradientPrimary,
    this.height = 50,
    this.icon,
  });
  @override State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap?.call();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1.0,
          duration: const Duration(milliseconds: 110),
          child: Container(
            height: widget.height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: widget.onTap == null
                    ? widget.colors.map((c) => c.withOpacity(0.4)).toList()
                    : widget.colors,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: widget.onTap != null
                  ? [
                      BoxShadow(
                        color: widget.colors.first.withOpacity(0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : [],
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (widget.icon != null) ...[widget.icon!, const SizedBox(width: 8)],
              Text(
                widget.label,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ]),
          ),
        ),
      );
}

// ── GhostButton — theme-aware ─────────────────────────────────────────────────
class GhostButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  const GhostButton({super.key, required this.label, this.onTap, this.color});
  @override State<GhostButton> createState() => _GhostButtonState();
}

class _GhostButtonState extends State<GhostButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final c = widget.color ?? (isDark ? AppColors.text2Dark : AppColors.text2Light);
    final bg     = isDark ? AppColors.surface2Dark : AppColors.surface2Light;
    final border = isDark ? AppColors.border2Dark  : AppColors.border2Light;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.onTap?.call(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 110),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            widget.label,
            style: GoogleFonts.plusJakartaSans(
                fontSize: 13, fontWeight: FontWeight.w600, color: c),
          ),
        ),
      ),
    );
  }
}

// ── MagicButton ───────────────────────────────────────────────────────────────
class MagicButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  const MagicButton({super.key, required this.label, this.onTap});
  @override State<MagicButton> createState() => _MagicButtonState();
}

class _MagicButtonState extends State<MagicButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap?.call();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.95 : 1.0,
          duration: const Duration(milliseconds: 110),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppColors.gradientMagic),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.magic.withOpacity(0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Text(
              widget.label,
              style: GoogleFonts.plusJakartaSans(
                color: const Color(0xFF0A0F1E),
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        ),
      );
}

// ── ActionBtn — theme-aware ───────────────────────────────────────────────────
class ActionBtn extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  final IconData? icon;
  const ActionBtn({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
    this.icon,
  });
  @override State<ActionBtn> createState() => _ActionBtnState();
}

class _ActionBtnState extends State<ActionBtn> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // On light bg, deepen color for legibility
    final c = isDark ? widget.color : _deepen(widget.color);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.onTap(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: c.withOpacity(isDark ? 0.12 : 0.10),
            border: Border.all(color: c.withOpacity(isDark ? 0.28 : 0.38)),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, size: 11, color: c),
              const SizedBox(width: 3),
            ],
            Text(
              widget.label,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 11, fontWeight: FontWeight.w700, color: c),
            ),
          ]),
        ),
      ),
    );
  }

  Color _deepen(Color c) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness - 0.18).clamp(0.0, 1.0)).toColor();
  }
}

// ════════════════════════════════════════════════════════════════════════════
// PROGRESS & STATS
// ════════════════════════════════════════════════════════════════════════════

// ── AppProgressBar — glowing gradient bar ─────────────────────────────────────
class AppProgressBar extends StatelessWidget {
  final double percent; // 0–100
  final List<Color>? colors;
  final double height;
  const AppProgressBar({
    super.key,
    required this.percent,
    this.colors,
    this.height = 5,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final pct = (percent / 100).clamp(0.0, 1.0);
    final barColors = colors ?? AppColors.gradientPrimary;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Stack(children: [
        Container(height: height, color: trackColor),
        if (pct > 0)
          FractionallySizedBox(
            widthFactor: pct,
            child: Container(
              height: height,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: barColors),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: barColors.first.withOpacity(isDark ? 0.45 : 0.25),
                    blurRadius: isDark ? 6 : 3,
                  ),
                ],
              ),
            ),
          ),
      ]),
    );
  }
}

// ── StatTile — gradient card, works both modes ────────────────────────────────
class StatTile extends StatelessWidget {
  final String label, value, unit, emoji;
  final Color startColor, endColor;
  final Color? lightStartColor, lightEndColor; // optional light-mode override
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.emoji,
    required this.startColor,
    required this.endColor,
    this.lightStartColor,
    this.lightEndColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final c1 = isDark ? startColor : (lightStartColor ?? startColor);
    final c2 = isDark ? endColor   : (lightEndColor   ?? endColor);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c1, c2],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: c1.withOpacity(isDark ? 0.3 : 0.2),
            blurRadius: isDark ? 18 : 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            label.toUpperCase(),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 9, fontWeight: FontWeight.w700,
              color: Colors.white.withOpacity(0.65), letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(value, style: AppTypography.monoTimer(Colors.white, 28)),
          Text(unit, style: GoogleFonts.plusJakartaSans(
              fontSize: 11, color: Colors.white.withOpacity(0.55))),
        ]),
        Positioned(
          right: 0, top: 0,
          child: Text(emoji, style: TextStyle(
            fontSize: 26,
            color: Colors.white.withOpacity(isDark ? 0.22 : 0.35),
          )),
        ),
      ]),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.15, end: 0, curve: Curves.easeOut);
  }
}

// ── CircularProgress — donut-style percentage display ────────────────────────
class CircularProgress extends StatelessWidget {
  final double percent; // 0–100
  final double size;
  final List<Color> colors;
  final String label;
  final double strokeWidth;
  const CircularProgress({
    super.key,
    required this.percent,
    this.size = 72,
    this.colors = AppColors.gradientPrimary,
    this.label = '',
    this.strokeWidth = 6,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: size, height: size,
      child: Stack(alignment: Alignment.center, children: [
        CustomPaint(
          size: Size(size, size),
          painter: _ArcPainter(
            percent: percent / 100,
            trackColor: isDark ? AppColors.borderDark : AppColors.borderLight,
            colors: colors,
            strokeWidth: strokeWidth,
          ),
        ),
        Text(
          label.isEmpty ? '${percent.round()}%' : label,
          style: AppTypography.monoTimer(
            isDark ? AppColors.textDark : AppColors.textLight,
            size * 0.18,
          ),
        ),
      ]),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double percent;
  final Color trackColor;
  final List<Color> colors;
  final double strokeWidth;
  const _ArcPainter({required this.percent, required this.trackColor,
    required this.colors, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2;
    final r  = (size.width - strokeWidth) / 2;
    final trackPaint = Paint()
      ..color = trackColor ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth ..strokeCap = StrokeCap.round;
    canvas.drawCircle(Offset(cx, cy), r, trackPaint);
    if (percent <= 0) return;
    final rect  = Rect.fromCircle(center: Offset(cx, cy), radius: r);
    final sweep = 2 * 3.14159 * percent;
    final paint = Paint()
      ..shader = SweepGradient(
        startAngle: -3.14159 / 2,
        endAngle: -3.14159 / 2 + sweep,
        colors: colors,
        transform: const GradientRotation(-3.14159 / 2),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -3.14159 / 2, sweep, false, paint);
  }
  @override bool shouldRepaint(_ArcPainter o) => o.percent != percent;
}

// ════════════════════════════════════════════════════════════════════════════
// TYPOGRAPHY & LABELS
// ════════════════════════════════════════════════════════════════════════════

// ── SectionLabel — theme-aware ────────────────────────────────────────────────
class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text.toUpperCase(),
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.9,
          color: isDark ? AppColors.text3Dark : AppColors.text3Light,
        ),
      ),
    );
  }
}

// ── ActivityDot ───────────────────────────────────────────────────────────────
class ActivityDot extends StatelessWidget {
  final String hex;
  final double size;
  const ActivityDot({super.key, required this.hex, this.size = 10});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final c = AppColors.hexToColor(hex);
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: c, shape: BoxShape.circle,
        boxShadow: isDark
            ? [BoxShadow(color: c.withOpacity(0.5), blurRadius: 4)]
            : [],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// EMPTY / LOADING STATES
// ════════════════════════════════════════════════════════════════════════════

// ── EmptyState — theme-aware ──────────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final String emoji, text;
  const EmptyState({super.key, required this.emoji, required this.text});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(emoji, style: const TextStyle(fontSize: 52))
              .animate()
              .scale(begin: const Offset(0.5, 0.5), curve: Curves.elasticOut),
          const SizedBox(height: 14),
          Text(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: isDark ? AppColors.text3Dark : AppColors.text3Light,
              height: 1.55,
            ),
          ),
        ]),
      ),
    );
  }
}

// ── ShimmerLoader — skeleton loading card ────────────────────────────────────
class ShimmerLoader extends StatelessWidget {
  final double height;
  final double borderRadius;
  const ShimmerLoader({super.key, this.height = 80, this.borderRadius = 16});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? AppColors.surface2Dark : AppColors.surface2Light;
    return Container(
      height: height,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .shimmer(
          duration: 1200.ms,
          color: isDark
              ? Colors.white.withOpacity(0.06)
              : AppColors.borderLight.withOpacity(0.8),
        );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// SHEET HELPERS
// ════════════════════════════════════════════════════════════════════════════

Future<T?> showAppSheet<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: child,
      ),
    );

// ── SheetHandle — theme-aware ─────────────────────────────────────────────────
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Container(
        margin: const EdgeInsets.only(top: 12, bottom: 20),
        width: 36, height: 4,
        decoration: BoxDecoration(
          color: isDark ? AppColors.border2Dark : AppColors.border2Light,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// DIVIDER
// ════════════════════════════════════════════════════════════════════════════

class AppDivider extends StatelessWidget {
  final EdgeInsets? margin;
  const AppDivider({super.key, this.margin});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 0.5,
      margin: margin ?? const EdgeInsets.symmetric(vertical: 12),
      color: isDark ? AppColors.borderDark : AppColors.borderLight,
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// UTILS
// ════════════════════════════════════════════════════════════════════════════

String formatDuration(double minutes) {
  final m = minutes.round();
  final h = m ~/ 60, rem = m % 60;
  if (h > 0) return '${h}j ${rem}m';
  return '${m}m';
}

String formatSeconds(int secs) {
  final m = secs ~/ 60, s = secs % 60;
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}
