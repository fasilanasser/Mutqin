import 'package:flutter/material.dart';

import '../core/config/app_config.dart';
import '../data/mock/mock_quran.dart';
import '../data/models/models.dart';
import '../data/repositories/quran_repository_impl.dart';

/// Mushaf navigation state: current page, zoom, selection and page cache.
class MushafState extends ChangeNotifier {
  MushafState({QuranRepository? repository})
      : _repo = repository ?? createQuranRepository();

  final QuranRepository _repo;

  int currentPage = 579;
  double zoom = 1.0;
  bool imageMode = false;

  Ayah? selectedAyah;
  int? highlightAyahNumber;
  int? hiddenAyahNumber;

  final Map<int, MushafPage> _cache = {};

  MushafPage? get page => _cache[currentPage];
  bool get isLoaded => _cache.containsKey(currentPage);

  int get juz => AppConfig.juzForPage(currentPage);

  Future<void> loadPage(int pageNumber) async {
    currentPage = pageNumber;
    notifyListeners();
    if (_cache.containsKey(pageNumber)) return;
    final loaded = await _repo.getMushafPage(pageNumber);
    _cache[pageNumber] = loaded;
    notifyListeners();
  }

  Future<void> prefetch(int pageNumber) async {
    if (_cache.containsKey(pageNumber)) return;
    _cache[pageNumber] = await _repo.getMushafPage(pageNumber);
    notifyListeners();
  }

  void setZoom(double value) {
    zoom = value.clamp(0.8, 2.4);
    notifyListeners();
  }

  void toggleImageMode() {
    imageMode = !imageMode;
    notifyListeners();
  }

  void selectAyah(Ayah? ayah) {
    selectedAyah = ayah;
    notifyListeners();
  }

  void setHighlight(int? ayahNumber) {
    highlightAyahNumber = ayahNumber;
    notifyListeners();
  }

  void setHidden(int? ayahNumber) {
    hiddenAyahNumber = ayahNumber;
    notifyListeners();
  }

  void goToJuz(int juz) {
    loadPage(AppConfig.juzStartPages[(juz - 1).clamp(0, 29)]);
  }

  void goToSurah(int surahNumber) {
    loadPage(MockQuran.surahByNumber(surahNumber).startPage);
  }
}
