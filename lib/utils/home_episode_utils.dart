import 'package:podcast_search/podcast_search.dart';
import 'package:podcasks/repository/history_repo.dart';

typedef TrackInfoLookup = TrackInfo? Function(Episode episode);

const int defaultRecentDaysWindow = 7;
const int defaultRecentMaxItems = 15;

enum HomeCardStatus {
  ongoing,
  upNext,
  caughtUp,
}

class HomePodcastEntry {
  final Podcast podcast;
  final Episode episode;
  final HomeCardStatus status;
  final int episodeNumber;
  final int totalEpisodes;
  final Duration? remaining;
  final Duration? totalDuration;
  final DateTime? lastPlayedAt;
  final DateTime? latestReleaseDate;

  const HomePodcastEntry({
    required this.podcast,
    required this.episode,
    required this.status,
    required this.episodeNumber,
    required this.totalEpisodes,
    this.remaining,
    this.totalDuration,
    this.lastPlayedAt,
    this.latestReleaseDate,
  });

  Duration? get effectiveDuration {
    if (totalDuration != null && totalDuration!.inSeconds > 0) {
      return totalDuration;
    }
    if (episode.duration != null && episode.duration!.inSeconds > 0) {
      return episode.duration;
    }
    return null;
  }

  double? get progress {
    if (status != HomeCardStatus.ongoing) return null;
    final total = effectiveDuration;
    if (total == null || total.inSeconds <= 0 || remaining == null) {
      return null;
    }
    final elapsed = total.inSeconds - remaining!.inSeconds;
    return (elapsed / total.inSeconds).clamp(0.0, 1.0);
  }
}

/// Null-safe descending comparator for nullable [DateTime] values (nulls last).
int compareNullableDatesDesc(DateTime? a, DateTime? b) {
  if (a == null && b == null) return 0;
  if (a == null) return 1;
  if (b == null) return -1;
  return b.compareTo(a);
}

/// Comparator for sorting podcasts by their newest episode's publication date descending.
int comparePodcastsByLatestEpisode(Podcast a, Podcast b) =>
    compareNullableDatesDesc(
      a.episodes.firstOrNull?.publicationDate,
      b.episodes.firstOrNull?.publicationDate,
    );

/// Comparator for sorting `(Episode, Podcast)` pairs by episode publication date descending.
int compareEpisodePairsByDateDesc((Episode, Podcast) a, (Episode, Podcast) b) =>
    compareNullableDatesDesc(a.$1.publicationDate, b.$1.publicationDate);

/// Returns [episodes] sorted chronologically oldest -> newest.
/// Reverses feed order first so feeds without publicationDate still sort oldest -> newest.
List<Episode> sortEpisodesChronologically(List<Episode> episodes) {
  final indexed = episodes.reversed.toList().asMap().entries.toList()
    ..sort((a, b) {
      final dateA = a.value.publicationDate;
      final dateB = b.value.publicationDate;
      if (dateA != null && dateB != null) {
        final cmp = dateA.compareTo(dateB);
        if (cmp != 0) return cmp;
      } else if (dateA != null) {
        return 1;
      } else if (dateB != null) {
        return -1;
      }
      return a.key.compareTo(b.key);
    });
  return indexed.map((e) => e.value).toList();
}

/// Checks whether two [Episode] instances represent the same episode.
bool episodesMatch(Episode a, Episode b) {
  if (a.contentUrl != null &&
      a.contentUrl!.isNotEmpty &&
      a.contentUrl == b.contentUrl) {
    return true;
  }
  if (a.guid.isNotEmpty && a.guid == b.guid) {
    return true;
  }
  return a.title.isNotEmpty && a.title == b.title;
}

