import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/navigation/main_nav_screen.dart';
import 'shared/widgets/gradient_background.dart';

void main() {
  runApp(
    const ProviderScope(
      child: PoddiumApp(),
    ),
  );
}

class PoddiumApp extends StatelessWidget {
  const PoddiumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PODDIUM',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      // Paints the global grey -> gold gradient behind every route. Screens
      // use transparent scaffolds so this shows through; immersive screens
      // (broadcasting/playback) opt out with their own opaque background.
      builder: (context, child) => GradientBackground(child: child!),
      home: const MainNavScreen(),
    );
  }
}
