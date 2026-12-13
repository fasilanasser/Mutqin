import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quran_tarteel/quran_tarteel.dart';
import 'package:qvp_flutter/qvp_flutter.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/waveform.dart';
import '../../data/mock/mock_quran.dart';
import '../../data/models/models.dart';
import '../../data/services/mushaf_qvp.dart';
import '../../data/services/qaf_api.dart';
import '../../data/services/tarteel_service.dart';
import '../../state/app_state.dart';
import '../../state/player_controller.dart';
import '../mushaf/widgets/mushaf_page_renderer.dart';
import 'compare_sheet.dart';

/// Listen & Recite — Mushaf-first, audio playback, recording and live tracking.
class ListenScreen extends StatefulWidget {
  const ListenScreen({super.key, this.surahNumber = 112});

  final int surahNumber;

  @override
  State<ListenScreen> createState() => _ListenScreenState();
}

class _ListenScreenState extends State<ListenScreen> {
  late Surah _surah;
  late List<Ayah> _ayahs;
  int _ayahIndex = 0;
  bool _hidden = false;
  bool _recording = false;
  int _seconds = 0;
  Timer? _timer;
  Reciter _reciter = MockQuran.reciters.first;

  final _tarteel = TarteelService.instance;
  StreamSubscription<WordMatchedEvent>? _verdictSub;
  QvpPage? _qvpPage;

  /// Page-level word indices still masked.
  final Set<int> _hide = {};

  String _lastVerdict = '';

