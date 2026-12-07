import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:psikotest/data/models/registration.dart';
import 'package:psikotest/data/repositories/auth_repository.dart';
import 'package:psikotest/data/repositories/registration_repository.dart';

const _baseUrl = 'http://server.test';

final _request = RegistrationRequest(
  name: 'Budi Santoso',
  email: 'budi@example.com',
  birthPlace: 'Bandung',
  birthDate: DateTime(2005, 1, 9),
  gender: Gender.male,
  classId: '2',
  password: 'rahasia123',
);

ApiRegistrationRepository _repo(MockClientHandler handler) =>
    ApiRegistrationRepository(client: MockClient(handler), baseUrl: _baseUrl);

http.Response _json(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  test('getClasses membaca daftar kelas dari /api/kelas', () async {
    final repo = _repo((req) async {
      expect(req.method, 'GET');
      expect(req.url.toString(), '$_baseUrl/api/kelas');
      expect(req.headers['Accept'], 'application/json');
      return _json({
        'data': [
          {'id': 1, 'nama_kelas': 'Batch 1'},
          {'id': 2, 'nama_kelas': 'Batch 2'},
        ],
      }, 200);
    });

    final classes = await repo.getClasses();
    expect(classes.map((c) => c.id), ['1', '2']);
    expect(classes.map((c) => c.name), ['Batch 1', 'Batch 2']);
  });

  test('register mengirim field sesuai form web', () async {
    late Map<String, dynamic> sent;
    final repo = _repo((req) async {
      expect(req.method, 'POST');
      expect(req.url.toString(), '$_baseUrl/api/register');
      sent = jsonDecode(req.body) as Map<String, dynamic>;
      return _json({
        'message': 'Registrasi berhasil. Akun Anda sudah aktif, silakan login.',
        'verification_required': false,
      }, 201);
    });

    final result = await repo.register(_request);
    expect(sent, {
      'nama': 'Budi Santoso',
      'email': 'budi@example.com',
      'tempat_lahir': 'Bandung',
      'tanggal_lahir': '2005-01-09',
      'gender': 'Laki - Laki',
      'kelas_id': '2',
      'password': 'rahasia123',
    });
    expect(result.verificationRequired, isFalse);
  });

  test('register membaca verification_required dari server', () async {
    final repo = _repo(
      (_) async => _json({
        'message': 'Registrasi berhasil. Silakan cek email.',
        'verification_required': true,
      }, 201),
    );
    expect((await repo.register(_request)).verificationRequired, isTrue);
  });

  test('error validasi 422 menampilkan pesan pertama dari server', () {
    final repo = _repo(
      (_) async => _json({
        'message': 'Email sudah terdaftar.',
        'errors': {
          'email': ['Email sudah terdaftar. Gunakan email lain.'],
        },
      }, 422),
    );
    expect(
      repo.register(_request),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          'Email sudah terdaftar. Gunakan email lain.',
        ),
      ),
    );
  });

  test('server error dan koneksi gagal menjadi AuthException', () async {
    final serverError = _repo((_) async => http.Response('<html>', 500));
    await expectLater(
      serverError.register(_request),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          contains('kesalahan di server (500)'),
        ),
      ),
    );

    final offline = _repo((_) async => throw http.ClientException('offline'));
    await expectLater(
      offline.getClasses(),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          contains('Tidak dapat terhubung ke server'),
        ),
      ),
    );
  });
}
