import 'package:flutter/material.dart';
import 'package:qvp_flutter/qvp_flutter.dart';

import '../../../data/models/models.dart';
import '../../../data/services/mushaf_qvp.dart';

/// Renders one page of the Madinah Mushaf with the QVP engine.
///
/// The engine owns layout, ornament dressing, masking, highlighting and
/// hit-testing; this widget only feeds it a page and forwards taps.
class MushafPageRenderer extends StatelessWidget {
  const MushafPageRenderer({
    super.key,
    required this.page,
    this.focusAyah,
    this.focusSurah,
    this.highlightAyah,
    this.highlightSurah,
    this.revealed = true,
    this.zoom = 1.0,
        this.imageMode = false,
        this.onAyahTap,
        this.manageMask = true,
      });


  final MushafPage page;
  final int? focusAyah;
  final int? focusSurah;
  final int? highlightAyah;
  final int? highlightSurah;
  final bool revealed;
  final double zoom;
  final bool imageMode;
  final void Function(int surah, int ayah)? onAyahTap;

  /// When false, the renderer leaves masking to the caller.
  final bool manageMask;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<QvpPage>(
      future: MushafQvp.instance.page(page.pageNumber),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        final qvpPage = snapshot.data;
        if (snapshot.hasError || qvpPage == null) {
          return _ErrorPage(pageNumber: page.pageNumber);
        }



                   // Revision: hide every ayah except the focused one.
                   if (manageMask) {
                     qvpPage.unmask();
                     if (focusAyah != null && !revealed) {
                       final hide = <int>[];
                       for (final w in qvpPage.words) {
                         final isTarget = w.ayah == focusAyah &&
                             (focusSurah == null || w.surah == focusSurah);
                         if (!isTarget) hide.add(w.index);
                       }
                       if (hide.isNotEmpty) {
                         qvpPage.mask(hide, 'hide');
                       }
                     }
                   }






        return QvpPageView(
          page: qvpPage,
          layout: const QvpViewLayout(
            padTop: 8,
            padBottom: 8,
            padSide: 8,
            fillHeight: true,
          ),
          paper: const Color(0xFFFFFDF7),
          onWordTap: (word, hit) {
            onAyahTap?.call(word.surah, word.ayah);
          },
        );
      },
    );
  }
}

class _ErrorPage extends StatelessWidget {
  const _ErrorPage({required this.pageNumber});

  final int pageNumber;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFFFDF7),
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 40, color: Color(0xFFC9A227)),
            const SizedBox(height: 12),
            Text(
              'Page $pageNumber',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1B2A3F),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Could not load this page.\nCheck your connection.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, height: 1.5, color: Color(0xFF6B7A90)),
            ),
          ],
        ),
      ),
    );
  }
}
