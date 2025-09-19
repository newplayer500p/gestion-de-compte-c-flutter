// lib/views/retrait/retrait_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../service/transaction_service.dart';
import '../../providers/auth_provider.dart';
import '../../utils/validateurs.dart';

class RetraitPage extends ConsumerStatefulWidget {
  const RetraitPage({super.key});

  @override
  ConsumerState<RetraitPage> createState() => _RetraitPageState();
}

class _RetraitPageState extends ConsumerState<RetraitPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _accCtrl = TextEditingController();

  bool _loading = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _accCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final success = await TransactionService.instance.withdraw(
      _accCtrl.text.trim(),
      double.parse(_amountCtrl.text.replaceAll(',', '.')),
    );
    setState(() => _loading = false);
    final snack = SnackBar(
      content: Text(success ? 'Retrait réussi' : 'Échec du retrait'),
    );
    ScaffoldMessenger.of(context).showSnackBar(snack);
    if (success) _amountCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    if (auth.accountNumber != null && _accCtrl.text.isEmpty)
      _accCtrl.text = auth.accountNumber!;
    return Scaffold(
      appBar: AppBar(title: const Text('Retrait')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _accCtrl,
                decoration: const InputDecoration(labelText: 'N° compte'),
                validator: Validators.required,
              ),
              TextFormField(
                controller: _amountCtrl,
                decoration: const InputDecoration(labelText: 'Montant'),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: Validators.positiveNumber,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loading ? null : _submit,
                child:
                    _loading
                        ? const CircularProgressIndicator()
                        : const Text('Retirer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
