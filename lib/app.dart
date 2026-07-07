import 'package:flutter/material.dart';

import 'core/theme/appTheme.dart';
import 'features/stations/presentation/screens/stationsScreen.dart';

class RadioApp extends StatelessWidget {
  const RadioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wave Radio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const StationsScreen(),
    );
  }
}