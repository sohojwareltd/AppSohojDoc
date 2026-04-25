import 'package:dio/dio.dart';

import '../core/env.dart';

/// Dio client for Laravel `/api` (base URL includes `/api`, paths start with `/`).
class ApiClient {
  ApiClient()
      : dio = Dio(
          BaseOptions(
            baseUrl: Env.apiBaseUrl,
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 30),
            headers: {
              'Accept': 'application/json',
            },
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final t = _token;
          if (t != null && t.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $t';
          } else {
            options.headers.remove('Authorization');
          }
          return handler.next(options);
        },
      ),
    );
  }

  final Dio dio;
  String? _token;

  void setToken(String? token) {
    final t = token?.trim();
    _token = (t == null || t.isEmpty) ? null : t;
  }

  bool get hasToken => _token != null && _token!.isNotEmpty;
}
