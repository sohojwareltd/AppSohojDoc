import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  Env._();

  /// Base URL including `/api`, no trailing slash.
  static String get apiBaseUrl {
    final v = dotenv.env['API_BASE_URL']?.trim();
    if (v == null || v.isEmpty) {
      throw StateError(
        'API_BASE_URL is missing. Copy .env.example to .env and set your Laravel API base URL.',
      );
    }
    return v.endsWith('/') ? v.substring(0, v.length - 1) : v;
  }

  /// Scheme + host (+ port) for resolving relative `storage/...` URLs from Laravel `asset()`.
  static String get apiOrigin => Uri.parse(apiBaseUrl).origin;

  /// Absolute URL for a path or URL returned by the API (e.g. `/storage/...`).
  static String resolveMediaUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    final t = url.trim();
    if (t.startsWith('http://') || t.startsWith('https://')) return t;
    return '$apiOrigin${t.startsWith('/') ? t : '/$t'}';
  }
}
