import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/app_config.dart';
import '../../../data/models/models.dart';

/// Tunable geometry for the printed Madinah page.
class MushafMetrics {
  MushafMetrics._();

  /// Text-block area inside the ornamental border, as a fraction of the page.
  ///
  /// The quran-svg crop is exactly this rectangle: its viewBox is 345 x 550
  /// (aspect 0.6273) and the frame's text block is 543.6 x 867.7 (aspect
  /// 0.6265) — a 0.1% difference. So one rule works for all 604 pages.
  static const double insetX = 0.115;
  static const double insetY = 0.070;

  static EdgeInsets insetsFor(int pageNumber) =>
      const EdgeInsets.fromLTRB(insetX, insetY, insetX, insetY);

  /// Pages 1 and 2 have a decorative surah-name band that quran-svg drops.
  /// We redraw it ourselves.
  ///
  /// Names are literals rather than looked up in MockQuran: that list only
  /// holds ~20 surahs and its `orElse` silently returns Al-Fatihah for
  /// anything missing — which made page 2 read الفاتحة too.
  static const Map<int, String> pageSurahName = {
    1: 'سُورَةُ الفَاتِحَة',
    2: 'سُورَةُ البَقَرَة',
  };

  static const Map<int, Rect> surahBand = {
    1: Rect.fromLTRB(0.517, 0.222, 0.734, 0.287),
    2: Rect.fromLTRB(0.299, 0.221, 0.558, 0.290),
  };

  // The Mushaf is a printed page: it stays light in dark mode.
  static const Color paper = Color(0xFFFFFDF7);
  static const Color ink = Color(0xFF1B2A3F);
  static const Color gold = Color(0xFFC9A227);
}

/// Fetches and caches the KFQC vector pages from cdn.quran.ws.
///
/// Each page is ~181 KB and served `Cache-Control: immutable`, so a page is
/// downloaded at most once per session.
class MushafSvgRepository {
  MushafSvgRepository._();
  static final MushafSvgRepository instance = MushafSvgRepository._();

  static const String _base = 'https://cdn.quran.ws/svg/pages/v1.1.1/hafs-kfqc';

  final Map<int, String> _cache = {};

  String urlFor(int pageNumber) =>
      '$_base/${pageNumber.toString().padLeft(3, '0')}.svg';

  Future<String> svgFor(int pageNumber) async {
    final cached = _cache[pageNumber];
    if (cached != null) return cached;

    final resp = await http.get(Uri.parse(urlFor(pageNumber)));
    if (resp.statusCode != 200) {
      throw Exception('Mushaf page $pageNumber: HTTP ${resp.statusCode}');
    }
    final svg = utf8.decode(resp.bodyBytes);
    _cache[pageNumber] = svg;
    return svg;
  }

  bool isCached(int pageNumber) => _cache.containsKey(pageNumber);
}

/// Applies Revision masking / highlighting by rewriting the invisible
/// `ayahPolygon` paths that ship inside every page SVG.
///
/// The polygons sit on top of the artwork, so filling one with paper hides
/// that ayah exactly — no geometry maths, no coordinate transforms.
String applyAyahMask(
  String svg, {
  int? focusSurah,
  int? focusAyah,
  bool revealed = true,
  int? highlightSurah,
  int? highlightAyah,
}) {
  final pattern = RegExp(
    r'<path class="ayahPolygon"[^>]*?ayah="(\d+)"[^>]*?surah="(\d+)"[^>]*?/>',
  );

  return svg.replaceAllMapped(pattern, (match) {
    final ayah = int.tryParse(match.group(1) ?? '') ?? 0;
    final surah = int.tryParse(match.group(2) ?? '') ?? 0;
    var element = match.group(0)!;

    final isFocus = focusAyah != null &&
        ayah == focusAyah &&
        (focusSurah == null || surah == focusSurah);

    final isHighlight = highlightAyah != null &&
        ayah == highlightAyah &&
        (highlightSurah == null || surah == highlightSurah);

    final shouldMask = focusAyah != null && !revealed && !isFocus;

    if (shouldMask) {
      element = element
          .replaceFirst(
            '<path class="ayahPolygon"',
            '<path class="ayahPolygon" fill="#FFFDF7"',
          )
          .replaceFirst('fill-opacity="0"', 'fill-opacity="1"');
    } else if (isHighlight || (isFocus && !revealed)) {
      element = element
          .replaceFirst(
            '<path class="ayahPolygon"',
            '<path class="ayahPolygon" fill="#2F7CF6"',
          )
          .replaceFirst('fill-opacity="0"', 'fill-opacity="0.30"');
    }

    return element;
  });
}

