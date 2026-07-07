import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import 'package:radio_app/features/stations/models/radioStation.dart';

class RadioPlayerState {
  final RadioStation? currentStation;
  final bool isPlaying;
  final bool isLoading;
  final double volume;
  final String? errorMessage;

  const RadioPlayerState({
    this.currentStation,
    this.isPlaying = false,
    this.isLoading = false,
    this.volume = 0.8,
    this.errorMessage,
  });

  RadioPlayerState copyWith({
    RadioStation? currentStation,
    bool? isPlaying,
    bool? isLoading,
    double? volume,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RadioPlayerState(
      currentStation: currentStation ?? this.currentStation,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      volume: volume ?? this.volume,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class PlayerController extends Notifier<RadioPlayerState> {
  late final AudioPlayer _audioPlayer;

  @override
  RadioPlayerState build() {
    _audioPlayer = AudioPlayer();

    const initialState = RadioPlayerState();

    unawaited(_audioPlayer.setVolume(initialState.volume));

    final playerStateSubscription =
        _audioPlayer.playerStateStream.listen((playerState) {
      final processingState = playerState.processingState;

      final isLoading = processingState == ProcessingState.loading ||
          processingState == ProcessingState.buffering;

      state = state.copyWith(
        isPlaying: playerState.playing,
        isLoading: isLoading,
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

  Future<void> playStation(RadioStation station) async {
    try {
      state = state.copyWith(
        currentStation: station,
        isLoading: true,
        isPlaying: false,
        clearError: true,
      );

      await _audioPlayer.stop();
      await _audioPlayer.setUrl(station.streamUrl);
      await _audioPlayer.play();
    } catch (_) {
      state = state.copyWith(
        isPlaying: false,
        isLoading: false,
        errorMessage: 'This station could not be played. Try another one.',
      );
    }
  }

  Future<void> togglePlayPause() async {
    if (state.currentStation == null) return;

    if (_audioPlayer.playing) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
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
}

final playerControllerProvider =
    NotifierProvider<PlayerController, RadioPlayerState>(
  PlayerController.new,
);