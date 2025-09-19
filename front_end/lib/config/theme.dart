// lib/config/theme.dart
import 'package:flutter/material.dart';

final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  primarySwatch: Colors.blue,
  scaffoldBackgroundColor: Colors.grey[50],
  appBarTheme: const AppBarTheme(elevation: 0, centerTitle: true),
  visualDensity: VisualDensity.adaptivePlatformDensity,
);

final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  primarySwatch: Colors.deepPurple,
  scaffoldBackgroundColor: const Color.fromARGB(255, 27, 27, 27),
  appBarTheme: const AppBarTheme(elevation: 0, centerTitle: true),
  visualDensity: VisualDensity.adaptivePlatformDensity,
);
