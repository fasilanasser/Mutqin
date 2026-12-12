import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../data/mock/mock_quran.dart';
import '../../data/models/models.dart';

enum RevisionRangeType { surah, juz, page }

class RevisionConfig {
  const RevisionConfig({
    required this.rangeType,
    required this.fromSurah,
    required this.toSurah,
    required this.reciter,
    required this.questionCount,
    required this.audioFirst,
  });

  final RevisionRangeType rangeType;
  final int fromSurah;
  final int toSurah;
  final Reciter reciter;
  final int questionCount;
  final bool audioFirst;

  String get rangeLabel {
    if (fromSurah == toSurah) return MockQuran.surahByNumber(fromSurah).nameEnglish;
    return '${MockQuran.surahByNumber(fromSurah).nameEnglish} – ${MockQuran.surahByNumber(toSurah).nameEnglish}';
  }
}

class RevisionQuestion {
  RevisionQuestion({required this.ayah, required this.page});

  final Ayah ayah;
  final MushafPage page;
  bool? correct;
  bool skipped = false;

  String get surahName => MockQuran.surahByNumber(ayah.surahNumber).nameEnglish;
}

/// Drives a Revision session: random ayah selection, reveal, feedback, summary.
///
/// The "teacher-style" loop is:
///   audio → recite from memory → reveal the page → self-assess → next.
class RevisionController extends ChangeNotifier {
  RevisionController({required this.config});

  final RevisionConfig config;
  final _random = Random();

  final List<RevisionQuestion> questions = [];
  int index = 0;
  bool revealed = false;
  bool playing = false;
  DateTime? _startedAt;

  RevisionQuestion? get current => index < questions.length ? questions[index] : null;
  int get total => questions.length;
  int get answered => questions.where((q) => q.correct != null).length;
  int get correctCount => questions.where((q) => q.correct == true).length;
  int get missedCount => questions.where((q) => q.correct == false).length;
  int get skippedCount => questions.where((q) => q.skipped).length;
  bool get isFinished => index >= questions.length;

  double get accuracy => answered == 0 ? 0 : correctCount / answered;

  Duration get elapsed => _startedAt == null ? Duration.zero : DateTime.now().difference(_startedAt!);

  List<RevisionQuestion> get missed => questions.where((q) => q.correct == false).toList();

  void start() {
    _startedAt = DateTime.now();
    final pool = MockQuran.ayahsInRange(fromSurah: config.fromSurah, toSurah: config.toSurah);
    final usable = pool.isEmpty ? MockQuran.allAyahs : pool;

    final picked = <Ayah>[];
    final used = <String>{};
    var guard = 0;
    while (picked.length < config.questionCount && guard < config.questionCount * 40) {
      guard++;
      final candidate = usable[_random.nextInt(usable.length)];
      if (used.add(candidate.key)) picked.add(candidate);
    }

    questions
      ..clear()
      ..addAll(picked.map((a) => RevisionQuestion(ayah: a, page: MockQuran.page(a.page))));
    index = 0;
    revealed = false;
    notifyListeners();
  }

  void setPlaying(bool value) {
    playing = value;
    notifyListeners();
  }

  void reveal() {
    revealed = true;
    notifyListeners();
  }

  void answer(bool correct) {
    final q = current;
    if (q == null) return;
    q.correct = correct;
    _advance();
  }

  void skip() {
    final q = current;
    if (q == null) return;
    q.skipped = true;
    _advance();
  }

  void _advance() {
    revealed = false;
    playing = false;
    index++;
    notifyListeners();
  }

  void restart() {
    for (final q in questions) {
      q.correct = null;
      q.skipped = false;
    }
    index = 0;
    revealed = false;
    _startedAt = DateTime.now();
    notifyListeners();
  }
}
