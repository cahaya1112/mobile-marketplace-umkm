import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../data/repositories/auth_repository.dart';
import '../models/auth_session.dart';

enum AuthStatus { initializing, signedOut, authenticated, guest }

/// State autentikasi tunggal untuk seluruh aplikasi.
class AuthController extends ChangeNotifier {
  AuthController({required AuthRepository repository})
      : _repository = repository;

  final AuthRepository _repository;

  AuthStatus _status = AuthStatus.initializing;
  AuthSession? _session;
  bool _isSubmitting = false;
  bool _isRefreshing = false;
  String? _error;

  AuthStatus get status => _status;
  AuthSession? get session => _session;
  bool get isSubmitting => _isSubmitting;
  bool get isRefreshing => _isRefreshing;
  String? get error => _error;
  bool get isGuest => _status == AuthStatus.guest;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  Future<void> bootstrap() async {
    final started = DateTime.now();
    _status = AuthStatus.initializing;
    notifyListeners();

    var restored = await _repository.restoreSession();
    if (restored != null) {
      try {
        restored = await _repository.refreshSession(restored);
      } on ApiException catch (error) {
        debugPrint('[AUTH] Validasi sesi gagal: ${error.message}');
        // Error jaringan/server tidak membuang sesi lokal.
      } catch (error) {
        debugPrint('[AUTH] Validasi sesi gagal: $error');
      }
    }

    _session = restored;
    _status = restored == null ? AuthStatus.signedOut : AuthStatus.authenticated;

    // Jeda minimum agar splash tidak berkedip.
    const minimum = Duration(milliseconds: 900);
    final elapsed = DateTime.now().difference(started);
    if (elapsed < minimum) {
      await Future<void>.delayed(minimum - elapsed);
    }
    notifyListeners();
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    if (_isSubmitting) return false;

    _isSubmitting = true;
    _error = null;
    notifyListeners();

    try {
      final session = await _repository.signIn(
        email: email.trim(),
        password: password,
      );
      _session = session;
      _status = AuthStatus.authenticated;
      return true;
    } on ApiException catch (error) {
      _error = error.message;
      _status = AuthStatus.signedOut;
      return false;
    } catch (error) {
      debugPrint('[AUTH] Login gagal: $error');
      _error = 'Terjadi kesalahan tak terduga. Coba lagi.';
      _status = AuthStatus.signedOut;
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void continueAsGuest() {
    _session = null;
    _error = null;
    _status = AuthStatus.guest;
    notifyListeners();
  }

  void backToLogin() {
    _session = null;
    _error = null;
    _status = AuthStatus.signedOut;
    notifyListeners();
  }

  Future<void> signOut() async {
    if (_isSubmitting) return;
    _isSubmitting = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.signOut(_session);
    } finally {
      _session = null;
      _isSubmitting = false;
      _status = AuthStatus.signedOut;
      notifyListeners();
    }
  }

  Future<bool> refreshProfile() async {
    final current = _session;
    if (current == null || _isRefreshing) return false;

    _isRefreshing = true;
    _error = null;
    notifyListeners();

    try {
      final updated = await _repository.refreshSession(current);
      if (updated == null) {
        _session = null;
        _status = AuthStatus.signedOut;
        _error = 'Sesi berakhir. Silakan masuk kembali.';
        return false;
      }
      _session = updated;
      return true;
    } on ApiException catch (error) {
      _error = error.message;
      return false;
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }
}
