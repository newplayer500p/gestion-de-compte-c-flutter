import 'package:flutter/material.dart';
import 'package:frontend/view/dashBoard/widget_accueille/compact_feature.dart';

class InfoCard extends StatelessWidget {
  final ThemeData theme;
  const InfoCard({super.key, required this.theme});

  @override
  Widget build(BuildContext context) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: theme.dividerColor.withOpacity(isDark ? 0.28 : 0.5),
        ),
      ),
      child: Column(
        children: [
          Text(
            'Ce que vous pouvez faire',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: const [
              CompactFeature(text: 'Créer un compte', icon: Icons.person_add),
              CompactFeature(text: 'Connexion sécurisée', icon: Icons.security),
              CompactFeature(
                text: 'Consulter le solde',
                icon: Icons.account_balance_wallet,
              ),
              CompactFeature(
                text: 'Opérations fictives',
                icon: Icons.swap_horiz,
              ),
              CompactFeature(text: 'Exporter QR', icon: Icons.qr_code),
            ],
          ),
        ],
      ),
    );
  }
}
