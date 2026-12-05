import '../dummy/dummy_data.dart';
import '../models/participant.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Kontrak autentikasi. Tahap berikutnya cukup menambahkan implementasi
/// berbasis Laravel API tanpa mengubah UI.
abstract interface class AuthRepository {
  Future<Participant> login({
    required String identifier,
    required String password,
  });

  Future<void> logout();
}

/// Simulasi login lokal menggunakan akun demo.
class DummyAuthRepository implements AuthRepository {
  const DummyAuthRepository({
    this.latency = const Duration(milliseconds: 1200),
  });

  final Duration latency;

  @override
  Future<Participant> login({
    required String identifier,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    final id = identifier.trim().toLowerCase();
    final matchesIdentifier =
        id == DummyData.demoEmail.toLowerCase() ||
        id == DummyData.demoParticipantNumber.toLowerCase();
    if (!matchesIdentifier || password != DummyData.demoPassword) {
      throw const AuthException(
        'Email/No. Peserta atau password salah. Periksa kembali data Anda.',
      );
    }
    return DummyData.participant;
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }
}
