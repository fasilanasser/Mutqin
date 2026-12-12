import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import '../mock/mock_quran.dart';
import '../models/models.dart';
import '../services/quran_foundation_api.dart';

/// Contract for the Qur'an content layer.
abstract class QuranRepository {
  Future<List<Surah>> getSurahs();
  Future<Surah> getSurah(int number);
  Future<List<Ayah>> getAyahsForSurah(int surahNumber);
  Future<MushafPage> getMushafPage(int pageNumber);
  Future<List<Ayah>> getAyahsInRange({required int fromSurah, required int toSurah});
  Future<List<Ayah>> getAllAyahs();
}

/// Offline-first implementation backed by the bundled mock corpus.
class MockQuranRepository implements QuranRepository {
  @override
  Future<List<Surah>> getSurahs() async => MockQuran.surahs;

  @override
  Future<Surah> getSurah(int number) async => MockQuran.surahByNumber(number);

  @override
  Future<List<Ayah>> getAyahsForSurah(int surahNumber) async =>
      MockQuran.ayahsForSurah(surahNumber);

  @override
  Future<MushafPage> getMushafPage(int pageNumber) async => MockQuran.page(pageNumber);

  @override
  Future<List<Ayah>> getAyahsInRange({required int fromSurah, required int toSurah}) async =>
      MockQuran.ayahsInRange(fromSurah: fromSurah, toSurah: toSurah);

  @override
  Future<List<Ayah>> getAllAyahs() async => MockQuran.allAyahs;
}

/// Live implementation against the Quran Foundation API, with graceful
/// fallback to the bundled corpus whenever the network or credentials fail.
class LiveQuranRepository implements QuranRepository {
  LiveQuranRepository({QuranFoundationApi? api}) : _api = api ?? QuranFoundationApi();

  final QuranFoundationApi _api;
  final MockQuranRepository _fallback = MockQuranRepository();

  @override
  Future<List<Surah>> getSurahs() async {
    try {
      final raw = await _api.getChapters();
      if (raw.isEmpty) return _fallback.getSurahs();
      return raw.map(Surah.fromJson).toList();
    } catch (_) {
      return _fallback.getSurahs();
    }
  }

  @override
  Future<Surah> getSurah(int number) async {
    final all = await getSurahs();
    return all.firstWhere(
      (s) => s.number == number,
      orElse: () => MockQuran.surahByNumber(number),
    );
  }

  @override
  Future<List<Ayah>> getAyahsForSurah(int surahNumber) async {
    try {
      final raw = await _api.getVersesByChapter(surahNumber);
      if (raw.isEmpty) return _fallback.getAyahsForSurah(surahNumber);
      return raw.map((j) => Ayah.fromJson(j, surahNumber: surahNumber)).toList();
    } catch (_) {
      return _fallback.getAyahsForSurah(surahNumber);
    }
  }

  @override
  Future<MushafPage> getMushafPage(int pageNumber) async {
    try {
      final raw = await _api.getVersesByPage(pageNumber);
      if (raw.isEmpty) return _fallback.getMushafPage(pageNumber);
      final ayahs = raw.map((j) => Ayah.fromJson(j)).toList();
      final surah = await getSurah(ayahs.first.surahNumber);
      return MushafPage(
        pageNumber: pageNumber,
        juz: AppConfig.juzForPage(pageNumber),
        surahName: surah.nameEnglish,
        surahNameArabic: surah.nameArabic,
        ayahs: ayahs,
      );
    } catch (_) {
      return _fallback.getMushafPage(pageNumber);
    }
  }

  @override
  Future<List<Ayah>> getAyahsInRange({required int fromSurah, required int toSurah}) async {
    final out = <Ayah>[];
    for (var s = fromSurah; s <= toSurah; s++) {
      out.addAll(await getAyahsForSurah(s));
    }
    return out.isEmpty
        ? _fallback.getAyahsInRange(fromSurah: fromSurah, toSurah: toSurah)
        : out;
  }

  @override
  Future<List<Ayah>> getAllAyahs() async {
    final out = <Ayah>[];
    for (final s in await getSurahs()) {
      out.addAll(await getAyahsForSurah(s.number));
    }
    return out.isEmpty ? _fallback.getAllAyahs() : out;
  }
}

/// Chooses the right implementation from [AppConfig.useLiveApis].
QuranRepository createQuranRepository() =>
    AppConfig.useLiveApis ? LiveQuranRepository() : MockQuranRepository();

/// Small helper kept here so the repository layer owns all HTTP concerns.
Future<Map<String, dynamic>> decodeJsonResponse(http.Response resp) async {
  if (resp.statusCode < 200 || resp.statusCode >= 300) {
    throw Exception('HTTP ${resp.statusCode}');
  }
  return jsonDecode(resp.body) as Map<String, dynamic>;
}
