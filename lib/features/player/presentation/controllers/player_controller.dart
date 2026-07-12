import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_service/audio_service.dart';

import 'package:radio_app/features/stations/models/radio_station.dart';

class RadioPlayerState {
  final RadioStation? currentStation;
  final bool isPlaying;
  final bool isLoading;
  final double volume;
  final String? errorMessage;
  final List<RadioStation> stationQueue;
  final int currentIndex;

  const RadioPlayerState({
    this.currentStation,
    this.isPlaying = false,
    this.isLoading = false,
    this.volume = 0.8,
    this.errorMessage,
    this.stationQueue = const [],
    this.currentIndex = -1,
  });

  RadioPlayerState copyWith({
    RadioStation? currentStation,
    bool? isPlaying,
    bool? isLoading,
    double? volume,
    String? errorMessage,
    List<RadioStation>? stationQueue,
    int? currentIndex,
    bool clearError = false,
  }) {
    return RadioPlayerState(
      currentStation: currentStation ?? this.currentStation,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      volume: volume ?? this.volume,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      stationQueue: stationQueue ?? this.stationQueue,
      currentIndex: currentIndex ?? this.currentIndex,
    );
  }

  bool get hasPrevious {
    return stationQueue.isNotEmpty && currentIndex > 0;
  }

  bool get hasNext {
    return stationQueue.isNotEmpty &&
        currentIndex >= 0 &&
        currentIndex < stationQueue.length - 1;
  }
}

class PlayerController extends Notifier<RadioPlayerState> {
  late final AudioPlayer _audioPlayer;

  @override
  RadioPlayerState build() {
    _audioPlayer = AudioPlayer();

    const initialState = RadioPlayerState();

    unawaited(_audioPlayer.setVolume(initialState.volume));

    final playerStateSubscription = _audioPlayer.playerStateStream.listen((
      playerState,
    ) {
      final processingState = playerState.processingState;

      final isLoading =
          processingState == ProcessingState.loading ||
          processingState == ProcessingState.buffering;

      state = state.copyWith(
        isPlaying: playerState.playing,
        isLoading: isLoading,
        clearError: playerState.playing,
      );
    });

    final volumeSubscription = _audioPlayer.volumeStream.listen((volume) {
      state = state.copyWith(volume: volume);
    });

    ref.onDispose(() {
      unawaited(playerStateSubscription.cancel());
      unawaited(volumeSubscription.cancel());
      unawaited(_audioPlayer.dispose());
    });

    return initialState;
  }

  Future<void> playStation(
    RadioStation station, {
    List<RadioStation> queue = const [],
  }) async {
    final effectiveQueue = queue.isNotEmpty ? queue : [station];

    final selectedIndex = effectiveQueue.indexWhere(
      (queuedStation) => queuedStation.id == station.id,
    );

    try {
      state = state.copyWith(
        currentStation: station,
        isLoading: true,
        isPlaying: false,
        stationQueue: effectiveQueue,
        currentIndex: selectedIndex >= 0 ? selectedIndex : 0,
        clearError: true,
      );

      await _audioPlayer.stop();

      await _audioPlayer.setAudioSource(
        AudioSource.uri(
          Uri.parse(station.streamUrl),
          tag: MediaItem(
            id: station.id,
            title: station.name,
            artist: station.country.isNotEmpty ? station.country : 'Live radio',
            artUri: station.favicon.trim().isNotEmpty
                ? Uri.tryParse(station.favicon)
                : null,
          ),
        ),
      );

      await _audioPlayer.play();

      state = state.copyWith(
        isPlaying: true,
        isLoading: false,
        clearError: true,
      );
    } catch (_) {
      if (_audioPlayer.playing) {
        state = state.copyWith(
          isPlaying: true,
          isLoading: false,
          clearError: true,
        );
        return;
      }

      state = state.copyWith(
        isPlaying: false,
        isLoading: false,
        errorMessage: 'This station could not be played. Try another one.',
      );
    }
  }

  Future<void> togglePlayPause() async {
    if (state.currentStation == null) return;

    if (_audioPlayer.playing || state.isPlaying) {
      await _audioPlayer.pause();

      state = state.copyWith(isPlaying: false, isLoading: false);

      return;
    }

    try {
      state = state.copyWith(isLoading: true, clearError: true);

      await _audioPlayer.play();

      state = state.copyWith(
        isPlaying: true,
        isLoading: false,
        clearError: true,
      );
    } catch (_) {
      state = state.copyWith(
        isPlaying: false,
        isLoading: false,
        errorMessage: 'This station could not be played. Try another one.',
      );
    }
  }

  Future<void> increaseVolume() async {
    final newVolume = (state.volume + 0.1).clamp(0.0, 1.0).toDouble();
    await _audioPlayer.setVolume(newVolume);
  }

  Future<void> decreaseVolume() async {
    final newVolume = (state.volume - 0.1).clamp(0.0, 1.0).toDouble();
    await _audioPlayer.setVolume(newVolume);
  }

  Future<void> setVolume(double volume) async {
    final safeVolume = volume.clamp(0.0, 1.0).toDouble();
    await _audioPlayer.setVolume(safeVolume);
  }

  Future<void> stop() async {
    await _audioPlayer.stop();
    state = const RadioPlayerState();
  }

  Future<void> playNext() async {
    if (!state.hasNext) return;

    final nextStation = state.stationQueue[state.currentIndex + 1];

    await playStation(nextStation, queue: state.stationQueue);
  }

  Future<void> playPrevious() async {
    if (!state.hasPrevious) return;

    final previousStation = state.stationQueue[state.currentIndex - 1];

    await playStation(previousStation, queue: state.stationQueue);
  }
}

final playerControllerProvider =
    NotifierProvider<PlayerController, RadioPlayerState>(PlayerController.new);
