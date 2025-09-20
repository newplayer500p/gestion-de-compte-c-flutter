// lib/screens/accueil_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/view/dashBoard/widget_accueille/action_button.dart';
import 'package:frontend/view/dashBoard/widget_accueille/feature_grid.dart';
import 'package:frontend/view/dashBoard/widget_accueille/footer.dart';
import 'package:frontend/view/dashBoard/widget_accueille/hero_card.dart';
import 'package:frontend/view/dashBoard/widget_accueille/info_card.dart';
import 'package:frontend/widget/change_theme.dart';

class AccueilPage extends ConsumerWidget {
  const AccueilPage({Key? key}) : super(key: key);

  static const _horizontalPadding = 16.0;
  static const _verticalPadding = 20.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Banque Simulation'),
        centerTitle: true,
        elevation: 2,
        actions: const [ThemeToggleButton(), SizedBox(width: 8)],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // mobile-first: default small maxWidth
            final maxContentWidth =
                constraints.maxWidth >= 1100 ? 1100.0 : constraints.maxWidth;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: _horizontalPadding,
                vertical: _verticalPadding,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxContentWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HeroCard(theme: theme),
                      const SizedBox(height: 20),
                      InfoCard(theme: theme),
                      const SizedBox(height: 20),
                      ActionButtons(theme: theme),
                      const SizedBox(height: 20),
                      FeaturesGrid(maxWidth: maxContentWidth),
                      const SizedBox(height: 24),
                      FooterBar(theme: theme),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