/// Resolves which episode to display for [podcast] on the homepage grid:
/// 0. Currently active/playing episode in the player (if it belongs to [podcast]).
/// 1. Most recently played ongoing episode (if any).
/// 2. Chronologically next episode after the latest finished episode.
/// 3. Caught up (showing newest episode) if the newest episode is finished.
/// 4. Newest episode (upNext) if the user has no listening history yet.
HomePodcastEntry? resolveHomePodcastEntry(
  Podcast podcast,
  TrackInfoLookup getTrackInfo, {
  Episode? activeEpisode,
  DateTime? activeAt,
}) {
  if (podcast.episodes.isEmpty) return null;

  final sortedEpisodes = sortEpisodesChronologically(podcast.episodes);

  DateTime? latestReleaseDate;
  for (final ep in sortedEpisodes) {
    final d = ep.publicationDate;
    if (d != null &&
        (latestReleaseDate == null || d.isAfter(latestReleaseDate))) {
      latestReleaseDate = d;
    }
  }

  // 0. Currently active/playing episode takes immediate priority
  if (activeEpisode != null) {
    final activeIndex =
        sortedEpisodes.indexWhere((ep) => episodesMatch(ep, activeEpisode));
    if (activeIndex != -1) {
      final ep = sortedEpisodes[activeIndex];
      final info = getTrackInfo(ep);
      final remaining = (info != null && !info.finished && info.remaining.inSeconds > 0)
          ? info.remaining
          : ep.duration;
      final totalDuration = (info != null && info.total.inSeconds > 0)
          ? info.total
          : ep.duration;
      return HomePodcastEntry(
        podcast: podcast,
        episode: ep,
        status: HomeCardStatus.ongoing,
        episodeNumber: activeIndex + 1,
        totalEpisodes: sortedEpisodes.length,
        remaining: remaining,
        totalDuration: totalDuration,
        lastPlayedAt: activeAt ?? DateTime.now(),
        latestReleaseDate: latestReleaseDate,
      );
    }
  }

  int latestFinishedIndex = -1;
  int? bestOngoingIndex;
  TrackInfo? bestOngoingInfo;

  for (int i = 0; i < sortedEpisodes.length; i++) {
    final ep = sortedEpisodes[i];
    final info = getTrackInfo(ep);
    if (info == null) continue;

    if (info.finished) {
      latestFinishedIndex = i;
    } else if (info.remaining.inSeconds > 0) {
      final isNewerInteraction = bestOngoingInfo == null ||
          info.lastPlayed.isAfter(bestOngoingInfo.lastPlayed) ||
          (info.lastPlayed.isAtSameMomentAs(bestOngoingInfo.lastPlayed) &&
              i > bestOngoingIndex!);
      if (isNewerInteraction) {
        bestOngoingIndex = i;
        bestOngoingInfo = info;
      }
    }
  }

  // 1. Ongoing episode (most recently played)
  if (bestOngoingIndex != null && bestOngoingInfo != null) {
    final ep = sortedEpisodes[bestOngoingIndex];
    return HomePodcastEntry(
      podcast: podcast,
      episode: ep,
      status: HomeCardStatus.ongoing,
      episodeNumber: bestOngoingIndex + 1,
      totalEpisodes: sortedEpisodes.length,
      remaining: bestOngoingInfo.remaining,
      totalDuration: bestOngoingInfo.total.inSeconds > 0
          ? bestOngoingInfo.total
          : ep.duration,
      lastPlayedAt: bestOngoingInfo.lastPlayed,
      latestReleaseDate: latestReleaseDate,
    );
  }

  // 2. User has finished at least one episode
  if (latestFinishedIndex >= 0) {
    if (latestFinishedIndex + 1 < sortedEpisodes.length) {
      final nextEp = sortedEpisodes[latestFinishedIndex + 1];
      return HomePodcastEntry(
        podcast: podcast,
        episode: nextEp,
        status: HomeCardStatus.upNext,
        episodeNumber: latestFinishedIndex + 2,
        totalEpisodes: sortedEpisodes.length,
        totalDuration: nextEp.duration,
        latestReleaseDate: latestReleaseDate,
      );
    }

    // Finished the newest episode -> caught up
    final lastEp = sortedEpisodes.last;
    return HomePodcastEntry(
      podcast: podcast,
      episode: lastEp,
      status: HomeCardStatus.caughtUp,
      episodeNumber: sortedEpisodes.length,
      totalEpisodes: sortedEpisodes.length,
      totalDuration: lastEp.duration,
      latestReleaseDate: latestReleaseDate,
    );
  }

  // 3. No listening history yet -> default to newest episode
  final newestEp = sortedEpisodes.last;
  return HomePodcastEntry(
    podcast: podcast,
    episode: newestEp,
    status: HomeCardStatus.upNext,
    episodeNumber: sortedEpisodes.length,
    totalEpisodes: sortedEpisodes.length,
    totalDuration: newestEp.duration,
    latestReleaseDate: latestReleaseDate,
  );
}

/// Orders grid entries: Ongoing (most recently played) -> Up Next (newest release) -> Caught Up.
int compareHomeEntries(HomePodcastEntry a, HomePodcastEntry b) {
  final statusCmp = a.status.index.compareTo(b.status.index);
  if (statusCmp != 0) return statusCmp;

  if (a.status == HomeCardStatus.ongoing) {
    final playedCmp = compareNullableDatesDesc(a.lastPlayedAt, b.lastPlayedAt);
    if (playedCmp != 0) return playedCmp;
  }

  return compareNullableDatesDesc(
    a.latestReleaseDate ?? a.episode.publicationDate,
    b.latestReleaseDate ?? b.episode.publicationDate,
  );
}

/// Resolves and sorts homepage grid entries for all followed [favourites].
List<HomePodcastEntry> buildHomeEntries(
  List<Podcast> favourites,
  TrackInfoLookup getTrackInfo, {
  Episode? activeEpisode,
  DateTime? activeAt,
}) {
  final entries = <HomePodcastEntry>[];
  for (final p in favourites) {
    final entry = resolveHomePodcastEntry(
      p,
      getTrackInfo,
      activeEpisode: activeEpisode,
      activeAt: activeAt,
    );
    if (entry != null) {
      entries.add(entry);
    }
  }
  entries.sort(compareHomeEntries);
  return entries;
}

/// Collects unfinished episodes published within [daysWindow] days across [favourites],
/// sorted newest-first and capped at [maxItems].
List<(Episode, Podcast)> buildRecentReleases(
  List<Podcast> favourites,
  TrackInfoLookup getTrackInfo, {
  int daysWindow = defaultRecentDaysWindow,
  int maxItems = defaultRecentMaxItems,
}) {
  final now = DateTime.now();
  final cutoff = DateTime(now.year, now.month, now.day - (now.weekday - DateTime.monday) % 7);
  final recent = <(Episode, Podcast)>[];

  for (final p in favourites) {
    for (final ep in p.episodes) {
      final pubDate = ep.publicationDate;
      if (pubDate == null || !pubDate.isAfter(cutoff)) continue;
      final info = getTrackInfo(ep);
      if (info != null && info.finished) continue;
      recent.add((ep, p));
    }
  }

  recent.sort(compareEpisodePairsByDateDesc);
  return recent.take(maxItems).toList();
}
