import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/surface_card.dart';
import '../../data/models/models.dart';

/// Full tafseer entry with scholar info and references.
class TafseerDetailScreen extends StatelessWidget {
  const TafseerDetailScreen({super.key, required this.entry});

  final TafseerEntry entry;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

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
                    child: Text(
                      '${entry.surahName} ${entry.ayahRange}',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.text),
                    ),
                  ),
                  CircleIconButton(icon: Icons.bookmark_border_rounded, size: 38, onPressed: () {}),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(S.page, S.sm, S.page, S.xl),
                physics: const BouncingScrollPhysics(),
                children: [
                  Text(
                    entry.title,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.7,
                      height: 1.2,
                      color: p.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${entry.scholar} • ${entry.readingMinutes} min read',
                    style: TextStyle(fontSize: 12.5, color: p.muted),
                  ),
                  const SizedBox(height: S.lg),
                  SurfaceCard(
                    padding: const EdgeInsets.all(S.md),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: p.glacierSoft,
                          child: Text(
                            entry.scholar.substring(0, 1),
                            style: TextStyle(fontWeight: FontWeight.w700, color: p.primary),
                          ),
                        ),
                        const SizedBox(width: S.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.scholar,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: p.text,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                entry.scholarBio,
                                style: TextStyle(fontSize: 11.5, height: 1.45, color: p.muted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: S.lg),
                  for (final para in entry.body.split('\n\n')) ...[
                    Text(
                      para,
                      style: TextStyle(fontSize: 15, height: 1.75, color: p.text),
                    ),
                    const SizedBox(height: S.md),
                  ],
                  const SizedBox(height: S.sm),
                  const SectionHeader(title: 'References'),
                  SurfaceCard(
                    padding: const EdgeInsets.all(S.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: entry.references
                          .map((r) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(Icons.menu_book_rounded, size: 13, color: p.primary),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        r,
                                        style: TextStyle(fontSize: 12.5, height: 1.4, color: p.muted),
                                      ),
                                    ),
                                  ],
                                ),
                              ))
                          .toList(),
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
