import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart' as ja;

import '../models/models.dart';

/// Playback abstraction so the UI never talks to an audio plugin directly.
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

/// Real streaming engine backed by just_audio.
class JustAudioEngine extends AudioEngine {
  JustAudioEngine() {
    _player.positionStream.listen((p) {
      position = p;
      notifyListeners();
    });
    _player.durationStream.listen((d) {
      if (d != null) {
        duration = d;
        notifyListeners();
      }
    });
    _player.playerStateStream.listen((s) {
      playing = s.playing;
      completed = s.processingState == ja.ProcessingState.completed;
      notifyListeners();
    });
  }

  final ja.AudioPlayer _player = ja.AudioPlayer();

  @override
  Future<void> load(AudioTrack track) async {
    final url = track.url;
    if (url == null || url.isEmpty) return;
    position = Duration.zero;
    completed = false;
    notifyListeners();
    await _player.setUrl(url);
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration p) => _player.seek(p);

  @override
  Future<void> stop() async {
    await _player.stop();
    position = Duration.zero;
    playing = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}

AudioEngine createAudioEngine() => JustAudioEngine();
