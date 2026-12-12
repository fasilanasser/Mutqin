/// Models for the QUL Madinah Mushaf layout + word table.
///
/// Layout file (`assets/data/mushaf_layout_glyph.json`):
/// ```json
/// {"pages": [
///   {"page_number":1,"line_number":1,"line_type":"surah_name",
///    "is_centered":1,"first_word_id":"","last_word_id":"","surah_number":1},
///   {"page_number":1,"line_number":2,"line_type":"ayah",
///    "is_centered":1,"first_word_id":1,"last_word_id":5,"surah_number":""}
/// ]}
/// ```
///
/// Word file (`assets/data/quran_words.json`):
/// ```json
/// {"1:1:1":{"id":1,"surah":"1","ayah":"1","word":"1","text":"بِسۡمِ"}}
/// ```
library;

int? _intOrNull(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  final s = v.toString().trim();
  if (s.isEmpty) return null;
  return int.tryParse(s);
}

/// One line of one page of the Mushaf.
class LayoutLine {
  const LayoutLine({
    required this.pageNumber,
    required this.lineNumber,
    required this.lineType,
    required this.isCentered,
    this.firstWordId,
    this.lastWordId,
    this.surahNumber,
  });

  final int pageNumber;

  /// 1..15 — vertical position on the page.
  final int lineNumber;

  /// `ayah` | `surah_name` | `basmallah`
  final String lineType;

  final bool isCentered;
  final int? firstWordId;
  final int? lastWordId;
  final int? surahNumber;

  bool get isAyah => lineType == 'ayah';
  bool get isSurahName => lineType == 'surah_name';
  bool get isBasmallah => lineType == 'basmallah' || lineType == 'basmala';

  factory LayoutLine.fromJson(Map<String, dynamic> j) => LayoutLine(
        pageNumber: _intOrNull(j['page_number']) ?? 0,
        lineNumber: _intOrNull(j['line_number']) ?? 0,
        lineType: (j['line_type'] as String?)?.toLowerCase() ?? 'ayah',
        isCentered: _intOrNull(j['is_centered']) == 1,
        firstWordId: _intOrNull(j['first_word_id']),
        lastWordId: _intOrNull(j['last_word_id']),
        surahNumber: _intOrNull(j['surah_number']),
      );
}

/// One word of the Qur'an, keyed by its global id.
class QuranWord {
  const QuranWord({
    required this.id,
    required this.surah,
    required this.ayah,
    required this.word,
    required this.text,
  });

  /// Global word id — matches `first_word_id` / `last_word_id` in the layout.
  final int id;
  final int surah;
  final int ayah;

  /// Position of this word within its ayah, starting at 1.
  final int word;

  final String text;

  /// True when this "word" is really the ayah-number marker (e.g. `١`).
  bool get isAyahMarker => RegExp(r'^[\u0660-\u0669]+$').hasMatch(text.trim());

  int? get ayahMarkerNumber {
    if (!isAyahMarker) return null;
    const digits = '٠١٢٣٤٥٦٧٨٩';
    var value = 0;
    for (final ch in text.trim().split('')) {
      final i = digits.indexOf(ch);
      if (i < 0) return null;
      value = value * 10 + i;
    }
    return value;
  }

  factory QuranWord.fromJson(Map<String, dynamic> j) => QuranWord(
        id: _intOrNull(j['id']) ?? 0,
        surah: _intOrNull(j['surah']) ?? 0,
        ayah: _intOrNull(j['ayah']) ?? 0,
        word: _intOrNull(j['word']) ?? 0,
        text: (j['text'] as String?) ?? '',
      );
}
