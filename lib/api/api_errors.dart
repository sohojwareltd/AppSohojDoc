import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Logs full API failure details in debug/profile (console / DevTools).
void logApiFailure(String context, Object error, [StackTrace? stackTrace]) {
  if (kReleaseMode) return;
  final buf = StringBuffer('[$context] ');
  if (error is DioException) {
    buf.writeln('DioException type=${error.type}');
    buf.writeln('uri=${error.requestOptions.uri}');
    buf.writeln('method=${error.requestOptions.method}');
    buf.writeln('statusCode=${error.response?.statusCode}');
    buf.writeln('innerErrorType=${error.error.runtimeType}');
    buf.writeln('innerError=${error.error}');
    buf.writeln('responseDataType=${error.response?.data.runtimeType}');
    buf.writeln('responseData=${error.response?.data}');
    buf.writeln('dioMessage=${error.message}');
  } else {
    buf.writeln(error.toString());
  }
  developer.log(
    buf.toString(),
    name: 'ApiErrors',
    stackTrace: stackTrace,
    level: 900,
  );
}

String _firstValidationMessage(Map<String, dynamic> map) {
  final errs = map['errors'];
  if (errs is! Map) return '';
  for (final v in errs.values) {
    if (v is List && v.isNotEmpty) {
      final first = v.first;
      if (first is String && first.isNotEmpty) return first;
    }
  }
  return '';
}

String messageFromDio(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final fieldMsg = _firstValidationMessage(map);
      if (fieldMsg.isNotEmpty) {
        return fieldMsg;
      }
      final msg = map['message'];
      if (msg is String && msg.isNotEmpty) {
        return msg;
      }
    } else if (data is String && data.trim().isNotEmpty) {
      final s = data.trim();
      return s.length > 200 ? '${s.substring(0, 200)}…' : s;
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Check your network and API URL.';
      case DioExceptionType.connectionError:
        return 'Could not reach the server. Check API_BASE_URL and that the backend is running.';
      case DioExceptionType.badCertificate:
        return 'Secure connection failed (certificate).';
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        break;
    }

    final inner = error.error?.toString();
    if (inner != null && inner.isNotEmpty) {
      return inner;
    }
    final sc = error.response?.statusCode;
    if (sc != null) {
      return 'Request failed with status $sc.';
    }
    if (error.message != null && error.message!.isNotEmpty) {
      return error.message!;
    }
    return 'Network error (${error.type}).';
  }

  if (error is Error) {
    return error.toString();
  }
  return 'Something went wrong. Please try again.';
}
