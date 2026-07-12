import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:radio_app/core/theme/app_theme.dart';
import 'package:radio_app/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:radio_app/features/player/presentation/controllers/player_controller.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerControllerProvider);
    final playerController = ref.read(playerControllerProvider.notifier);

    final station = playerState.currentStation;

    if (station == null) {
      return const SizedBox.shrink();
    }

    final favoritesAsync = ref.watch(favoritesControllerProvider);
    final favoriteStations = favoritesAsync.value ?? [];

    final isFavorite = favoriteStations.any(
      (favorite) => favorite.id == station.id,
    );

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: AppTheme.primary.withOpacity(0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.26),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
     child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (playerState.errorMessage != null && !playerState.isPlaying) ...[
            Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.orangeAccent,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    playerState.errorMessage!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.orangeAccent,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],

          Row(
            children: [
              _MiniPlayerStationLogo(
                imageUrl: station.favicon,
                isLoading: playerState.isLoading,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      playerState.isLoading
                          ? 'Connecting...'
                          : playerState.isPlaying
                              ? 'Live now'
                              : 'Paused',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed:
                    playerState.hasPrevious ? playerController.playPrevious : null,
                icon: Icon(
                  Icons.skip_previous_rounded,
                  size: 32,
                  color: playerState.hasPrevious
                      ? AppTheme.textPrimary
                      : AppTheme.textSecondary.withOpacity(0.35),
                ),
              ),

              const SizedBox(width: 4),

              IconButton(
                onPressed: playerController.togglePlayPause,
                icon: Icon(
                  playerState.isPlaying
                      ? Icons.pause_circle_filled_rounded
                      : Icons.play_circle_fill_rounded,
                  color: AppTheme.primaryLight,
                  size: 48,
                ),
              ),

              const SizedBox(width: 4),

              IconButton(
                onPressed: playerState.hasNext ? playerController.playNext : null,
                icon: Icon(
                  Icons.skip_next_rounded,
                  size: 32,
                  color: playerState.hasNext
                      ? AppTheme.textPrimary
                      : AppTheme.textSecondary.withOpacity(0.35),
                ),
              ),

              const SizedBox(width: 4),

              IconButton(
                onPressed: () {
                  ref
                      .read(favoritesControllerProvider.notifier)
                      .toggleFavorite(station);
                },
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFavorite ? Colors.pinkAccent : AppTheme.textSecondary,
                  size: 28,
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          Row(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: playerController.decreaseVolume,
                icon: const Icon(
                  Icons.volume_down_rounded,
                  size: 22,
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 12,
                    ),
                  ),
                  child: Slider(
                    value: playerState.volume,
                    min: 0,
                    max: 1,
                    divisions: 10,
                    onChanged: playerController.setVolume,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: playerController.increaseVolume,
                icon: const Icon(
                  Icons.volume_up_rounded,
                  size: 22,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniPlayerStationLogo extends StatelessWidget {
  final String imageUrl;
  final bool isLoading;

  const _MiniPlayerStationLogo({
    required this.imageUrl,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl.trim().isNotEmpty;

    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.16),
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasImage)
            CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => const Icon(
                Icons.radio_rounded,
                color: AppTheme.primaryLight,
              ),
              placeholder: (_, __) => const Icon(
                Icons.radio_rounded,
                color: AppTheme.primaryLight,
              ),
            )
          else
            const Icon(
              Icons.radio_rounded,
              color: AppTheme.primaryLight,
            ),

          if (isLoading)
            Container(
              color: Colors.black.withOpacity(0.35),
              child: const Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}