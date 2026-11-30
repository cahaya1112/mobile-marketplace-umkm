import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/network/api_exception.dart';
import '../../models/app_user.dart';
import '../../models/auth_session.dart';
import '../services/auth_service.dart';

/// Menjembatani [AuthService] dengan penyimpanan token yang aman.
///
/// Token tidak pernah ditulis ke SharedPreferences biasa dan kata sandi tidak
/// pernah disimpan.
class AuthRepository {
  AuthRepository({
    required AuthService service,
    FlutterSecureStorage? storage,
  })  : _service = service,
        _storage = storage ?? const FlutterSecureStorage();

  static const String _tokenKey = 'pasar_umkm_token';
  static const String _userKey = 'pasar_umkm_user';

  final AuthService _service;
  final FlutterSecureStorage _storage;

  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    final session = await _service.login(email: email, password: password);
    await _persist(session);
    return session;
  }

  Future<AuthSession?> restoreSession() async {
    try {
      final token = await _storage.read(key: _tokenKey);
      final rawUser = await _storage.read(key: _userKey);
      if (token == null || token.isEmpty || rawUser == null) return null;

      final decoded = jsonDecode(rawUser);
      if (decoded is! Map<String, dynamic>) return null;

      return AuthSession(
        token: token,
        user: AppUser.fromJson(decoded),
      );
    } catch (error) {
      debugPrint('[AUTH] Gagal memulihkan sesi tersimpan: $error');
      await clearSession();
      return null;
    }
  }

  /// Memvalidasi token ke server dan memperbarui profil lokal.
  ///
  /// 401/403 berarti token tidak berlaku. Error jaringan tidak menghapus sesi
  /// agar pengguna tetap bisa membuka aplikasi saat offline.
  Future<AuthSession?> refreshSession(AuthSession current) async {
    try {
      final user = await _service.me(token: current.token);
      final updated = AuthSession(token: current.token, user: user);
      await _persist(updated);
      return updated;
    } on ApiException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 403) {
        await clearSession();
        return null;
      }
      rethrow;
    }
  }

  Future<void> signOut(AuthSession? session) async {
    if (session != null) {
      try {
        await _service.logout(token: session.token);
      } on ApiException catch (error) {
        // Logout lokal tetap dilakukan agar pengguna tidak terjebak.
        debugPrint('[AUTH] Logout server gagal: ${error.message}');
      }
    }
    await clearSession();
  }

  Future<void> clearSession() async {
    try {
      await _storage.delete(key: _tokenKey);
      await _storage.delete(key: _userKey);
    } catch (error) {
      debugPrint('[AUTH] Gagal menghapus sesi: $error');
    }
  }

  Future<void> _persist(AuthSession session) async {
    try {
      await _storage.write(key: _tokenKey, value: session.token);
      await _storage.write(
        key: _userKey,
        value: jsonEncode(session.user.toJson()),
      );
    } catch (error) {
      // Penyimpanan aman bisa tidak tersedia di sebagian browser.
      // Sesi tetap hidup di memori selama aplikasi berjalan.
      debugPrint('[AUTH] Gagal menyimpan sesi secara aman: $error');
    }
  }
}
