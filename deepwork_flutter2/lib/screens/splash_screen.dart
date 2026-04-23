import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/theme.dart';

// ─────────────────────────────────────────────────────────────────────────────
// SplashScreen
// Timeline:
//  0ms    → background + particles start
//  200ms  → logo scales in (elastic)
//  900ms  → app name + tagline slide up
//  1800ms → loading bar fills
//  2800ms → full screen fade out → onComplete
// ─────────────────────────────────────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const SplashScreen({super.key, required this.onComplete});
  @override State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  // ── Animation controllers ─────────────────────────────────────────────────
  late final AnimationController _bgCtrl;      // ambient bg pulse
  late final AnimationController _logoCtrl;    // logo entrance
  late final AnimationController _textCtrl;    // text entrance
  late final AnimationController _barCtrl;     // loading bar
  late final AnimationController _exitCtrl;    // full screen exit fade

  // ── Derived animations ────────────────────────────────────────────────────
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _textSlide;
  late final Animation<double> _textFade;
  late final Animation<double> _barProgress;

  @override
  void initState() {
    super.initState();

    // Full screen immersive
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    // ── Controllers ──────────────────────────────────────────────────
    _bgCtrl   = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
    _logoCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _textCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _barCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _exitCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));

    // ── Animations ───────────────────────────────────────────────────
    _logoScale = CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut);
    _logoFade  = CurvedAnimation(parent: _logoCtrl, curve: const Interval(0, 0.4, curve: Curves.easeIn));

    _textSlide = Tween<double>(begin: 28, end: 0).animate(
        CurvedAnimation(parent: _textCtrl, curve: Curves.easeOutCubic));
    _textFade  = CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut);

    _barProgress = CurvedAnimation(parent: _barCtrl, curve: Curves.easeInOutCubic);

    // ── Sequence ─────────────────────────────────────────────────────
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _logoCtrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) _textCtrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) _barCtrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 2800), () {
      if (mounted) {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
        _exitCtrl.forward().then((_) {
          if (mounted) widget.onComplete();
        });
      }
    });
  }

  @override
  void dispose() {
    _bgCtrl.dispose(); _logoCtrl.dispose(); _textCtrl.dispose();
    _barCtrl.dispose(); _exitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;

    return AnimatedBuilder(
      animation: _exitCtrl,
      builder: (_, child) => Opacity(
        opacity: 1.0 - Curves.easeIn.transform(_exitCtrl.value),
        child: child,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF07080D),
        body: Stack(fit: StackFit.expand, children: [

          // ── 1. Animated radial gradient BG ──────────────────────────
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, __) {
              final t = _bgCtrl.value;
              return Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(sin(t * pi * 2) * 0.2, -0.2 + cos(t * pi) * 0.15),
                    radius: 1.2 + t * 0.3,
                    colors: [
                      Color.lerp(const Color(0xFF1A0A4C), const Color(0xFF0A1A4C), t)!,
                      const Color(0xFF07080D),
                    ],
                    stops: const [0.0, 0.75],
                  ),
                ),
              );
            },
          ),

          // ── 2. Particle field ────────────────────────────────────────
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, __) => CustomPaint(
              painter: _ParticleField(tick: _bgCtrl.value),
            ),
          ),

          // ── 3. Glow rings (expand + fade) ────────────────────────────
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, __) => CustomPaint(
              painter: _GlowRings(tick: _bgCtrl.value),
            ),
          ),

          // ── 4. Center column: logo + text + bar ──────────────────────
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                // ── Logo ───────────────────────────────────────────────
                AnimatedBuilder(
                  animation: Listenable.merge([_logoScale, _logoFade]),
                  builder: (_, __) => Transform.scale(
                    scale: _logoScale.value,
                    child: Opacity(
                      opacity: _logoFade.value.clamp(0.0, 1.0),
                      child: _LogoWidget(bgAnim: _bgCtrl),
                    ),
                  ),
                ),

                const SizedBox(height: 36),

                // ── App name ──────────────────────────────────────────
                AnimatedBuilder(
                  animation: Listenable.merge([_textSlide, _textFade]),
                  builder: (_, __) => Transform.translate(
                    offset: Offset(0, _textSlide.value),
                    child: Opacity(
                      opacity: _textFade.value.clamp(0.0, 1.0),
                      child: Column(children: [
                        // Gradient app name
                        ShaderMask(
                          shaderCallback: (r) => const LinearGradient(
                            colors: [Color(0xFF9B6DFF), Color(0xFF4B8EFF), Color(0xFF00CFFF)],
                          ).createShader(r),
                          child: Text(
                            'Magic DeepWork',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Tagline
                        Text(
                          'AI PRODUCTIVITY SUITE',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 11,
                            color: const Color(0xFF4B6A9A),
                            letterSpacing: 3.0,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),

                const SizedBox(height: 52),

                // ── Loading bar ────────────────────────────────────────
                AnimatedBuilder(
                  animation: Listenable.merge([_textFade, _barProgress]),
                  builder: (_, __) => Opacity(
                    opacity: _textFade.value.clamp(0.0, 1.0),
                    child: _LoadingBar(
                      progress: _barProgress.value,
                      width: sw * 0.48,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── 5. Bottom label ──────────────────────────────────────────
          Positioned(
            bottom: 44, left: 0, right: 0,
            child: AnimatedBuilder(
              animation: _textFade,
              builder: (_, __) => Opacity(
                opacity: (_textFade.value * 0.7).clamp(0.0, 1.0),
                child: Text(
                  'Focus · Build · Ship',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: const Color(0xFF3A5070),
                    letterSpacing: 1.0,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),

        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Logo widget — logo image + pulsing glow rings
// ─────────────────────────────────────────────────────────────────────────────
class _LogoWidget extends StatelessWidget {
  final AnimationController bgAnim;
  const _LogoWidget({required this.bgAnim});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: bgAnim,
    builder: (_, __) {
      final pulse = (sin(bgAnim.value * pi * 2) + 1) / 2; // 0→1→0
      return Stack(alignment: Alignment.center, children: [
        // Outermost glow blob
        Container(
          width: 160, height: 160,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4B8EFF).withOpacity(0.10 + pulse * 0.08),
                blurRadius: 60 + pulse * 20,
                spreadRadius: 10,
              ),
              BoxShadow(
                color: const Color(0xFF9B6DFF).withOpacity(0.08 + pulse * 0.06),
                blurRadius: 80,
                spreadRadius: 20,
              ),
            ],
          ),
        ),
        // Mid glow ring
        Container(
          width: 128, height: 128,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF4B8EFF).withOpacity(0.12 + pulse * 0.10),
              width: 1,
            ),
          ),
        ),
        // Logo container
        Container(
          width: 106, height: 106,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF0D0F1C),
            border: Border.all(
              color: const Color(0xFF9B6DFF).withOpacity(0.25 + pulse * 0.15),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4B8EFF).withOpacity(0.15 + pulse * 0.10),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(22),
          child: Image.asset(
            'assets/logo.png',
            fit: BoxFit.contain,
          ),
        ),
      ]);
    },
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Loading bar — gradient fill with shimmer
// ─────────────────────────────────────────────────────────────────────────────
class _LoadingBar extends StatelessWidget {
  final double progress;
  final double width;
  const _LoadingBar({required this.progress, required this.width});

  @override
  Widget build(BuildContext context) => Column(children: [
    // Track
    ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: width, height: 3,
        child: Stack(children: [
          // Background track
          Container(color: const Color(0xFF1C2B42)),
          // Fill
          FractionallySizedBox(
            widthFactor: progress,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF9B6DFF), Color(0xFF4B8EFF), Color(0xFF00CFFF)],
                ),
              ),
            ),
          ),
          // Shimmer dot at tip
          if (progress > 0.02 && progress < 0.99)
            Positioned(
              left: width * progress - 6,
              top: -2,
              child: Container(
                width: 7, height: 7,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Color(0xFF4B8EFF), blurRadius: 8, spreadRadius: 2)],
                ),
              ),
            ),
        ]),
      ),
    ),
    const SizedBox(height: 12),
    // Loading text
    Text(
      _label(progress),
      style: GoogleFonts.jetBrainsMono(
        fontSize: 9,
        color: const Color(0xFF2A3F5F),
        letterSpacing: 1.2,
      ),
    ),
  ]);

  String _label(double p) {
    if (p < 0.3) return 'INITIALIZING...';
    if (p < 0.6) return 'LOADING AI ENGINE...';
    if (p < 0.9) return 'SETTING UP WORKSPACE...';
    return 'ALMOST READY...';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Particle field painter
// ─────────────────────────────────────────────────────────────────────────────
class _ParticleField extends CustomPainter {
  final double tick;
  static final _rng = Random(7);
  static final _pts = List.generate(24, (i) => _Dot(
    x:     _rng.nextDouble(),
    baseY: _rng.nextDouble(),
    spd:   0.06 + _rng.nextDouble() * 0.10,
    r:     1.0 + _rng.nextDouble() * 2.2,
    phase: _rng.nextDouble(),
    drift: (_rng.nextDouble() - 0.5) * 0.25,
    cyan:  i % 4 == 0,
    mid:   i % 4 == 1,
  ));

  const _ParticleField({required this.tick});

  @override
  void paint(Canvas canvas, Size size) {
    for (final d in _pts) {
      final t    = (tick * d.spd + d.phase) % 1.0;
      final y    = size.height * (1.0 - t);
      final x    = size.width  * d.x + sin(t * pi * 2 + d.phase * 6) * size.width * d.drift;
      final fade = sin(t * pi).clamp(0.0, 1.0);
      final col  = d.cyan
          ? const Color(0xFF00CFFF)
          : d.mid
              ? const Color(0xFF4B8EFF)
              : const Color(0xFF9B6DFF);

      canvas.drawCircle(
        Offset(x, y), d.r,
        Paint()
          ..color = col.withOpacity(fade * 0.55)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, d.r * 0.8),
      );
    }
  }

  @override
  bool shouldRepaint(_ParticleField o) => o.tick != tick;
}

class _Dot {
  final double x, baseY, spd, r, phase, drift;
  final bool cyan, mid;
  const _Dot({required this.x, required this.baseY, required this.spd, required this.r,
    required this.phase, required this.drift, required this.cyan, required this.mid});
}

// ─────────────────────────────────────────────────────────────────────────────
// Glow rings painter
// ─────────────────────────────────────────────────────────────────────────────
class _GlowRings extends CustomPainter {
  final double tick;
  const _GlowRings({required this.tick});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width  / 2;
    final cy = size.height / 2 - 40;

    for (int i = 0; i < 4; i++) {
      final phase   = (tick * 0.25 + i * 0.25) % 1.0;
      final radius  = 90.0 + i * 70 + phase * 50;
      final opacity = (1.0 - phase) * 0.09;

      // Alternate gradient ring vs plain
      if (i % 2 == 0) {
        canvas.drawCircle(
          Offset(cx, cy), radius,
          Paint()
            ..color = const Color(0xFF4B8EFF).withOpacity(opacity)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
      } else {
        canvas.drawCircle(
          Offset(cx, cy), radius,
          Paint()
            ..color = const Color(0xFF9B6DFF).withOpacity(opacity * 0.8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_GlowRings o) => o.tick != tick;
}
