// lib/views/transfer/transfer_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../service/transaction_service.dart';
import '../../providers/auth_provider.dart';
import '../../utils/validateurs.dart';

class TransferPage extends ConsumerStatefulWidget {
  const TransferPage({super.key});

  @override
  ConsumerState<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends ConsumerState<TransferPage> {
  final _formKey = GlobalKey<FormState>();
  final _fromCtrl = TextEditingController();
  final _toCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _fromCtrl.dispose();
    _toCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final success = await TransactionService.instance.transfer(
      _fromCtrl.text.trim(),
      _toCtrl.text.trim(),
      double.parse(_amountCtrl.text.replaceAll(',', '.')),
    );
    setState(() => _loading = false);
    final snack = SnackBar(
      content: Text(success ? 'Transfert réussi' : 'Échec du transfert'),
    );
    ScaffoldMessenger.of(context).showSnackBar(snack);
    if (success) _amountCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    if (auth.accountNumber != null && _fromCtrl.text.isEmpty)
      _fromCtrl.text = auth.accountNumber!;
    return Scaffold(
      appBar: AppBar(title: const Text('Transfert')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _fromCtrl,
                decoration: const InputDecoration(labelText: 'De (N° compte)'),
                validator: Validators.required,
              ),
              TextFormField(
                controller: _toCtrl,
                decoration: const InputDecoration(labelText: 'À (N° compte)'),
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
                        : const Text('Transférer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
