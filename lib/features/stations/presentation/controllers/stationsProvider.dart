import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dioClient.dart';
import '../../data/radioBrowserApi.dart';
import '../../data/stationsRepository.dart';
import '../../models/radioStation.dart';

final dioProvider = Provider<Dio>((ref) {
  return DioClient.create();
});

final radioBrowserApiProvider = Provider<RadioBrowserApi>((ref) {
  final Dio dio = ref.watch(dioProvider);
  return RadioBrowserApi(dio);
});

final stationsRepositoryProvider = Provider<StationsRepository>((ref) {
  final RadioBrowserApi api = ref.watch(radioBrowserApiProvider);
  return StationsRepository(api);
});

final topStationsProvider =
    FutureProvider.autoDispose<List<RadioStation>>((ref) {
  final StationsRepository repository = ref.watch(stationsRepositoryProvider);
  return repository.getTopStations();
});