  @override
  void initState() {
    super.initState();
    _surah = MockQuran.surahByNumber(widget.surahNumber);
    _ayahs = MockQuran.ayahsForSurah(widget.surahNumber);

    _tarteel.init().then((_) {
      if (!mounted) return;
      final scorer = _tarteel.scorer;
      if (scorer == null) return;
      _verdictSub = scorer.onWordEvaluated.listen(_onVerdict);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _verdictSub?.cancel();
    _tarteel.stop();
    final page = _qvpPage;
    if (page != null) {
      try {
        page.unmask();
        page.clearStyles();
      } catch (_) {}
    }
    super.dispose();
  }

  Ayah? get _current => _ayahIndex < _ayahs.length ? _ayahs[_ayahIndex] : null;

  // ---------------------------------------------------------------------------
  // Masking
  // ---------------------------------------------------------------------------

  /// Masks every word still in [_hide]. O(1) per word.
  void _applyMask(QvpPage page) {
    page.unmask();
    if (_hide.isNotEmpty) page.mask(_hide.toList(), 'hide');
  }

  // ---------------------------------------------------------------------------
  // Live tracking
  // ---------------------------------------------------------------------------

  Future<void> _onVerdict(WordMatchedEvent e) async {
    if (!mounted) return;
    final qvpPage = _qvpPage;
    if (qvpPage == null) return;

    // Advance the scorer when this ayah is finished.
    if (e.verdict == WordEvaluationVerdict.correct) {
      final info = qvpPage.ayahWordCount(e.surah, e.ayah);
      if (info.isComplete) {
        final next = e.ayah + 1;
        final total = MockQuran.surahByNumber(e.surah).ayahCount;
        if (next <= total) {
          _tarteel.scorer?.setTargetAyah(e.surah, next);
        }
      }
    }

    final color = switch (e.verdict) {
      WordEvaluationVerdict.correct => '#2E7D32',
      WordEvaluationVerdict.tajweedWarning => '#F9A825',
      WordEvaluationVerdict.skipped => '#C62828',
      _ => null,
    };

    if (color != null) {
      final pageWord = qvpPage.findWord(e.surah, e.ayah, e.wordInAyah);

      if (_hidden) {
        // Hidden mode — unmask + green only when correct.
        if (e.verdict == WordEvaluationVerdict.correct) {
          _hide.remove(pageWord);
          qvpPage.style(Sel.word(pageWord), color, layer: QvpLayer.top);
          _applyMask(qvpPage);
        }
      } else {
        // Visible mode — recolour the ayah's ink.
        qvpPage.styleTarget('${e.surah}:${e.ayah}', color);
      }
    }

    _lastVerdict = '${e.surah}:${e.ayah} word ${e.wordInAyah} → ${e.verdict}';
  }

  Future<void> _toggleTarteel() async {
    final a = _current;
    if (a == null) return;

    final qvpPage = await MushafQvp.instance.page(_surah.startPage);
    _qvpPage = qvpPage;

    if (_tarteel.listening.value) {
      await _tarteel.stop();
      qvpPage.unmask();
      qvpPage.clearStyles();
      _hide.clear();
      if (mounted) setState(() {});
      return;
    }

    qvpPage.clearStyles();
    _hide.clear();
    if (_hidden) {
      for (final w in qvpPage.words) {
        _hide.add(w.index);
      }
      _applyMask(qvpPage);
    }

    await _tarteel.start(a.surahNumber, a.numberInSurah);
    if (mounted) setState(() {});
  }

  // ---------------------------------------------------------------------------
  // Playback / recording
  // ---------------------------------------------------------------------------

  void _play() {
    final a = _current;
    if (a == null) return;
    context.read<PlayerController>().playTrack(
          PlayerController.ayahTrack(
            reciter: _reciter,
            surah: a.surahNumber,
            ayah: a.numberInSurah,
            surahName: _surah.nameEnglish,
          ),
        );
  }

  void _toggleRecord() {
    if (_recording) {
      _timer?.cancel();
      setState(() => _recording = false);
      _compare();
      return;
    }
    setState(() {
      _recording = true;
      _seconds = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds++);
    });
  }

  Future<void> _compare() async {
    final a = _current;
    if (a == null) return;
    final analysis = await QafApi().analyze(
      audioPath: 'demo://recording.m4a',
      surah: a.surahNumber,
      fromAyah: a.numberInSurah,
      toAyah: a.numberInSurah,
    );
    if (!mounted) return;
    await showCompareSheet(
      context,
      analysis: analysis,
      ayah: a,
      surahName: _surah.nameEnglish,
    );
  }

  void _finishSession() {
    context.read<AppState>().recordSession(
          mode: 'Listen',
          correct: _ayahIndex + 1,
          total: _ayahs.length,
          duration: Duration(seconds: _seconds + 60),
          pagesAdvanced: 1,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Session saved to your progress')),
    );
    Navigator.of(context).maybePop();
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final a = _current;
    final page = MockQuran.page(_surah.startPage);
    final tracking = _tarteel.listening.value;

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(S.xs, S.xs, S.md, S.xs),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                    style: IconButton.styleFrom(
                      backgroundColor: p.card,
                      shape: const CircleBorder(),
                      side: BorderSide(color: p.stroke),
                    ),
                  ),
                  const SizedBox(width: S.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Listen & Recite',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: p.text,
                          ),
                        ),
                        Text(
                          '${_surah.nameEnglish} • Ayah ${_ayahIndex + 1} of ${_ayahs.length}',
                          style: TextStyle(fontSize: 11.5, color: p.muted),
                        ),
                      ],
                    ),
                  ),
                  CircleIconButton(
                    icon: _hidden
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    size: 38,
                    onPressed: tracking
                        ? null
                        : () => setState(() => _hidden = !_hidden),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: S.md),
                    child: MushafPageRenderer(
                      page: page,
                      focusAyah: (_hidden && !tracking) ? a?.numberInSurah : null,
                      focusSurah: (_hidden && !tracking) ? _surah.number : null,
                      revealed: !(_hidden && !tracking),
                      highlightAyah: a?.numberInSurah,
                      zoom: 0.9,
                      manageMask: !(_hidden && tracking),
                    ),

              ),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(S.md, S.sm, S.md, S.sm),
              padding: const EdgeInsets.all(S.md),
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: BorderRadius.circular(R.xl),
                border: Border.all(color: p.stroke),
                boxShadow: p.cardShadow,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Waveform(
                    bars: 36,
                    height: 38,
                    playing: _recording ||
                        tracking ||
                        context.watch<PlayerController>().isPlaying,
                    seed: _ayahIndex + 3,
                  ),
                  const SizedBox(height: S.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _RoundAction(
                        icon: Icons.replay_rounded,
                        label: 'Replay',
                        onTap: _play,
                      ),
                      GestureDetector(
                        onTap: _toggleRecord,
                        child: RecordingPulse(size: 74, active: _recording),
                      ),
                      _RoundAction(
                        icon: tracking ? Icons.stop_circle : Icons.mic_none_rounded,
                        label: tracking ? 'Stop' : 'Track',
                        onTap: _toggleTarteel,
                      ),
                      _RoundAction(
                        icon: Icons.compare_arrows_rounded,
                        label: 'Compare',
                        onTap: _compare,
                      ),
                    ],
                  ),
                  const SizedBox(height: S.sm),
                  Text(
                    tracking
                        ? 'Listening… recite and watch the words light up'
                        : _recording
                            ? 'Recording… ${_seconds}s — tap to stop & compare'
                            : 'Tap the mic to record, or Track to follow your recitation',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.5, color: p.muted),
                  ),
                  if (_lastVerdict.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      _lastVerdict,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 10.5, color: p.primary),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(S.page, 0, S.page, S.md),
              child: Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: 'Previous',
                      onPressed:
                          _ayahIndex == 0 ? null : () => setState(() => _ayahIndex--),
                    ),
                  ),
                  const SizedBox(width: S.sm),
                  Expanded(
                    child: _ayahIndex >= _ayahs.length - 1
                        ? PrimaryButton(label: 'Finish', onPressed: _finishSession)
                        : PrimaryButton(
                            label: 'Next Ayah',
                            onPressed: () => setState(() => _ayahIndex++),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      borderRadius: BorderRadius.circular(R.sm),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: p.cardAlt,
                shape: BoxShape.circle,
                border: Border.all(color: p.stroke),
              ),
              child: Icon(icon, size: 20, color: p.text),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: p.muted),
            ),
          ],
        ),
      ),
    );
  }
}
