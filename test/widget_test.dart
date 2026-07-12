import 'package:flutter_test/flutter_test.dart';
import 'package:radio_app/features/stations/models/radio_station.dart';

void main() {
  group('RadioStation', () {
    test('creates a station from Radio Browser API json', () {
      final station = RadioStation.fromJson({
        'stationuuid': 'station-1',
        'name': 'Wave Test Radio',
        'url': 'http://example.com/live',
        'url_resolved': 'http://example.com/resolved-live',
        'favicon': 'http://example.com/icon.png',
        'country': 'Spain',
        'countrycode': 'ES',
        'language': 'spanish',
        'tags': 'music,pop',
        'votes': 123,
      });

      expect(station.id, 'station-1');
      expect(station.name, 'Wave Test Radio');
      expect(station.streamUrl, 'http://example.com/resolved-live');
      expect(station.favicon, 'http://example.com/icon.png');
      expect(station.country, 'Spain');
      expect(station.countryCode, 'ES');
      expect(station.language, 'spanish');
      expect(station.tags, 'music,pop');
      expect(station.votes, 123);
      expect(station.hasValidStream, true);
    });

    test('falls back to raw url when resolved url is empty', () {
      final station = RadioStation.fromJson({
        'stationuuid': 'station-2',
        'name': 'Fallback Radio',
        'url': 'http://example.com/live',
        'url_resolved': '',
      });

      expect(station.streamUrl, 'http://example.com/live');
      expect(station.hasValidStream, true);
    });

    test('serializes station to json', () {
      const station = RadioStation(
        id: 'station-3',
        name: 'Favorite Radio',
        streamUrl: 'http://example.com/live',
        favicon: 'http://example.com/icon.png',
        country: 'United Kingdom',
        countryCode: 'GB',
        language: 'english',
        tags: 'news',
        votes: 45,
      );

      final json = station.toJson();

      expect(json['id'], 'station-3');
      expect(json['name'], 'Favorite Radio');
      expect(json['streamUrl'], 'http://example.com/live');
      expect(json['country'], 'United Kingdom');
      expect(json['countryCode'], 'GB');
      expect(json['votes'], 45);
    });
  });
}
