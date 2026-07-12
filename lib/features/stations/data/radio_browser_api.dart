import 'package:dio/dio.dart';

import 'package:radio_app/features/stations/models/radio_station.dart';

class RadioBrowserApi {
  final Dio _dio;

  const RadioBrowserApi(this._dio);

  Future<List<RadioStation>> getTopStations({
    String? countryCode,
    int limit = 60,
  }) async {
    final queryParameters = <String, dynamic>{
      'hidebroken': true,
      'order': 'votes',
      'reverse': true,
      'limit': limit,
    };

    if (countryCode != null && countryCode.isNotEmpty) {
      queryParameters['countrycode'] = countryCode;
    }

    final response = await _dio.get(
      '/json/stations/search',
      queryParameters: queryParameters,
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

  Future<List<RadioStation>> searchStations({
    required String query,
    String? countryCode,
    int limit = 60,
  }) async {
    final queryParameters = <String, dynamic>{
      'hidebroken': true,
      'order': 'votes',
      'reverse': true,
      'limit': limit,
    };

    if (query.trim().isNotEmpty) {
      queryParameters['name'] = query.trim();
    }

    if (countryCode != null && countryCode.isNotEmpty) {
      queryParameters['countrycode'] = countryCode;
    }

    final response = await _dio.get(
      '/json/stations/search',
      queryParameters: queryParameters,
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
