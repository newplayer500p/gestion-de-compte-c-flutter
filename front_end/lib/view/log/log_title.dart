// lib/widgets/log_tile.dart
import 'package:flutter/material.dart';
import 'package:frontend/models/transaction_models.dart';
import 'package:intl/intl.dart';

class LogTile extends StatelessWidget {
  final TransactionLog log;
  const LogTile({Key? key, required this.log}) : super(key: key);

  IconData _iconForType(String t) {
    switch (t) {
      case 'deposit':
        return Icons.arrow_downward;
      case 'withdraw':
        return Icons.arrow_upward;
      case 'transfer':
        return Icons.swap_horiz;
      default:
        return Icons.receipt_long;
    }
  }

  Color _colorForType(BuildContext context, String t) {
    switch (t) {
      case 'deposit':
        return Colors.green.shade600;
      case 'withdraw':
        return Colors.red.shade600;
      case 'transfer':
        return Theme.of(context).colorScheme.primary;
      default:
        return Theme.of(context).colorScheme.onSurface;
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'deposit':
        return 'DÉPÔT';
      case 'withdraw':
        return 'RETRAIT';
      case 'transfer':
        return 'TRANSFERT';
      default:
        return type.toUpperCase();
    }
  }

  String _formatAmount(double a) {
    final f = NumberFormat.currency(
      locale: 'fr_FR',
      symbol: '',
      decimalDigits: 2,
    );
    return f.format(a);
  }

  String _formatDate(String s) {
    try {
      final dt = DateTime.parse(s);
      return DateFormat('yyyy-MM-dd HH:mm').format(dt.toLocal());
    } catch (_) {
      return s;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: _colorForType(context, log.type).withOpacity(0.12),
        child: Icon(
          _iconForType(log.type),
          color: _colorForType(context, log.type),
        ),
      ),
      title: Text(
        '${_getTypeLabel(log.type)} — ${_formatAmount(log.amount)} Ariary',
      ),
      subtitle: Text(
        '${log.accountNumber}${log.toAccountNumber != null ? ' → ${log.toAccountNumber}' : ''}\n${_formatDate(log.createdAt)}',
      ),
      isThreeLine: true,
      dense: true,
    );
  }
}
