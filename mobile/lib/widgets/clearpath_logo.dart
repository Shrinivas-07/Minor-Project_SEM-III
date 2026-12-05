import 'package:flutter/material.dart';
import '../config/app_theme.dart';

/// Vector brand mark faithfully matching ClearPath's SVG geometry:
/// Crescent 'C', ascending pathway, North-East compass arrow, dashed milestone lane.
class ClearPathMark extends StatelessWidget {
  const ClearPathMark({
    super.key,
    this.size = 24,
    this.color = Colors.white,
    this.strokeWidth = 2.0,
  });

  final double size;
  final Color color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ClearPathMarkPainter(color: color, strokeWidth: strokeWidth),
      ),
    );
  }
}

class _ClearPathMarkPainter extends CustomPainter {
  const _ClearPathMarkPainter({
    required this.color,
    required this.strokeWidth,
  });

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * sx
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // 1. Stylized 'C' Crescent Arc
    final cArc = Path()
      ..moveTo(17.5 * sx, 4.8 * sy)
      ..cubicTo(14.8 * sx, 3.2 * sy, 11.2 * sx, 2.8 * sy, 8.0 * sx, 4.0 * sy)
      ..cubicTo(4.5 * sx, 5.5 * sy, 2.0 * sx, 9.0 * sy, 2.0 * sx, 13.0 * sy)
      ..cubicTo(2.0 * sx, 17.5 * sy, 5.2 * sx, 21.2 * sy, 9.5 * sx, 21.8 * sy)
      ..cubicTo(
        13.5 * sx,
        22.3 * sy,
        17.0 * sx,
        20.5 * sy,
        19.0 * sx,
        17.5 * sy,
      );
    canvas.drawPath(cArc, paint);

    // 2. Unfolding Forward Trajectory
    final road = Path()
      ..moveTo(6.5 * sx, 17.5 * sy)
      ..cubicTo(9.5 * sx, 14.5 * sy, 13.0 * sx, 10.5 * sy, 19.5 * sx, 4.5 * sy);
    canvas.drawPath(road, paint);

    // 3. North-East Compass Arrowhead
    final arrow = Path()
      ..moveTo(14.5 * sx, 4.5 * sy)
      ..lineTo(19.5 * sx, 4.5 * sy)
      ..lineTo(19.5 * sx, 9.5 * sy);
    canvas.drawPath(arrow, paint);

    // 4. Dotted Milestone Perspective Lane
    final lanePaint = Paint()
      ..color = color.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 0.78 * sx
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(11.0 * sx, 18.8 * sy),
      Offset(13.8 * sx, 15.8 * sy),
      lanePaint,
    );
    canvas.drawLine(
      Offset(16.0 * sx, 13.4 * sy),
      Offset(18.8 * sx, 10.2 * sy),
      lanePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ClearPathMarkPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

class ClearPathLogo extends StatelessWidget {
  const ClearPathLogo({
    super.key,
    this.badgeSize = 36,
    this.fontSize = 18,
    this.subtitle,
    this.darkSurface = false,
  });

  final double badgeSize;
  final double fontSize;
  final String? subtitle;
  final bool darkSurface;

  @override
  Widget build(BuildContext context) {
    final badgeBg = darkSurface ? Colors.white : AppTheme.inkPrimary;
    final markColor = darkSurface ? AppTheme.inkPrimary : Colors.white;
    final textColor = darkSurface ? Colors.white : AppTheme.inkPrimary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: badgeSize,
          height: badgeSize,
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(badgeSize * 0.28),
          ),
          alignment: Alignment.center,
          child: ClearPathMark(size: badgeSize * 0.56, color: markColor),
        ),
        const SizedBox(width: 10),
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
                    style: TextStyle(color: AppTheme.brandBlue),
                  ),
                ],
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: darkSurface ? Colors.white70 : AppTheme.inkMuted,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
