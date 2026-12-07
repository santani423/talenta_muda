import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/api_config.dart';
import '../dummy/dummy_data.dart';
import '../models/registration.dart';
import 'auth_repository.dart';

/// Hasil registrasi dari server.
class RegistrationResult {
  const RegistrationResult({
    required this.verificationRequired,
    required this.message,
  });

  /// True bila akun baru harus diverifikasi lewat email sebelum bisa login
  /// (REGISTRATION_EMAIL_VERIFICATION di .env Laravel).
  final bool verificationRequired;
  final String message;
}

/// Kontrak registrasi peserta.
abstract interface class RegistrationRepository {
  /// Kelas aktif yang dapat dipilih di form registrasi.
  Future<List<ClassGroup>> getClasses();

  /// Melempar [AuthException] bila registrasi ditolak (mis. email terdaftar)
  /// atau server tidak dapat dihubungi.
  Future<RegistrationResult> register(RegistrationRequest request);
}

/// Registrasi melalui API Laravel: `GET /api/kelas` dan `POST /api/register`.
class ApiRegistrationRepository implements RegistrationRepository {
  ApiRegistrationRepository({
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

  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  @override
  Future<List<ClassGroup>> getClasses() async {
    final body = await _send(
      () => _client.get(Uri.parse('$_baseUrl/api/kelas'), headers: _headers),
    );
    final data = body['data'];
    if (data is! List) {
      throw const AuthException('Daftar kelas dari server tidak valid.');
    }
    return [
      for (final item in data.whereType<Map<String, dynamic>>())
        ClassGroup(id: '${item['id']}', name: '${item['nama_kelas']}'),
    ];
  }

  @override
  Future<RegistrationResult> register(RegistrationRequest request) async {
    final body = await _send(
      () => _client.post(
        Uri.parse('$_baseUrl/api/register'),
        headers: _headers,
        body: jsonEncode({
          'nama': request.name,
          'email': request.email,
          'tempat_lahir': request.birthPlace,
          'tanggal_lahir': _isoDate(request.birthDate),
          'gender': request.gender.apiValue,
          'kelas_id': request.classId,
          'password': request.password,
        }),
      ),
    );
    return RegistrationResult(
      verificationRequired: body['verification_required'] == true,
      message: body['message'] is String
          ? body['message'] as String
          : 'Registrasi berhasil.',
    );
  }

  /// Mengirim request dan mengubah kegagalan menjadi [AuthException] dengan
  /// pesan yang dapat ditampilkan ke peserta.
  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout);
    } on TimeoutException {
      throw const AuthException(
        'Server tidak merespons. Periksa koneksi internet lalu coba lagi.',
      );
    } on Exception {
      throw const AuthException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet lalu coba '
        'lagi.',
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

    if (status == 422) {
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) {
          throw AuthException('${first.first}');
        }
      }
    }
    if (status == 429) {
      throw const AuthException(
        'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.',
      );
    }
    if (status < 500 && body['message'] is String) {
      throw AuthException(body['message'] as String);
    }
    throw AuthException(
      'Terjadi kesalahan di server ($status). Coba lagi nanti.',
    );
  }

  static String _isoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

/// Simulasi registrasi lokal (dipakai di test).
class DummyRegistrationRepository implements RegistrationRepository {
  DummyRegistrationRepository({
    this.latency = const Duration(milliseconds: 1200),
    this.verificationRequired = false,
  });

  final Duration latency;
  final bool verificationRequired;

  final Set<String> _registeredEmails = {DummyData.demoEmail.toLowerCase()};

  @override
  Future<List<ClassGroup>> getClasses() async {
    await Future<void>.delayed(latency ~/ 3);
    return DummyData.classes;
  }

  @override
  Future<RegistrationResult> register(RegistrationRequest request) async {
    await Future<void>.delayed(latency);
    final email = request.email.trim().toLowerCase();
    if (!_registeredEmails.add(email)) {
      throw const AuthException(
        'Email sudah terdaftar. Gunakan email lain atau masuk dengan email '
        'tersebut.',
      );
    }
    return RegistrationResult(
      verificationRequired: verificationRequired,
      message: 'Registrasi berhasil.',
    );
  }
}
