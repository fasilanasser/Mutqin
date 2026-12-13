import 'package:flutter/foundation.dart';
import 'package:quran_tarteel/quran_tarteel.dart';

/// Wraps the QuranLab TajweedFormer SDK: client, model, scorer, mic session.
class TarteelService {
  TarteelService._();
  static final TarteelService instance = TarteelService._();

  static const String _key = String.fromEnvironment('QURANLAB_KEY');
  static const String _appId = 'com.example.mutqin';

  QuranScorer? _scorer;
  TajweedModel? _model;
  TajweedSessionBinder? _binder;
  TajweedSession? _session;
  Future<void>? _initFuture;

  bool get isReady => _scorer != null;
  QuranScorer? get scorer => _scorer;

  final ValueNotifier<double> downloadProgress = ValueNotifier(0);
  final ValueNotifier<bool> listening = ValueNotifier(false);

  /// Loads the model once. Safe to call repeatedly.
  Future<void> init() => _initFuture ??= _doInit();

  Future<void> _doInit() async {
    if (_key.isEmpty) {
      debugPrint('TarteelService: QURANLAB_KEY missing');
      return;
    }
    debugPrint('QURANLAB key tail: ...${_key.substring(_key.length - 6)}');

    final client = await TajweedClient.create(
      _key,
      options: const TajweedClientOptions(appId: _appId),
    );

    final model = await client.model(
      onProgress: (done, total) {
        downloadProgress.value = total == 0 ? 0 : done / total;
      },
    );
    _model = model;

    final repo = await QuranRepository.loadBundled();
    final scorer = QuranScorer(repository: repo, isTajweed: true);
    await scorer.initialize();
    _scorer = scorer;

    debugPrint('TarteelService ready');
  }

  /// Opens a take and starts scoring against [surah]:[ayah].
  Future<void> start(int surah, int ayah) async {
    await init();
    await stop();

    final model = _model;
    final scorer = _scorer;
    if (model == null || scorer == null) {
      debugPrint('TarteelService: not ready');
      return;
    }

    scorer.setTargetAyah(surah, ayah);

    final binder = TajweedSessionBinder(
      vocab: model.tokens,
      scorer: scorer,
      onError: (err, st) => debugPrint('Tarteel error: $err'),
    );
    _binder = binder;

    TajweedSession session;
    try {
      session = await model.listen(
        options: const TajweedSessionOptions(
          heads: TajweedTakeDecoder.activeHeads,
          topK: TajweedTakeDecoder.defaultTopK,
          endOnSilenceMs: 1500,
        ),
      );
    } catch (e) {
      debugPrint('Tarteel listen failed: $e');
      _binder = null;
      return;
    }

    _session = session;
    await binder.attach(session);
    listening.value = true;
    debugPrint('Tarteel listening');
  }

  /// Closes the take immediately so the model is free for the next one.
  Future<void> stop() async {
    final session = _session;
    _session = null;
    _binder = null;
    listening.value = false;
    if (session == null) return;
    try {
      await session.cancel();
      debugPrint('Tarteel stopped');
    } catch (e) {
      debugPrint('Tarteel cancel: $e');
    }
  }
}
