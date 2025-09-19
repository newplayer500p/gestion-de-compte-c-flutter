// lib/screens/accueil_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/widget/change_theme.dart';

class AccueilPage extends ConsumerWidget {
  const AccueilPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Banque Simulation'),
        centerTitle: true,
        elevation: 4,
        actions: const [ThemeToggleButton(), SizedBox(width: 10)],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 800;
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 18),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isWide ? 1100 : 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHero(context),
                    const SizedBox(height: 28),
                    _buildExplanationSection(theme, context),
                    const SizedBox(height: 28),
                    _buildActionButtons(context),
                    const SizedBox(height: 28),
                    _buildFeatureSection(theme, context, isWide),
                    const SizedBox(height: 20),
                    _buildFooter(context),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: Colors.white.withOpacity(0.9),
            child: Icon(
              Icons.account_balance,
              size: 36,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bienvenue sur Banque Simulation',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Apprenez et testez des opérations bancaires en toute sécurité — interface pédagogique et simple.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _compactBadge(context),
        ],
      ),
    );
  }

  Widget _compactBadge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.star, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            'Version Demo',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildExplanationSection(ThemeData theme, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor.withOpacity(0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ce que vous pouvez faire',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              _buildFeatureItem(
                'Créer un compte personnalisé',
                Icons.person_add,
                context,
              ),
              _buildFeatureItem('Connexion sécurisée', Icons.security, context),
              _buildFeatureItem(
                'Consulter le solde en temps réel',
                Icons.account_balance_wallet,
                context,
              ),
              _buildFeatureItem(
                'Effectuer des opérations fictives',
                Icons.swap_horiz,
                context,
              ),
              _buildFeatureItem(
                'Exporter / partager QR codes',
                Icons.qr_code,
                context,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(String text, IconData icon, BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 320),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      margin: const EdgeInsets.only(top: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Flexible(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pushNamed('/login'),
              icon: const Icon(Icons.login),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Se connecter', style: TextStyle(fontSize: 16)),
              ),
              style: ElevatedButton.styleFrom(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pushNamed('/signup'),
              icon: const Icon(Icons.person_add),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Créer un compte', style: TextStyle(fontSize: 16)),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Theme.of(context).colorScheme.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureSection(
    ThemeData theme,
    BuildContext context,
    bool isWide,
  ) {
    final cards = [
      _featureCardData(Icons.security, 'Sécurisé', 'Données protégées'),
      _featureCardData(Icons.speed, 'Rapide', 'Opérations instantanées'),
      _featureCardData(Icons.phone_iphone, 'Mobile', 'Disponible partout'),
      _featureCardData(Icons.school, 'Pédagogique', 'Apprenez par la pratique'),
      _featureCardData(Icons.analytics, 'Analyse', 'Historique et rapports'),
      _featureCardData(Icons.share, 'Partage', 'Exporter & partager'),
    ];

    return GridView.count(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      crossAxisCount: isWide ? 3 : 2,
      crossAxisSpacing: 14,
      mainAxisSpacing: 14,
      childAspectRatio: 1.3,
      children:
          cards.map((c) {
            return _buildFeatureCard(
              icon: c.icon,
              title: c.title,
              subtitle: c.subtitle,
              context: context,
            );
          }).toList(),
    );
  }

  _FeatureCardData _featureCardData(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return _FeatureCardData(icon: icon, title: title, subtitle: subtitle);
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required BuildContext context,
  }) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.06),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Ouvrir : $title')));
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 34,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '© ${DateTime.now().year} Banque Simulation',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        TextButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Support technique')));
          },
          icon: const Icon(Icons.help_outline),
          label: const Text('Aide'),
        ),
      ],
    );
  }
}

class _FeatureCardData {
  final IconData icon;
  final String title;
  final String subtitle;

  _FeatureCardData({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}
