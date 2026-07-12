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
                    if (playerState.isLoading)
                      Text(
                        'Connecting...',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      )
                    else if (playerState.isPlaying)
                      const _LiveBars()
                    else
                      Text(
                        'Paused',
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
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(
                      scale: animation,
                      child: child,
                    );
                  },
                  child: Icon(
                    playerState.isPlaying
                        ? Icons.pause_circle_filled_rounded
                        : Icons.play_circle_fill_rounded,
                    key: ValueKey(playerState.isPlaying),
                    color: AppTheme.primaryLight,
                    size: 48,
                  ),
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

              _AnimatedFavoriteButton(
                isFavorite: isFavorite,
                onPressed: () {
                  ref
                      .read(favoritesControllerProvider.notifier)
                      .toggleFavorite(station);
                },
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

class _LiveBars extends StatefulWidget {
  const _LiveBars();

  @override
  State<_LiveBars> createState() => _LiveBarsState();
}

class _LiveBarsState extends State<_LiveBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          'LIVE',
          style: TextStyle(
            color: AppTheme.primaryLight,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(width: 8),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final value = _controller.value;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _AnimatedBar(height: 6 + value * 10),
                const SizedBox(width: 3),
                _AnimatedBar(height: 14 - value * 8),
                const SizedBox(width: 3),
                _AnimatedBar(height: 8 + value * 7),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _AnimatedBar extends StatelessWidget {
  final double height;

  const _AnimatedBar({
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 4,
      height: height,
      decoration: BoxDecoration(
        color: AppTheme.primaryLight,
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}

class _AnimatedFavoriteButton extends StatefulWidget {
  final bool isFavorite;
  final VoidCallback onPressed;

  const _AnimatedFavoriteButton({
    required this.isFavorite,
    required this.onPressed,
  });

  @override
  State<_AnimatedFavoriteButton> createState() =>
      _AnimatedFavoriteButtonState();
}

class _AnimatedFavoriteButtonState extends State<_AnimatedFavoriteButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.35).chain(
          CurveTween(curve: Curves.easeOutBack),
        ),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.35, end: 1.0).chain(
          CurveTween(curve: Curves.easeInOut),
        ),
        weight: 50,
      ),
    ]).animate(_controller);
  }

  void _handleTap() {
    _controller.forward(from: 0);
    widget.onPressed();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: _handleTap,
      icon: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          transitionBuilder: (child, animation) {
            return ScaleTransition(
              scale: animation,
              child: child,
            );
          },
          child: Icon(
            widget.isFavorite
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            key: ValueKey(widget.isFavorite),
            color:
                widget.isFavorite ? Colors.pinkAccent : AppTheme.textSecondary,
            size: 28,
          ),
        ),
      ),
    );
  }
}