/// Renders one page of the Madinah Mushaf: the green frame plus the authentic
/// KFQC vector page, with per-ayah masking.
class MushafPageRenderer extends StatelessWidget {
  const MushafPageRenderer({
    super.key,
    required this.page,
    this.focusAyah,
    this.focusSurah,
    this.highlightAyah,
    this.highlightSurah,
    this.revealed = true,
    this.zoom = 1.0,
    this.imageMode = false,
  });

  final MushafPage page;
  final int? focusAyah;
  final int? focusSurah;
  final int? highlightAyah;
  final int? highlightSurah;
  final bool revealed;
  final double zoom;
  final bool imageMode;

  @override
  Widget build(BuildContext context) {
    if (imageMode && AppConfig.qulPageImageBase.isNotEmpty) {
      return _ImagePage(pageNumber: page.pageNumber);
    }

    final repo = MushafSvgRepository.instance;

    return FutureBuilder<String>(
      future: repo.svgFor(page.pageNumber),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        if (snapshot.hasError || snapshot.data == null) {
          return _ErrorPage(pageNumber: page.pageNumber);
        }

        final masked = applyAyahMask(
          snapshot.data!,
          focusSurah: focusSurah,
          focusAyah: focusAyah,
          revealed: revealed,
          highlightSurah: highlightSurah,
          highlightAyah: highlightAyah,
        );

        return _FramedPage(
          pageNumber: page.pageNumber,
          svg: masked,
        );
      },
    );
  }
}

Widget _frameFor(int pageNumber) {
  if (pageNumber == 1) {
    return SvgPicture.asset(
      'assets/mushaf/frame_fatihah.svg',
      fit: BoxFit.fill,
      placeholderBuilder: (_) => const ColoredBox(color: MushafMetrics.paper),
    );
  }
  if (pageNumber == 2) {
    return SvgPicture.asset(
      'assets/mushaf/frame_baqarah.svg',
      fit: BoxFit.fill,
      placeholderBuilder: (_) => const ColoredBox(color: MushafMetrics.paper),
    );
  }
  return Image.asset(
    'assets/mushaf/frame.png',
    fit: BoxFit.fill,
    errorBuilder: (_, __, ___) => const ColoredBox(color: MushafMetrics.paper),
  );
}

class _FramedPage extends StatelessWidget {
  const _FramedPage({
    required this.pageNumber,
    required this.svg,
  });

  final int pageNumber;
  final String svg;

  /// The frame artwork is 706 x 1009. Locking the page to that ratio keeps
  /// `BoxFit.fill` from stretching the frame, so the fractional text insets
  /// stay aligned with the printed text block.
  static const double _pageAspect = 706 / 1009;

  @override
  Widget build(BuildContext context) {
    final insets = MushafMetrics.insetsFor(pageNumber);

    return Center(
      child: AspectRatio(
        aspectRatio: _pageAspect,
        child: Container(
          decoration: BoxDecoration(
            color: MushafMetrics.paper,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.28),
                blurRadius: 26,
                offset: const Offset(0, 10),
                spreadRadius: -8,
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;

              final band = MushafMetrics.surahBand[pageNumber];
              final surahName = MushafMetrics.pageSurahName[pageNumber];

              return Stack(
                children: [
                  Positioned.fill(child: _frameFor(pageNumber)),
                  Positioned(
                    left: w * insets.left,
                    top: h * insets.top,
                    width: w * (1 - insets.left - insets.right),
                    height: h * (1 - insets.top - insets.bottom),
                    child: SvgPicture.string(
                      svg,
                      fit: BoxFit.contain,
                      placeholderBuilder: (_) => const SizedBox.shrink(),
                    ),
                  ),
                  if (band != null && surahName != null)
                    Positioned(
                      left: w * band.left,
                      top: h * band.top,
                      width: w * (band.right - band.left),
                      height: h * (band.bottom - band.top),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            surahName,
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(
                              fontFamily: 'UthmanicHafs',
                              fontSize: 24,
                              height: 1.0,
                              color: Color(0xFF1C5F3F),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}


class _ImagePage extends StatelessWidget {
  const _ImagePage({required this.pageNumber});

  final int pageNumber;

  @override
  Widget build(BuildContext context) {
    final url =
        '${AppConfig.qulPageImageBase}/${pageNumber.toString().padLeft(3, '0')}.png';
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        url,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _ErrorPage(pageNumber: pageNumber),
      ),
    );
  }
}

class _ErrorPage extends StatelessWidget {
  const _ErrorPage({required this.pageNumber});

  final int pageNumber;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: MushafMetrics.paper,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: MushafMetrics.gold.withOpacity(0.5)),
      ),
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded,
                size: 40, color: MushafMetrics.gold),
            const SizedBox(height: 12),
            Text(
              'Page $pageNumber',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: MushafMetrics.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Could not load this page.\nCheck your connection.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, height: 1.5, color: Color(0xFF6B7A90)),
            ),
          ],
        ),
      ),
    );
  }
}
