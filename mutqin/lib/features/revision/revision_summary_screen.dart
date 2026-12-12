import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/surface_card.dart';
import 'revision_controller.dart';

/// Post-session summary: score, breakdown, and the ayat to revisit.
class RevisionSummaryScreen extends StatelessWidget {
  const RevisionSummaryScreen({super.key, required this.controller});

  final RevisionController controller;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final missed = controller.missed;
    final minutes = controller.elapsed.inMinutes;

    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        children: [
          Positioned(
            top: -140,
            left: -70,
            right: -70,
            height: 320,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [p.glacier.withOpacity(p.isDark ? 0.2 : 0.55), p.bg.withOpacity(0)],
                  radius: 0.95,
                ),
              ),
            ),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(S.page, S.lg, S.page, S.xxl),
              physics: const BouncingScrollPhysics(),
              children: [
                Center(
                  child: Column(
                    children: [
                      ProgressRing(
                        value: controller.accuracy,
                        size: 132,
                        strokeWidth: 11,
                        color: controller.accuracy >= 0.8 ? p.success : p.warning,
                        label: 'accuracy',
                      ),
                      const SizedBox(height: S.lg),
                      Text(
                        'Session complete',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.6,
                          color: p.text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        controller.config.rangeLabel,
                        style: TextStyle(fontSize: 13, color: p.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: S.xl),
                SurfaceCard(
                  padding: const EdgeInsets.symmetric(vertical: S.md),
                  child: Row(
                    children: [
                      _Stat(value: '${controller.total}', label: 'Questions'),
                      _Divider(),
                      _Stat(value: '${controller.correctCount}', label: 'Correct', color: p.success),
                      _Divider(),
                      _Stat(value: '${controller.missedCount}', label: 'Missed', color: p.danger),
                      _Divider(),
                      _Stat(value: '$minutes m', label: 'Time'),
                    ],
                  ),
                ),
                const SizedBox(height: S.xl),
                if (missed.isNotEmpty) ...[
                  const SectionHeader(title: 'Review these ayat'),
                  SurfaceCard(
                    padding: const EdgeInsets.symmetric(vertical: S.xs),
                    child: Column(
                      children: [
                        for (var i = 0; i < missed.length; i++) ...[
                          Padding(
                            padding: const EdgeInsets.all(S.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: p.danger.withOpacity(0.10),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '${missed[i].surahName} ${missed[i].ayah.numberInSurah}',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: p.danger,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      'p.${missed[i].ayah.page}',
                                      style: TextStyle(fontSize: 10.5, color: p.muted),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  missed[i].ayah.textUthmani,
                                  textDirection: TextDirection.rtl,
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontSize: 17,
                                    height: 2,
                                    color: p.text,
                                    fontFamily: 'UthmanicHafs',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (i < missed.length - 1) Divider(height: 1, color: p.stroke),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: S.xl),
                ],
                if (controller.skippedCount > 0) ...[
                  SurfaceCard(
                    padding: const EdgeInsets.all(S.md),
                    child: Row(
                      children: [
                        Icon(Icons.skip_next_rounded, size: 18, color: p.muted),
                        const SizedBox(width: 8),
                        Text(
                          '${controller.skippedCount} skipped',
                          style: TextStyle(fontSize: 13, color: p.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: S.md),
                ],
                PrimaryButton(
                  label: 'Done',
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: S.sm),
                SecondaryButton(
                  label: 'Run another session',
                  icon: Icons.refresh_rounded,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, this.color});

  final String value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: color ?? p.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 10.5, color: p.muted)),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 26, color: context.palette.stroke);
  }
}
