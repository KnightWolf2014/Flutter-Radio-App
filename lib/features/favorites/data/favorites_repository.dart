import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:radio_app/features/stations/models/radio_station.dart';

class FavoritesRepository {
  static const String _favoritesKey = 'favorite_stations';

  Future<List<RadioStation>> getFavorites() async {
    final preferences = await SharedPreferences.getInstance();
    final rawFavorites = preferences.getStringList(_favoritesKey) ?? [];

    return rawFavorites
        .map((rawStation) {
          try {
            final decoded = jsonDecode(rawStation);

            if (decoded is Map<String, dynamic>) {
              return RadioStation.fromJson(decoded);
            }

            return null;
          } catch (_) {
            return null;
          }
        })
        .whereType<RadioStation>()
        .toList();
  }

  Future<void> saveFavorites(List<RadioStation> stations) async {
    final preferences = await SharedPreferences.getInstance();

    final encodedStations = stations
        .map((station) => jsonEncode(station.toJson()))
        .toList();

    await preferences.setStringList(_favoritesKey, encodedStations);
  }
}
