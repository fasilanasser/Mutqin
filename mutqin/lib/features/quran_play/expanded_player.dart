import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/waveform.dart';
import '../../state/player_controller.dart';

Future<void> showExpandedPlayer(BuildContext context) {
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (_, __, ___) => const ExpandedPlayer(),
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(curved),
          child: child,
        );
      },
    ),
  );
}

/// Full-screen player with queue, favourites and playback controls.
class ExpandedPlayer extends StatefulWidget {
  const ExpandedPlayer({super.key});

  @override
  State<ExpandedPlayer> createState() => _ExpandedPlayerState();
}

class _ExpandedPlayerState extends State<ExpandedPlayer> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final player = context.watch<PlayerController>();
    final track = player.current;

    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        children: [
          Positioned(
            top: -120,
            left: -80,
            right: -80,
            height: 420,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [p.glacier.withOpacity(p.isDark ? 0.24 : 0.7), p.bg.withOpacity(0)],
                  radius: 0.9,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(S.md, S.xs, S.md, 0),
                  child: Row(
                    children: [
                      CircleIconButton(
                        icon: Icons.keyboard_arrow_down_rounded,
                        size: 38,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      const Spacer(),
                      Text(
                        'Now Playing',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.muted),
                      ),
                      const Spacer(),
                      CircleIconButton(
                        icon: Icons.more_horiz_rounded,
                        size: 38,
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: S.lg),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: S.xxl),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [p.primary, p.glacier],
                        ),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: p.primary.withOpacity(0.28),
                            blurRadius: 40,
                            offset: const Offset(0, 18),
                            spreadRadius: -10,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(Icons.graphic_eq_rounded, color: Colors.white, size: 72),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: S.xl),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: S.xl),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              track?.title ?? 'Nothing playing',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                                color: p.text,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              track?.subtitle ?? '—',
                              style: TextStyle(fontSize: 13, color: p.muted),
                            ),
                          ],
                        ),
                      ),
                      if (track != null)
                        IconButton(
                          onPressed: () => player.toggleFavorite(track),
                          icon: Icon(
                            player.isFavorite(track)
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: player.isFavorite(track) ? p.danger : p.muted,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: S.md),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: S.xl),
                  child: Waveform(
                    bars: 48,
                    height: 44,
                    playing: player.isPlaying,
                    progress: player.progress,
                    seed: 21,
                  ),
                ),
                const SizedBox(height: S.sm),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: S.xl),
                  child: Slider(
                    value: player.progress.clamp(0.0, 1.0),
                    onChanged: (v) => player.seek(
                      Duration(milliseconds: (player.duration.inMilliseconds * v).round()),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: S.xl),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(player.engine.positionLabel, style: TextStyle(fontSize: 11, color: p.muted)),
                      Text(player.engine.durationLabel, style: TextStyle(fontSize: 11, color: p.muted)),
                    ],
                  ),
                ),
                const SizedBox(height: S.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () => player.skipBackward(10),
                      icon: Icon(Icons.replay_10_rounded, size: 26, color: p.text),
                    ),
                    const SizedBox(width: S.md),
                    IconButton(
                      onPressed: player.previous,
                      icon: Icon(Icons.skip_previous_rounded, size: 34, color: p.text),
                    ),
                    const SizedBox(width: S.sm),
                    GestureDetector(
                      onTap: player.togglePlay,
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          gradient: p.primaryGradient,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: p.primary.withOpacity(0.35),
                              blurRadius: 22,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Icon(
                          player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 34,
                        ),
                      ),
                    ),
                    const SizedBox(width: S.sm),
                    IconButton(
                      onPressed: player.next,
                      icon: Icon(Icons.skip_next_rounded, size: 34, color: p.text),
                    ),
                    const SizedBox(width: S.md),
                    IconButton(
                      onPressed: () => player.skipForward(10),
                      icon: Icon(Icons.forward_10_rounded, size: 26, color: p.text),
                    ),
                  ],
                ),
                const SizedBox(height: S.md),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: S.md),
                    decoration: BoxDecoration(
                      color: p.card,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(R.xxl)),
                      border: Border.all(color: p.stroke),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(S.md, S.sm, S.md, 0),
                          child: Row(
                            children: [
                              for (var i = 0; i < 2; i++) ...[
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => setState(() => _tab = i),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: _tab == i ? p.primary : Colors.transparent,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        i == 0 ? 'Up Next' : 'Lyrics',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: _tab == i ? p.primary : p.muted,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Expanded(
                          child: _tab == 0
                              ? ListView.builder(
                                  padding: const EdgeInsets.symmetric(vertical: S.xs),
                                  itemCount: player.queue.length,
                                  itemBuilder: (context, i) {
                                    final t = player.queue[i];
                                    final active = i == player.index;
                                    return ListTile(
                                      dense: true,
                                      onTap: () => player.playQueue(player.queue, startIndex: i),
                                      leading: Icon(
                                        active ? Icons.graphic_eq_rounded : Icons.play_arrow_rounded,
                                        size: 18,
                                        color: active ? p.primary : p.muted,
                                      ),
                                      title: Text(
                                        t.title,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                                          color: active ? p.primary : p.text,
                                        ),
                                      ),
                                      subtitle: Text(
                                        t.subtitle,
                                        style: TextStyle(fontSize: 11, color: p.muted),
                                      ),
                                      trailing: Text(
                                        t.durationLabel,
                                        style: TextStyle(fontSize: 11, color: p.muted),
                                      ),
                                    );
                                  },
                                )
                              : Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(S.lg),
                                    child: Text(
                                      'Ayah-by-ayah text appears here while playing.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 12.5, color: p.muted),
                                    ),
                                  ),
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
      ),
    );
  }
}
