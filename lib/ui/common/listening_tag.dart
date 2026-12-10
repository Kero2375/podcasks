import 'package:flutter/material.dart';
import 'package:podcast_search/podcast_search.dart';
import 'package:podcasks/ui/common/themes.dart';
import 'package:podcasks/ui/vms/list_vm.dart';
import 'package:podcasks/utils.dart';

class ListeningTag extends StatelessWidget {
  final Episode? ep;
  final EpisodeState episodeState;
  final EdgeInsets padding;
  final bool playing;
  final Duration? remaining;

  const ListeningTag({
    super.key,
    required this.ep,
    required this.episodeState,
    this.padding = const EdgeInsets.all(0),
    this.playing = false,
    this.remaining,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (playing) {
      return ListeningTagBadge(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        icon: Icons.headphones,
        text: remaining != null && remaining!.inSeconds > 0
            ? "-${parseRemainingTime(remaining!)}"
            : context.l10n!.playing,
        padding: padding,
      );
    } else if (episodeState == EpisodeState.finished) {
      return ListeningTagBadge(
        backgroundColor: colorScheme.secondaryContainer.withAlpha(240),
        foregroundColor: colorScheme.onSecondaryContainer,
        icon: Icons.check_rounded,
        text: context.l10n!.finished,
        padding: padding,
      );
    } else if (episodeState case EpisodeState.started) {
      return ListeningTagBadge(
        backgroundColor: colorScheme.primaryContainer.withAlpha(240),
        foregroundColor: colorScheme.onPrimaryContainer,
        icon: Icons.hourglass_empty_rounded,
        text: remaining != null && remaining!.inSeconds > 0
            ? "-${parseRemainingTime(remaining!)}"
            : context.l10n!.inProgress,
        padding: padding,
      );
    }
    return const SizedBox.shrink();
  }
}

class ListeningTagBadge extends StatelessWidget {
  final Color backgroundColor;
  final Color foregroundColor;
  final String text;
  final IconData icon;
  final EdgeInsets padding;

  const ListeningTagBadge({
    super.key,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.text,
    required this.icon,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: foregroundColor),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textStyleSmall.copyWith(
                  height: 1.5,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: foregroundColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
