import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../data/models/models.dart';
import '../../state/app_state.dart';

Future<void> showCreateGoalSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _CreateGoalSheet(),
  );
}

class _CreateGoalSheet extends StatefulWidget {
  const _CreateGoalSheet();

  @override
  State<_CreateGoalSheet> createState() => _CreateGoalSheetState();
}

class _CreateGoalSheetState extends State<_CreateGoalSheet> {
  final _title = TextEditingController(text: 'Daily Reading');
  int _target = 7;
  String _unit = 'pages';
  String _icon = 'book';

  static const _presets = [
    ('Daily Reading', 'book', 'pages', 7),
    ('Memorization', 'sparkle', 'ayat', 10),
    ('Revision', 'refresh', 'sessions', 5),
    ('Khatmah', 'target', 'pages', 20),
  ];

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Padding(
      padding: EdgeInsets.only(
        left: S.page,
        right: S.page,
        top: S.xl,
        bottom: MediaQuery.of(context).viewInsets.bottom + S.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create a goal',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: p.text),
          ),
          const SizedBox(height: 4),
          Text(
            'Small, consistent goals beat big intentions.',
            style: TextStyle(fontSize: 13, color: p.muted),
          ),
          const SizedBox(height: S.lg),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _presets.map((preset) {
              final selected = _title.text == preset.$1;
              return GestureDetector(
                onTap: () => setState(() {
                  _title.text = preset.$1;
                  _icon = preset.$2;
                  _unit = preset.$3;
                  _target = preset.$4;
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: selected ? p.glacierSoft : p.cardAlt,
                    borderRadius: BorderRadius.circular(R.pill),
                    border: Border.all(color: selected ? p.primary : p.stroke),
                  ),
                  child: Text(
                    preset.$1,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: selected ? p.primary : p.text,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: S.lg),
          TextField(
            controller: _title,
            decoration: const InputDecoration(hintText: 'Goal title'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: S.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Target: $_target $_unit',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: p.text),
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _target = (_target - 1).clamp(1, 604)),
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
              IconButton(
                onPressed: () => setState(() => _target = (_target + 1).clamp(1, 604)),
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
            ],
          ),
          const SizedBox(height: S.lg),
          PrimaryButton(
            label: 'Create Goal',
            onPressed: () {
              final goal = Goal(
                id: DateTime.now().microsecondsSinceEpoch.toString(),
                title: _title.text.isEmpty ? 'New Goal' : _title.text,
                subtitle: '$_target $_unit',
                current: 0,
                target: _target,
                unit: _unit,
                icon: _icon,
              );
              context.read<AppState>().addGoal(goal);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
