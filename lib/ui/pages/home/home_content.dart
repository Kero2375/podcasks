import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podcast_search/podcast_search.dart';
import 'package:podcasks/manager/download_manager.dart';
import 'package:podcasks/ui/common/episode_menu.dart';
import 'package:podcasks/ui/common/home_episode_card.dart';
import 'package:podcasks/ui/common/opml_utils.dart';
import 'package:podcasks/ui/common/recent_episode_card.dart';
import 'package:podcasks/ui/common/themes.dart';
import 'package:podcasks/ui/pages/episode_page.dart';
import 'package:podcasks/ui/pages/podcast/podcast_page.dart';
import 'package:podcasks/ui/vms/episodes_home_vm.dart';
import 'package:podcasks/ui/vms/home_vm.dart';
import 'package:podcasks/ui/vms/listening_vm.dart';
import 'package:podcasks/ui/vms/player_vm.dart';
import 'package:podcasks/utils.dart';

class HomeContentPage extends ConsumerStatefulWidget {
  const HomeContentPage({super.key});

  @override
  ConsumerState<HomeContentPage> createState() => _HomeContentPageState();
}

class _HomeContentPageState extends ConsumerState<HomeContentPage> {
  @override
  void initState() {
    super.initState();
    final homeVm = ref.read(homeViewmodel);
    final episodesVm = ref.read(episodesHomeViewmodel);
    episodesVm.refreshHomeList(homeVm);
  }

