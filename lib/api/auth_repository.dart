import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_client.dart';
import 'api_errors.dart';

const _kToken = 'medicare_auth_token';

/// Sanctum token + auth endpoints.
class AuthRepository {
  AuthRepository._();

  static final AuthRepository instance = AuthRepository._();

  final ApiClient client = ApiClient();
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<void> restoreToken() async {
    final t = await _storage.read(key: _kToken);
    client.setToken(t);
  }

  Future<void> persistToken(String token) async {
    await _storage.write(key: _kToken, value: token);
    client.setToken(token);
  }

  Future<void> clearToken() async {
    await _storage.delete(key: _kToken);
    client.setToken(null);
  }

  /// Returns true if a valid session exists.
  Future<bool> validateSession() async {
    await restoreToken();
    if (!client.hasToken) return false;
    try {
      await client.dio.get<Map<String, dynamic>>('/auth/me');
      return true;
    } on DioException {
      await clearToken();
      return false;
    }
  }

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final res = await client.dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {
        'username': username.trim(),
        'password': password,
        'device_name': 'sohojdoctor-flutter',
      },
    );
    final data = res.data;
    final token = data?['token'] as String?;
    if (token == null || token.isEmpty) {
      throw StateError('Missing token in login response');
    }
    await persistToken(token);
    final user = data?['user'] as Map<String, dynamic>?;
    return user ?? {};
  }

  Future<Map<String, dynamic>> register({
    required String name,
    String? email,
    String? phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    final res = await client.dio.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'name': name.trim(),
        if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        'password': password,
        'password_confirmation': passwordConfirmation,
        'device_name': 'sohojdoctor-flutter',
      },
    );
    final data = res.data;
    final token = data?['token'] as String?;
    if (token == null || token.isEmpty) {
      throw StateError('Missing token in register response');
    }
    await persistToken(token);
    final user = data?['user'] as Map<String, dynamic>?;
    return user ?? {};
  }

  Future<void> logout() async {
    try {
      if (client.hasToken) {
        await client.dio.post<void>('/auth/logout');
      }
    } catch (_) {
      // ignore network errors on logout
    }
    await clearToken();
  }

  Future<Map<String, dynamic>> me() async {
    final res = await client.dio.get<Map<String, dynamic>>('/auth/me');
    final user = res.data?['user'] as Map<String, dynamic>?;
    if (user == null) throw StateError('Invalid /auth/me response');
    return user;
  }

  Future<void> forgotPassword(String username) async {
    await client.dio.post<void>(
      '/auth/forgot-password',
      data: {'username': username.trim()},
    );
  }

  Future<void> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    await client.dio.post<void>(
      '/auth/reset-password',
      data: {
        'email': email.trim(),
        'token': token.trim(),
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
  }

  Future<void> resendVerificationEmail() async {
    await client.dio.post<void>('/auth/email/resend');
  }

  String readableError(Object e) => messageFromDio(e);
}
