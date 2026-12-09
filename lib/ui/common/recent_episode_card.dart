import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:podcast_search/podcast_search.dart';
import 'package:podcasks/ui/common/themes.dart';
import 'package:podcasks/utils.dart';

class RecentEpisodeCard extends StatefulWidget {
  const RecentEpisodeCard({
    super.key,
    required this.episode,
    required this.podcast,
    required this.onCardTap,
    required this.onPlayTap,
    required this.onLongTap,
    this.isPlaying = false,
    this.isLoading = false,
  });

  final Episode episode;
  final Podcast podcast;
  final VoidCallback onCardTap;
  final VoidCallback onPlayTap;
  final void Function(Offset) onLongTap;
  final bool isPlaying;
  final bool isLoading;

  @override
  State<RecentEpisodeCard> createState() => _RecentEpisodeCardState();
}

class _RecentEpisodeCardState extends State<RecentEpisodeCard> {
  Offset _tapPos = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final pubDate = widget.episode.publicationDate;

    return SizedBox(
      width: 276,
      child: Card(
        margin: EdgeInsets.zero,
        color: colorScheme.onPrimary,
        clipBehavior: Clip.hardEdge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(6),
        ),
        child: InkWell(
          onTap: widget.onCardTap,
          onTapDown: (details) =>
              setState(() => _tapPos = details.globalPosition),
          onLongPress: () => widget.onLongTap(_tapPos),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: widget.podcast.image != null
                    ? CachedNetworkImage(
                  imageUrl: widget.podcast.image!,
                  fit: BoxFit.cover,
                )
                    : Container(
                  color: colorScheme.surfaceContainerHighest,
                  child: Icon(
                    Icons.podcasts,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.calendar_today, color: colorScheme.onSurface.withAlpha(127), size: 12),
                          const SizedBox(width: 8),
                          if (pubDate != null)
                            Text(
                              pubDate.toTimeAgo(),
                              maxLines: 1,
                              style: textStyleSmallGray(context)
                                  .copyWith(fontSize: 11),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.episode.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textStyleBody.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 34,
                height: 64,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(34, 34),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    backgroundColor: widget.isPlaying || widget.isLoading
                        ? colorScheme.primary
                        : colorScheme.primaryContainer,
                    foregroundColor: widget.isPlaying || widget.isLoading
                        ? colorScheme.onPrimary
                        : colorScheme.onPrimaryContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(0),
                    ),
                  ),
                  onPressed: widget.onPlayTap,
                  child: widget.isLoading
                      ? SizedBox(
                          width: 14,
                          height: 14,
                          child: Padding(
                            padding: const EdgeInsets.all(2.0),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              strokeCap: StrokeCap.round,
                              color: colorScheme.onPrimary,
                            ),
                          ),
                        )
                      : Icon(
                          widget.isPlaying ? Icons.pause : Icons.play_arrow,
                          size: 18,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
