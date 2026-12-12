import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/surface_card.dart';
import '../../data/mock/mock_quran.dart';
import '../../data/models/models.dart';
import 'revision_controller.dart';
import 'revision_session_screen.dart';

/// Range + reciter selection. Surah / Juz / Page, then question count.
class RevisionSetupScreen extends StatefulWidget {
  const RevisionSetupScreen({super.key});

  @override
  State<RevisionSetupScreen> createState() => _RevisionSetupScreenState();
}

class _RevisionSetupScreenState extends State<RevisionSetupScreen> {
  RevisionRangeType _type = RevisionRangeType.surah;
  int _from = 112;
  int _to = 114;
  int _juz = 30;
  int _fromPage = 604;
  int _toPage = 604;
  int _questions = 5;
  Reciter _reciter = MockQuran.reciters.first;
  bool _audioFirst = true;

  int get _fromSurah => switch (_type) {
        RevisionRangeType.surah => _from,
        RevisionRangeType.juz => MockQuran.surahs.first.number,
        RevisionRangeType.page => MockQuran.surahs.first.number,
      };

  int get _toSurah => switch (_type) {
        RevisionRangeType.surah => _to,
        RevisionRangeType.juz => MockQuran.surahs.last.number,
        RevisionRangeType.page => MockQuran.surahs.last.number,
      };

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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Revision setup',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: p.text),
                        ),
                        Text(
                          'Choose what to revise',
                          style: TextStyle(fontSize: 12, color: p.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(S.page, S.sm, S.page, S.xl),
                physics: const BouncingScrollPhysics(),
                children: [
                  _Segmented(
                    options: const ['Surah', 'Juz', 'Page'],
                    selected: _type.index,
                    onChanged: (i) => setState(() => _type = RevisionRangeType.values[i]),
                  ),
                  const SizedBox(height: S.lg),
                  if (_type == RevisionRangeType.surah) _surahRange(p),
                  if (_type == RevisionRangeType.juz) _juzRange(p),
                  if (_type == RevisionRangeType.page) _pageRange(p),
                  const SizedBox(height: S.xl),
                  const SectionHeader(title: 'Reciter'),
                  SizedBox(
                    height: 96,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: MockQuran.reciters.length,
                      separatorBuilder: (_, __) => const SizedBox(width: S.sm),
                      itemBuilder: (context, i) {
                        final r = MockQuran.reciters[i];
                        final selected = r.id == _reciter.id;
                        return GestureDetector(
                          onTap: () => setState(() => _reciter = r),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 108,
                            padding: const EdgeInsets.all(S.sm),
                            decoration: BoxDecoration(
                              color: selected ? p.glacierSoft : p.card,
                              borderRadius: BorderRadius.circular(R.md),
                              border: Border.all(
                                color: selected ? p.primary : p.stroke,
                                width: selected ? 1.5 : 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: Color(r.accent).withOpacity(0.14),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Icon(Icons.graphic_eq_rounded, size: 15, color: Color(r.accent)),
                                ),
                                const Spacer(),
                                Text(
                                  r.name,
                                  maxLines: 2,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    height: 1.25,
                                    color: p.text,
                                  ),
                                ),
                                Text(r.style, style: TextStyle(fontSize: 10, color: p.muted)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: S.xl),
                  const SectionHeader(title: 'Questions'),
                  SurfaceCard(
                    padding: const EdgeInsets.all(S.md),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            for (final n in [3, 5, 10, 20]) ...[
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(() => _questions = n),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 3),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: _questions == n ? p.primary : p.cardAlt,
                                      borderRadius: BorderRadius.circular(R.sm),
                                    ),
                                    child: Text(
                                      '$n',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: _questions == n ? Colors.white : p.text,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: S.sm),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: _audioFirst,
                          onChanged: (v) => setState(() => _audioFirst = v),
                          title: Text(
                            'Audio first',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.text),
                          ),
                          subtitle: Text(
                            'Play the ayah before you recite',
                            style: TextStyle(fontSize: 11.5, color: p.muted),
                          ),
                          activeColor: p.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(S.page, S.sm, S.page, S.md),
              child: PrimaryButton(
                label: 'Begin Session',
                icon: Icons.graphic_eq_rounded,
                onPressed: () {
                  final config = RevisionConfig(
                    rangeType: _type,
                    fromSurah: _fromSurah,
                    toSurah: _toSurah,
                    reciter: _reciter,
                    questionCount: _questions,
                    audioFirst: _audioFirst,
                  );
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => RevisionSessionScreen(config: config)),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _surahRange(Palette p) {
    return SurfaceCard(
      padding: const EdgeInsets.all(S.md),
      child: Column(
        children: [
          _PickerRow(
            label: 'From',
            value: MockQuran.surahByNumber(_from).label,
            onTap: () => _pickSurah(p, isFrom: true),
          ),
          Divider(height: S.lg, color: p.stroke),
          _PickerRow(
            label: 'To',
            value: MockQuran.surahByNumber(_to).label,
            onTap: () => _pickSurah(p, isFrom: false),
          ),
        ],
      ),
    );
  }

  Widget _juzRange(Palette p) {
    return SurfaceCard(
      padding: const EdgeInsets.all(S.md),
      child: Column(
        children: [
          Row(
            children: [
              Text('Juz', style: TextStyle(fontSize: 13, color: p.muted)),
              const Spacer(),
              Text(
                'Juz $_juz',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.text),
              ),
            ],
          ),
          Slider(
            value: _juz.toDouble(),
            min: 1,
            max: 30,
            divisions: 29,
            onChanged: (v) => setState(() => _juz = v.round()),
          ),
        ],
      ),
    );
  }

  Widget _pageRange(Palette p) {
    return SurfaceCard(
      padding: const EdgeInsets.all(S.md),
      child: Column(
        children: [
          Row(
            children: [
              Text('Pages', style: TextStyle(fontSize: 13, color: p.muted)),
              const Spacer(),
              Text(
                '$_fromPage – $_toPage',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.text),
              ),
            ],
          ),
          RangeSlider(
            values: RangeValues(_fromPage.toDouble(), _toPage.toDouble()),
            min: 1,
            max: 604,
            onChanged: (v) => setState(() {
              _fromPage = v.start.round();
              _toPage = v.end.round();
            }),
          ),
        ],
      ),
    );
  }

  void _pickSurah(Palette p, {required bool isFrom}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.7,
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(R.xxl)),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: S.md),
          itemCount: MockQuran.surahs.length,
          itemBuilder: (context, i) {
            final s = MockQuran.surahs[i];
            return ListTile(
              title: Text(
                s.nameEnglish,
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: p.text),
              ),
              subtitle: Text('${s.ayahCount} ayat', style: TextStyle(fontSize: 11.5, color: p.muted)),
              onTap: () {
                setState(() {
                  if (isFrom) {
                    _from = s.number;
                    if (_to < _from) _to = _from;
                  } else {
                    _to = s.number;
                    if (_from > _to) _from = _to;
                  }
                });
                Navigator.of(ctx).pop();
              },
            );
          },
        ),
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.options, required this.selected, required this.onChanged});

  final List<String> options;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.cardAlt,
        borderRadius: BorderRadius.circular(R.md),
        border: Border.all(color: p.stroke),
      ),
      child: Row(
        children: List.generate(options.length, (i) {
          final active = i == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? p.card : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: active ? p.softShadow : null,
                ),
                child: Text(
                  options[i],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: active ? p.text : p.muted,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({required this.label, required this.value, required this.onTap});

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Text(label, style: TextStyle(fontSize: 13, color: p.muted)),
            const Spacer(),
            Text(value, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: p.text)),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 18, color: p.muted),
          ],
        ),
      ),
    );
  }
}
