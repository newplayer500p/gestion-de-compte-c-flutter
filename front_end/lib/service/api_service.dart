// lib/services/api_service.dart
import 'package:dio/dio.dart';
import '../config/constantes.dart';
import 'stockage_local.dart';

class ApiService {
  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: Constantes.baseUrl,
        connectTimeout: Duration(seconds: Constantes.timeoutSeconds),
        receiveTimeout: Duration(seconds: Constantes.timeoutSeconds),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Interceptor: inject token if present
    // api_service.dart
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await StockageLocal.instance.read('token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          } else {
            // Remove any existing authorization header if no token
            options.headers.remove('Authorization');
          }
          return handler.next(options);
        },
        onError: (DioError error, handler) async {
          if (error.response?.statusCode == 401) {
            // Token expired or invalid
            await StockageLocal.instance.delete('token');
            ApiService.instance.clearToken();
          }
          return handler.next(error);
        },
      ),
    );
  }

  static final ApiService _instance = ApiService._internal();
  static ApiService get instance => _instance;

  late final Dio _dio;
  Dio get dio => _dio;

  /// Optionally let providers set token explicitly (not required by interceptor)
  void setToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void clearToken() {
    _dio.options.headers.remove('Authorization');
  }
}
