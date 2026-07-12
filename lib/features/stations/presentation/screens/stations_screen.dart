import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:radio_app/core/theme/app_theme.dart';
import 'package:radio_app/features/stations/presentation/controllers/stations_provider.dart';
import 'package:radio_app/features/stations/presentation/widgets/station_card.dart';
import 'package:radio_app/features/player/presentation/controllers/player_controller.dart';
import 'package:radio_app/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:radio_app/features/stations/presentation/widgets/stations_search_bar.dart';

class StationsScreen extends ConsumerWidget {
  const StationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stationsAsync = ref.watch(stationsProvider);
    final favoritesAsync = ref.watch(favoritesControllerProvider);
    final favoriteStations = favoritesAsync.value ?? [];

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(stationsProvider);
            await ref.read(stationsProvider.future);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                sliver: SliverToBoxAdapter(child: const _Header()),
              ),
              stationsAsync.when(
                loading: () => const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, stackTrace) => SliverFillRemaining(
                  child: _ErrorState(
                    message: error.toString(),
                    onRetry: () {
                      ref.invalidate(stationsProvider);
                    },
                  ),
                ),
                data: (stations) {
                  if (stations.isEmpty) {
                    return const SliverFillRemaining(child: _EmptyState());
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    sliver: SliverList.builder(
                      itemCount: stations.length,
                      itemBuilder: (context, index) {
                        final station = stations[index];

                        return StationCard(
                          station: station,
                          isFavorite: favoriteStations.any(
                            (favorite) => favorite.id == station.id,
                          ),
                          onFavoritePressed: () {
                            ref
                                .read(favoritesControllerProvider.notifier)
                                .toggleFavorite(station);
                          },
                          onTap: () {
                            ref
                                .read(playerControllerProvider.notifier)
                                .playStation(station, queue: stations);
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.radio_rounded,
                color: AppTheme.primaryLight,
                size: 30,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Wave Radio',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Discover live radio worldwide.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const StationSearchBar(),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              size: 54,
              color: AppTheme.primaryLight,
            ),
            const SizedBox(height: 16),
            Text(
              'Could not load stations',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'No stations found.',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}
