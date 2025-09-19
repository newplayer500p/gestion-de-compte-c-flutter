// lib/providers/theme_provider.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeNotifier extends StateNotifier<ThemeMode> {
  static const _prefKey = 'theme_mode';
  ThemeNotifier() : super(ThemeMode.system) {
    _load();
  }

  Future<void> _load() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final raw = sp.getString(_prefKey);
      if (raw == 'light') {
        state = ThemeMode.light;
      } else if (raw == 'dark')
        // ignore: curly_braces_in_flow_control_structures
        state = ThemeMode.dark;
      else
        // ignore: curly_braces_in_flow_control_structures
        state = ThemeMode.system;
    } catch (_) {
      // ignore et garder ThemeMode.system si problème
      state = ThemeMode.system;
    }
  }

  Future<void> toggle() async {
    final next = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    state = next;
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_prefKey, next == ThemeMode.light ? 'light' : 'dark');
  }

  Future<void> setTheme(ThemeMode mode) async {
    state = mode;
    final sp = await SharedPreferences.getInstance();
    final v =
        mode == ThemeMode.light
            ? 'light'
            : mode == ThemeMode.dark
            ? 'dark'
            : 'system';
    await sp.setString(_prefKey, v);
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>(
  (ref) => ThemeNotifier(),
);
