import 'package:dio/dio.dart';

import '../models/radioStation.dart';

class RadioBrowserApi {
  final Dio _dio;

  const RadioBrowserApi(this._dio);

  Future<List<RadioStation>> getTopStations({
    String countryCode = 'ES',
    int limit = 40,
  }) async {
    final response = await _dio.get(
      '/json/stations/search',
      queryParameters: {
        'countrycode': countryCode,
        'hidebroken': true,
        'order': 'votes',
        'reverse': true,
        'limit': limit,
      },
    );

    final data = response.data;

    if (data is! List) {
      throw Exception('Unexpected API response');
    }

    return data
        .whereType<Map<String, dynamic>>()
        .map(RadioStation.fromJson)
        .where((station) => station.hasValidStream)
        .toList();
  }

  Future<List<RadioStation>> searchStations(String query) async {
    final response = await _dio.get(
      '/json/stations/search',
      queryParameters: {
        'name': query,
        'hidebroken': true,
        'order': 'votes',
        'reverse': true,
        'limit': 40,
      },
    );

    final data = response.data;

    if (data is! List) {
      throw Exception('Unexpected API response');
    }

    return data
        .whereType<Map<String, dynamic>>()
        .map(RadioStation.fromJson)
        .where((station) => station.hasValidStream)
        .toList();
  }
}