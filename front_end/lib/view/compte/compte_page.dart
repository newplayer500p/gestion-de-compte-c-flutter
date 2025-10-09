// lib/views/compte/compte_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../providers/auth_provider.dart';
import '../../providers/compte_provider.dart';
import '../../utils/save_png.dart';

class ComptePage extends ConsumerStatefulWidget {
  const ComptePage({Key? key}) : super(key: key);

  @override
  ConsumerState<ComptePage> createState() => _ComptePageState();
}

class _ComptePageState extends ConsumerState<ComptePage> {
  bool _isGeneratingQR = false;

  @override
  void initState() {
    super.initState();
    final acc = ref.read(authProvider).accountNumber;
    if (acc != null) {
      ref.read(compteProvider.notifier).load(acc);
    }
  }

  Future<void> _generateAndExportQR(String code) async {
    setState(() {
      _isGeneratingQR = true;
    });

    try {
      final bytes = await QRExporter.generateQRImage(code);

      if (bytes != null) {
        await QRExporter.exportQRCode(
          context: context,
          code: code,
          generateQRFunction: () async => bytes,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erreur: $e")));
    } finally {
      setState(() {
        _isGeneratingQR = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final compte = ref.watch(compteProvider);
    print(compte);
    final auth = ref.watch(authProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mon Compte',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: theme.colorScheme.onBackground,
      ),
      body:
          compte == null
              ? const Center(child: CircularProgressIndicator())
              : LayoutBuilder(
                builder: (context, constraints) {
                  final maxWidth = constraints.maxWidth;
                  final contentWidth = maxWidth > 600 ? 500.0 : maxWidth * 0.9;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: contentWidth),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Section QR Code
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Mon QR Code',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  QrImageView(
                                    data:
                                        compte['account_number'] ??
                                        auth.accountNumber ??
                                        'unknown',
                                    version: QrVersions.auto,
                                    size: 180.0,
                                    backgroundColor: Colors.white,
                                    eyeStyle: const QrEyeStyle(
                                      eyeShape: QrEyeShape.square,
                                      color: Colors.black,
                                    ),
                                    dataModuleStyle: const QrDataModuleStyle(
                                      dataModuleShape: QrDataModuleShape.square,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _isGeneratingQR
                                      ? const CircularProgressIndicator()
                                      : ElevatedButton(
                                        onPressed:
                                            () => _generateAndExportQR(
                                              compte['account_number'] ??
                                                  auth.accountNumber ??
                                                  '',
                                            ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              theme.colorScheme.primary,
                                          foregroundColor:
                                              theme.colorScheme.onPrimary,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 24,
                                            vertical: 12,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        child: const Text(
                                          "Exporter le QR Code",
                                        ),
                                      ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Informations du compte
                            Text(
                              'Informations du compte',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _InfoTile(
                                    icon: Icons.person,
                                    title: 'Nom complete',
                                    value: compte['name'] ?? '--',
                                  ),
                                  _InfoTile(
                                    icon: Icons.account_balance,
                                    title: 'N° de compte',
                                    value: compte['account_number'] ?? '--',
                                  ),
                                  _InfoTile(
                                    icon: Icons.account_balance_wallet,
                                    title: 'Solde',
                                    value:
                                        compte['balance'] != null
                                            ? '${compte['balance']} Ar'
                                            : '--',
                                    valueStyle: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                      fontSize: 16,
                                    ),
                                  ),
                                  _InfoTile(
                                    icon: Icons.badge,
                                    title: 'CIN',
                                    value: compte['numero_cin'] ?? '--',
                                  ),
                                  _InfoTile(
                                    icon: Icons.email,
                                    title: 'Email',
                                    value: compte['email'] ?? '--',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Bouton de déconnexion - Centré avec largeur limitée
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  await ref
                                      .read(authProvider.notifier)
                                      .logout();
                                  ref.read(compteProvider.notifier).clear();
                                  Navigator.of(
                                    context,
                                  ).pushReplacementNamed('/');
                                },
                                icon: const Icon(Icons.logout),
                                label: const Text(
                                  'Déconnexion',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      theme.colorScheme.errorContainer,
                                  foregroundColor:
                                      theme.colorScheme.onErrorContainer,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final TextStyle? valueStyle;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
    this.valueStyle,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: theme.colorScheme.primary),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: theme.colorScheme.onSurface.withOpacity(0.7),
        ),
      ),
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 200),
        child: Text(
          value,
          style:
              valueStyle ??
              TextStyle(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurface,
              ),
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
        ),
      ),
    );
  }
}
