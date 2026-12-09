import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podcast_search/podcast_search.dart';
import 'package:podcasks/ui/vms/home_vm.dart';
import 'package:podcasks/ui/vms/list_vm.dart';
import 'package:podcasks/ui/vms/player_vm.dart';
import 'package:podcasks/utils/home_episode_utils.dart';

export 'package:podcasks/utils/home_episode_utils.dart'
    show HomeCardStatus, HomePodcastEntry;

final episodesHomeViewmodel = ChangeNotifierProvider(
  (ref) => EpisodesHomeViewmodel(
    getActiveEpisode: () {
      final player = ref.read(playerViewmodel);
      final ep = player.playing;
      if (ep == null) return null;
      final isActive =
          player.isPlaying() || player.isLoadingTrack(ep.contentUrl);
      return isActive ? ep : null;
    },
  ),
);

class EpisodesHomeViewmodel extends ListViewmodel {
  final Episode? Function()? _getActiveEpisode;

  EpisodesHomeViewmodel({
    super.historyRepo,
    super.queueRepo,
    Episode? Function()? getActiveEpisode,
  }) : _getActiveEpisode = getActiveEpisode;

  List<HomePodcastEntry> _homeEntries = [];
  List<HomePodcastEntry> get homeEntries => _homeEntries;

  List<HomePodcastEntry> get displayingEntries =>
      _homeEntries.take(displayingEpisodes.length).toList();

  List<(Episode, Podcast)> _recentReleases = [];
  List<(Episode, Podcast)> get recentReleases => _recentReleases;

  void refreshFromFavourites(
    List<Podcast> favourites, {
    Episode? activeEpisode,
  }) {
    final effectiveActive = activeEpisode ?? _getActiveEpisode?.call();
    _homeEntries = buildHomeEntries(
      favourites,
      historyRepo.getTrackInfo,
      activeEpisode: effectiveActive,
    );
    _recentReleases = buildRecentReleases(
      favourites,
      historyRepo.getTrackInfo,
    );

    super.init(
      _homeEntries.map((e) => (e.episode, e.podcast)).toList(),
      maxItems: 30,
    );
  }

  @override
  void refreshHomeList(HomeViewmodel homeVm) {
    refreshFromFavourites(homeVm.favourites);
  }

  Podcast? tempPodcast;

  initPodcast(Podcast? podcast, {int? maxItems}) async {
    if (podcast == null) return;
    loading();
    tempPodcast = podcast;
    final episodes = tempPodcast?.episodes.map((e) => (e, podcast)).toList();
    await super.init(episodes, maxItems: maxItems);
    success();
  }

  @override
  List<(Episode, Podcast)>? get episodes {
    final raw = super.episodes;
    if (raw == null) return null;
    if (tempPodcast == null) return raw;
    return raw.where((e) => e.$2.url == tempPodcast?.url).toList();
  }

  showListening(HomeViewmodel homeVm) async {
    tempPodcast = null;
    await super.init(episodes, maxItems: 30);
    notifyListeners();
  }
}
