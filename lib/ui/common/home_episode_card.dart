import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:podcasks/ui/common/themes.dart';
import 'package:podcasks/utils.dart';
import 'package:podcasks/utils/home_episode_utils.dart';

class HomeEpisodeCard extends StatefulWidget {
  const HomeEpisodeCard({
    super.key,
    required this.entry,
    required this.onPlayTap,
    required this.onCardTap,
    required this.onLongTap,
    this.isPlaying = false,
    this.isLoading = false,
    this.liveRemaining,
    this.liveProgress,
  });

  final HomePodcastEntry entry;
  final VoidCallback onPlayTap;
  final VoidCallback onCardTap;
  final void Function(Offset) onLongTap;
  final bool isPlaying;
  final bool isLoading;
  final Duration? liveRemaining;
  final double? liveProgress;

  @override
  State<HomeEpisodeCard> createState() => _HomeEpisodeCardState();
}

class _HomeEpisodeCardState extends State<HomeEpisodeCard> {
  Offset _tapPos = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final entry = widget.entry;
    final isActive = widget.isPlaying || widget.isLoading;
    final isCaughtUp =
        entry.status == HomeCardStatus.caughtUp && !isActive;
    final effectiveRemaining = widget.liveRemaining ?? entry.remaining;
    final effectiveProgress = widget.liveProgress ?? entry.progress;
    final isOngoing = entry.status == HomeCardStatus.ongoing ||
        (isActive && effectiveProgress != null);

    String? durationLabel;
    if (isOngoing &&
        effectiveRemaining != null &&
        effectiveRemaining.inSeconds > 0) {
      durationLabel = '-${parseRemainingTime(effectiveRemaining)}';
    } else {
      durationLabel = entry.effectiveDuration?.toEnlapsed();
    }

    return Card(
      margin: EdgeInsets.zero,
      color: colorScheme.onPrimary,
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        onTap: widget.onCardTap,
        onTapDown: (details) =>
            setState(() => _tapPos = details.globalPosition),
        onLongPress: () => widget.onLongTap(_tapPos),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Opacity(
                        opacity: isCaughtUp ? 0.5 : 1.0,
                        child: entry.podcast.image != null
                            ? CachedNetworkImage(
                                imageUrl: entry.podcast.image!,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                color: colorScheme.surfaceContainerHighest,
                                child: Icon(
                                  Icons.podcasts,
                                  size: 40,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                      ),
                      Positioned(
                        top: 6,
                        left: 6,
                        right: 6,
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: _StatusPill(
                            status: entry.status,
                            isPlaying: isActive,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: isCaughtUp
                    ? _CaughtUpBody(podcastTitle: entry.podcast.title ?? '')
                    : _ActiveEpisodeBody(
                        entry: entry,
                        isPlaying: widget.isPlaying,
                        isLoading: widget.isLoading,
                        durationLabel: durationLabel,
                        onPlayTap: widget.onPlayTap,
                        effectiveProgress: effectiveProgress,
                        isCaughtUp: isCaughtUp,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.status,
    required this.isPlaying,
  });

  final HomeCardStatus status;
  final bool isPlaying;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = context.l10n!;

    final Color bg;
    final Color fg;
    final IconData icon;
    final String label;

    if (isPlaying) {
      bg = colorScheme.primary;
      fg = colorScheme.onPrimary;
      icon = Icons.graphic_eq;
      label = l10n.playing;
    } else {
      switch (status) {
        case HomeCardStatus.ongoing:
          bg = colorScheme.primaryContainer.withAlpha(240);
          fg = colorScheme.onPrimaryContainer;
          icon = Icons.timelapse_rounded;
          label = l10n.inProgress;
        case HomeCardStatus.upNext:
          bg = Colors.black.withAlpha(175);
          fg = Colors.white;
          icon = Icons.skip_next_rounded;
          label = l10n.upNext;
        case HomeCardStatus.caughtUp:
          bg = colorScheme.surfaceContainerHighest.withAlpha(235);
          fg = colorScheme.onSurfaceVariant;
          icon = Icons.check_rounded;
          label = l10n.caughtUp;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyleSmall.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CaughtUpBody extends StatelessWidget {
  const _CaughtUpBody({required this.podcastTitle});

  final String podcastTitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Icon(
          Icons.verified_rounded,
          size: 18,
          color: Theme.of(context).colorScheme.secondary.withAlpha(240),
        ),
        const SizedBox(width: 8),
        Text(
          podcastTitle,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: textStyleBody,
        ),
      ],
    );
  }
}

class _ActiveEpisodeBody extends StatelessWidget {
  const _ActiveEpisodeBody({
    required this.entry,
    required this.isPlaying,
    required this.isLoading,
    required this.durationLabel,
    required this.onPlayTap,
    required this.effectiveProgress,
    required this.isCaughtUp,
  });

  final HomePodcastEntry entry;
  final bool isPlaying;
  final bool isLoading;
  final String? durationLabel;
  final VoidCallback onPlayTap;
  final double? effectiveProgress;
  final bool isCaughtUp;

  @override
  Widget build(BuildContext context) {
    final pubDate = entry.episode.publicationDate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          entry.episode.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textStyleBody.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
        if (effectiveProgress != null && !isCaughtUp)
          LinearProgressIndicator(
            value: effectiveProgress,
            minHeight: 4,
            borderRadius: BorderRadius.circular(20),
            backgroundColor: Colors.black38,
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).colorScheme.primary,
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '#${entry.episodeNumber}/${entry.totalEpisodes}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyleSmallGray(context).copyWith(fontSize: 11),
                  ),
                  if (pubDate != null)
                    Text(
                      pubDate.toTimeAgo(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textStyleSmallGray(context).copyWith(fontSize: 11),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            SizedBox(
              height: 28,
              child: durationLabel != null
                  ? FilledButton.icon(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.fromLTRB(4, 0, 8, 0),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: onPlayTap,
                      icon: isLoading
                          ? SizedBox(
                              width: 14,
                              height: 14,
                              child: Padding(
                                padding: const EdgeInsets.all(2.0),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  strokeCap: StrokeCap.round,
                                  color: Theme.of(context).colorScheme.onPrimary,
                                ),
                              ),
                            )
                          : Icon(
                              isPlaying ? Icons.pause : Icons.play_arrow,
                              size: 16,
                            ),
                      label: Text(
                        durationLabel!,
                        style: textStyleSmall.copyWith(fontSize: 11),
                      ),
                    )
                  : FilledButton(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(32, 28),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: onPlayTap,
                      child: isLoading
                          ? SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                strokeCap: StrokeCap.round,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            )
                          : Icon(
                              isPlaying ? Icons.pause : Icons.play_arrow,
                              size: 16,
                            ),
                    ),
            ),
          ],
        ),
      ],
    );
  }
}
