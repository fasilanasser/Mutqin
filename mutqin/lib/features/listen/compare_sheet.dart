import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/progress_ring.dart';
import '../../data/models/models.dart';
import '../../data/services/qaf_api.dart';

/// Recitation comparison result.
///
/// Everything here is driven by [RecitationAnalysis], so when QAF.AI is wired
/// up (https://docs.qaf.ai/) the real transcript, word-level mistakes, tajweed
/// notes and similar-ayah warnings appear with no UI changes.
Future<void> showCompareSheet(
  BuildContext context, {
  required RecitationAnalysis analysis,
  required Ayah ayah,
  required String surahName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final p = ctx.palette;
      return Container(
        height: MediaQuery.of(ctx).size.height * 0.82,
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(R.xxl)),
        ),
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(S.page, S.md, S.page, S.xl),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.stroke,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: S.lg),
              Row(
                children: [
                  ProgressRing(
                    value: analysis.accuracy,
                    size: 72,
                    strokeWidth: 7,
                    color: analysis.accuracy > 0.85 ? p.success : p.warning,
                  ),
                  const SizedBox(width: S.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recitation compared',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.text),
                        ),
                        Text(
                          '$surahName • Ayah ${ayah.numberInSurah}',
                          style: TextStyle(fontSize: 12, color: p.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: S.lg),
              _Block(
                title: 'Your recitation',
                child: Text(
                  analysis.transcript ?? 'No transcript available.',
                  style: TextStyle(fontSize: 13, height: 1.5, color: p.text),
                ),
              ),
              const SizedBox(height: S.md),
              _Block(
                title: 'Mistakes',
                child: analysis.mistakes.isEmpty
                    ? Text('No mistakes detected.', style: TextStyle(fontSize: 13, color: p.success))
                    : Column(
                        children: analysis.mistakes.map((m) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: (m.severity == 'major' ? p.danger : p.warning).withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    m.severity,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: m.severity == 'major' ? p.danger : p.warning,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${m.word} — heard "${m.heard}"',
                                    style: TextStyle(fontSize: 12.5, height: 1.4, color: p.text),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
              ),
              const SizedBox(height: S.md),
              _Block(
                title: 'Tajweed notes',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: analysis.tajweedNotes
                      .map((n) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.circle, size: 5, color: p.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    n,
                                    style: TextStyle(fontSize: 12.5, height: 1.45, color: p.text),
                                  ),
                                ),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: S.md),
              _Block(
                title: 'Similar ayat',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: analysis.similarAyahWarnings
                      .map((n) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              n,
                              style: TextStyle(fontSize: 12.5, height: 1.45, color: p.muted),
                            ),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: S.lg),
              PrimaryButton(
                label: 'Continue',
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _Block extends StatelessWidget {
  const _Block({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(S.md),
      decoration: BoxDecoration(
        color: p.cardAlt,
        borderRadius: BorderRadius.circular(R.md),
        border: Border.all(color: p.stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              color: p.muted,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
