import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../data/mock/mock_quran.dart';
import '../../data/models/models.dart';
import '../../state/app_state.dart';

Future<void> showSurahSheet(BuildContext context, {required ValueChanged<int> onSelected}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final p = ctx.palette;
      return Container(
        height: MediaQuery.of(ctx).size.height * 0.72,
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(R.xxl)),
        ),
        child: Column(
          children: [
            const _Grabber(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: S.page, vertical: S.sm),
              child: Row(
                children: [
                  Text('Surah', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.text)),
                  const Spacer(),
                  Text('${MockQuran.surahs.length} available', style: TextStyle(fontSize: 12, color: p.muted)),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: S.sm),
                itemCount: MockQuran.surahs.length,
                separatorBuilder: (_, __) => Divider(height: 1, color: p.stroke),
                itemBuilder: (context, i) {
                  final s = MockQuran.surahs[i];
                  return ListTile(
                    onTap: () {
                      Navigator.of(ctx).pop();
                      onSelected(s.number);
                    },
                    leading: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: p.glacierSoft,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Text(
                        '${s.number}',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.primary),
                      ),
                    ),
                    title: Text(
                      s.nameEnglish,
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: p.text),
                    ),
                    subtitle: Text(
                      '${s.meaning} • ${s.ayahCount} ayat • p.${s.startPage}',
                      style: TextStyle(fontSize: 11.5, color: p.muted),
                    ),
                    trailing: Text(
                      s.nameArabic,
                      style: TextStyle(
                        fontSize: 16,
                        color: p.text,
                        fontFamily: 'UthmanicHafs',
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> showJuzSheet(BuildContext context, {required ValueChanged<int> onSelected}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final p = ctx.palette;
      return Container(
        height: MediaQuery.of(ctx).size.height * 0.6,
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(R.xxl)),
        ),
        child: Column(
          children: [
            const _Grabber(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: S.page, vertical: S.sm),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Juz', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.text)),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(S.md),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.5,
                ),
                itemCount: AppConfig.totalJuz,
                itemBuilder: (context, i) {
                  final juz = i + 1;
                  return InkWell(
                    borderRadius: BorderRadius.circular(R.sm),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      onSelected(juz);
                    },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: p.cardAlt,
                        borderRadius: BorderRadius.circular(R.sm),
                        border: Border.all(color: p.stroke),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$juz',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.text),
                          ),
                          Text(
                            'p.${AppConfig.juzStartPages[i]}',
                            style: TextStyle(fontSize: 9.5, color: p.muted),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> showPageSheet(
  BuildContext context, {
  required int current,
  required ValueChanged<int> onSelected,
}) {
  var value = current.toDouble();
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final p = ctx.palette;
      return StatefulBuilder(
        builder: (ctx, setState) {
          return Container(
            padding: const EdgeInsets.fromLTRB(S.page, S.md, S.page, S.xl),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(R.xxl)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _Grabber(),
                const SizedBox(height: S.md),
                Text('Page ${value.round()}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: p.text)),
                const SizedBox(height: 4),
                Text(
                  'Juz ${AppConfig.juzForPage(value.round())}',
                  style: TextStyle(fontSize: 12.5, color: p.muted),
                ),
                Slider(
                  value: value,
                  min: 1,
                  max: AppConfig.totalPages.toDouble(),
                  onChanged: (v) => setState(() => value = v),
                ),
                const SizedBox(height: S.sm),
                PrimaryButton(
                  label: 'Go to page',
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    onSelected(value.round());
                  },
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

Future<void> showAyahSheet(
  BuildContext context, {
  required int pageNumber,
  required ValueChanged<int> onSelected,
}) {
  final data = MockQuran.page(pageNumber);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final p = ctx.palette;
      return Container(
        height: MediaQuery.of(ctx).size.height * 0.55,
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(R.xxl)),
        ),
        child: Column(
          children: [
            const _Grabber(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: S.page, vertical: S.sm),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Highlight an ayah', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.text)),
              ),
            ),
            Expanded(
              child: data.ayahs.isEmpty
                  ? Center(child: Text('No ayat cached for this page', style: TextStyle(color: p.muted)))
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: S.md),
                      itemCount: data.ayahs.length,
                      separatorBuilder: (_, __) => Divider(height: 1, color: p.stroke),
                      itemBuilder: (context, i) {
                        final a = data.ayahs[i];
                        return ListTile(
                          onTap: () {
                            Navigator.of(ctx).pop();
                            onSelected(a.numberInSurah);
                          },
                          title: Text(
                            a.textUthmani,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            style: TextStyle(fontSize: 16, height: 1.9, color: p.text, fontFamily: 'UthmanicHafs'),
                          ),
                          subtitle: Text(
                            '${data.surahName} • Ayah ${a.numberInSurah}',
                            style: TextStyle(fontSize: 11, color: p.muted),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> showNoteSheet(BuildContext context, {required int pageNumber}) {
  final controller = TextEditingController();
  final data = MockQuran.page(pageNumber);
  final surahName = data.surahName;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final p = ctx.palette;
      return Padding(
        padding: EdgeInsets.only(
          left: S.page,
          right: S.page,
          top: S.xl,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + S.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add a note', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: p.text)),
            const SizedBox(height: 4),
            Text(
              '$surahName • Page $pageNumber',
              style: TextStyle(fontSize: 12.5, color: p.muted),
            ),
            const SizedBox(height: S.md),
            TextField(
              controller: controller,
              maxLines: 4,
              decoration: const InputDecoration(hintText: 'Your reflection…'),
            ),
            const SizedBox(height: S.md),
            PrimaryButton(
              label: 'Save note',
              onPressed: () {
                if (controller.text.trim().isEmpty) {
                  Navigator.of(ctx).pop();
                  return;
                }
                final note = NoteItem(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  surahName: surahName,
                  ayahNumber: 1,
                  body: controller.text.trim(),
                  kind: NoteKind.note,
                  page: pageNumber,
                  createdAt: DateTime.now(),
                );
                context.read<AppState>().addNote(note);
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Note saved')),
                );
              },
            ),
          ],
        ),
      );
    },
  );
}

class _Grabber extends StatelessWidget {
  const _Grabber();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(color: p.stroke, borderRadius: BorderRadius.circular(4)),
      ),
    );
  }
}
