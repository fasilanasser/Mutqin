import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/surface_card.dart';
import '../../state/app_state.dart';
import '../study/study_screen.dart';
import 'create_goal_sheet.dart';

/// Progress tab — khatmah ring, weekly activity, stats and history.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final app = context.watch<AppState>();

    final weekly = [0.4, 0.7, 0.35, 0.9, 0.6, 0.25, 0.8];

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(S.page, S.md, S.page, 140),
          physics: const BouncingScrollPhysics(),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Progress',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.7,
                      color: p.text,
                    ),
                  ),
                ),
                CircleIconButton(
                  icon: Icons.ios_share_rounded,
                  size: 38,
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: S.lg),
            SurfaceCard(
              padding: const EdgeInsets.all(S.lg),
              child: Row(
                children: [
                  ProgressRing(
                    value: app.khatmahProgress,
                    size: 110,
                    strokeWidth: 10,
                    label: 'Khatmah',
                  ),
                  const SizedBox(width: S.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${app.khatmahPagesRead} / ${app.khatmahTotalPages} pages',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: p.text,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Keep going — every page counts.',
                          style: TextStyle(fontSize: 12, height: 1.4, color: p.muted),
                        ),
                        const SizedBox(height: S.md),
                        Row(
                          children: [
                            Icon(Icons.local_fire_department_rounded, size: 15, color: p.warning),
                            const SizedBox(width: 4),
                            Text(
                              '${app.streakDays} day streak',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: p.text,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: S.xl),
            const SectionHeader(title: 'This week'),
            SurfaceCard(
              padding: const EdgeInsets.all(S.md),
              child: SizedBox(
                height: 120,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(weekly.length, (i) {
                    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                    final active = i == 6;
                    return Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 500),
                            height: 90 * weekly[i],
                            margin: const EdgeInsets.symmetric(horizontal: 5),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: active
                                    ? [p.primary, p.glacier]
                                    : [p.glacier.withOpacity(0.7), p.glacier.withOpacity(0.25)],
                              ),
                              borderRadius: BorderRadius.circular(7),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            days[i],
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: active ? p.primary : p.muted,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: S.xl),
            const SectionHeader(title: 'Lifetime'),
            Row(
              children: [
                Expanded(child: _Stat(value: '${app.pagesRead}', label: 'Pages read', icon: Icons.menu_book_rounded)),
                const SizedBox(width: S.sm),
                Expanded(child: _Stat(value: '${app.hoursRecited.toStringAsFixed(1)}h', label: 'Recited', icon: Icons.timer_outlined)),
              ],
            ),
            const SizedBox(height: S.sm),
            Row(
              children: [
                Expanded(child: _Stat(value: '${app.revisionSessions}', label: 'Revisions', icon: Icons.graphic_eq_rounded)),
                const SizedBox(width: S.sm),
                Expanded(child: _Stat(value: '${app.lessonsCompleted}', label: 'Lessons', icon: Icons.school_outlined)),
              ],
            ),
            const SizedBox(height: S.xl),
            SectionHeader(
              title: 'Goals',
              action: 'New',
              onAction: () => showCreateGoalSheet(context),
            ),
            SurfaceCard(
              padding: const EdgeInsets.all(S.md),
              child: Column(
                children: [
                  for (final g in app.goals) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            g.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: p.text,
                            ),
                          ),
                        ),
                        Text(
                          '${g.current}/${g.target}',
                          style: TextStyle(fontSize: 11.5, color: p.muted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SlimProgressBar(value: g.progress),
                    if (g != app.goals.last) const SizedBox(height: S.md),
                  ],
                ],
              ),
            ),
            const SizedBox(height: S.xl),
            const SectionHeader(title: 'Recent sessions'),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(vertical: S.xs),
              child: Column(
                children: [
                  for (var i = 0; i < app.sessions.length && i < 5; i++) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: S.md, vertical: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: p.glacierSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              app.sessions[i].mode == 'Revision'
                                  ? Icons.graphic_eq_rounded
                                  : Icons.school_outlined,
                              size: 15,
                              color: p.primary,
                            ),
                          ),
                          const SizedBox(width: S.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  app.sessions[i].mode,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: p.text,
                                  ),
                                ),
                                Text(
                                  '${app.sessions[i].correct}/${app.sessions[i].total} correct',
                                  style: TextStyle(fontSize: 11, color: p.muted),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${(app.sessions[i].accuracy * 100).round()}%',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: app.sessions[i].accuracy >= 0.8 ? p.success : p.warning,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (i < app.sessions.length - 1 && i < 4)
                      Divider(height: 1, indent: 56, color: p.stroke),
                  ],
                ],
              ),
            ),
            const SizedBox(height: S.xl),
            SurfaceCard(
              padding: const EdgeInsets.all(S.md),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const StudyScreen()),
              ),
              child: Row(
                children: [
                  Icon(Icons.school_rounded, size: 18, color: p.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Continue studying',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: p.text),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 18, color: p.muted),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.icon});

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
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
          Icon(icon, size: 17, color: p.primary),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: p.text),
          ),
          Text(label, style: TextStyle(fontSize: 11, color: p.muted)),
        ],
      ),
    );
  }
}
