import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../data/mock/mock_quran.dart';
import '../../state/app_state.dart';
import '../../state/mushaf_state.dart';
import 'mushaf_navigation_sheets.dart';
import 'widgets/mushaf_page_renderer.dart';

/// The Mushaf tab — the page occupies most of the screen.
class MushafScreen extends StatefulWidget {
  const MushafScreen({super.key});

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    final mushaf = context.read<MushafState>();
    _pageController = PageController(initialPage: mushaf.currentPage - 1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      mushaf.loadPage(mushaf.currentPage);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _jumpTo(int page) {
    _pageController.animateToPage(
      page - 1,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final mushaf = context.watch<MushafState>();
    final app = context.watch<AppState>();

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _MushafTopBar(
              mushaf: mushaf,
              onSurah: () => showSurahSheet(context, onSelected: (s) {
                _jumpTo(MockQuran.surahByNumber(s).startPage);
              }),
              onJuz: () => showJuzSheet(context, onSelected: (j) {
                _jumpTo(AppConfig.juzStartPages[j - 1]);
              }),
              onPage: () => showPageSheet(context, current: mushaf.currentPage, onSelected: _jumpTo),
              onToggleMode: mushaf.toggleImageMode,
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                reverse: true,
                itemCount: AppConfig.totalPages,
                onPageChanged: (i) {
                  final page = i + 1;
                  mushaf.loadPage(page);
                  mushaf.prefetch(page + 1);
                  final data = MockQuran.page(page);
                  app.setLastRead(
                    page: page,
                    juz: 'Juz ${AppConfig.juzForPage(page)}',
                    surah: data.surahName,
                  );
                },
                itemBuilder: (context, i) {
                  final pageNumber = i + 1;
                  final data = MockQuran.page(pageNumber);
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(S.sm, 4, S.sm, 4),
                    child: InteractiveViewer(
                      minScale: 1,
                      maxScale: 3,
                      child: MushafPageRenderer(
                        page: data,
                        zoom: mushaf.zoom,
                        imageMode: mushaf.imageMode,
                        highlightAyah: mushaf.highlightAyahNumber,
                      ),
                    ),
                  );
                },
              ),
            ),
            _MushafBottomBar(
              mushaf: mushaf,
              bookmarked: app.isBookmarked(mushaf.currentPage),
              onBookmark: () => app.toggleBookmark(mushaf.currentPage),
              onZoomIn: () => mushaf.setZoom(mushaf.zoom + 0.15),
              onZoomOut: () => mushaf.setZoom(mushaf.zoom - 0.15),
              onAyah: () => showAyahSheet(
                context,
                pageNumber: mushaf.currentPage,
                onSelected: (n) => mushaf.setHighlight(n),
              ),
              onNote: () => showNoteSheet(context, pageNumber: mushaf.currentPage),
            ),
          ],
        ),
      ),
    );
  }
}

class _MushafTopBar extends StatelessWidget {
  const _MushafTopBar({
    required this.mushaf,
    required this.onSurah,
    required this.onJuz,
    required this.onPage,
    required this.onToggleMode,
  });

  final MushafState mushaf;
  final VoidCallback onSurah;
  final VoidCallback onJuz;
  final VoidCallback onPage;
  final VoidCallback onToggleMode;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final data = MockQuran.page(mushaf.currentPage);

    return Padding(
      padding: const EdgeInsets.fromLTRB(S.md, S.xs, S.md, S.xs),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: onSurah,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.surahName,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: p.text,
                    ),
                  ),
                  Text(
                    'Juz ${mushaf.juz} • Page ${mushaf.currentPage}',
                    style: TextStyle(fontSize: 11.5, color: p.muted),
                  ),
                ],
              ),
            ),
          ),
          _TopChip(label: 'Juz', onTap: onJuz),
          const SizedBox(width: 6),
          _TopChip(label: 'Page', onTap: onPage),
          const SizedBox(width: 6),
          CircleIconButton(
            icon: mushaf.imageMode ? Icons.text_fields_rounded : Icons.image_outlined,
            size: 38,
            onPressed: onToggleMode,
          ),
        ],
      ),
    );
  }
}

class _TopChip extends StatelessWidget {
  const _TopChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(R.pill),
          border: Border.all(color: p.stroke),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: p.text),
        ),
      ),
    );
  }
}

class _MushafBottomBar extends StatelessWidget {
  const _MushafBottomBar({
    required this.mushaf,
    required this.bookmarked,
    required this.onBookmark,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onAyah,
    required this.onNote,
  });

  final MushafState mushaf;
  final bool bookmarked;
  final VoidCallback onBookmark;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onAyah;
  final VoidCallback onNote;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      padding: const EdgeInsets.fromLTRB(S.md, 8, S.md, 8),
      decoration: BoxDecoration(
        color: p.card,
        border: Border(top: BorderSide(color: p.stroke)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _Tool(icon: Icons.notes_rounded, label: 'Notes', onTap: onNote),
            _Tool(
              icon: bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              label: 'Bookmark',
              active: bookmarked,
              onTap: onBookmark,
            ),
            _Tool(icon: Icons.highlight_alt_rounded, label: 'Ayah', onTap: onAyah),
            _Tool(icon: Icons.zoom_out_rounded, label: 'Out', onTap: onZoomOut),
            _Tool(icon: Icons.zoom_in_rounded, label: 'In', onTap: onZoomIn),
          ],
        ),
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = active ? p.primary : p.muted;
    return InkWell(
      borderRadius: BorderRadius.circular(R.sm),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 3),
            Text(label, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }
}
