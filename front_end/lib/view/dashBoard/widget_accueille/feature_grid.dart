import 'package:flutter/material.dart';
import 'package:frontend/view/dashBoard/widget_accueille/feature_model.dart';
import 'package:frontend/view/dashBoard/widget_accueille/feature_tile.dart';

class FeaturesGrid extends StatelessWidget {
  final double maxWidth;
  const FeaturesGrid({super.key, required this.maxWidth});

  @override
  Widget build(BuildContext context) {
    // columns: 1 for narrow, 2 for mid, 3 for wide
    final int columns = maxWidth >= 1000 ? 3 : (maxWidth >= 600 ? 2 : 1);
    final features = [
      FeatureModele(Icons.security, 'Sécurisé', 'Données protégées'),
      FeatureModele(Icons.speed, 'Rapide', 'Opérations instantanées'),
      FeatureModele(Icons.phone_iphone, 'Mobile', 'Disponible partout'),
      FeatureModele(Icons.school, 'Pédagogique', 'Apprenez par la pratique'),
      FeatureModele(Icons.analytics, 'Analyse', 'Historique & rapports'),
      FeatureModele(Icons.share, 'Partage', 'Exporter & partager'),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: features.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 3.2,
      ),
      itemBuilder: (context, index) {
        final f = features[index];
        return FeatureTile(icon: f.icon, title: f.title, subtitle: f.subtitle);
      },
    );
  }
}
