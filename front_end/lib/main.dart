// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/routes.dart';
import 'providers/theme_provider.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  static const seedBlue = Color(0xFF81D4FA); // bleu clair
  static const seedBlueSombre = Color(0xFF0D47A1); // bleu sombre

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final light = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedBlue,
        brightness: Brightness.light,
      ),
      useMaterial3: true,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      textTheme: Typography.blackMountainView,
      appBarTheme: const AppBarTheme(centerTitle: true, elevation: 4),
    );

    final dark = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedBlueSombre,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      textTheme: Typography.whiteMountainView,
      appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
    );

    return MaterialApp(
      title: 'Mon App Compte',

      theme: light,
      darkTheme: dark,
      themeMode: themeMode,
      routes: appRoutes,
      initialRoute: '/',
    );
  }
}
