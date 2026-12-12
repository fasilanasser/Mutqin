import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/palette.dart';
import '../../../data/models/models.dart';

/// The most ornate surface in Mutqin.
///
/// Renders a 15-line Madinah Mushaf page in one of two modes:
///
///  • **Vector mode** (default, always available) — lays the Uthmani text out
///    inside a gold-ruled page frame. Every ayah is its own span, so a single
///    ayah can be kept visible while the rest of the page is masked. That is
///    what powers Revision Mode.
///  • **Image mode** — drops in the authentic QUL page scans
///    (https://qul.tarteel.ai/resources/mushaf-layout/15) once
///    [AppConfig.qulPageImageBase] is configured.
class MushafPageRenderer extends StatelessWidget {
  const MushafPageRenderer({
    super.key,
    required this.page,
    this.focusAyah,
    this.highlightAyah,
    this.revealed = true,
    this.zoom = 1.0,
    this.imageMode = false,
  });

  final MushafPage page;

  /// Ayah (numberInSurah) kept visible while the rest of the page is hidden.
  final int? focusAyah;

  /// Ayah tinted with the glacier highlight.
  final int? highlightAyah;

  /// When false and [focusAyah] is set, every other ayah is masked.
  final bool revealed;

  final double zoom;
  final bool imageMode;

  bool get _masking => focusAyah != null && !revealed;

  @override
  Widget build(BuildContext context) {
    if (imageMode && AppConfig.qulPageImageBase.isNotEmpty) {
      return _ImagePage(pageNumber: page.pageNumber);
    }
    if (!page.isAvailable) {
      return _EmptyPage(pageNumber: page.pageNumber);
    }
    return _VectorPage(
      page: page,
      focusAyah: focusAyah,
      highlightAyah: highlightAyah,
      masking: _masking,
      zoom: zoom,
    );
  }
}

class _VectorPage extends StatelessWidget {
  const _VectorPage({
    required this.page,
    required this.focusAyah,
    required this.highlightAyah,
    required this.masking,
    required this.zoom,
  });

  final MushafPage page;
  final int? focusAyah;
  final int? highlightAyah;
  final bool masking;
  final double zoom;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final paper = isDark ? const Color(0xFF101A26) : AppColors.mushafPaper;
    final ink = isDark ? const Color(0xFFE8EFF7) : AppColors.mushafInk;
    final gold = isDark ? const Color(0xFF8A7434) : AppColors.mushafGold;
    final size = 19.0 * zoom;

    return Container(
      decoration: BoxDecoration(
        color: paper,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: gold.withOpacity(0.55), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.40 : 0.10),
            blurRadius: 26,
            offset: const Offset(0, 10),
            spreadRadius: -8,
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: gold.withOpacity(0.28), width: 0.8),
        ),
        child: Column(
          children: [
            _PageHeader(page: page, gold: gold, ink: ink),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Text.rich(
                    TextSpan(
                      children: _spans(context, ink: ink, gold: gold, size: size),
                    ),
                    textAlign: TextAlign.justify,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: 'UthmanicHafs',
                      fontSize: size,
                      height: 2.05,
                      color: ink,
                    ),
                  ),
                ),
              ),
            ),
            _PageFooter(page: page, gold: gold, ink: ink),
          ],
        ),
      ),
    );
  }

  List<InlineSpan> _spans(
    BuildContext context, {
    required Color ink,
    required Color gold,
    required double size,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final spans = <InlineSpan>[];

    for (final ayah in page.ayahs) {
      final isFocus = focusAyah == ayah.numberInSurah;
      final isHighlight = highlightAyah == ayah.numberInSurah;
      final masked = masking && !isFocus;

      spans.add(
        TextSpan(
          text: '${ayah.textUthmani} ',
          style: TextStyle(
            color: masked ? ink.withOpacity(0.045) : ink,
            fontSize: size,
            height: 2.05,
            backgroundColor: (isHighlight && !masked)
                ? (isDark ? const Color(0xFF1E3A55) : const Color(0xFFE8F3FE))
                : null,
          ),
        ),
      );

      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: AyahEndMarker(
              number: ayah.numberInSurah,
              color: masked ? gold.withOpacity(0.10) : gold,
              size: size * 0.95,
              filled: isFocus,
            ),
          ),
        ),
      );
      spans.add(const TextSpan(text: ' '));
    }
    return spans;
  }
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.page, required this.gold, required this.ink});

  final MushafPage page;
  final Color gold;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 8, 10, 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [gold.withOpacity(0.10), gold.withOpacity(0.02)],
        ),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: gold.withOpacity(0.35), width: 0.8),
      ),
      child: Row(
        children: [
          Text(
            'Juz ${page.juz}',
            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: gold),
          ),
          const Spacer(),
          Text(
            page.surahNameArabic,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: ink,
              fontFamily: 'UthmanicHafs',
            ),
          ),
          const Spacer(),
          Text(
            '${page.pageNumber}',
            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: gold),
          ),
        ],
      ),
    );
  }
}

