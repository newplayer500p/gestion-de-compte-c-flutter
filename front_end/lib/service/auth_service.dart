// lib/services/auth_service.dart
import 'package:dio/dio.dart';
import 'api_service.dart';

class AuthService {
  AuthService._internal();
  static final AuthService _instance = AuthService._internal();
  static AuthService get instance => _instance;

  final Dio _dio = ApiService.instance.dio;

  Future<Map<String, dynamic>> login({
    required String accountNumber,
    required String password,
  }) async {
    final response = await _dio.post(
      '/login',
      data: {'account_number': accountNumber, 'password': password},
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> signUp({
    required String name,
    required String email,
    required String numeroCin,
    required String password,
  }) async {
    final response = await _dio.post(
      '/signUp',
      data: {
        'name': name,
        'email': email,
        'numero_cin': numeroCin,
        'password': password,
      },
    );
    return _handleResponse(response);
  }

  Map<String, dynamic> _handleResponse(Response response) {
    if (response.statusCode != null &&
        response.statusCode! >= 200 &&
        response.statusCode! < 300) {
      if (response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      } else {
        return {'success': true, 'data': response.data};
      }
    } else {
      throw Exception('Erreur API: ${response.statusCode}');
    }
  }
}
