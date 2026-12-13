import 'package:flutter/foundation.dart';

import '../data/mock/mock_quran.dart';
import '../data/models/models.dart';
import '../data/services/audio_service.dart';
import '../data/services/quran_audio.dart';

/// Queue + playback + favourites for Qur'an Play, Revision and Teacher Mode.
class PlayerController extends ChangeNotifier {
  PlayerController({AudioEngine? engine}) : engine = engine ?? createAudioEngine() {
    this.engine.addListener(_onEngine);
  }

  final AudioEngine engine;

  final List<AudioTrack> queue = [];
  int index = 0;
  final Set<String> favorites = {};
  final List<AudioTrack> recentlyPlayed = [];

  AudioTrack? get current => queue.isEmpty ? null : queue[index];
  bool get isPlaying => engine.playing;
  Duration get position => engine.position;
  Duration get duration => engine.duration;
  double get progress => engine.progress;
  bool get hasTrack => current != null;

  void _onEngine() => notifyListeners();

  Future<void> playTrack(AudioTrack track, {List<AudioTrack>? queueOverride}) async {
    if (queueOverride != null && queueOverride.isNotEmpty) {
      queue
        ..clear()
        ..addAll(queueOverride);
      index = queue.indexWhere((t) => t.id == track.id);
      if (index < 0) index = 0;
    } else if (queue.isEmpty || !queue.any((t) => t.id == track.id)) {
      queue
        ..clear()
        ..add(track);
      index = 0;
    } else {
      index = queue.indexWhere((t) => t.id == track.id);
    }

    recentlyPlayed.removeWhere((t) => t.id == track.id);
    recentlyPlayed.insert(0, track);
    if (recentlyPlayed.length > 12) recentlyPlayed.removeLast();

    await engine.load(track);
    await engine.play();
    notifyListeners();
  }

  Future<void> playQueue(List<AudioTrack> tracks, {int startIndex = 0}) async {
    if (tracks.isEmpty) return;
    queue
      ..clear()
      ..addAll(tracks);
    index = startIndex.clamp(0, tracks.length - 1);
    await engine.load(queue[index]);
    await engine.play();
    notifyListeners();
  }

  Future<void> togglePlay() async {
    if (!hasTrack) return;
    if (engine.playing) {
      await engine.pause();
    } else {
      await engine.play();
    }
    notifyListeners();
  }

  Future<void> next() async {
    if (queue.isEmpty) return;
    index = (index + 1) % queue.length;
    await engine.load(queue[index]);
    await engine.play();
    notifyListeners();
  }

  Future<void> previous() async {
    if (queue.isEmpty) return;
    index = (index - 1 + queue.length) % queue.length;
    await engine.load(queue[index]);
    await engine.play();
    notifyListeners();
  }

  Future<void> seek(Duration d) async {
    await engine.seek(d);
    notifyListeners();
  }

  Future<void> skipForward([int seconds = 10]) async {
    await engine.seek(engine.position + Duration(seconds: seconds));
    notifyListeners();
  }

  Future<void> skipBackward([int seconds = 10]) async {
    await engine.seek(engine.position - Duration(seconds: seconds));
    notifyListeners();
  }

  Future<void> stop() async {
    await engine.stop();
    notifyListeners();
  }

  void toggleFavorite(AudioTrack track) {
    if (favorites.contains(track.id)) {
      favorites.remove(track.id);
    } else {
      favorites.add(track.id);
    }
    notifyListeners();
  }

  bool isFavorite(AudioTrack track) => favorites.contains(track.id);

  void addToQueue(AudioTrack track) {
    queue.add(track);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Builders
  // ---------------------------------------------------------------------------

  /// Full surahs for one reciter.
  static List<AudioTrack> tracksForReciter(Reciter reciter) {
    return MockQuran.surahs.map((s) {
      return AudioTrack(
        id: '${s.number}-${reciter.id}',
        title: s.nameEnglish,
        subtitle: reciter.name,
        duration: Duration(
          minutes: 2 + (s.ayahCount * 5) % 24,
          seconds: (s.number * 7) % 60,
        ),
        reciterId: reciter.id,
        url: QuranAudio.chapterUrl(reciterId: reciter.id, surah: s.number),
      );
    }).toList();
  }

  /// A single ayah, for Revision / Teacher / Listen.
  static AudioTrack ayahTrack({
    required Reciter reciter,
    required int surah,
    required int ayah,
    required String surahName,
  }) {
    return AudioTrack(
      id: 'ayah-$surah-$ayah-${reciter.id}',
      title: '$surahName • Ayah $ayah',
      subtitle: reciter.name,
      duration: Duration(seconds: 8 + (ayah % 9)),
      reciterId: reciter.id,
      url: QuranAudio.ayahUrl(
        reciterId: reciter.id,
        surah: surah,
        ayah: ayah,
      ),
    );
  }

  @override
  void dispose() {
    engine.removeListener(_onEngine);
    engine.dispose();
    super.dispose();
  }
}
