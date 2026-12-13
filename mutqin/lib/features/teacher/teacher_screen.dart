import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/surface_card.dart';
import '../../core/widgets/waveform.dart';
import '../../data/mock/mock_quran.dart';
import '../../data/models/models.dart';
import '../../data/services/qaf_api.dart';
import '../../state/app_state.dart';
import '../../state/player_controller.dart';
import '../listen/compare_sheet.dart';
import '../mushaf/widgets/mushaf_page_renderer.dart';

enum TeacherStep { listen, repeatLooking, repeatHidden, record, compare, review }

/// Teacher Mode — a guided memorization loop with configurable repetitions.
class TeacherScreen extends StatefulWidget {
  const TeacherScreen({super.key, this.surahNumber = 112});

  final int surahNumber;

  @override
  State<TeacherScreen> createState() => _TeacherScreenState();
}

class _TeacherScreenState extends State<TeacherScreen> {
  late final Surah _surah;
  late final List<Ayah> _ayahs;

  TeacherStep _step = TeacherStep.listen;
  int _repetition = 0;
  int _listenTarget = 3;
  int _lookingTarget = 3;
  int _hiddenTarget = 2;
  Reciter _reciter = MockQuran.reciters.first;
  bool _recording = false;
  RecitationAnalysis? _analysis;

  @override
  void initState() {
    super.initState();
    _surah = MockQuran.surahByNumber(widget.surahNumber);
    _ayahs = MockQuran.ayahsForSurah(widget.surahNumber);
  }

  int get _target => switch (_step) {
        TeacherStep.listen => _listenTarget,
        TeacherStep.repeatLooking => _lookingTarget,
        TeacherStep.repeatHidden => _hiddenTarget,
        _ => 1,
      };

  void _play() {
    if (_ayahs.isEmpty) return;
    final tracks = _ayahs
        .map((a) => PlayerController.ayahTrack(
              reciter: _reciter,
              surah: _surah.number,
              ayah: a.numberInSurah,
              surahName: _surah.nameEnglish,
            ))
        .toList();
    context.read<PlayerController>().playQueue(tracks);
  }


  void _advance() {
    setState(() {
      if (_repetition + 1 < _target) {
        _repetition++;
        return;
      }
      _repetition = 0;
      _step = TeacherStep.values[(_step.index + 1).clamp(0, TeacherStep.values.length - 1)];
    });
  }

