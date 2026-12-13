/// Resolves Qur'an audio URLs from the Quran Foundation CDNs.
///
/// Verified: 200 OK, audio/mpeg, Access-Control-Allow-Origin: *,
/// Accept-Ranges: bytes — playback and seeking work on Android and web.
class QuranAudio {
  QuranAudio._();

  static const String _ayahBase = 'https://verses.quran.com';
  static const String _chapterBase = 'https://download.quranicaudio.com/qdc';

  /// Ayah-by-ayah recitation id → CDN folder.
  static const Map<int, String> ayahFolders = {
    2: 'AbdulBaset/Murattal',
    3: 'Sudais',
    7: 'Alafasy',
  };

  /// Chapter (full-surah) reciter id → CDN folder.
  static const Map<int, String> chapterFolders = {
    2: 'abdul_baset',
    3: 'abdurrahmaan_as_sudais',
    7: 'mishari_al_afasy',
  };

  static bool hasAyah(int reciterId) => ayahFolders.containsKey(reciterId);
  static bool hasChapter(int reciterId) => chapterFolders.containsKey(reciterId);

  static String ayahUrl({
    required int reciterId,
    required int surah,
    required int ayah,
  }) {
    final folder = ayahFolders[reciterId] ?? 'Alafasy';
    final s = surah.toString().padLeft(3, '0');
    final a = ayah.toString().padLeft(3, '0');
    return '$_ayahBase/$folder/mp3/$s$a.mp3';
  }

  static String chapterUrl({required int reciterId, required int surah}) {
    final folder = chapterFolders[reciterId];
    if (folder == null) return '';
    return '$_chapterBase/$folder/murattal/$surah.mp3';
  }
}
