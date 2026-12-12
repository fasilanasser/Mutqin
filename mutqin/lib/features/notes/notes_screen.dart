import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/surface_card.dart';
import '../../data/models/models.dart';
import '../../state/app_state.dart';

/// Notes, highlights and bookmarks saved from the Mushaf.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  NoteKind? _filter;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final app = context.watch<AppState>();
    final items = _filter == null ? app.notes : app.notes.where((n) => n.kind == _filter).toList();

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
                      'Notes & Bookmarks',
                      style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: p.text),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: S.page),
                children: [
                  _FilterChip(
                    label: 'All',
                    active: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  _FilterChip(
                    label: 'Notes',
                    active: _filter == NoteKind.note,
                    onTap: () => setState(() => _filter = NoteKind.note),
                  ),
                  _FilterChip(
                    label: 'Highlights',
                    active: _filter == NoteKind.highlight,
                    onTap: () => setState(() => _filter = NoteKind.highlight),
                  ),
                  _FilterChip(
                    label: 'Bookmarks',
                    active: _filter == NoteKind.bookmark,
                    onTap: () => setState(() => _filter = NoteKind.bookmark),
                  ),
                ],
              ),
            ),
            const SizedBox(height: S.sm),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        'Nothing saved yet',
                        style: TextStyle(fontSize: 13, color: p.muted),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(S.page, 0, S.page, S.xl),
                      physics: const BouncingScrollPhysics(),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: S.sm),
                      itemBuilder: (context, i) {
                        final n = items[i];
                        return SurfaceCard(
                          padding: const EdgeInsets.all(S.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    switch (n.kind) {
                                      NoteKind.note => Icons.notes_rounded,
                                      NoteKind.highlight => Icons.highlight_alt_rounded,
                                      NoteKind.bookmark => Icons.bookmark_rounded,
                                    },
                                    size: 15,
                                    color: p.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    n.reference,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: p.primary,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    'p.${n.page}',
                                    style: TextStyle(fontSize: 10.5, color: p.muted),
                                  ),
                                  const SizedBox(width: 4),
                                  GestureDetector(
                                    onTap: () => app.removeNote(n.id),
                                    child: Icon(Icons.close_rounded, size: 15, color: p.muted),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                n.body,
                                style: TextStyle(fontSize: 13, height: 1.5, color: p.text),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? p.primary : p.card,
            borderRadius: BorderRadius.circular(R.pill),
            border: Border.all(color: active ? p.primary : p.stroke),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : p.text,
            ),
          ),
        ),
      ),
    );
  }
}
