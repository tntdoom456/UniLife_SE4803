import 'package:dio/dio.dart';
import 'api_config.dart';
import 'token_storage.dart';

class ApiClient {
  final TokenStorage _tokenStorage;
  late final Dio dio;

  /// Callback opsional ketika server mengembalikan 401 (token kedaluwarsa)
  void Function()? onUnauthorized;

  ApiClient(this._tokenStorage) {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final path = error.requestOptions.path;
          final isAuthEndpoint =
              path.contains('/auth/login') || path.contains('/auth/register');

          if (error.response?.statusCode == 401 && !isAuthEndpoint) {
            await _tokenStorage.deleteToken();
            onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  /// Ekstrak pesan error NestJS (mendukung string tunggal maupun array dari ValidationPipe)
  static String extractErrorMessage(Object error) {
    if (error is DioException) {
      final statusCode = error.response?.statusCode ?? 0;
      if (statusCode >= 500) {
        return 'Server sedang bermasalah atau database tidak aktif. Coba lagi nanti.';
      }
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final msg = data['message'];
        if (msg is List && msg.isNotEmpty) {
          return msg.first.toString();
        }
        if (msg is String && msg.isNotEmpty) {
          return msg;
        }
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.connectionError) {
        return 'Tidak dapat terhubung ke server. Pastikan backend NestJS sedang berjalan.';
      }
    }
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}