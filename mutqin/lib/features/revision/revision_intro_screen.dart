import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/surface_card.dart';
import '../../state/app_state.dart';
import 'revision_setup_screen.dart';

/// Entry point for Revision Mode — explains the loop, then hands off to setup.
class RevisionIntroScreen extends StatelessWidget {
  const RevisionIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final app = context.watch<AppState>();

    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        children: [
          Positioned(
            top: -140,
            left: -70,
            right: -70,
            height: 340,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [p.glacier.withOpacity(p.isDark ? 0.22 : 0.6), p.bg.withOpacity(0)],
                  radius: 0.95,
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(S.page, S.xs, S.page, S.xxl),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: p.glacierSoft,
                          borderRadius: BorderRadius.circular(R.pill),
                        ),
                        child: Text(
                          'Core Mode',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: p.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: S.lg),
                  Text(
                    'Revision',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1,
                      color: p.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'A teacher-style session. Mutqin picks a random ayah, plays it, hides the page, and lets you continue from memory.',
                    style: TextStyle(fontSize: 14, height: 1.55, color: p.muted),
                  ),
                  const SizedBox(height: S.xl),
                  SurfaceCard(
                    padding: const EdgeInsets.all(S.lg),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            ProgressRing(
                              value: app.revisionSessions == 0 ? 0 : 0.86,
                              size: 84,
                              label: 'accuracy',
                            ),
                            const SizedBox(width: S.lg),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _Row(label: 'Sessions', value: '${app.revisionSessions}'),
                                  const SizedBox(height: 8),
                                  _Row(label: 'Streak', value: '${app.streakDays} days'),
                                  const SizedBox(height: 8),
                                  _Row(label: 'Khatmah', value: '${(app.khatmahProgress * 100).round()}%'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: S.xl),
                  const SectionHeader(title: 'How it works'),
                  _Step(
                    number: '1',
                    title: 'Choose your range',
                    body: 'Pick a surah, juz or page range — and your reciter.',
                  ),
                  _Step(
                    number: '2',
                    title: 'Listen to one ayah',
                    body: 'Mutqin selects a random ayah and plays it for you.',
                  ),
                  _Step(
                    number: '3',
                    title: 'Continue from memory',
                    body: 'The page stays hidden. Recite the next ayah out loud.',
                  ),
                  _Step(
                    number: '4',
                    title: 'Reveal & review',
                    body: 'The page appears, you self-assess, and the session summary tracks what to revisit.',
                    last: true,
                  ),
                  const SizedBox(height: S.xl),
                  PrimaryButton(
                    label: 'Start Revision',
                    icon: Icons.play_arrow_rounded,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const RevisionSetupScreen()),
                    ),
                  ),
                  const SizedBox(height: S.sm),
                  Center(
                    child: Text(
                      'Audio-first • No multiple choice',
                      style: TextStyle(fontSize: 11.5, color: p.muted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12.5, color: p.muted)),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.text)),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.number,
    required this.title,
    required this.body,
    this.last = false,
  });

  final String number;
  final String title;
  final String body;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : S.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.glacierSoft,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              number,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.primary),
            ),
          ),
          const SizedBox(width: S.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.text),
                ),
                const SizedBox(height: 2),
                Text(body, style: TextStyle(fontSize: 12.5, height: 1.45, color: p.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
