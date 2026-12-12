import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/surface_card.dart';
import '../../state/app_state.dart';
import 'study_data.dart';
import 'tafseer_detail_screen.dart';

/// Study & Tafseer — library, translations, scholars, videos, bookmarks.
class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  int _tab = 0;

  static const _tabs = ['Tafseer', 'Translations', 'Scholars', 'Videos'];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final app = context.watch<AppState>();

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
                      'Study & Tafseer',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: p.text),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: S.page),
                itemCount: _tabs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final active = i == _tab;
                  return GestureDetector(
                    onTap: () => setState(() => _tab = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? p.primary : p.card,
                        borderRadius: BorderRadius.circular(R.pill),
                        border: Border.all(color: active ? p.primary : p.stroke),
                      ),
                      child: Text(
                        _tabs[i],
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: active ? Colors.white : p.text,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: S.sm),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(S.page, 0, S.page, S.xl),
                physics: const BouncingScrollPhysics(),
                children: [
                  if (_tab == 0) ...[
                    for (final entry in StudyData.tafseer) ...[
                      SurfaceCard(
                        padding: const EdgeInsets.all(S.md),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => TafseerDetailScreen(entry: entry)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: p.glacierSoft,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${entry.surahName} ${entry.ayahRange}',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: p.primary,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '${entry.readingMinutes} min read',
                                  style: TextStyle(fontSize: 10.5, color: p.muted),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              entry.title,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: p.text,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              entry.scholar,
                              style: TextStyle(fontSize: 12, color: p.muted),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              entry.body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12.5, height: 1.5, color: p.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: S.sm),
                    ],
                  ],
                  if (_tab == 1)
                    for (final t in StudyData.translations) ...[
                      SurfaceCard(
                        padding: const EdgeInsets.all(S.md),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: p.glacierSoft,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(Icons.translate_rounded, size: 18, color: p.primary),
                            ),
                            const SizedBox(width: S.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.name,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: p.text,
                                    ),
                                  ),
                                  Text(
                                    '${t.language} • ${t.author}',
                                    style: TextStyle(fontSize: 11.5, color: p.muted),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.check_circle_rounded,
                                size: 18, color: t.id == 'en-sahih' ? p.primary : p.stroke),
                          ],
                        ),
                      ),
                      const SizedBox(height: S.sm),
                    ],
                  if (_tab == 2)
                    for (final s in StudyData.scholars) ...[
                      SurfaceCard(
                        padding: const EdgeInsets.all(S.md),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: p.glacierSoft,
                              child: Text(
                                s.name.substring(0, 1),
                                style: TextStyle(fontWeight: FontWeight.w700, color: p.primary),
                              ),
                            ),
                            const SizedBox(width: S.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.name,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: p.text,
                                    ),
                                  ),
                                  Text(
                                    '${s.specialty} • ${s.era}',
                                    style: TextStyle(fontSize: 11.5, color: p.muted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: S.sm),
                    ],
                  if (_tab == 3)
                    for (final v in StudyData.videos) ...[
                      SurfaceCard(
                        padding: const EdgeInsets.all(S.sm),
                        child: Row(
                          children: [
                            Container(
                              width: 84,
                              height: 58,
                              decoration: BoxDecoration(
                                gradient: p.primaryGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                            ),
                            const SizedBox(width: S.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    v.title,
                                    maxLines: 2,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      height: 1.3,
                                      color: p.text,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${v.scholar} • ${v.duration.inMinutes} min',
                                    style: TextStyle(fontSize: 11, color: p.muted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: S.sm),
                    ],
                  const SizedBox(height: S.md),
                  const SectionHeader(title: 'Study bookmarks'),
                  if (app.notes.isEmpty)
                    Text(
                      'No bookmarks yet — save ayat from the Mushaf.',
                      style: TextStyle(fontSize: 12.5, color: p.muted),
                    )
                  else
                    for (final n in app.notes.take(3)) ...[
                      SurfaceCard(
                        padding: const EdgeInsets.all(S.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              n.reference,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: p.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              n.body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12.5, height: 1.45, color: p.text),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: S.sm),
                    ],
                  const SizedBox(height: S.md),
                  SecondaryButton(
                    label: 'Open notes & bookmarks',
                    icon: Icons.notes_rounded,
                    onPressed: () {},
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
