// lib/services/transaction_service.dart
import 'package:dio/dio.dart';
import 'api_service.dart';

class TransactionService {
  TransactionService._internal();
  static final TransactionService instance = TransactionService._internal();

  final Dio _dio = ApiService.instance.dio;

  Future<bool> deposit(String accountNumber, double amount) async {
    try {
      final res = await _dio.post(
        '/transaction/deposit',
        data: {'account_number': accountNumber, 'amount': amount},
      );
      return res.statusCode == 200;
    } on DioError catch (e) {
      _handleDioError(e);
      return false;
    } catch (e) {
      print('Erreur inconnue: $e');
      return false;
    }
  }

  Future<bool> withdraw(String accountNumber, double amount) async {
    try {
      final res = await _dio.post(
        '/transaction/withdraw',
        data: {'account_number': accountNumber, 'amount': amount},
      );
      return res.statusCode == 200;
    } on DioError catch (e) {
      _handleDioError(e);
      return false;
    } catch (e) {
      print('Erreur inconnue: $e');
      return false;
    }
  }

  Future<bool> transfer(
    String fromAccount,
    String toAccount,
    double amount,
  ) async {
    try {
      final res = await _dio.post(
        '/transaction/transfer',
        data: {
          'from_account': fromAccount,
          'to_account': toAccount,
          'amount': amount,
        },
      );
      return res.statusCode == 200;
    } on DioError catch (e) {
      _handleDioError(e);
      return false;
    } catch (e) {
      print('Erreur inconnue: $e');
      return false;
    }
  }

  void _handleDioError(DioError e) {
    if (e.response != null) {
      switch (e.response?.statusCode) {
        case 400:
          print('Erreur 400: Requête invalide');
          break;
        case 401:
          print('Erreur 401: Non autorisé');
          break;
        case 403:
          print('Erreur 403: Interdit');
          break;
        case 500:
          print('Erreur 500: Erreur serveur');
          break;
        default:
          print('Erreur HTTP: ${e.response?.statusCode}');
      }
      print('Détails: ${e.response?.data}');
    } else {
      print('Erreur réseau ou timeout: ${e.message}');
    }
  }
}
