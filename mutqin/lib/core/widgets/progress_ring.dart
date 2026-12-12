import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/palette.dart';

/// Animated circular progress ring — used for Khatmah %, session scores, etc.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 96,
    this.strokeWidth = 9,
    this.label,
    this.sublabel,
    this.color,
    this.trackColor,
    this.showPercent = true,
  });

  final double value;
  final double size;
  final double strokeWidth;
  final String? label;
  final String? sublabel;
  final Color? color;
  final Color? trackColor;
  final bool showPercent;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final ringColor = color ?? p.primary;

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) {
          return Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size, size),
                painter: _RingPainter(
                  value: v,
                  strokeWidth: strokeWidth,
                  color: ringColor,
                  track: trackColor ?? p.stroke,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showPercent)
                    Text(
                      '${(v * 100).round()}%',
                      style: TextStyle(
                        fontSize: size * 0.24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.8,
                        color: p.text,
                      ),
                    ),
                  if (label != null)
                    Text(
                      label!,
                      style: TextStyle(
                        fontSize: size * 0.115,
                        fontWeight: FontWeight.w600,
                        color: p.muted,
                      ),
                    ),
                  if (sublabel != null)
                    Text(
                      sublabel!,
                      style: TextStyle(fontSize: size * 0.1, color: p.muted),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.strokeWidth,
    required this.color,
    required this.track,
  });

  final double value;
  final double strokeWidth;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradient = SweepGradient(
      startAngle: -math.pi / 2,
      endAngle: 3 * math.pi / 2,
      colors: [color.withOpacity(0.55), color],
    ).createShader(rect);

    final arcPaint = Paint()
      ..shader = gradient
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * value, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}

/// Slim horizontal progress bar with rounded caps.
class SlimProgressBar extends StatelessWidget {
  const SlimProgressBar({
    super.key,
    required this.value,
    this.height = 6,
    this.color,
    this.trackColor,
  });

  final double value;
  final double height;
  final Color? color;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Stack(
          children: [
            Container(height: height, color: trackColor ?? p.stroke),
            FractionallySizedBox(
              widthFactor: v,
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [p.glacier, color ?? p.primary],
                  ),
                  borderRadius: BorderRadius.circular(height),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
