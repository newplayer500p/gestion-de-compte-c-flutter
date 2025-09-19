// lib/views/dash_board/dashboard.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/widget/change_theme.dart';
import '../../providers/auth_provider.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          ThemeToggleButton(),
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              Navigator.pushNamed(context, '/compte');
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Bienvenue', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 16.0,
                  horizontal: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _ActionButton(
                      icon: Icons.add_circle,
                      label: 'Dépôt',
                      onTap: () => Navigator.pushNamed(context, '/depot'),
                    ),
                    _ActionButton(
                      icon: Icons.remove_circle,
                      label: 'Retrait',
                      onTap: () => Navigator.pushNamed(context, '/retrait'),
                    ),
                    _ActionButton(
                      icon: Icons.swap_horiz,
                      label: 'Transfert',
                      onTap: () => Navigator.pushNamed(context, '/transfert'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.account_balance_wallet),
              title: const Text('Mon compte'),
              subtitle: Text(auth.accountNumber ?? 'Non connecté'),
              trailing: ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/compte'),
                child: const Text('Voir'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(radius: 28, child: Icon(icon, size: 28)),
          const SizedBox(height: 8),
          Text(label),
        ],
      ),
    );
  }
}
