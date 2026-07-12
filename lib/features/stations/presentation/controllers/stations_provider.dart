import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:radio_app/core/network/dio_client.dart';
import 'package:radio_app/features/stations/data/radio_browser_api.dart';
import 'package:radio_app/features/stations/data/stations_repository.dart';
import 'package:radio_app/features/stations/models/radio_station.dart';

final dioProvider = Provider<Dio>((ref) {
  return DioClient.create();
});

final radioBrowserApiProvider = Provider<RadioBrowserApi>((ref) {
  final dio = ref.watch(dioProvider);
  return RadioBrowserApi(dio);
});

final stationsRepositoryProvider = Provider<StationsRepository>((ref) {
  final api = ref.watch(radioBrowserApiProvider);
  return StationsRepository(api);
});

class StationSearchQueryController extends Notifier<String> {
  @override
  String build() {
    return '';
  }

  void setQuery(String query) {
    state = query.trim();
  }

  void clear() {
    state = '';
  }
}

final stationSearchQueryProvider =
    NotifierProvider<StationSearchQueryController, String>(
  StationSearchQueryController.new,
);

class CountryFilter {
  final String label;
  final String? code;

  const CountryFilter({
    required this.label,
    required this.code,
  });
}

const countryFilters = [
  CountryFilter(label: 'Worldwide', code: null),
  CountryFilter(label: 'Spain', code: 'ES'),
  CountryFilter(label: 'United States', code: 'US'),
  CountryFilter(label: 'United Kingdom', code: 'GB'),
  CountryFilter(label: 'France', code: 'FR'),
  CountryFilter(label: 'Germany', code: 'DE'),
  CountryFilter(label: 'Italy', code: 'IT'),
  CountryFilter(label: 'Portugal', code: 'PT'),
  CountryFilter(label: 'Japan', code: 'JP'),
  CountryFilter(label: 'China', code: 'CN'),
];

class CountryFilterController extends Notifier<CountryFilter> {
  @override
  CountryFilter build() {
    return countryFilters.first;
  }

  void selectCountry(CountryFilter country) {
    final isSameCountry = state.code == country.code;

    if (isSameCountry && country.code != null) {
      state = countryFilters.first;
      return;
    }

    state = country;
  }
}

final countryFilterProvider =
    NotifierProvider<CountryFilterController, CountryFilter>(
  CountryFilterController.new,
);

final stationsProvider = FutureProvider.autoDispose<List<RadioStation>>((ref) {
  final repository = ref.watch(stationsRepositoryProvider);
  final query = ref.watch(stationSearchQueryProvider);
  final selectedCountry = ref.watch(countryFilterProvider);

  return repository.searchStations(
    query: query,
    countryCode: selectedCountry.code,
  );
});