import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:radio_app/features/favorites/data/favorites_repository.dart';
import 'package:radio_app/features/stations/models/radio_station.dart';

final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  return FavoritesRepository();
});

class FavoritesController extends AsyncNotifier<List<RadioStation>> {
  @override
  Future<List<RadioStation>> build() async {
    final repository = ref.watch(favoritesRepositoryProvider);
    return repository.getFavorites();
  }

  Future<void> toggleFavorite(RadioStation station) async {
    final currentFavorites = state.value ?? [];

    final alreadyFavorite = currentFavorites.any(
      (favorite) => favorite.id == station.id,
    );

    final updatedFavorites = alreadyFavorite
        ? currentFavorites
            .where((favorite) => favorite.id != station.id)
            .toList()
        : [station, ...currentFavorites];

    state = AsyncData(updatedFavorites);

    final repository = ref.read(favoritesRepositoryProvider);
    await repository.saveFavorites(updatedFavorites);
  }

  bool isFavorite(RadioStation station) {
    final currentFavorites = state.value ?? [];

    return currentFavorites.any(
      (favorite) => favorite.id == station.id,
    );
  }
}

final favoritesControllerProvider =
    AsyncNotifierProvider<FavoritesController, List<RadioStation>>(
  FavoritesController.new,
);