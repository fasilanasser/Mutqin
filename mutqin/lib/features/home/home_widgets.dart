import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/surface_card.dart';
import '../../data/models/models.dart';
import '../../state/app_state.dart';
import '../progress/create_goal_sheet.dart';

/// Orange flame streak card.
class StreakCard extends StatelessWidget {
  const StreakCard({super.key, required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: S.md, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: p.warning.withOpacity(0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.local_fire_department_rounded, color: p.warning, size: 21),
          ),
          const SizedBox(width: S.sm),
          Expanded(
            child: Text(
              '$days Day Streak',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
                color: p.text,
              ),
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 20, color: p.muted.withOpacity(0.7)),
        ],
      ),
    );
  }
}

/// Glacier "Continue Reading" hero card.
class ContinueReadingCard extends StatelessWidget {
  const ContinueReadingCard({
    super.key,
    required this.juz,
    required this.surah,
    required this.page,
    required this.onOpen,
  });

  final String juz;
  final String surah;
  final int page;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SurfaceCard(
      gradient: p.glacierGradient,
      border: false,
      padding: const EdgeInsets.all(S.md),
      onTap: onOpen,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Continue Reading',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: p.muted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  juz,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: p.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Page $page • $surah',
                  style: TextStyle(fontSize: 12.5, color: p.muted),
                ),
              ],
            ),
          ),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: p.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: p.primary.withOpacity(0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 26),
          ),
        ],
      ),
    );
  }
}

/// 2×2 grid: Pages Read · Time Recited · Revision Sessions · Lessons.
class StatsGrid extends StatelessWidget {
  const StatsGrid({super.key, required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    Widget cell(String value, String label, IconData icon, Color accent) {
      return Container(
        padding: const EdgeInsets.all(S.md),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(R.lg),
          border: Border.all(color: p.stroke),
          boxShadow: p.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: accent),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: p.text,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11.5, color: p.muted)),
          ],
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: cell('${app.pagesRead}', 'Pages Read', Icons.menu_book_rounded, p.primary)),
            const SizedBox(width: S.sm),
            Expanded(child: cell('${app.hoursRecited.toStringAsFixed(1)} h', 'Time Recited', Icons.timer_outlined, p.success)),
          ],
        ),
        const SizedBox(height: S.sm),
        Row(
          children: [
            Expanded(child: cell('${app.revisionSessions}', 'Revision Sessions', Icons.graphic_eq_rounded, p.warning)),
            const SizedBox(width: S.sm),
            Expanded(child: cell('${app.lessonsCompleted}', 'Lessons (Teacher)', Icons.school_outlined, p.gold)),
          ],
        ),
      ],
    );
  }
}

/// Goals list with progress bars + "Create New Goal".
class GoalsSection extends StatelessWidget {
  const GoalsSection({super.key, required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Goals'),
        SurfaceCard(
          padding: const EdgeInsets.all(S.md),
          child: Column(
            children: [
              for (final goal in app.goals) ...[
                _GoalRow(goal: goal),
                if (goal != app.goals.last) const SizedBox(height: S.md),
              ],
              const SizedBox(height: S.md),
              Divider(color: p.stroke, height: 1),
              const SizedBox(height: S.sm),
              InkWell(
                borderRadius: BorderRadius.circular(R.sm),
                onTap: () => showCreateGoalSheet(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_rounded, size: 17, color: p.primary),
                      const SizedBox(width: 6),
                      Text(
                        'Create New Goal',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: p.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({required this.goal});

  final Goal goal;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: p.glacierSoft,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(_iconFor(goal.icon), size: 15, color: p.primary),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    goal.title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: p.text,
                    ),
                  ),
                  Text(
                    goal.subtitle,
                    style: TextStyle(fontSize: 11.5, color: p.muted),
                  ),
                ],
              ),
            ),
            Text(
              '${goal.current} / ${goal.target}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: goal.completed ? p.success : p.muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SlimProgressBar(value: goal.progress, color: goal.completed ? p.success : null),
      ],
    );
  }

  static IconData _iconFor(String name) {
    switch (name) {
      case 'book':
        return Icons.menu_book_rounded;
      case 'sparkle':
        return Icons.auto_awesome_rounded;
      case 'refresh':
        return Icons.refresh_rounded;
      default:
        return Icons.flag_rounded;
    }
  }
}

/// Horizontal achievement cards.
class AchievementsSection extends StatelessWidget {
  const AchievementsSection({super.key, required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final items = app.achievements;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Achievements', action: 'View All'),
        SizedBox(
          height: 132,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: S.sm),
            itemBuilder: (context, i) {
              final a = items[i];
              return Container(
                width: 150,
                padding: const EdgeInsets.all(S.md),
                decoration: BoxDecoration(
                  color: p.card,
                  borderRadius: BorderRadius.circular(R.lg),
                  border: Border.all(color: p.stroke),
                  boxShadow: p.softShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: (a.unlocked ? p.gold : p.muted).withOpacity(0.14),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        a.unlocked ? Icons.emoji_events_rounded : Icons.lock_outline_rounded,
                        size: 17,
                        color: a.unlocked ? p.gold : p.muted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      a.title,
                      maxLines: 2,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                        color: p.text,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      a.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10.5, height: 1.3, color: p.muted),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Share Progress card (glacier gradient, big Share CTA).
class ShareProgressCard extends StatelessWidget {
  const ShareProgressCard({super.key, required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return SurfaceCard(
      gradient: p.glacierGradient,
      border: false,
      padding: const EdgeInsets.all(S.lg),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: p.card,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(Icons.auto_awesome_rounded, size: 19, color: p.primary),
              ),
              const SizedBox(width: S.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mutqin',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: p.text,
                    ),
                  ),
                  Text(
                    'My Qur\'an Journey',
                    style: TextStyle(fontSize: 11.5, color: p.muted),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: S.md),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  icon: Icons.local_fire_department_rounded,
                  value: '${app.streakDays}',
                  label: 'Day Streak',
                  color: p.warning,
                ),
              ),
              Expanded(
                child: _MiniStat(
                  icon: Icons.donut_large_rounded,
                  value: '${(app.khatmahProgress * 100).round()}%',
                  label: 'Khatmah',
                  color: p.primary,
                ),
              ),
              Expanded(
                child: _MiniStat(
                  icon: Icons.menu_book_rounded,
                  value: '${app.pagesRead}',
                  label: 'Pages',
                  color: p.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: S.md),
          PrimaryButton(
            label: 'Share',
            icon: Icons.ios_share_rounded,
            height: 46,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Progress card ready to share')),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.text),
        ),
        Text(label, style: TextStyle(fontSize: 10, color: p.muted)),
      ],
    );
  }
}
