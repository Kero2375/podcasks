import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podcasks/manager/download_manager.dart';
import 'package:podcasks/ui/common/divider.dart';
import 'package:podcasks/ui/common/episode_item.dart';
import 'package:podcasks/ui/common/opml_utils.dart';
import 'package:podcasks/ui/common/themes.dart';
import 'package:podcasks/ui/pages/home/home_content.dart';
import 'package:podcasks/ui/vms/home_vm.dart';
import 'package:podcasks/ui/vms/list_vm.dart';
import 'package:podcasks/utils.dart';
import 'package:podcasks/utils/home_episode_utils.dart';
import 'package:podcast_search/podcast_search.dart';

final chronoViewmodel = ChangeNotifierProvider((ref) => ChronoViewmodel());

class ChronoViewmodel extends ListViewmodel {}

class ChronoPage extends ConsumerStatefulWidget {
  const ChronoPage({super.key});

  @override
  ConsumerState<ChronoPage> createState() => _ChronoPageState();
}

class _ChronoPageState extends ConsumerState<ChronoPage> {
  void _initEpisodeList(ChronoViewmodel chronoVm, HomeViewmodel homeVm) {
    final favourites = homeVm.favourites;
    final list = <(Episode, Podcast)>[];

    for (Podcast p in favourites) {
      list.addAll(p.episodes.map((e) => (e, p)));
    }

    list.sort(compareEpisodePairsByDateDesc);

    chronoVm.init(list, maxItems: 30);
  }

  @override
  void initState() {
    super.initState();
    final homeVm = ref.read(homeViewmodel);
    final chronoVm = ref.read(chronoViewmodel);
    _initEpisodeList(chronoVm, homeVm);
  }

  @override
  Widget build(BuildContext context) {
    final homeVm = ref.watch(homeViewmodel);
    final chronoVm = ref.watch(chronoViewmodel);
    final dm = ref.watch(downloadManager);

    ref.listen(homeViewmodel, (previous, next) {
      _initEpisodeList(chronoVm, next);
    });

    return RefreshIndicator(
      onRefresh: () async {
        sync(ref);
        await Future.delayed(const Duration(seconds: 2));
      },
      child: (chronoVm.displayingEpisodes.isEmpty)
          ? LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) =>
                  SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: _welcomeContent(context, homeVm),
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _episodesList(chronoVm, dm)),
              ],
            ),
    );
  }

  Widget _episodesList(ChronoViewmodel chronoVm, DownloadManager dm) =>
      ListView.separated(
        physics: const ScrollPhysics(),
        scrollDirection: Axis.vertical,
        controller: chronoVm.controller,
        shrinkWrap: true,
        itemCount: chronoVm.displayingEpisodes.length,
        itemBuilder: (context, i) {
          return EpisodeItem(
            vm: chronoVm,
            dm: dm,
            episode: chronoVm.displayingEpisodes[i].$1,
            podcast: chronoVm.displayingEpisodes[i].$2,
            showImage: true,
            showDesc: false,
          );
        },
        separatorBuilder: (BuildContext context, int index) => divider(context),
      );

  Widget _welcomeContent(BuildContext context, HomeViewmodel homeVm) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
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