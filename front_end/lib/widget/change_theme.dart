// lib/widgets/theme_toggle_button.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/theme_provider.dart';

class ThemeToggleButton extends ConsumerWidget {
  // optionnel : size / tooltip paramétrables
  final double iconSize;
  final String? tooltip;

  const ThemeToggleButton({super.key, this.iconSize = 24.0, this.tooltip});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    final icon =
        themeMode == ThemeMode.light
            ? Icons.dark_mode_outlined
            : themeMode == ThemeMode.dark
            ? Icons.light_mode_outlined
            : Icons.brightness_auto_outlined;

    return IconButton(
      iconSize: iconSize,
      tooltip:
          tooltip ??
          (themeMode == ThemeMode.light
              ? 'Activer le mode sombre'
              : 'Activer le mode clair'),
      icon: Icon(icon),
      onPressed: () {
        // toggle entre clair <-> sombre ; si system, on bascule vers sombre
        ref.read(themeProvider.notifier).toggle();
      },
    );
  }
}
