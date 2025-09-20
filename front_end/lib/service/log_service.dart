// lib/services/compte_service.dart
// import 'dart:convert';
// import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:frontend/models/transaction_models.dart';
import 'api_service.dart';

class LogService {
  LogService._internal();
  static final LogService instance = LogService._internal();

  final Dio _dio = ApiService.instance.dio;

  Future<List<TransactionLog>> getLogDetails(String accountNumber) async {
    // Suppose backend endpoint /account/details?account_number=...
    final res = await _dio.get(
      '/log',
      queryParameters: {'account_number': accountNumber},
    );

    if (res.statusCode == 200) {
      final Map<String, dynamic> body = res.data as Map<String, dynamic>;
      final List<dynamic> list = body['transactions'] ?? [];
      return list
          .map((e) => TransactionLog.fromJson(e as Map<String, dynamic>))
          .toList();
    } else if (res.statusCode == 401) {
      throw Exception('Unauthorized. Token invalide ou expiré.');
    } else if (res.statusCode == 403) {
      throw Exception('Forbidden.');
    } else {
      String msg = 'Erreur serveur (${res.statusCode})';
      try {
        final Map<String, dynamic> err = res.data as Map<String, dynamic>;
        if (err.containsKey('error')) msg = err['error'];
      } catch (_) {}
      throw Exception(msg);
    }
  }
}
