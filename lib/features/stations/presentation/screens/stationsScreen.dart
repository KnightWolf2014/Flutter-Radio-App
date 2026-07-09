import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/appTheme.dart';
import '../controllers/stationsProvider.dart';
import '../widgets/stationCard.dart';
import 'package:radio_app/features/player/presentation/controllers/playerController.dart';
import 'package:radio_app/features/favorites/presentation/controllers/favoritesController.dart';

class StationsScreen extends ConsumerWidget {
  const StationsScreen({super.key});

@override
Widget build(BuildContext context, WidgetRef ref) {
  final stationsAsync = ref.watch(topStationsProvider);
  final favoritesAsync = ref.watch(favoritesControllerProvider);
  final favoriteStations = favoritesAsync.value ?? [];

  return Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(topStationsProvider);
                await ref.read(topStationsProvider.future);
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                    sliver: SliverToBoxAdapter(
                      child: _Header(
                        onRefresh: () {
                          ref.invalidate(topStationsProvider);
                        },
                      ),
                    ),
                  ),
                  stationsAsync.when(
                    loading: () => const SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (error, stackTrace) => SliverFillRemaining(
                      child: _ErrorState(
                        message: error.toString(),
                        onRetry: () {
                          ref.invalidate(topStationsProvider);
                        },
                      ),
                    ),
                    data: (stations) {
                      if (stations.isEmpty) {
                        return const SliverFillRemaining(
                          child: _EmptyState(),
                        );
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
                                    .playStation(station);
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
        ],
      ),
    ),
  );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onRefresh;

  const _Header({
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.graphic_eq_rounded,
              color: AppTheme.primaryLight,
              size: 32,
            ),
            const Spacer(),
            IconButton(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Refresh stations',
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          'Wave Radio',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'Top live radio stations from Spain.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.textSecondary,
              ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.14),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: AppTheme.primary.withOpacity(0.22),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.public_rounded,
                color: AppTheme.primaryLight,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Powered by the free Radio Browser API.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({
    required this.message,
    required this.onRetry,
  });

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