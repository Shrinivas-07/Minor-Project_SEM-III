import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../config/app_theme.dart';

/// Zero-dependency 60/120fps confetti burst painter for milestone completions.
class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({super.key, required this.controller});

  final ConfettiBurstController controller;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class ConfettiBurstController extends ChangeNotifier {
  VoidCallback? _trigger;

  void fire() => _trigger?.call();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  final List<_Particle> _particles = [];
  final _rng = math.Random();

  static const List<Color> _palette = [
    AppTheme.brandBlue,
    AppTheme.emerald,
    AppTheme.amber,
    AppTheme.rose,
    AppTheme.violet,
  ];

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..addListener(() => setState(() {}));

    widget.controller._trigger = _spawnAndPlay;
  }

  void _spawnAndPlay() {
    _particles.clear();
    for (var i = 0; i < 42; i++) {
      final angle = -math.pi / 2 + (_rng.nextDouble() - 0.5) * 1.9;
      final speed = 180 + _rng.nextDouble() * 300;
      _particles.add(
        _Particle(
          vx: math.cos(angle) * speed,
          vy: math.sin(angle) * speed,
          size: 5 + _rng.nextDouble() * 5,
          color: _palette[i % _palette.length],
          spin: (_rng.nextDouble() - 0.5) * 8,
        ),
      );
    }
    _anim.forward(from: 0);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_anim.isAnimating) return const SizedBox.shrink();
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ConfettiPainter(
          progress: _anim.value,
          particles: _particles,
        ),
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
    required this.spin,
  });

  final double vx;
  final double vy;
  final double size;
  final Color color;
  final double spin;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.progress, required this.particles});

  final double progress;
  final List<_Particle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width * 0.5, size.height * 0.62);
    final t = progress * 1.4;
    final opacity = (1.0 - Curves.easeIn.transform(progress)).clamp(0.0, 1.0);

    for (final p in particles) {
      final dx = origin.dx + p.vx * t;
      final dy = origin.dy + p.vy * t + 340 * t * t;
      final paint = Paint()..color = p.color.withValues(alpha: opacity);

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(p.spin * t);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.6,
          ),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
