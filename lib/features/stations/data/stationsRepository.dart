import '../models/radioStation.dart';
import 'radioBrowserApi.dart';

class StationsRepository {
  final RadioBrowserApi _api;

  const StationsRepository(this._api);

  Future<List<RadioStation>> getTopStations() {
    return _api.getTopStations();
  }

  Future<List<RadioStation>> searchStations(String query) {
    final cleanQuery = query.trim();

    if (cleanQuery.isEmpty) {
      return getTopStations();
    }

    return _api.searchStations(cleanQuery);
  }
}