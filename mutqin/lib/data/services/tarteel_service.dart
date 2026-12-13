import 'package:flutter/foundation.dart';
import 'package:quran_tarteel/quran_tarteel.dart';

/// Wraps the QuranLab TajweedFormer SDK: client, model, scorer, mic session.
class TarteelService {
  TarteelService._();
  static final TarteelService instance = TarteelService._();

  static const String _key = kIsWeb
      ? String.fromEnvironment('QURANLAB_KEY_WEB')
      : String.fromEnvironment('QURANLAB_KEY_ANDROID');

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
    final scorer = QuranScorer(
      repository: repo,
      isTajweed: false,
      config: const TrackerConfig(
        recitationSpeed: RecitationSpeed.fast,
        enableAutoReanchor: true,
        reanchorStallThreshold: 60,
      ),
    );
    await scorer.initialize();
    _scorer = scorer;

    debugPrint('TarteelService ready');
  }

  /// Opens a take and starts scoring against [surah]:[ayah].
  Future<void> start(int surah, int ayah) async {
    await init();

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

  /// Closes the take. Uses finish(), not cancel() — cancel() crashes the app.
  Future<void> stop() async {
    final session = _session;
    _session = null;
    _binder = null;
    listening.value = false;
    if (session == null) return;
    try {
      await session.finish();
      debugPrint('Tarteel finished');
    } catch (e) {
      debugPrint('Tarteel finish: $e');
    }
  }
}
