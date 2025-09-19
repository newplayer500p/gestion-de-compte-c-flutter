// lib/services/compte_service.dart
import 'package:dio/dio.dart';
import 'api_service.dart';

class CompteService {
  CompteService._internal();
  static final CompteService instance = CompteService._internal();

  final Dio _dio = ApiService.instance.dio;

  Future<Map<String, dynamic>> getAccountDetails(String accountNumber) async {
    // Suppose backend endpoint /account/details?account_number=...
    final res = await _dio.get(
      '/account/details',
      queryParameters: {'account_number': accountNumber},
    );
    return res.data is Map
        ? Map<String, dynamic>.from(res.data)
        : {'data': res.data};
  }

  Future<double> getBalance(String accountNumber) async {
    final res = await _dio.get(
      '/account/balance',
      queryParameters: {'account_number': accountNumber},
    );
    // res could be { balance: 123.45 } or similar
    final data = res.data as Map<String, dynamic>;
    return (data['balance'] as num).toDouble();
  }

  Future<void> deleteAccount(String accountNumber) async {
    // Suppose endpoint DELETE /account/delete with body account_number
    await _dio.delete(
      '/account/delete',
      data: {'account_number': accountNumber},
    );
  }
}
