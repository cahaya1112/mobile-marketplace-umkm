import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'api_exception.dart';

/// Pembungkus tunggal seluruh panggilan HTTP ke Laravel.
///
/// Tanggung jawab:
/// - menyusun URL & query string,
/// - header `Accept`, `Content-Type`, dan `Authorization: Bearer`,
/// - timeout,
/// - parsing JSON yang aman (termasuk respons kosong / HTML error),
/// - memetakan status HTTP menjadi [ApiException] berbahasa Indonesia.
class ApiClient {
  ApiClient({
    http.Client? client,
    String? baseUrl,
    this.timeout = const Duration(seconds: 15),
  })  : _client = client ?? http.Client(),
        baseUrl = baseUrl ?? ApiConfig.baseUrl;

  static const String _log = '[API]';

  final http.Client _client;
  final String baseUrl;
  final Duration timeout;

  Map<String, String> _headers({String? token, bool hasBody = false}) {
    return <String, String>{
      'Accept': 'application/json',
      if (hasBody) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    String? token,
  }) {
    return _send('GET', path, query: query, token: token);
  }

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) {
    return _send('POST', path, body: body, token: token);
  }

  Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) {
    return _send('PATCH', path, body: body, token: token);
  }

  Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) {
    return _send('DELETE', path, body: body, token: token);
  }

  Uri buildUri(String path, [Map<String, dynamic>? query]) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$baseUrl$cleanPath');
    if (query == null || query.isEmpty) return uri;

    final params = <String, String>{...uri.queryParameters};
    query.forEach((key, value) {
      if (value == null) return;
      final text = value.toString().trim();
      if (text.isEmpty) return;
      params[key] = text;
    });

    return uri.replace(queryParameters: params);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? query,
    String? token,
  }) async {
    final uri = buildUri(path, query);
    final headers = _headers(token: token, hasBody: body != null);

    if (kDebugMode) debugPrint('$_log -> $method ${uri.toString()}');

    late http.Response response;
    try {
      final encodedBody = body == null ? null : jsonEncode(body);
      final future = switch (method) {
        'GET' => _client.get(uri, headers: headers),
        'POST' => _client.post(uri, headers: headers, body: encodedBody),
        'PATCH' => _client.patch(uri, headers: headers, body: encodedBody),
        'DELETE' => _client.delete(uri, headers: headers, body: encodedBody),
        _ => throw ApiException('Metode HTTP $method belum didukung.'),
      };
      response = await future.timeout(timeout);
    } on TimeoutException {
      if (kDebugMode) debugPrint('$_log x timeout ${timeout.inSeconds}s $method $path');
      throw const ApiException(
        'Server tidak merespons. Periksa koneksi atau alamat API.',
        isNetworkError: true,
      );
    } on ApiException {
      rethrow;
    } catch (error) {
      if (kDebugMode) debugPrint('$_log x koneksi gagal: $error');
      throw ApiException(
        'Tidak dapat terhubung ke $baseUrl. Pastikan server Node.js + Express berjalan '
        'dan alamat API dapat dijangkau perangkat.',
        isNetworkError: true,
      );
    }

    if (kDebugMode) {
      debugPrint('$_log <- HTTP ${response.statusCode} $method $path');
      if (response.statusCode >= 400 && response.body.isNotEmpty) {
        debugPrint('$_log body: ${_shorten(response.body)}');
      }
    }

    final decoded = _decode(response.bodyBytes);
    final status = response.statusCode;

    if (status >= 200 && status < 300) {
      return decoded;
    }

    throw _exceptionFor(status, decoded);
  }

  dynamic _decode(List<int> bytes) {
    if (bytes.isEmpty) return <String, dynamic>{};
    try {
      final text = utf8.decode(bytes);
      if (text.trim().isEmpty) return <String, dynamic>{};
      return jsonDecode(text);
    } catch (_) {
      if (kDebugMode) debugPrint('$_log respons bukan JSON yang valid');
      return <String, dynamic>{};
    }
  }

  ApiException _exceptionFor(int status, dynamic decoded) {
    final payload = decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{};
    final serverMessage = payload['message'];
    final fieldErrors = _parseFieldErrors(payload['errors']);
    final firstFieldError = fieldErrors.values
        .expand((messages) => messages)
        .cast<String?>()
        .firstWhere((message) => message != null && message.isNotEmpty,
            orElse: () => null);

    String defaultMessage;
    switch (status) {
      case 400:
        defaultMessage = 'Permintaan belum lengkap atau tidak valid.';
      case 401:
        defaultMessage = 'Sesi tidak valid atau sudah berakhir. Silakan masuk kembali.';
      case 403:
        defaultMessage = 'Akun ini tidak memiliki akses ke data tersebut.';
      case 404:
        defaultMessage = 'Data atau endpoint tidak ditemukan (HTTP 404).';
      case 405:
        defaultMessage = 'Metode permintaan tidak diizinkan oleh server.';
      case 409:
        defaultMessage = 'Permintaan bertentangan dengan data terbaru di server.';
      case 422:
        defaultMessage = firstFieldError?.toString() ??
            'Data yang dikirim belum lolos validasi server.';
      case 429:
        defaultMessage = 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';
      case 500:
      case 502:
      case 503:
      case 504:
        defaultMessage = 'Server sedang bermasalah (HTTP $status). Coba lagi nanti.';
      default:
        defaultMessage = 'Permintaan gagal (HTTP $status).';
    }

    final message = serverMessage is String && serverMessage.trim().isNotEmpty
        ? (status == 422
            ? (firstFieldError?.toString() ?? serverMessage.trim())
            : serverMessage.trim())
        : defaultMessage;

    return ApiException(
      message,
      statusCode: status,
      fieldErrors: fieldErrors,
    );
  }

  Map<String, List<String>> _parseFieldErrors(dynamic raw) {
    if (raw is! Map) return const <String, List<String>>{};
    final result = <String, List<String>>{};
    raw.forEach((key, value) {
      if (value is List) {
        result[key.toString()] =
            value.map((item) => item.toString()).toList(growable: false);
      } else if (value != null) {
        result[key.toString()] = <String>[value.toString()];
      }
    });
    return result;
  }

  String _shorten(String value) =>
      value.length <= 300 ? value : '${value.substring(0, 300)}...';
}
