import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.example.radio_app.audio',
    androidNotificationChannelName: 'Wave Radio playback',
    androidNotificationOngoing: true,
  );

  runApp(
    const ProviderScope(
      child: RadioApp(),
    ),
  );
}