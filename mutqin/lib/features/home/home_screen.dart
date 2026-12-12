import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/mutqin_logo.dart';
import '../../core/widgets/surface_card.dart';
import '../../state/app_state.dart';
import '../listen/listen_screen.dart';
import '../mushaf/mushaf_screen.dart';
import '../quran_play/quran_play_screen.dart';
import '../revision/revision_intro_screen.dart';
import '../teacher/teacher_screen.dart';
import 'home_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final app = context.watch<AppState>();

    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        children: [
          Positioned(
            top: -160,
            left: -80,
            right: -80,
            height: 360,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [p.glacier.withOpacity(p.isDark ? 0.20 : 0.55), p.bg.withOpacity(0)],
                    radius: 0.95,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(S.page, S.xs, S.page, 140),
              physics: const BouncingScrollPhysics(),
              children: [
                _Greeting(name: app.displayName),
                const SizedBox(height: S.lg),
                StreakCard(days: app.streakDays),
                const SizedBox(height: S.md),
                ContinueReadingCard(
                  juz: app.lastReadJuz,
                  surah: app.lastReadSurah,
                  page: app.lastReadPage,
                  onOpen: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MushafScreen()),
                  ),
                ),
                const SizedBox(height: S.md),
                StatsGrid(app: app),
                const SizedBox(height: S.lg),
                const QuickModes(),
                const SizedBox(height: S.xl),
                GoalsSection(app: app),
                const SizedBox(height: S.xl),
                AchievementsSection(app: app),
                const SizedBox(height: S.xl),
                ShareProgressCard(app: app),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'As-Salāmu ʿAlaykum,',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: p.muted),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.6,
                      color: p.text,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text('🤲', style: TextStyle(fontSize: 18)),
                ],
              ),
            ],
          ),
        ),
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: p.card,
            shape: BoxShape.circle,
            border: Border.all(color: p.stroke),
            boxShadow: p.softShadow,
          ),
          child: Icon(Icons.notifications_none_rounded, size: 20, color: p.text),
        ),
      ],
    );
  }
}

/// The four quick-mode launchers — Revision, Recite, Teacher, Play.
class QuickModes extends StatelessWidget {
  const QuickModes({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final items = [
      (Icons.graphic_eq_rounded, 'Revision', p.primary, RevisionIntroScreen()),
      (Icons.mic_none_rounded, 'Recite', p.success, const ListenScreen()),
      (Icons.school_outlined, 'Teacher', p.warning, const TeacherScreen()),
      (Icons.play_circle_outline_rounded, 'Play', p.gold, const QuranPlayScreen()),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: items.map((item) {
        return Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(R.md),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => item.$4),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [item.$3.withOpacity(0.16), item.$3.withOpacity(0.05)],
                      ),
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: item.$3.withOpacity(0.18)),
                    ),
                    child: Icon(item.$1, color: item.$3, size: 23),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    item.$2,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: p.text,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Small brand footer used at the bottom of Home.
class HomeFooter extends StatelessWidget {
  const HomeFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: Column(
        children: [
          const MutqinLogo(size: 26),
          const SizedBox(height: 6),
          Text(
            'Mutqin • Recite • Revise • Reflect',
            style: TextStyle(fontSize: 10.5, color: p.muted.withOpacity(0.8)),
          ),
        ],
      ),
    );
  }
}
