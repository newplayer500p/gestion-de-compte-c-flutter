// lib/views/compte/compte_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../providers/auth_provider.dart';
import '../../providers/compte_provider.dart';

class ComptePage extends ConsumerStatefulWidget {
  const ComptePage({Key? key}) : super(key: key);

  @override
  ConsumerState<ComptePage> createState() => _ComptePageState();
}

class _ComptePageState extends ConsumerState<ComptePage> {
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final acc = ref.read(authProvider).accountNumber;
    if (acc != null) {
      ref.read(compteProvider.notifier).load(acc);
    }
  }

  @override
  Widget build(BuildContext context) {
    final compte = ref.watch(compteProvider);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mon compte')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child:
            compte == null
                ? const Center(child: Text('Aucune information disponible'))
                : Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Center(
                      child: QrImageView(
                        data:
                            compte['account_number'] ??
                            auth.accountNumber ??
                            'unknown',
                        version: QrVersions.auto,
                        size: 160.0,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      title: const Text('N° compte'),
                      subtitle: Text(compte['account_number'] ?? '--'),
                    ),
                    ListTile(
                      title: const Text('Solde'),
                      subtitle: Text(
                        (compte['balance'] != null
                            ? '${compte['balance']} Ar'
                            : '--'),
                      ),
                    ),
                    ListTile(
                      title: const Text('CIN'),
                      subtitle: Text(compte['numero_cin'] ?? '--'),
                    ),
                    ListTile(
                      title: const Text('Email'),
                      subtitle: Text(compte['email'] ?? '--'),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () async {
                        await ref.read(authProvider.notifier).logout();
                        ref.read(compteProvider.notifier).clear();
                        Navigator.of(context).pushReplacementNamed('/');
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text('Déconnexion'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: () async {
                        setState(() => _loading = true);
                        await ref.read(authProvider.notifier).deleteAccount();
                        setState(() => _loading = false);
                        Navigator.of(context).pushReplacementNamed('/');
                      },
                      icon:
                          _loading
                              ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(),
                              )
                              : const Icon(Icons.delete_forever),
                      label: const Text('Supprimer le compte'),
                    ),
                  ],
                ),
      ),
    );
  }
}
