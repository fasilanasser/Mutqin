import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/waveform.dart';
import '../../state/app_state.dart';
import '../../state/player_controller.dart';
import '../mushaf/widgets/mushaf_page_renderer.dart';
import 'revision_controller.dart';
import 'revision_summary_screen.dart';

/// The Revision session: audio → recite from memory → reveal → assess.
class RevisionSessionScreen extends StatefulWidget {
  const RevisionSessionScreen({super.key, required this.config});

  final RevisionConfig config;

  @override
  State<RevisionSessionScreen> createState() => _RevisionSessionScreenState();
}

class _RevisionSessionScreenState extends State<RevisionSessionScreen> {
  late final RevisionController _controller;
  int _lastPlayedIndex = -1;

  @override
  void initState() {
    super.initState();
    _controller = RevisionController(config: widget.config)..start();
    _controller.addListener(_onChange);
    _lastPlayedIndex = _controller.index;
    WidgetsBinding.instance.addPostFrameCallback((_) => _playCurrent());
  }

  @override
  void dispose() {
    _controller.removeListener(_onChange);
    _controller.dispose();
    super.dispose();
  }

  void _onChange() {
    if (!mounted) return;
    setState(() {});
    if (_controller.isFinished) {
      _finish();
      return;
    }
    // Play only when the question actually changes — prevents a notify loop.
    if (_controller.index != _lastPlayedIndex) {
      _lastPlayedIndex = _controller.index;
      _playCurrent();
    }
  }

  Future<void> _playCurrent() async {
    final q = _controller.current;
    if (q == null) return;
    final player = context.read<PlayerController>();
    await player.stop();
    final track = PlayerController.ayahTrack(
      reciter: widget.config.reciter,
      surah: q.ayah.surahNumber,
      ayah: q.ayah.numberInSurah,
      surahName: q.surahName,
    );
    _controller.setPlaying(true);
    await player.playTrack(track);
  }

  void _finish() {
    if (!mounted) return;
    final app = context.read<AppState>();
    app.recordSession(
      mode: 'Revision',
      correct: _controller.correctCount,
      total: _controller.answered == 0 ? _controller.total : _controller.answered,
      duration: _controller.elapsed,
      pagesAdvanced: 1,
    );
    context.read<PlayerController>().stop();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => RevisionSummaryScreen(controller: _controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final q = _controller.current;

    if (q == null) {
      return Scaffold(backgroundColor: p.bg, body: const SizedBox.shrink());
    }

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              index: _controller.index,
              total: _controller.total,
              rangeLabel: widget.config.rangeLabel,
              onClose: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: S.md),
                child: Column(
                  children: [
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: MushafPageRenderer(
                          key: ValueKey('${q.ayah.key}-${_controller.revealed}'),
                          page: q.page,
                          focusAyah: q.ayah.numberInSurah,
                          focusSurah: q.ayah.surahNumber,
                          revealed: _controller.revealed,
                          highlightAyah:
                              _controller.revealed ? q.ayah.numberInSurah : null,
                          zoom: 0.92,
                        ),
                      ),
                    ),
                    const SizedBox(height: S.sm),
                    _Prompt(
                      revealed: _controller.revealed,
                      surahName: q.surahName,
                      ayah: q.ayah.numberInSurah,
                    ),
                  ],
                ),
              ),
            ),
            _Controls(
              revealed: _controller.revealed,
              playing: _controller.playing,
              onPlay: _playCurrent,
              onSkip: _controller.skip,
              onReveal: _controller.reveal,
              onCorrect: () => _controller.answer(true),
              onMissed: () => _controller.answer(false),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.index,
    required this.total,
    required this.rangeLabel,
    required this.onClose,
  });

  final int index;
  final int total;
  final String rangeLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(S.md, S.xs, S.md, S.xs),
      child: Column(
        children: [
          Row(
            children: [
              CircleIconButton(icon: Icons.close_rounded, size: 38, onPressed: onClose),
              const Spacer(),
              Column(
                children: [
                  Text(
                    'Question ${index + 1} of $total',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: p.text,
                    ),
                  ),
                  Text(rangeLabel, style: TextStyle(fontSize: 11, color: p.muted)),
                ],
              ),
              const Spacer(),
              const SizedBox(width: 38),
            ],
          ),
          const SizedBox(height: S.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : index / total,
              minHeight: 4,
              backgroundColor: p.stroke,
              valueColor: AlwaysStoppedAnimation(p.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _Prompt extends StatelessWidget {
  const _Prompt({
    required this.revealed,
    required this.surahName,
    required this.ayah,
  });

  final bool revealed;
  final String surahName;
  final int ayah;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: S.md, vertical: S.sm),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(R.md),
        border: Border.all(color: p.stroke),
      ),
      child: Row(
        children: [
          Icon(
            revealed ? Icons.visibility_rounded : Icons.visibility_off_rounded,
            size: 17,
            color: revealed ? p.success : p.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              revealed
                  ? '$surahName • Ayah $ayah revealed'
                  : 'Page hidden — continue reciting from memory',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: p.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.revealed,
    required this.playing,
    required this.onPlay,
    required this.onSkip,
    required this.onReveal,
    required this.onCorrect,
    required this.onMissed,
  });

  final bool revealed;
  final bool playing;
  final VoidCallback onPlay;
  final VoidCallback onSkip;
  final VoidCallback onReveal;
  final VoidCallback onCorrect;
  final VoidCallback onMissed;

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
          Waveform(bars: 40, height: 42, playing: playing, progress: 0.35, seed: 11),
          const SizedBox(height: S.md),
          if (!revealed)
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: 'Skip',
                    icon: Icons.skip_next_rounded,
                    onPressed: onSkip,
                  ),
                ),
                const SizedBox(width: S.sm),
                Expanded(
                  flex: 2,
                  child: PrimaryButton(
                    label: 'Reveal Page',
                    icon: Icons.visibility_rounded,
                    onPressed: onReveal,
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: _FeedbackButton(
                    label: 'Missed',
                    icon: Icons.close_rounded,
                    color: p.danger,
                    onTap: onMissed,
                  ),
                ),
                const SizedBox(width: S.sm),
                Expanded(
                  child: _FeedbackButton(
                    label: 'Got it',
                    icon: Icons.check_rounded,
                    color: p.success,
                    onTap: onCorrect,
                  ),
                ),
              ],
            ),
          const SizedBox(height: S.sm),
          TextButton.icon(
            onPressed: onPlay,
            icon: Icon(Icons.replay_rounded, size: 17, color: p.primary),
            label: Text(
              'Replay ayah',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: p.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedbackButton extends StatelessWidget {
  const _FeedbackButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(R.md),
        onTap: onTap,
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withOpacity(0.10),
            borderRadius: BorderRadius.circular(R.md),
            border: Border.all(color: color.withOpacity(0.35)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
