import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:radio_app/core/theme/app_theme.dart';
import 'package:radio_app/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:radio_app/features/player/presentation/controllers/player_controller.dart';
import 'package:radio_app/features/stations/presentation/widgets/station_card.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesControllerProvider);

    return SafeArea(
      child: favoritesAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => _FavoritesError(
          message: error.toString(),
        ),
        data: (favorites) {
          if (favorites.isEmpty) {
            return const _EmptyFavorites();
          }

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: _FavoritesHeader(
                    totalFavorites: favorites.length,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                sliver: SliverList.builder(
                  itemCount: favorites.length,
                  itemBuilder: (context, index) {
                    final station = favorites[index];

                    return StationCard(
                      station: station,
                      isFavorite: true,
                      onFavoritePressed: () {
                        ref
                            .read(favoritesControllerProvider.notifier)
                            .toggleFavorite(station);
                      },
                      onTap: () {
                        ref
                            .read(playerControllerProvider.notifier)
                            .playStation(
                              station,
                              queue: favorites,
                            );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FavoritesHeader extends StatelessWidget {
  final int totalFavorites;

  const _FavoritesHeader({
    required this.totalFavorites,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.favorite_rounded,
          color: Colors.pinkAccent,
          size: 32,
        ),
        const SizedBox(height: 18),
        Text(
          'Favorites',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 8),
        Text(
          '$totalFavorites saved stations ready to play anytime.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.textSecondary,
              ),
        ),
      ],
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.favorite_border_rounded,
              size: 64,
              color: AppTheme.primaryLight,
            ),
            const SizedBox(height: 18),
            Text(
              'No favorites yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the heart icon on any station to save it here.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoritesError extends StatelessWidget {
  final String message;

  const _FavoritesError({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}