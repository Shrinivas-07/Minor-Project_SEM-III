import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Vector brand mark matching the redesigned ClearPath Compass-Road emblem
/// from client/src/components/common/ClearPathLogo.jsx.
class ClearPathMark extends StatelessWidget {
  const ClearPathMark({
    super.key,
    this.size = 36,
    this.color = Colors.white,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _CompassRoadMarkPainter()),
    );
  }
}

class _CompassRoadMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 36.0;
    final sy = size.height / 36.0;

    // 1. Compass Horizon Disc
    final center = Offset(18.0 * sx, 19.0 * sy);
    final radius = 13.8 * sx;

    final discPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(6 * sx, 6 * sy),
        Offset(30 * sx, 30 * sy),
        const [Color(0xFF1E2B6B), Color(0xFF111842), Color(0xFF090D26)],
        const [0.0, 0.6, 1.0],
      );
    canvas.drawCircle(center, radius, discPaint);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4 * sx
      ..shader = ui.Gradient.linear(
        Offset(4 * sx, 4 * sy),
        Offset(32 * sx, 32 * sy),
        [
          const Color(0xFF38BDF8).withValues(alpha: 0.8),
          const Color(0xFF818CF8).withValues(alpha: 0.35),
        ],
      );
    canvas.drawCircle(center, radius, ringPaint);

    // 2. Subtle Cardinal Guide Marks
    final tickPaint = Paint()
      ..color = const Color(0xFF7DD3FC).withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3 * sx
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(4.8 * sx, 19 * sy), Offset(6.8 * sx, 19 * sy), tickPaint);
    canvas.drawLine(Offset(29.2 * sx, 19 * sy), Offset(31.2 * sx, 19 * sy), tickPaint);
    canvas.drawLine(Offset(18 * sx, 5.8 * sy), Offset(18 * sx, 7.8 * sy), tickPaint);

    // 3. Winding Ascending Perspective Career Road
    final roadPath = Path()
      ..moveTo(8.4 * sx, 29.2 * sy)
      ..cubicTo(12.2 * sx, 26.3 * sy, 14.8 * sx, 24.4 * sy, 13.4 * sx, 22.0 * sy)
      ..cubicTo(11.8 * sx, 19.2 * sy, 15.5 * sx, 15.6 * sy, 22.4 * sx, 14.3 * sy)
      ..lineTo(24.7 * sx, 15.1 * sy)
      ..cubicTo(19.7 * sx, 17.3 * sy, 17.8 * sx, 19.8 * sy, 19.6 * sx, 22.6 * sy)
      ..cubicTo(21.8 * sx, 25.8 * sy, 19.1 * sx, 29.1 * sy, 16.9 * sx, 31.5 * sy)
      ..quadraticBezierTo(12.4 * sx, 31.3 * sy, 8.4 * sx, 29.2 * sy)
      ..close();

    final roadPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(10 * sx, 31 * sy),
        Offset(24 * sx, 14 * sy),
        const [Color(0xFF38BDF8), Color(0xFFBAE6FD), Color(0xFFFFFFFF)],
        const [0.0, 0.45, 1.0],
      );
    canvas.drawPath(roadPath, roadPaint);

    // 4. Center Lane Line
    final lanePath = Path()
      ..moveTo(13.0 * sx, 29.6 * sy)
      ..cubicTo(16.4 * sx, 26.8 * sy, 17.5 * sx, 24.2 * sy, 16.4 * sx, 22.0 * sy)
      ..cubicTo(15.1 * sx, 19.6 * sy, 17.9 * sx, 16.7 * sy, 23.4 * sx, 14.8 * sy);
    final lanePaint = Paint()
      ..color = const Color(0xFF0F172A).withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * sx
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(lanePath, lanePaint);

    // 5. Student Starting Checkpoint
    canvas.drawCircle(
      Offset(12.7 * sx, 29.8 * sy),
      1.6 * sx,
      Paint()..color = const Color(0xFF10B981),
    );
    canvas.drawCircle(
      Offset(12.7 * sx, 29.8 * sy),
      1.6 * sx,
      Paint()
        ..color = const Color(0xFFECFDF5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9 * sx,
    );

    // 6. Destination Waypoint Pin at Summit
    final pinPath = Path()
      ..moveTo(23.8 * sx, 2.6 * sy)
      ..cubicTo(20.8 * sx, 2.6 * sy, 18.7 * sx, 4.8 * sy, 18.7 * sx, 7.6 * sy)
      ..cubicTo(18.7 * sx, 10.6 * sy, 22.3 * sx, 13.0 * sy, 23.8 * sx, 14.6 * sy)
      ..cubicTo(25.3 * sx, 13.0 * sy, 28.9 * sx, 10.6 * sy, 28.9 * sx, 7.6 * sy)
      ..cubicTo(28.9 * sx, 4.8 * sy, 26.8 * sx, 2.6 * sy, 23.8 * sx, 2.6 * sy)
      ..close();

    final pinPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(19 * sx, 3 * sy),
        Offset(29 * sx, 14 * sy),
        const [Color(0xFFFDE68A), Color(0xFFF59E0B), Color(0xFFEA580C)],
        const [0.0, 0.5, 1.0],
      );
    canvas.drawPath(pinPath, pinPaint);

    canvas.drawCircle(
      Offset(23.8 * sx, 7.5 * sy),
      2.0 * sx,
      Paint()..color = const Color(0xFF0B102B),
    );
    canvas.drawCircle(
      Offset(23.8 * sx, 7.5 * sy),
      0.85 * sx,
      Paint()..color = const Color(0xFFFEF3C7),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ClearPathLogo extends StatelessWidget {
  const ClearPathLogo({
    super.key,
    this.badgeSize = 44,
    this.fontSize = 20,
    this.subtitle,
    this.darkSurface = true,
  });

  final double badgeSize;
  final double fontSize;
  final String? subtitle;
  final bool darkSurface;

  @override
  Widget build(BuildContext context) {
    final textColor = darkSurface ? Colors.white : const Color(0xFF0F172A);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClearPathMark(size: badgeSize),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: textColor,
                ),
                children: const [
                  TextSpan(text: 'Clear'),
                  TextSpan(
                    text: 'Path',
                    style: TextStyle(color: Color(0xFF38BDF8)),
                  ),
                ],
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: darkSurface ? Colors.white70 : const Color(0xFF64748B),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
