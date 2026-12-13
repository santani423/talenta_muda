import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// Galat dari API Laravel dengan pesan yang siap ditampilkan ke peserta.
class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.code,
    this.data,
    this.isNetworkError = false,
  });

  final String message;

  /// Status HTTP, atau null bila server tidak dapat dihubungi.
  final int? statusCode;

  /// Kode singkat dari server (mis. `part_selesai`, `part_terkunci`).
  final String? code;

  /// Data tambahan dari server (mis. status ujian terbaru pada 409).
  final Map<String, dynamic>? data;

  /// True bila gagal karena koneksi/timeout (perlu dicoba lagi).
  final bool isNetworkError;

  bool get isUnauthorized => statusCode == 401;

  bool get isConflict => statusCode == 409;

  @override
  String toString() => message;
}

/// Klien HTTP JSON untuk `/api/peserta/*` dengan Bearer token.
class ApiClient {
  ApiClient({
    http.Client? client,
    String baseUrl = ApiConfig.baseUrl,
    this.timeout = ApiConfig.timeout,
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl.endsWith('/')
           ? baseUrl.substring(0, baseUrl.length - 1)
           : baseUrl;

  final http.Client _client;
  final String _baseUrl;
  final Duration timeout;

  /// Token login peserta; diisi setelah login/memulihkan sesi.
  String? token;

  Map<String, String> get _headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Uri _uri(String path) => Uri.parse('$_baseUrl/api/$path');

  Future<Map<String, dynamic>> get(String path) =>
      _send(() => _client.get(_uri(path), headers: _headers));

  Future<Map<String, dynamic>> post(String path, [Object? body]) => _send(
    () => _client.post(
      _uri(path),
      headers: _headers,
      body: body == null ? null : jsonEncode(body),
    ),
  );

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout);
    } on TimeoutException {
      throw const ApiException(
        'Server tidak merespons. Periksa koneksi internet lalu coba lagi.',
        isNetworkError: true,
      );
    } on Exception {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet lalu coba '
        'lagi.',
        isNetworkError: true,
      );
    }

    Map<String, dynamic> body = const {};
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) body = decoded;
    } on FormatException {
      // Bukan JSON (mis. halaman error HTML); ditangani di bawah.
    }

    final status = response.statusCode;
    if (status >= 200 && status < 300) return body;

    final message = body['message'];
    final data = body['data'];
    if (status == 422) {
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) {
          throw ApiException('${first.first}', statusCode: status);
        }
      }
    }
    if (status == 429) {
      throw const ApiException(
        'Terlalu banyak permintaan. Tunggu sebentar lalu coba lagi.',
        statusCode: 429,
        isNetworkError: true,
      );
    }
    if (status < 500 && message is String) {
      throw ApiException(
        message,
        statusCode: status,
        code: body['kode'] is String ? body['kode'] as String : null,
        data: data is Map<String, dynamic> ? data : null,
      );
    }
    throw ApiException(
      'Terjadi kesalahan di server ($status). Coba lagi nanti.',
      statusCode: status,
      isNetworkError: status >= 500,
    );
  }
}
