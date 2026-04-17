import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../design_tokens.dart';

/// Full-screen animated aurora field.
///
/// Three soft orbs drift over [kBg] on independent controllers with prime-ish
/// periods so they never fully resynchronise. Each orb is a RadialGradient
/// inside a heavily-blurred layer. A seeded grain overlay sits on top — that's
/// the thing that keeps flat gradients from reading as AI slop.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with TickerProviderStateMixin {
  // Three controllers — different periods, different colors, different paths.
  late final AnimationController _roseCtrl;
  late final AnimationController _irisCtrl;
  late final AnimationController _cyanCtrl;

  @override
  void initState() {
    super.initState();
    _roseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    )..repeat();
    _irisCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 28),
    )..repeat();
    _cyanCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 34),
    )..repeat();
  }

  @override
  void dispose() {
    _roseCtrl.dispose();
    _irisCtrl.dispose();
    _cyanCtrl.dispose();
    super.dispose();
  }

  /// Returns an Alignment that traces a smooth closed Lissajous-ish path.
  /// [t] is 0..1, [ax]/[ay] are the frequency multipliers, [phase] offsets
  /// the phase so three orbs never collide on the same path.
  Alignment _driftPath(double t, double ax, double ay, double phase) {
    final theta = t * 2 * math.pi;
    final x = math.sin(theta * ax + phase);
    final y = math.cos(theta * ay + phase * 1.3);
    return Alignment(x * 1.05, y * 1.05);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Flat ink canvas — the floor of the stack.
        const ColoredBox(color: kBg),

        // 2. Aurora orbs. Each is blurred heavily so its edges feel gaseous.
        //    Blur is applied via ImageFiltered (cheaper than BackdropFilter
        //    when the input is a single gradient container).
        AnimatedBuilder(
          animation: _roseCtrl,
          builder: (context, _) {
            return _Orb(
              alignment: _driftPath(_roseCtrl.value, 1.0, 1.2, 0.0),
              color: kAuroraRose,
              size: 520,
            );
          },
        ),
        AnimatedBuilder(
          animation: _irisCtrl,
          builder: (context, _) {
            return _Orb(
              alignment: _driftPath(_irisCtrl.value, 1.3, 0.9, 2.1),
              color: kAuroraIris,
              size: 640,
            );
          },
        ),
        AnimatedBuilder(
          animation: _cyanCtrl,
          builder: (context, _) {
            return _Orb(
              alignment: _driftPath(_cyanCtrl.value, 0.8, 1.1, 4.2),
              color: kAuroraCyan,
              size: 480,
            );
          },
        ),

        // 3. A whisper of amber, static, anchored top-right. The "warm note".
        //    Deliberately NOT animated — gives the eye a fixed point.
        const Align(
          alignment: Alignment(0.9, -0.9),
          child: _Orb(
            alignment: Alignment.center,
            color: kAuroraAmber,
            size: 280,
            opacity: 0.22,
          ),
        ),

        // 4. A deep vignette to pull attention inward and crush the edges.
        //    Without this, the orbs wash out the corners.
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: 1.1,
                colors: [
                  Colors.transparent,
                  Color(0x66000000),
                  Color(0xCC0A0B14),
                ],
                stops: [0.55, 0.85, 1.0],
              ),
            ),
            child: SizedBox.expand(),
          ),
        ),

        // 5. Grain overlay. The cinematic finisher. CustomPainter plots
        //    ~2000 seeded pixels at sub-1% alpha. Stable across rebuilds.
        const IgnorePointer(
          child: _GrainLayer(),
        ),

        // 6. Real content sits on top of the whole field.
        widget.child,
      ],
    );
  }
}

/// A single soft aurora orb. Lives inside a heavy blur for gaseous edges.
class _Orb extends StatelessWidget {
  const _Orb({
    required this.alignment,
    required this.color,
    required this.size,
    this.opacity = 0.55,
  });

  final Alignment alignment;
  final Color color;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: alignment,
        child: ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 80, sigmaY: 80),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withOpacity(opacity),
                  color.withOpacity(opacity * 0.4),
                  color.withOpacity(0),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Film-grain layer. Seeded RNG so the grain is stable (doesn't shimmer on
/// rebuild). Plotted as ~1800 tiny translucent squares. Pure CPU, but it only
/// paints once because the RepaintBoundary above it never invalidates.
class _GrainLayer extends StatelessWidget {
  const _GrainLayer();

  @override
  Widget build(BuildContext context) {
    return const RepaintBoundary(
      child: CustomPaint(
        painter: _GrainPainter(),
        size: Size.infinite,
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  const _GrainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Fixed seed → deterministic noise pattern.
    final rng = math.Random(42);
    // Density: one dot per ~400 logical px^2. Enough texture, not too heavy.
    final count = ((size.width * size.height) / 400).clamp(800, 4000).toInt();
    final paint = Paint();
    for (var i = 0; i < count; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      // Mix warm + cool grain so it doesn't read as pure grey noise.
      final warm = rng.nextBool();
      final alpha = 0.015 + rng.nextDouble() * 0.025;
      paint.color = warm
          ? Color.fromRGBO(255, 245, 230, alpha)
          : Color.fromRGBO(200, 210, 255, alpha);
      // 1px square — a Rect is cheaper than a circle at this scale.
      canvas.drawRect(Rect.fromLTWH(x, y, 1.0, 1.0), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GrainPainter oldDelegate) => false;
}
