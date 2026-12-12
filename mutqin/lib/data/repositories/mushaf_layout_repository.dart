import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../mock/mock_quran.dart';
import '../models/mushaf_layout.dart';

/// Loads and indexes the QUL Madinah Mushaf layout + word table.
///
/// Everything the Mushaf renderer needs comes from here:
///   page → lines → word id range → words
///
/// Loading is lazy and cached; call [ensureLoaded] before rendering.
class MushafLayoutRepository {
  MushafLayoutRepository._();
  static final MushafLayoutRepository instance = MushafLayoutRepository._();

  static const _layoutAsset = 'assets/data/mushaf_layout_glyph.json';
  static const _wordsAsset = 'assets/data/quran_words.json';
  static const _surahNamesAsset = 'assets/data/surah_names.json';

  final Map<int, List<LayoutLine>> _linesByPage = {};
  final Map<int, QuranWord> _wordsById = {};
  final Map<int, String> _surahNames = {};

  Future<void>? _loading;
  bool _loaded = false;

  bool get isLoaded => _loaded;
  int get pageCount => _linesByPage.length;
  int get wordCount => _wordsById.length;

  /// Loads once; subsequent calls return the same future.
  Future<void> ensureLoaded() {
    if (_loaded) return Future<void>.value();
    return _loading ??= _load();
  }

  Future<void> _load() async {
    // ---- layout -------------------------------------------------------------
    final layoutRaw = await rootBundle.loadString(_layoutAsset);
    final layout = jsonDecode(layoutRaw) as Map<String, dynamic>;
    final rows = (layout['pages'] as List?) ?? const [];

    for (final row in rows) {
      final line = LayoutLine.fromJson(row as Map<String, dynamic>);
      if (line.pageNumber <= 0) continue;
      (_linesByPage[line.pageNumber] ??= <LayoutLine>[]).add(line);
    }
    for (final list in _linesByPage.values) {
      list.sort((a, b) => a.lineNumber.compareTo(b.lineNumber));
    }

    // ---- words --------------------------------------------------------------
    final wordsRaw = await rootBundle.loadString(_wordsAsset);
    final words = jsonDecode(wordsRaw) as Map<String, dynamic>;
    for (final value in words.values) {
      final word = QuranWord.fromJson(value as Map<String, dynamic>);
      if (word.id > 0) _wordsById[word.id] = word;
    }

    // ---- surah names (optional) --------------------------------------------
    try {
      final namesRaw = await rootBundle.loadString(_surahNamesAsset);
      final decoded = jsonDecode(namesRaw);
      if (decoded is Map) {
        decoded.forEach((k, v) {
          final number = int.tryParse(k.toString());
          if (number == null) return;
          if (v is String) {
            _surahNames[number] = v;
          } else if (v is Map) {
            final name = v['name_arabic'] ?? v['arabic'] ?? v['name'];
            if (name is String) _surahNames[number] = name;
          }
        });
      } else if (decoded is List) {
        for (final v in decoded) {
          if (v is! Map) continue;
          final number = int.tryParse((v['id'] ?? v['number'] ?? '').toString());
          final name = v['name_arabic'] ?? v['arabic'] ?? v['name'];
          if (number != null && name is String) _surahNames[number] = name;
        }
      }
    } catch (_) {
      // Optional asset — ignore if absent or malformed.
    }

    _loaded = true;
  }

  // ---------------------------------------------------------------------------
  // Queries
  // ---------------------------------------------------------------------------

  List<LayoutLine> linesForPage(int pageNumber) =>
      _linesByPage[pageNumber] ?? const <LayoutLine>[];

  bool hasPage(int pageNumber) => _linesByPage.containsKey(pageNumber);

  QuranWord? word(int id) => _wordsById[id];

  /// All words on a line, in order.
  List<QuranWord> wordsForLine(LayoutLine line) {
    final first = line.firstWordId;
    final last = line.lastWordId;
    if (first == null || last == null || last < first) return const [];
    final out = <QuranWord>[];
    for (var id = first; id <= last; id++) {
      final w = _wordsById[id];
      if (w != null) out.add(w);
    }
    return out;
  }

  /// Arabic surah name, falling back to the bundled mock list.
  String surahNameArabic(int surahNumber) =>
      _surahNames[surahNumber] ?? MockQuran.surahByNumber(surahNumber).nameArabic;

  String surahNameEnglish(int surahNumber) =>
      MockQuran.surahByNumber(surahNumber).nameEnglish;

  /// Every ayah present on a page, as `(surah, ayah)` pairs in order.
  List<({int surah, int ayah})> ayahsOnPage(int pageNumber) {
    final seen = <String>{};
    final out = <({int surah, int ayah})>[];
    for (final line in linesForPage(pageNumber)) {
      if (!line.isAyah) continue;
      for (final w in wordsForLine(line)) {
        final key = '${w.surah}:${w.ayah}';
        if (seen.add(key)) out.add((surah: w.surah, ayah: w.ayah));
      }
    }
    return out;
  }

  /// Page number that contains a given ayah, or null.
  int? pageForAyah(int surah, int ayah) {
    for (final entry in _linesByPage.entries) {
      for (final line in entry.value) {
        if (!line.isAyah) continue;
        for (final w in wordsForLine(line)) {
          if (w.surah == surah && w.ayah == ayah) return entry.key;
        }
      }
    }
    return null;
  }
}
