// lib/models/transaction_log.dart
class TransactionLog {
  final int id;
  final int accountId;
  final String accountNumber;
  final String type;
  final double amount;
  final int? toAccountId;
  final String? toAccountNumber;
  final String createdAt;

  TransactionLog({
    required this.id,
    required this.accountId,
    required this.accountNumber,
    required this.type,
    required this.amount,
    this.toAccountId,
    this.toAccountNumber,
    required this.createdAt,
  });

  factory TransactionLog.fromJson(Map<String, dynamic> json) {
    return TransactionLog(
      id: json['id'] is int ? json['id'] : (json['id'] as num).toInt(),
      accountId:
          json['account_id'] is int
              ? json['account_id']
              : (json['account_id'] as num).toInt(),
      accountNumber: json['account_number'] ?? '',
      type: json['type'] ?? '',
      amount:
          (json['amount'] is num)
              ? (json['amount'] as num).toDouble()
              : double.parse(json['amount'].toString()),
      toAccountId:
          json['to_account_id'] == null
              ? null
              : (json['to_account_id'] is int
                  ? json['to_account_id']
                  : (json['to_account_id'] as num).toInt()),
      toAccountNumber:
          (json['to_account_number'] == null || json['to_account_number'] == '')
              ? null
              : json['to_account_number'] as String?,
      createdAt: json['created_at'] ?? '',
    );
  }
}
