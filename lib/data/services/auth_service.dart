import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../models/app_user.dart';
import '../../models/auth_session.dart';

/// Autentikasi Laravel Sanctum untuk aplikasi mobile.
///
/// Kontrak yang tersedia di source backend:
/// - `POST /api/auth/login`  { email, password } -> token + user
/// - `GET  /api/auth/me`     (Bearer)            -> user
/// - `POST /api/auth/logout` (Bearer)
///
/// Source backend saat ini belum mendaftarkan route `/api/auth/*`. Bila route
/// tersebut 404, aplikasi menampilkan pesan yang jujur dan tetap mengizinkan
/// penjelajahan katalog publik. Endpoint `/api/user` (Sanctum) dipakai sebagai
/// fallback profil karena benar-benar ada di backend.
class AuthService {
  AuthService({required this.client});

  final ApiClient client;

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final raw = await client.post(
        '/auth/login',
        body: <String, dynamic>{
          'email': email,
          'password': password,
          'device_name': 'pasar-umkm-mobile',
        },
      );

      final root = _unwrap(raw);
      final token = _readString(root, const [
        'token',
        'access_token',
        'plain_text_token',
      ]);

      if (token == null) {
        throw const ApiException(
          'Respons login tidak memuat token. Backend sepertinya memakai login '
          'sesi web, bukan Sanctum personal access token.',
        );
      }

      final userMap = _extractUser(root);
      final user = userMap != null
          ? AppUser.fromJson(userMap)
          : await me(token: token);

      return AuthSession(token: token, user: user);
    } on ApiException catch (error) {
      if (error.statusCode == 404 || error.statusCode == 405) {
        throw const ApiException(
          'Endpoint login mobile (/api/auth/login) belum tersedia di backend. '
          'Anda tetap dapat menjelajahi katalog sebagai tamu.',
          statusCode: 404,
        );
      }
      if (error.statusCode == 401) {
        throw const ApiException(
          'Email atau kata sandi tidak sesuai.',
          statusCode: 401,
        );
      }
      if (error.statusCode == 422) {
        throw ApiException(
          error.firstFieldError ?? 'Email atau kata sandi belum valid.',
          statusCode: 422,
          fieldErrors: error.fieldErrors,
        );
      }
      rethrow;
    }
  }

  Future<AppUser> me({required String token}) async {
    dynamic raw;
    try {
      raw = await client.get('/auth/me', token: token);
    } on ApiException catch (error) {
      if (error.statusCode != 404 && error.statusCode != 405) rethrow;
      // Endpoint /api/user sudah aktif di backend (middleware auth:sanctum).
      raw = await client.get('/user', token: token);
    }

    final root = _unwrap(raw);
    final userMap = _extractUser(root) ?? root;
    if (!userMap.containsKey('email') && !userMap.containsKey('nama')) {
      throw const ApiException(
        'Respons profil pengguna tidak sesuai kontrak API.',
      );
    }
    return AppUser.fromJson(userMap);
  }

  Future<void> logout({required String token}) async {
    await client.post('/auth/logout', token: token);
  }

  Map<String, dynamic> _unwrap(dynamic raw) {
    if (raw is! Map<String, dynamic>) {
      throw const ApiException('Respons server bukan objek JSON yang valid.');
    }

    final nested = raw['data'];
    if (nested is Map<String, dynamic>) {
      final looksLikePayload = nested.containsKey('token') ||
          nested.containsKey('access_token') ||
          nested.containsKey('plain_text_token') ||
          nested.containsKey('user') ||
          nested.containsKey('nama') ||
          nested.containsKey('email');
      if (looksLikePayload) return nested;
    }
    return raw;
  }

  String? _readString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return null;
  }

  Map<String, dynamic>? _extractUser(Map<String, dynamic> root) {
    for (final key in const ['user', 'pengguna', 'profile']) {
      final value = root[key];
      if (value is Map<String, dynamic>) return value;
    }

    final nested = root['data'];
    if (nested is Map<String, dynamic>) {
      for (final key in const ['user', 'pengguna', 'profile']) {
        final value = nested[key];
        if (value is Map<String, dynamic>) return value;
      }
    }
    return null;
  }
}
