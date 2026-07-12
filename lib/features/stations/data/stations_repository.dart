import 'package:radio_app/features/stations/models/radio_station.dart';
import 'package:radio_app/features/stations/data/radio_browser_api.dart';

class StationsRepository {
  final RadioBrowserApi _api;

  const StationsRepository(this._api);

  Future<List<RadioStation>> getTopStations({String? countryCode}) {
    return _api.getTopStations(countryCode: countryCode);
  }

  Future<List<RadioStation>> searchStations({
    required String query,
    String? countryCode,
  }) {
    final cleanQuery = query.trim();

    if (cleanQuery.isEmpty) {
      return getTopStations(countryCode: countryCode);
    }

    return _api.searchStations(query: cleanQuery, countryCode: countryCode);
  }
}
