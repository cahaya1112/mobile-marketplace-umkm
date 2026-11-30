import 'package:flutter/foundation.dart';

/// Konfigurasi API terpusat.
///
/// Base URL dapat diganti tanpa mengedit kode:
/// ```
/// flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api
/// ```
///
/// Nilai default menyesuaikan target:
/// - Web / desktop : http://127.0.0.1:8000/api
/// - Android emulator : http://10.0.2.2:8000/api
/// - iOS simulator / lainnya : http://127.0.0.1:8000/api
class ApiConfig {
  const ApiConfig._();

  static const String _override =
      String.fromEnvironment('API_BASE_URL', defaultValue: '');

  static String get baseUrl {
    final value = _override.trim();
    if (value.isNotEmpty) return _normalize(value);

    if (kIsWeb) return 'http://127.0.0.1:8000/api';

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'http://10.0.2.2:8000/api',
      _ => 'http://127.0.0.1:8000/api',
    };
  }

  /// Origin server Laravel tanpa prefix `/api`, dipakai untuk file storage.
  static String get serverOrigin {
    final uri = Uri.parse(baseUrl);
    final port = uri.hasPort ? ':${uri.port}' : '';
    return '${uri.scheme}://${uri.host}$port';
  }

  /// Mengubah URL gambar dari backend menjadi URL yang bisa dibuka perangkat.
  ///
  /// Laravel menghasilkan URL `asset('storage/...')`. Jika `APP_URL` backend
  /// masih `localhost`, host diganti dengan host API yang sedang dipakai
  /// (mis. 10.0.2.2 dari emulator Android atau IP LAN untuk HP fisik).
  static String? resolveMediaUrl(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return null;

    final parsed = Uri.tryParse(value);
    if (parsed == null) return value;

    if (!parsed.hasScheme) {
      final path = value.startsWith('/') ? value : '/$value';
      return '$serverOrigin$path';
    }

    const localHosts = {'localhost', '127.0.0.1', '0.0.0.0', '10.0.2.2'};
    if (!localHosts.contains(parsed.host)) return value;

    final base = Uri.parse(baseUrl);
    return Uri(
      scheme: base.scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: parsed.path,
      query: parsed.hasQuery ? parsed.query : null,
    ).toString();
  }

  static String _normalize(String value) {
    var result = value.trim();
    while (result.endsWith('/')) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }
}