  Future<void> _record() async {
    setState(() => _recording = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final analysis = await QafApi().analyze(
      audioPath: 'demo://teacher.m4a',
      surah: _surah.number,
      fromAyah: _ayahs.first.numberInSurah,
      toAyah: _ayahs.last.numberInSurah,
    );
    if (!mounted) return;
    setState(() {
      _recording = false;
      _analysis = analysis;
      _step = TeacherStep.compare;
    });
  }

  void _finish() {
    context.read<AppState>().recordSession(
          mode: 'Teacher',
          correct: 1,
          total: 1,
          duration: const Duration(minutes: 4),
          pagesAdvanced: 1,
        );
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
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
                          'Teacher Mode',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.text),
                        ),
                        Text(
                          '${_surah.nameEnglish} • ${_ayahs.length} ayat',
                          style: TextStyle(fontSize: 11.5, color: p.muted),
                        ),
                      ],
                    ),
                  ),
                  CircleIconButton(
                    icon: Icons.tune_rounded,
                    size: 38,
                    onPressed: _showSettings,
                  ),
                ],
              ),
            ),
            _StepRail(step: _step),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: S.md),
                child: Column(
                  children: [
                    Expanded(
                        child: MushafPageRenderer(
                          page: page,
                          focusAyah: _step == TeacherStep.repeatHidden ? _ayahs.first.numberInSurah : null,
                          focusSurah: _step == TeacherStep.repeatHidden ? _surah.number : null,
                          revealed: _step != TeacherStep.repeatHidden,
                          highlightAyah: _ayahs.isEmpty ? null : _ayahs.first.numberInSurah,
                          zoom: 0.88,
                        ),

                    ),
                    const SizedBox(height: S.sm),
                    _Instruction(step: _step, repetition: _repetition, target: _target),
                  ],
                ),
              ),
            ),
            _TeacherControls(
              step: _step,
              repetition: _repetition,
              target: _target,
              recording: _recording,
              onPlay: _play,
              onRepeat: _advance,
              onRecord: _record,
              onCompare: () {
                if (_analysis != null) {
                  showCompareSheet(
                    context,
                    analysis: _analysis!,
                    ayah: _ayahs.first,
                    surahName: _surah.nameEnglish,
                  );
                }
              },
              onFinish: _finish,
            ),
          ],
        ),
      ),
    );
  }

  void _showSettings() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final p = ctx.palette;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            Widget counter(String label, int value, ValueChanged<int> onChanged) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(label, style: TextStyle(fontSize: 14, color: p.text)),
                    ),
                    IconButton(
                      onPressed: () => setSheetState(() => onChanged((value - 1).clamp(1, 10))),
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                    ),
                    Text('$value', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.text)),
                    IconButton(
                      onPressed: () => setSheetState(() => onChanged((value + 1).clamp(1, 10))),
                      icon: const Icon(Icons.add_circle_outline_rounded),
                    ),
                  ],
                ),
              );
            }

            return Container(
              padding: const EdgeInsets.fromLTRB(S.page, S.lg, S.page, S.xl),
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(R.xxl)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Repetition counts',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.text),
                  ),
                  const SizedBox(height: S.sm),
                  counter('Listen', _listenTarget, (v) => setState(() => _listenTarget = v)),
                  counter('Repeat while looking', _lookingTarget, (v) => setState(() => _lookingTarget = v)),
                  counter('Repeat without looking', _hiddenTarget, (v) => setState(() => _hiddenTarget = v)),
                  const SizedBox(height: S.md),
                  PrimaryButton(label: 'Done', onPressed: () => Navigator.of(ctx).pop()),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _StepRail extends StatelessWidget {
  const _StepRail({required this.step});

  final TeacherStep step;

  static const _labels = ['Listen', 'Look', 'Hidden', 'Record', 'Compare', 'Review'];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(S.page, S.xs, S.page, S.sm),
      child: Row(
        children: List.generate(_labels.length, (i) {
          final done = i < step.index;
          final active = i == step.index;
          return Expanded(
            child: Column(
              children: [
                Container(
                  height: 3,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: done || active ? p.primary : p.stroke,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _labels[i],
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? p.primary : p.muted,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _Instruction extends StatelessWidget {
  const _Instruction({required this.step, required this.repetition, required this.target});

  final TeacherStep step;
  final int repetition;
  final int target;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (title, body) = switch (step) {
      TeacherStep.listen => ('Listen carefully', 'Follow the reciter and absorb the rhythm.'),
      TeacherStep.repeatLooking => ('Repeat while looking', 'Recite along with the page in front of you.'),
      TeacherStep.repeatHidden => ('Repeat without looking', 'The page is hidden. Recite from memory.'),
      TeacherStep.record => ('Record yourself', 'Tap the mic and recite the passage.'),
      TeacherStep.compare => ('Compare', 'See how your recitation matched the reference.'),
      TeacherStep.review => ('Review', 'Note the mistakes and run the loop again.'),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(S.md),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(R.md),
        border: Border.all(color: p.stroke),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.text),
                ),
                const SizedBox(height: 2),
                Text(body, style: TextStyle(fontSize: 12, height: 1.4, color: p.muted)),
              ],
            ),
          ),
          if (step.index <= TeacherStep.repeatHidden.index)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: p.glacierSoft,
                borderRadius: BorderRadius.circular(R.pill),
              ),
              child: Text(
                '${repetition + 1}/$target',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.primary),
              ),
            ),
        ],
      ),
    );
  }
}

class _TeacherControls extends StatelessWidget {
  const _TeacherControls({
    required this.step,
    required this.repetition,
    required this.target,
    required this.recording,
    required this.onPlay,
    required this.onRepeat,
    required this.onRecord,
    required this.onCompare,
    required this.onFinish,
  });

  final TeacherStep step;
  final int repetition;
  final int target;
  final bool recording;
  final VoidCallback onPlay;
  final VoidCallback onRepeat;
  final VoidCallback onRecord;
  final VoidCallback onCompare;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      padding: const EdgeInsets.fromLTRB(S.page, S.md, S.page, S.md),
      decoration: BoxDecoration(
        color: p.card,
        border: Border(top: BorderSide(color: p.stroke)),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(R.xxl)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Waveform(bars: 34, height: 32, playing: recording, seed: 5),
          const SizedBox(height: S.md),
          if (step == TeacherStep.record)
            GestureDetector(
              onTap: onRecord,
              child: RecordingPulse(size: 76, active: recording),
            )
          else if (step == TeacherStep.compare)
            PrimaryButton(label: 'Open comparison', icon: Icons.compare_arrows_rounded, onPressed: onCompare)
          else if (step == TeacherStep.review)
            PrimaryButton(label: 'Finish lesson', icon: Icons.check_rounded, onPressed: onFinish)
          else
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(label: 'Play', icon: Icons.play_arrow_rounded, onPressed: onPlay),
                ),
                const SizedBox(width: S.sm),
                Expanded(
                  flex: 2,
                  child: PrimaryButton(
                    label: repetition + 1 >= target ? 'Next step' : 'Repeat ${repetition + 1}/$target',
                    onPressed: onRepeat,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
