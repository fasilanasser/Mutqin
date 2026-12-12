import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/palette.dart';
import '../../core/widgets/buttons.dart';
import '../../data/models/models.dart';
import '../../state/player_controller.dart';
import 'expanded_player.dart';

/// Reciter profile — bio, surah library, play-all.
class ReciterProfileScreen extends StatelessWidget {
  const ReciterProfileScreen({super.key, required this.reciter});

  final Reciter reciter;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final player = context.read<PlayerController>();
    final tracks = PlayerController.tracksForReciter(reciter);

    return Scaffold(
      backgroundColor: p.bg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: p.bg,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleIconButton(
                icon: Icons.arrow_back_ios_new_rounded,
                size: 36,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(reciter.accent).withOpacity(0.85),
                      Color(reciter.accent).withOpacity(0.35),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(S.page, 60, S.page, S.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          reciter.nameArabic,
                          style: const TextStyle(
                            fontSize: 26,
                            color: Colors.white,
                            fontFamily: 'UthmanicHafs',
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          reciter.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${reciter.style} • ${tracks.length} surahs',
                          style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.85)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(S.page, S.md, S.page, S.sm),
              child: Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'Play all',
                      icon: Icons.play_arrow_rounded,
                      onPressed: () {
                        player.playQueue(tracks);
                        showExpandedPlayer(context);
                      },
                    ),
                  ),
                  const SizedBox(width: S.sm),
                  CircleIconButton(
                    icon: Icons.shuffle_rounded,
                    size: 50,
                    onPressed: () {
                      player.playQueue(tracks, startIndex: tracks.length ~/ 2);
                      showExpandedPlayer(context);
                    },
                  ),
                ],
              ),
            ),
          ),
          SliverList.separated(
            itemCount: tracks.length,
            separatorBuilder: (_, __) => Divider(height: 1, indent: 60, color: p.stroke),
            itemBuilder: (context, i) {
              final t = tracks[i];
              return ListTile(
                onTap: () {
                  player.playQueue(tracks, startIndex: i);
                  showExpandedPlayer(context);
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
                    '${i + 1}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.primary),
                  ),
                ),
                title: Text(
                  t.title,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.text),
                ),
                subtitle: Text(t.subtitle, style: TextStyle(fontSize: 11.5, color: p.muted)),
                trailing: Text(t.durationLabel, style: TextStyle(fontSize: 11, color: p.muted)),
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }
}
