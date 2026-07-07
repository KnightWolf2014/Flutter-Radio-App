import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:radio_app/core/theme/appTheme.dart';
import 'package:radio_app/features/player/presentation/controllers/playerController.dart';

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
          if (playerState.errorMessage != null) ...[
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
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: playerState.isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(15),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        Icons.radio_rounded,
                        color: AppTheme.primaryLight,
                      ),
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
              IconButton(
                onPressed: playerController.togglePlayPause,
                icon: Icon(
                  playerState.isPlaying
                      ? Icons.pause_circle_filled_rounded
                      : Icons.play_circle_fill_rounded,
                  color: AppTheme.primaryLight,
                  size: 42,
                ),
              ),
              IconButton(
                onPressed: playerController.stop,
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              IconButton(
                onPressed: playerController.decreaseVolume,
                icon: const Icon(Icons.volume_down_rounded),
              ),
              Expanded(
                child: Slider(
                  value: playerState.volume,
                  min: 0,
                  max: 1,
                  divisions: 10,
                  onChanged: playerController.setVolume,
                ),
              ),
              IconButton(
                onPressed: playerController.increaseVolume,
                icon: const Icon(Icons.volume_up_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}