  @override
  Widget build(BuildContext context) {
    final homeVm = ref.watch(homeViewmodel);
    final episodesVm = ref.watch(episodesHomeViewmodel);
    final dm = ref.watch(downloadManager);

    ref.listen(homeViewmodel, (previous, next) {
      episodesVm.refreshHomeList(next);
    });

    final isEmpty =
        episodesVm.displayingEntries.isEmpty && episodesVm.recentReleases.isEmpty;

    return RefreshIndicator(
      onRefresh: () async {
        sync(ref);
        await Future.delayed(const Duration(seconds: 2));
      },
      child: isEmpty
          ? LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) =>
                  SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints:
                      BoxConstraints(minHeight: constraints.maxHeight + 1),
                  child: _welcomeContent(context, homeVm),
                ),
              ),
            )
          : _homeScrollView(episodesVm, dm, homeVm),
    );
  }

  void _togglePlay(PlayerViewmodel playerVm, Episode ep, Podcast pod) {
    if (playerVm.isPlaying(url: ep.contentUrl) ||
        playerVm.isLoadingTrack(ep.contentUrl)) {
      playerVm.pause();
    } else {
      playerVm.play(
        track: ep,
        pod: pod,
        seekPos: true,
      );
    }
  }

  void _openMenu(
    EpisodesHomeViewmodel episodesVm,
    HomeViewmodel homeVm,
    Episode ep,
    Podcast pod,
    Offset tapPosition,
  ) {
    final (episodeState, _) = episodesVm.getEpisodeState(ep);
    showEpisodeMenu(
      context: context,
      value: episodeState,
      vm: episodesVm,
      dm: ref.read(downloadManager),
      playerVm: ref.read(playerViewmodel),
      ep: ep,
      pd: pod,
      tapPos: tapPosition,
      homeVm: homeVm,
    );
  }

  Widget _homeScrollView(
    EpisodesHomeViewmodel episodesVm,
    DownloadManager dm,
    HomeViewmodel homeVm,
  ) {
    final playerVm = ref.watch(playerViewmodel);
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width > 900 ? 5 : width > 600 ? 3 : 2;
    final recentReleases = episodesVm.recentReleases;
    final entries = episodesVm.displayingEntries;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      controller: episodesVm.controller,
      slivers: [
        if (recentReleases.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 8, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.l10n!.newThisWeek,
                    style: textStyleHeader,
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => homeVm.setPage(Pages.listening),
                    child: Text(
                      context.l10n!.seeAll,
                      style: textStyleSmall.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 64,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                scrollDirection: Axis.horizontal,
                itemCount: recentReleases.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final (ep, pod) = recentReleases[index];
                  final isPlaying = playerVm.isPlaying(url: ep.contentUrl);
                  final isLoading = playerVm.isLoadingTrack(ep.contentUrl);
                  return RecentEpisodeCard(
                    episode: ep,
                    podcast: pod,
                    isPlaying: isPlaying,
                    isLoading: isLoading,
                    onCardTap: () async {
                      await Navigator.pushNamed(
                        context,
                        EpisodePage.route,
                        arguments: (ep, pod, true),
                      );
                      if (mounted) {
                        episodesVm.refreshHomeList(ref.read(homeViewmodel));
                        episodesVm.update();
                      }
                    },
                    onPlayTap: () => _togglePlay(playerVm, ep, pod),
                    onLongTap: (pos) =>
                        _openMenu(episodesVm, homeVm, ep, pod, pos),
                  );
                },
              ),
            ),
          ),
        ],
        if (entries.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                12,
                recentReleases.isNotEmpty ? 16 : 12,
                12,
                8,
              ),
              child: Text(
                context.l10n!.favourites,
                style: textStyleHeader,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                childAspectRatio: 0.64,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final entry = entries[index];
                  final isCurrentTrack =
                      entry.episode.contentUrl != null &&
                          playerVm.playing?.contentUrl ==
                              entry.episode.contentUrl;
                  final isPlaying =
                      playerVm.isPlaying(url: entry.episode.contentUrl);
                  final isLoading =
                      playerVm.isLoadingTrack(entry.episode.contentUrl);

                  Duration? liveRemaining;
                  double? liveProgress;
                  if (isCurrentTrack && playerVm.duration > Duration.zero) {
                    final rem = playerVm.duration - playerVm.position;
                    liveRemaining = rem > Duration.zero ? rem : Duration.zero;
                    liveProgress = playerVm.percent.clamp(0.0, 1.0);
                  }

                  return HomeEpisodeCard(
                    entry: entry,
                    isPlaying: isPlaying,
                    isLoading: isLoading,
                    liveRemaining: liveRemaining,
                    liveProgress: liveProgress,
                    onCardTap: () async {
                      await Navigator.pushNamed(
                        context,
                        PodcastPage.route,
                        arguments: entry.podcast,
                      );
                      if (mounted) {
                        episodesVm.refreshHomeList(ref.read(homeViewmodel));
                        episodesVm.update();
                      }
                    },
                    onPlayTap: () =>
                        _togglePlay(playerVm, entry.episode, entry.podcast),
                    onLongTap: (pos) => _openMenu(
                      episodesVm,
                      homeVm,
                      entry.episode,
                      entry.podcast,
                      pos,
                    ),
                  );
                },
                childCount: entries.length,
              ),
            ),
          ),
        ],
        if (episodesVm.loadingMore)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 32.0),
              child: Center(
                child: CircularProgressIndicator(
                  strokeCap: StrokeCap.round,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _welcomeContent(BuildContext context, HomeViewmodel homeVm) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(context.l10n!.welcome, style: textStyleBody),
          Text(context.l10n!.notFavouritesMessage, style: textStyleBody),
          const SizedBox(height: 8),
          Text(context.l10n!.bohEmoji, style: textStyleBody),
          const SizedBox(height: 16),
          IntrinsicWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton(
                  onPressed: () {
                    homeVm.setPage(Pages.search);
                  },
                  style: buttonStyle,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.search),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          context.l10n!.explorePodcasts,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    pickFile(context, () => sync(ref), () {
                      homeVm.syncing = true;
                      homeVm.update();
                    });
                  },
                  style: buttonStyle,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.file_download_outlined),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          context.l10n!.importOpml,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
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

Future<void> sync(WidgetRef ref) async {
  final homeVm = ref.read(homeViewmodel);
  final epVm = ref.read(episodesHomeViewmodel);
  final lstVm = ref.read(listeningViewmodel);

  homeVm.syncing = true;
  homeVm.update();
  await homeVm.syncFavourites();
  await homeVm.fetchFavourites();
  await homeVm.fetchListening();
  epVm.refreshHomeList(homeVm);
  await epVm.update();
  lstVm.initEpisodesList();
  await lstVm.update();
  homeVm.syncing = false;
  await homeVm.update();
}
