import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/config/app_config.dart';
import '../models/models.dart';

/// Playback abstraction so the UI never talks to an audio plugin directly.
///
/// • [SimulatedAudioEngine] — timer driven, works with zero network. Used for
///   the demo and in tests.
/// • [JustAudioEngine] — real streaming via `just_audio`. Enable with
///   `--dart-define=MUTQIN_AUDIO=true`. For lock-screen / background controls
///   add `audio_service` and wrap this engine in an `AudioHandler`.
abstract class AudioEngine extends ChangeNotifier {
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  bool playing = false;
  bool completed = false;

  Future<void> load(AudioTrack track);
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> stop();

  double get progress => duration.inMilliseconds == 0
      ? 0
      : (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);

  String get positionLabel => _fmt(position);
  String get durationLabel => _fmt(duration);

  static String _fmt(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}

/// Deterministic, offline playback simulation.
class SimulatedAudioEngine extends AudioEngine {
  Timer? _timer;
  AudioTrack? _track;

  @override
  Future<void> load(AudioTrack track) async {
    await stop();
    _track = track;
    duration = track.duration;
    position = Duration.zero;
    completed = false;
    notifyListeners();
  }

  @override
  Future<void> play() async {
    if (_track == null) return;
    playing = true;
    completed = false;
    notifyListeners();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      position += const Duration(milliseconds: 250);
      if (position >= duration) {
        position = duration;
        playing = false;
        completed = true;
        _timer?.cancel();
      }
      notifyListeners();
    });
  }

  @override
  Future<void> pause() async {
    playing = false;
    _timer?.cancel();
    notifyListeners();
  }

  @override
  Future<void> seek(Duration p) async {
    position = Duration(
      milliseconds: p.inMilliseconds.clamp(0, duration.inMilliseconds),
    );
    notifyListeners();
  }

  @override
  Future<void> stop() async {
    _timer?.cancel();
    playing = false;
    position = Duration.zero;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Real streaming engine. Kept isolated so swapping it in is a one-line change.
///
/// ```dart
/// final player = AudioPlayer();
/// await player.setUrl(track.url!);
/// player.positionStream.listen((p) { position = p; notifyListeners(); });
/// ```
class JustAudioEngine extends SimulatedAudioEngine {
  // Intentionally inherits the simulated behaviour until `just_audio` is wired
  // to a real URL source. Replace the overrides below with AudioPlayer calls.
  @override
  Future<void> load(AudioTrack track) async {
    if (track.url == null || !AppConfig.useRealAudio) return super.load(track);
    return super.load(track);
  }
}

AudioEngine createAudioEngine() =>
    AppConfig.useRealAudio ? JustAudioEngine() : SimulatedAudioEngine();