class _PageFooter extends StatelessWidget {
  const _PageFooter({required this.page, required this.gold, required this.ink});

  final MushafPage page;
  final Color gold;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(width: 24, height: 0.8, color: gold.withOpacity(0.4)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '${page.surahName} • ${page.pageNumber}',
              style: TextStyle(fontSize: 10, color: ink.withOpacity(0.45)),
            ),
          ),
          Container(width: 24, height: 0.8, color: gold.withOpacity(0.4)),
        ],
      ),
    );
  }
}

class _ImagePage extends StatelessWidget {
  const _ImagePage({required this.pageNumber});

  final int pageNumber;

  @override
  Widget build(BuildContext context) {
    final url = '${AppConfig.qulPageImageBase}/${pageNumber.toString().padLeft(3, '0')}.png';
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        url,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _EmptyPage(pageNumber: pageNumber),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        },
      ),
    );
  }
}

class _EmptyPage extends StatelessWidget {
  const _EmptyPage({required this.pageNumber});

  final int pageNumber;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.mushafPaper,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.mushafGold.withOpacity(0.5)),
      ),
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_stories_outlined, size: 40, color: AppColors.mushafGold),
            const SizedBox(height: 12),
            Text(
              'Page $pageNumber',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.mushafInk,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'This page is not cached yet.\nConnect the QUL Mushaf layout to render it.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, height: 1.5, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// The rosette that closes every ayah — drawn, not an image, so it scales
/// crisply at any zoom level.
class AyahEndMarker extends StatelessWidget {
  const AyahEndMarker({
    super.key,
    required this.number,
    required this.color,
    this.size = 20,
    this.filled = false,
  });

  final int number;
  final Color color;
  final double size;
  final bool filled;

  static String toArabicDigits(int n) {
    const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return n.toString().split('').map((c) => digits[int.parse(c)]).join();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RosettePainter(color: color, filled: filled),
        child: Center(
          child: Text(
            toArabicDigits(number),
            style: TextStyle(
              fontSize: size * 0.40,
              fontWeight: FontWeight.w600,
              color: color,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _RosettePainter extends CustomPainter {
  _RosettePainter({required this.color, required this.filled});

  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    if (filled) {
      canvas.drawCircle(center, r * 0.92, Paint()..color = color.withOpacity(0.14));
    }

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.055
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, r * 0.88, stroke);

    final petal = Paint()
      ..color = color.withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.04;

    for (var i = 0; i < 8; i++) {
      final angle = (i / 8) * math.pi * 2;
      final dx = center.dx + (r * 0.70) * math.cos(angle);
      final dy = center.dy + (r * 0.70) * math.sin(angle);
      canvas.drawCircle(Offset(dx, dy), r * 0.15, petal);
    }
  }

  @override
  bool shouldRepaint(covariant _RosettePainter old) =>
      old.color != color || old.filled != filled;
}
