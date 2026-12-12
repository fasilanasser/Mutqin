import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/surface_card.dart';
import '../../data/mock/mock_quran.dart';
import '../../data/models/models.dart';
import '../../state/app_state.dart';
import '../../state/player_controller.dart';
import 'expanded_player.dart';
import 'reciter_profile_screen.dart';

/// Qur'an Play — Apple Music inspired audio library.
class QuranPlayScreen extends StatefulWidget {
  const QuranPlayScreen({super.key});

  @override
  State<QuranPlayScreen> createState() => _QuranPlayScreenState();
}

class _QuranPlayScreenState extends State<QuranPlayScreen> {
  int _tab = 0;

  static const _tabs = ['Library', 'Reciters', 'Playlists', 'Recent'];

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
                    child: Text(
                      'Qur\'an Play',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: p.text),
                    ),
                  ),
                  CircleIconButton(
                    icon: Icons.search_rounded,
                    size: 38,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: S.page),
                itemCount: _tabs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final active = i == _tab;
                  return GestureDetector(
                    onTap: () => setState(() => _tab = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? p.primary : p.card,
                        borderRadius: BorderRadius.circular(R.pill),
                        border: Border.all(color: active ? p.primary : p.stroke),
                      ),
                      child: Text(
                        _tabs[i],
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: active ? Colors.white : p.text,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: S.sm),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: const [
                  _LibraryTab(),
                  _RecitersTab(),
                  _PlaylistsTab(),
                  _RecentTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LibraryTab extends StatelessWidget {
  const _LibraryTab();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final player = context.read<PlayerController>();
    final tracks = PlayerController.tracksForReciter(MockQuran.reciters.first);

    return ListView(
      padding: const EdgeInsets.fromLTRB(S.page, 0, S.page, 120),
      physics: const BouncingScrollPhysics(),
      children: [
        SurfaceCard(
          gradient: p.glacierGradient,
          border: false,
          padding: const EdgeInsets.all(S.lg),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Continue listening',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: p.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Al-Mulk',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: p.text),
                    ),
                    Text(
                      'Mishary Alafasy',
                      style: TextStyle(fontSize: 12, color: p.muted),
                    ),
                    const SizedBox(height: S.md),
                    PrimaryButton(
                      label: 'Play',
                      icon: Icons.play_arrow_rounded,
                      expanded: false,
                      height: 44,
                      onPressed: () {
                        player.playQueue(tracks, startIndex: 1);
                        showExpandedPlayer(context);
                      },
                    ),
                  ],
                ),
              ),
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  gradient: p.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: p.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8)),
                  ],
                ),
                child: const Icon(Icons.graphic_eq_rounded, color: Colors.white, size: 36),
              ),
            ],
          ),
        ),
        const SizedBox(height: S.xl),
        const SectionHeader(title: 'Surah library'),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(vertical: S.xs),
          child: Column(
            children: [
              for (var i = 0; i < MockQuran.surahs.length; i++) ...[
                _TrackRow(
                  track: tracks[i],
                  index: i,
                  onTap: () {
                    player.playQueue(tracks, startIndex: i);
                    showExpandedPlayer(context);
                  },
                ),
                if (i < MockQuran.surahs.length - 1)
                  Divider(height: 1, indent: 60, color: p.stroke),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _RecitersTab extends StatelessWidget {
  const _RecitersTab();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(S.page, 0, S.page, 120),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: S.sm,
        crossAxisSpacing: S.sm,
        childAspectRatio: 0.92,
      ),
      itemCount: MockQuran.reciters.length,
      itemBuilder: (context, i) {
        final r = MockQuran.reciters[i];
        return GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ReciterProfileScreen(reciter: r)),
          ),
          child: Container(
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
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(r.accent).withOpacity(0.85),
                        Color(r.accent).withOpacity(0.45),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.person_rounded, color: Colors.white, size: 26),
                ),
                const Spacer(),
                Text(
                  r.name,
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: p.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(r.style, style: TextStyle(fontSize: 11, color: p.muted)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PlaylistsTab extends StatelessWidget {
  const _PlaylistsTab();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final app = context.watch<AppState>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(S.page, 0, S.page, 120),
      physics: const BouncingScrollPhysics(),
      children: [
        const SectionHeader(title: 'Your playlists'),
        for (final pl in app.playlists) ...[
          SurfaceCard(
            padding: const EdgeInsets.all(S.md),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: pl.coverAccent == 0
                          ? [p.primary, p.glacier]
                          : [p.success, p.glacier],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.queue_music_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: S.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pl.name,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.text),
                      ),
                      Text(
                        '${pl.trackIds.length} tracks',
                        style: TextStyle(fontSize: 11.5, color: p.muted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.play_circle_fill_rounded, color: p.primary, size: 30),
              ],
            ),
          ),
          const SizedBox(height: S.sm),
        ],
        const SizedBox(height: S.sm),
        SecondaryButton(
          label: 'New playlist',
          icon: Icons.add_rounded,
          onPressed: () => context.read<AppState>().addPlaylist(
                Playlist(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  name: 'Playlist ${app.playlists.length + 1}',
                  trackIds: const [],
                ),
              ),
        ),
      ],
    );
  }
}

class _RecentTab extends StatelessWidget {
  const _RecentTab();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final player = context.watch<PlayerController>();
    final recent = player.recentlyPlayed;

    if (recent.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history_rounded, size: 40, color: p.muted.withOpacity(0.5)),
            const SizedBox(height: 10),
            Text('Nothing played yet', style: TextStyle(fontSize: 13, color: p.muted)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(S.page, 0, S.page, 120),
      itemCount: recent.length,
      separatorBuilder: (_, __) => const SizedBox(height: S.sm),
      itemBuilder: (context, i) {
        final t = recent[i];
        return SurfaceCard(
          padding: const EdgeInsets.all(S.sm),
          onTap: () => player.playTrack(t),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: p.glacierSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.music_note_rounded, size: 20, color: p.primary),
              ),
              const SizedBox(width: S.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.title,
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: p.text),
                    ),
                    Text(t.subtitle, style: TextStyle(fontSize: 11.5, color: p.muted)),
                  ],
                ),
              ),
              Text(t.durationLabel, style: TextStyle(fontSize: 11, color: p.muted)),
            ],
          ),
        );
      },
    );
  }
}

class _TrackRow extends StatelessWidget {
  const _TrackRow({required this.track, required this.index, required this.onTap});

  final AudioTrack track;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: S.md, vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '${index + 1}',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.muted),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: p.text),
                  ),
                  Text(track.subtitle, style: TextStyle(fontSize: 11, color: p.muted)),
                ],
              ),
            ),
            Text(track.durationLabel, style: TextStyle(fontSize: 11, color: p.muted)),
            const SizedBox(width: 6),
            Icon(Icons.play_arrow_rounded, size: 18, color: p.primary),
          ],
        ),
      ),
    );
  }
}
