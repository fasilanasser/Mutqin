import 'package:flutter/material.dart';

import '../theme/palette.dart';

/// The Mutqin mark: two glacier-blue wave humps forming an abstract "M".
///
/// Deliberately free of any religious iconography — inspired by the geometric
/// confidence of Linear / Arc / Tarteel.
class MutqinLogo extends StatelessWidget {
  const MutqinLogo({super.key, this.size = 44, this.showWordmark = false, this.wordmarkColor});

  final double size;
  final bool showWordmark;
  final Color? wordmarkColor;

  @override
  Widget build(BuildContext context) {
    final mark = SizedBox(
      width: size,
      height: size * 0.72,
      child: CustomPaint(painter: _LogoPainter()),
    );

    if (!showWordmark) return mark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: size * 0.28),
        Text(
          'Mutqin',
          style: TextStyle(
            fontSize: size * 0.62,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.8,
            color: wordmarkColor ?? AppColors.navy,
          ),
        ),
      ],
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF9FD2FB), Color(0xFF5AA8F5), Color(0xFF2F7CF6)],
        stops: [0.0, 0.55, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.26
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(w * 0.10, h * 0.82)
      ..cubicTo(w * 0.10, h * 0.30, w * 0.34, h * 0.18, w * 0.44, h * 0.44)
      ..cubicTo(w * 0.52, h * 0.66, w * 0.56, h * 0.72, w * 0.60, h * 0.60)
      ..cubicTo(w * 0.66, h * 0.34, w * 0.78, h * 0.20, w * 0.90, h * 0.34);

    canvas.drawPath(path, paint);

    // Soft highlight pass for the premium glass feel.
    final highlight = Paint()
      ..color = Colors.white.withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.07
      ..strokeCap = StrokeCap.round;

    final hl = Path()
      ..moveTo(w * 0.14, h * 0.72)
      ..cubicTo(w * 0.16, h * 0.38, w * 0.34, h * 0.28, w * 0.42, h * 0.46);
    canvas.drawPath(hl, highlight);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Full lockup used on splash / onboarding / share card.
class MutqinLockup extends StatelessWidget {
  const MutqinLockup({super.key, this.size = 64, this.subtitle = 'Recite • Revise • Reflect'});

  final double size;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MutqinLogo(size: size),
        const SizedBox(height: 14),
        Text(
          'Mutqin',
          style: TextStyle(
            fontSize: size * 0.5,
            fontWeight: FontWeight.w700,
            letterSpacing: -1.2,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.4,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }
}
