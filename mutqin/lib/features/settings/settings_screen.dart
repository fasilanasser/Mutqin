import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/mutqin_logo.dart';
import '../../core/widgets/surface_card.dart';
import '../../core/widgets/tiles.dart';
import '../../state/app_state.dart';
import '../notes/notes_screen.dart';
import '../study/study_screen.dart';

/// Settings — appearance, Mushaf, audio, sync, account, about.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final app = context.watch<AppState>();

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(S.page, S.md, S.page, 140),
          physics: const BouncingScrollPhysics(),
          children: [
            Text(
              'Settings',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.7,
                color: p.text,
              ),
            ),
            const SizedBox(height: S.lg),
            SurfaceCard(
              padding: const EdgeInsets.all(S.md),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: p.glacierGradient,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(child: MutqinLogo(size: 30)),
                  ),
                  const SizedBox(width: S.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app.displayName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: p.text,
                          ),
                        ),
                        Text(
                          app.isGuest ? 'Guest • local only' : 'Signed in • syncing',
                          style: TextStyle(fontSize: 12, color: p.muted),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: p.glacierSoft,
                      borderRadius: BorderRadius.circular(R.pill),
                    ),
                    child: Text(
                      app.isGuest ? 'Guest' : 'Synced',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: p.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: S.xl),
            const SectionHeader(title: 'Appearance'),
            SurfaceCard(
              padding: const EdgeInsets.all(S.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.text),
                  ),
                  const SizedBox(height: S.sm),
                  Row(
                    children: [
                      for (final mode in [ThemeMode.light, ThemeMode.dark, ThemeMode.system]) ...[
                        Expanded(
                          child: GestureDetector(
                            onTap: () => app.setThemeMode(mode),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: app.themeMode == mode ? p.primary : p.cardAlt,
                                borderRadius: BorderRadius.circular(R.sm),
                              ),
                              child: Text(
                                switch (mode) {
                                  ThemeMode.light => 'Light',
                                  ThemeMode.dark => 'Dark',
                                  ThemeMode.system => 'System',
                                },
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: app.themeMode == mode ? Colors.white : p.text,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: S.xl),
            const SectionHeader(title: 'Content'),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(vertical: S.xs),
              child: Column(
                children: [
                  SettingsRow(
                    icon: Icons.menu_book_rounded,
                    title: 'Mushaf',
                    subtitle: '15-line Madinah • Uthmani script',
                    onTap: () {},
                  ),
                  Divider(height: 1, indent: 60, color: p.stroke),
                  SettingsRow(
                    icon: Icons.translate_rounded,
                    title: 'Translation',
                    subtitle: 'Sahih International',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const StudyScreen()),
                    ),
                  ),
                  Divider(height: 1, indent: 60, color: p.stroke),
                  SettingsRow(
                    icon: Icons.notes_rounded,
                    title: 'Notes & bookmarks',
                    subtitle: '${app.notes.length} saved',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const NotesScreen()),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: S.xl),
            const SectionHeader(title: 'Audio & recording'),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(vertical: S.xs),
              child: Column(
                children: [
                  SettingsRow(
                    icon: Icons.headphones_rounded,
                    title: 'Default reciter',
                    subtitle: 'Mishary Alafasy',
                    onTap: () {},
                  ),
                  Divider(height: 1, indent: 60, color: p.stroke),
                  SettingsRow(
                    icon: Icons.mic_none_rounded,
                    title: 'Recording quality',
                    subtitle: 'High (44.1 kHz)',
                    onTap: () {},
                  ),
                  Divider(height: 1, indent: 60, color: p.stroke),
                  SettingsRow(
                    icon: Icons.download_rounded,
                    title: 'Downloaded audio',
                    subtitle: 'Manage offline recitations',
                    onTap: () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: S.xl),
            const SectionHeader(title: 'Sync & backup'),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(vertical: S.xs),
              child: Column(
                children: [
                  SettingsRow(
                    icon: Icons.cloud_outlined,
                    title: app.isGuest ? 'Sign in to sync' : 'Cloud sync',
                    subtitle: app.isGuest
                        ? 'Optional — your data stays on this device'
                        : 'Progress, notes and playlists backed up',
                    onTap: () {},
                  ),
                  Divider(height: 1, indent: 60, color: p.stroke),
                  SettingsRow(
                    icon: Icons.restore_rounded,
                    title: 'Reset progress',
                    subtitle: 'Clears local stats and notes',
                    accent: p.danger,
                    onTap: () => _confirmReset(context, app),
                  ),
                ],
              ),
            ),
            const SizedBox(height: S.xl),
            const SectionHeader(title: 'About'),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(vertical: S.xs),
              child: Column(
                children: [
                  const SettingsRow(
                    icon: Icons.info_outline_rounded,
                    title: 'Mutqin',
                    subtitle: 'Version 1.0.0 • Recite • Revise • Reflect',
                    showChevron: false,
                  ),
                  Divider(height: 1, indent: 60, color: p.stroke),
                  const SettingsRow(
                    icon: Icons.api_rounded,
                    title: 'Data sources',
                    subtitle: 'Quran Foundation • QAF.AI • QUL',
                    showChevron: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: S.xl),
            Center(
              child: Column(
                children: [
                  const MutqinLogo(size: 28),
                  const SizedBox(height: 8),
                  Text(
                    'Made with care for the Qur\'an',
                    style: TextStyle(fontSize: 11, color: p.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmReset(BuildContext context, AppState app) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text('This clears your local stats, goals and notes. It cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              app.resetProgress();
              Navigator.of(ctx).pop();
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
