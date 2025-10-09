// lib/views/logs/log_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/models/transaction_models.dart';
import 'package:frontend/providers/auth_provider.dart';
import 'package:frontend/service/log_service.dart';
import 'package:frontend/view/log/log_title.dart';

class LogPage extends ConsumerStatefulWidget {
  const LogPage({super.key});

  @override
  ConsumerState<LogPage> createState() => _LogPageState();
}

class _LogPageState extends ConsumerState<LogPage> {
  String? _filterAccount;
  LogService log = LogService.instance;
  List<TransactionLog> transactionLogs = [];
  bool fetch = true;
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    _filterAccount = ref.read(authProvider).accountNumber;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      transactionLogs = await log.getLogDetails(_filterAccount!);
      fetch = false;
      setState(() {});
    });
  }

  Widget _buildBody(List<TransactionLog> dataTransactionlog) {
    if (fetch) {
      return Expanded(child: Center(child: CircularProgressIndicator()));
    }

    if (dataTransactionlog.isEmpty) {
      return const Center(child: Text('Aucune transaction trouvée.'));
    }
    return ListView.separated(
      itemCount: dataTransactionlog.length,
      separatorBuilder: (_, __) => const Divider(height: 0),
      itemBuilder: (context, i) => LogTile(log: dataTransactionlog[i]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Journal des transactions')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: _buildBody(transactionLogs),
      ),
    );
  }
}
