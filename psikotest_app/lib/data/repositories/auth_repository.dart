import '../../core/network/api_client.dart';
import '../models/participant.dart';
import '../storage/session_storage.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Kontrak autentikasi peserta.
abstract interface class AuthRepository {
  /// Melempar [AuthException] bila kredensial ditolak atau server tidak
  /// dapat dihubungi.
  Future<Participant> login({required String email, required String password});

  /// Memulihkan sesi dari token tersimpan. Mengembalikan null bila belum
  /// login atau token sudah tidak berlaku.
  Future<Participant?> restoreSession();

  Future<void> logout();
}

/// Login ke Laravel: `POST /api/peserta/login` (akun yang sama dengan
/// website). Token disimpan agar ujian dapat dilanjutkan setelah aplikasi
/// ditutup.
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository({required this.client, required this.storage});

  final ApiClient client;
  final SessionStorage storage;

  @override
  Future<Participant> login({
    required String email,
    required String password,
  }) async {
    try {
      final body = await client.post('peserta/login', {
        'email': email.trim(),
        'password': password,
      });
      final token = body['token'];
      final profile = body['peserta'];
      if (token is! String || profile is! Map<String, dynamic>) {
        throw const AuthException('Respons login dari server tidak valid.');
      }
      client.token = token;
      await storage.writeToken(token);
      await storage.writeProfile(profile);
      return Participant.fromJson(profile);
    } on ApiException catch (e) {
      throw AuthException(e.message);
    }
  }

  @override
  Future<Participant?> restoreSession() async {
    final token = await storage.readToken();
    if (token == null) return null;
    client.token = token;
    try {
      final body = await client.get('peserta/profil');
      final profile = body['data'];
      if (profile is Map<String, dynamic>) {
        await storage.writeProfile(profile);
        return Participant.fromJson(profile);
      }
    } on ApiException catch (e) {
      if (e.isUnauthorized || e.statusCode == 403) {
        await _clear();
        return null;
      }
      // Offline: tetap masuk dengan profil terakhir; data ujian dimuat ulang
      // dari server saat koneksi kembali.
      final cached = await storage.readProfile();
      if (cached != null) return Participant.fromJson(cached);
      rethrow;
    }
    return null;
  }

  @override
  Future<void> logout() async {
    try {
      if (client.token != null) await client.post('peserta/logout');
    } on ApiException {
      // Token tetap dihapus dari perangkat meskipun server tidak terjangkau.
    }
    await _clear();
  }

  Future<void> _clear() async {
    client.token = null;
    await storage.clear();
  }
}
