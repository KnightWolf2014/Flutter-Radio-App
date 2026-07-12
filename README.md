# Wave Radio

Wave Radio is a Flutter technical test app that allows users to discover, search, play and save live radio stations from around the world.

The app was built as a small but polished radio streaming experience, focusing on clean architecture, readable code, persistent favorites, background audio playback and a modern dark UI.

---

## Features

- Browse live radio stations worldwide
- Search stations by name
- Filter stations by country
- Play and pause live radio streams
- Previous and next station controls
- Volume controls
- Persistent favorite stations
- Favorite/unfavorite stations from the station list or the mini-player
- Mini-player with station logo, playback state and animated live indicator
- Background audio playback
- Android media notification support
- Custom app icon
- Dark themed UI

---

## Tech Stack

- Flutter
- Dart
- Riverpod for state management
- Dio for HTTP requests
- just_audio for audio streaming
- just_audio_background / audio_service for background playback
- shared_preferences for local favorites persistence
- cached_network_image for station logos
- Radio Browser API as the free radio station data source

---

## Platform

This technical test was developed and tested for:

```bash
Android
```

The app has been tested on a real Android device.

---

## How to Run

### 1. Clone the repository

```bash
git clone https://github.com/KnightWolf2014/Flutter-Radio-App.git
cd Flutter-Radio-App
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Run the app

Make sure an Android emulator or Android device is connected.

```bash
flutter run
```

To check available devices:

```bash
flutter devices
```

To run on a specific device:

```bash
flutter run -d <device-id>
```

---

## Build / Release Check

To run the app in release mode:

```bash
flutter run --release
```

To analyze the project:

```bash
flutter analyze
```

To run tests:

```bash
flutter test
```

---

## Project Structure

The project follows a feature-based structure to keep the code organized and easy to maintain.

```txt
lib/
  main.dart
  app.dart

  core/
    network/
      dio_client.dart
    theme/
      app_theme.dart

  features/
    favorites/
      data/
        favorites_repository.dart
      presentation/
        controllers/
          favorites_controller.dart
        screens/
          favorites_screen.dart

    home/
      presentation/
        screens/
          main_shell.dart

    player/
      presentation/
        controllers/
          player_controller.dart
        widgets/
          mini_player.dart

    stations/
      data/
        radio_browser_api.dart
        stations_repository.dart
      models/
        radio_station.dart
      presentation/
        controllers/
          stations_provider.dart
        screens/
          stations_screen.dart
        widgets/
          station_card.dart
          stations_search_bar.dart
```

---

## Architecture Overview

The app uses a simple feature-based architecture:

- `core/` contains shared infrastructure such as theme and network setup.
- `features/stations/` handles radio station fetching, searching and filtering.
- `features/player/` manages audio playback, player state and mini-player UI.
- `features/favorites/` handles local persistence and favorite station state.
- `features/home/` contains the main shell and bottom navigation.

Data access is separated through repositories and API classes, while UI state is handled with Riverpod providers and controllers.

---

## Main Implementation Details

### Radio Stations

Stations are fetched from the Radio Browser API using Dio.

The app supports:

- worldwide station discovery
- country filtering
- station search by name
- filtering out invalid stream URLs when possible

### Audio Playback

Audio streaming is handled with `just_audio`.

The player supports:

- play / pause
- previous / next station
- volume controls
- current station metadata
- background playback

### Favorites

Favorite stations are stored locally with `shared_preferences`.

Favorites persist after closing and reopening the app.

### Background Playback

The app uses `just_audio_background` and `audio_service` to keep playback active when the app goes to the background or the phone screen is locked.

---

## UX / UI Decisions

The UI was designed as a small but realistic radio streaming product:

- dark mode interface
- purple/lilac accent color
- compact station cards
- persistent mini-player
- animated live indicator
- country selector integrated into the search bar
- clean favorites experience
- custom app launcher icon

The goal was to avoid a basic default Flutter UI and make the app feel closer to a real MVP.

---

## Known Limitations

- Some radio streams may fail because the external station server is offline, blocked or does not support mobile streaming correctly.
- The app currently loads a limited number of stations per request instead of full pagination.
- Media notification actions are handled by the background audio package and are not fully customized.
- No advanced filtering by genre, language or tags has been implemented yet.

---

## Future Improvements

Given more time, I would improve the app with:

- Recently played stations
- Paginated station loading or infinite scrolling
- Advanced filters by language, tag or genre
- Custom media notification actions
- Better error handling per station
- Unit and widget tests
- Offline caching for the last loaded stations
- More detailed station screen

---

## Time Spent

Approximately 8 hours of development time.

---

## Demo

A screen recording demo is included in the delivery email.