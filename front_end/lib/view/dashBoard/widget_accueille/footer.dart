import 'package:flutter/material.dart';

class FooterBar extends StatelessWidget {
  final ThemeData theme;
  const FooterBar({super.key, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '© ${DateTime.now().year} Banque Simulation',
        style: theme.textTheme.bodySmall,
      ),
    );
  }
}
