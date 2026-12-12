import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/waveform.dart';
import '../../data/mock/mock_quran.dart';
import '../../data/models/models.dart';
import '../../data/services/qaf_api.dart';
import '../../state/app_state.dart';
import '../../state/player_controller.dart';
import '../mushaf/widgets/mushaf_page_renderer.dart';
import 'compare_sheet.dart';

/// Listen & Recite — Mushaf-first, audio playback + recording + comparison.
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

  @override
  void initState() {
    super.initState();
    _surah = MockQuran.surahByNumber(widget.surahNumber);
    _ayahs = MockQuran.ayahsForSurah(widget.surahNumber);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Ayah? get _current => _ayahIndex < _ayahs.length ? _ayahs[_ayahIndex] : null;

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
    await showCompareSheet(context, analysis: analysis, ayah: a, surahName: _surah.nameEnglish);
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

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final a = _current;
    final page = MockQuran.page(_surah.startPage);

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
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.text),
                        ),
                        Text(
                          '${_surah.nameEnglish} • Ayah ${_ayahIndex + 1} of ${_ayahs.length}',
                          style: TextStyle(fontSize: 11.5, color: p.muted),
                        ),
                      ],
                    ),
                  ),
                  CircleIconButton(
                    icon: _hidden ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                    size: 38,
                    onPressed: () => setState(() => _hidden = !_hidden),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: S.md),
                child: MushafPageRenderer(
                  page: page,
                  focusAyah: _hidden ? a?.numberInSurah : null,
                  focusSurah: _hidden ? _surah.number : null,
                  revealed: !_hidden,
                  highlightAyah: a?.numberInSurah,
                  zoom: 0.9,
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
                    playing: _recording || context.watch<PlayerController>().isPlaying,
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
                        icon: Icons.compare_arrows_rounded,
                        label: 'Compare',
                        onTap: _compare,
                      ),
                    ],
                  ),
                  const SizedBox(height: S.sm),
                  Text(
                    _recording
                        ? 'Recording… ${_seconds}s — tap to stop & compare'
                        : 'Tap the mic to record your recitation',
                    style: TextStyle(fontSize: 11.5, color: p.muted),
                  ),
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
                      onPressed: _ayahIndex == 0
                          ? null
                          : () => setState(() => _ayahIndex--),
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
            Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: p.muted)),
          ],
        ),
      ),
    );
  }
}
