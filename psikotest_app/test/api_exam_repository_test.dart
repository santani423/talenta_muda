import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:psikotest/core/network/api_client.dart';
import 'package:psikotest/data/models/exam.dart';
import 'package:psikotest/data/repositories/auth_repository.dart';
import 'package:psikotest/data/repositories/exam_repository.dart';
import 'package:psikotest/data/storage/session_storage.dart';

const _base = 'http://server.test';

http.Response _json(Object body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// Contoh respons `GET /api/peserta/ujian/{kode}` dari UjianPesertaService.
final _session = {
  'ujian': {
    'kode': 'merge_ujian_1',
    'nama': 'Tes Kepribadian',
    'status': 'berlangsung',
    'jumlah_part': 2,
    'part_selesai': 1,
    'part_aktif': 'part1_2',
    'parts': [
      {
        'kode': 'part1_1',
        'nama': 'Part 1.1',
        'urutan': 1,
        'jenis': 'pg',
        'status': 'selesai',
      },
      {
        'kode': 'part1_2',
        'nama': 'Part 1.2',
        'urutan': 2,
        'jenis': 'visual',
        'status': 'tersedia',
      },
    ],
  },
  'part': {
    'kode': 'part1_2',
    'nama': 'Part 1.2',
    'urutan': 2,
    'jenis': 'visual',
    'status': 'tersedia',
    'sudah_dimulai': false,
    'instruksi': [
      {'judul': 'part 1.2.', 'isi': 'Pilih <b>dua</b> gambar.'},
    ],
    'contoh_soal': [
      {
        'id': 1,
        'soal': null,
        'pilihan': [
          for (final c in ['A', 'B', 'C', 'D', 'E'])
            {
              'kode': c,
              'label': c,
              'isi': {'tipe': 'gambar', 'isi': '$_base/$c.png'},
            },
        ],
        'maks_pilihan': 2,
        'input': 'pilihan',
        'kunci_contoh': ['A', 'C'],
      },
    ],
  },
};

void main() {
  late MemorySessionStorage storage;
  late ApiClient client;
  late List<http.Request> requests;

  void serve(Future<http.Response> Function(http.Request) handler) {
    requests = [];
    client = ApiClient(
      baseUrl: '$_base/',
      client: MockClient((req) {
        requests.add(req);
        return handler(req);
      }),
    );
  }

  setUp(() => storage = MemorySessionStorage());

  test('login menyimpan token lalu dipakai sebagai Bearer', () async {
    serve((req) async {
      if (req.url.path == '/api/peserta/login') {
        expect(jsonDecode(req.body), {
          'email': 'andi@example.com',
          'password': 'psiko123',
        });
        return _json({
          'token': '1|abc',
          'peserta': {'id': 1, 'nama': 'Andi Pratama', 'email': 'a@b.c'},
        }, 200);
      }
      expect(req.headers['Authorization'], 'Bearer 1|abc');
      return _json({'data': <Object>[]}, 200);
    });
    final auth = ApiAuthRepository(client: client, storage: storage);
    final peserta = await auth.login(
      email: ' andi@example.com ',
      password: 'psiko123',
    );
    expect(peserta.name, 'Andi Pratama');
    expect(storage.token, '1|abc');

    await ApiExamRepository(client: client).getExams();
    expect(requests.last.url.toString(), '$_base/api/peserta/ujian');
  });

  test('pesan penolakan login dari server diteruskan apa adanya', () async {
    serve(
      (req) async => _json({
        'message':
            'Akun ini bukan akun peserta. Silakan masuk melalui website.',
      }, 403),
    );
    final auth = ApiAuthRepository(client: client, storage: storage);
    await expectLater(
      auth.login(email: 'guru@example.com', password: 'x'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          contains('bukan akun peserta'),
        ),
      ),
    );
    expect(storage.token, isNull);
  });

  test('token ditolak (401) saat memulihkan sesi: token dihapus', () async {
    storage.token = 'lama';
    serve((req) async => _json({'message': 'Sesi Anda telah berakhir.'}, 401));
    final auth = ApiAuthRepository(client: client, storage: storage);
    expect(await auth.restoreSession(), isNull);
    expect(storage.token, isNull);
  });

  test('offline saat memulihkan sesi: memakai profil terakhir', () async {
    storage
      ..token = 'tok'
      ..profile = {'id': 1, 'nama': 'Andi Pratama', 'email': 'a@b.c'};
    serve((req) async => throw http.ClientException('offline'));
    final auth = ApiAuthRepository(client: client, storage: storage);
    final peserta = await auth.restoreSession();
    expect(peserta?.name, 'Andi Pratama');
    expect(storage.token, 'tok');
  });

  test('sesi ujian: instruksi, contoh soal & status part dibaca dari '
      'server', () async {
    serve((req) async => _json({'data': _session}, 200));
    final session = await ApiExamRepository(
      client: client,
    ).getSession('merge_ujian_1');
    expect(session.overview.activePartNumber, 2);
    expect(session.overview.parts.first.status, PartStatus.completed);
    final active = session.activePart!;
    expect(active.started, isFalse);
    expect(active.part.type, PartType.visual);
    final example = active.examples.single;
    expect(example.question.maxSelections, 2);
    expect(
      example.check(const ChoiceAnswer(['C', 'A'], multiple: true)),
      isTrue,
    );
    expect(example.check(const ChoiceAnswer(['A'], multiple: true)), isFalse);
    expect(example.keyLabel, 'A dan C');
  });

  test('409 menjadi ExamConflictException berisi status terbaru', () async {
    serve(
      (req) async => _json({
        'message': 'Bagian ini sudah selesai dan tidak dapat dikerjakan ulang.',
        'kode': 'part_selesai',
        'data': _session,
      }, 409),
    );
    final repo = ApiExamRepository(client: client);
    await expectLater(
      repo.startPart('merge_ujian_1', 'part1_1'),
      throwsA(
        isA<ExamConflictException>()
            .having((e) => e.code, 'code', 'part_selesai')
            .having(
              (e) => e.session?.overview.activePartCode,
              'part aktif',
              'part1_2',
            ),
      ),
    );
    expect(jsonDecode(requests.single.body), {'part': 'part1_1'});
    expect(requests.single.url.path, '/api/peserta/ujian/merge_ujian_1/mulai');
  });

  test('menyimpan jawaban mengirim format soal_id/jawaban & membaca sisa '
      'waktu', () async {
    serve(
      (req) async => _json({
        'data': {
          'tersimpan': 2,
          'waktu': {'sisa_detik': 42, 'tampilkan_sisa_waktu_detik': 10},
        },
      }, 200),
    );
    final time = await ApiExamRepository(client: client).saveAnswers(
      'merge_ujian_1',
      'part1_2',
      {
        201: ['A', 'C'],
        202: null,
      },
    );
    expect(time.remaining, const Duration(seconds: 42));
    expect(jsonDecode(requests.single.body), {
      'part': 'part1_2',
      'jawaban': [
        {
          'soal_id': 201,
          'jawaban': ['A', 'C'],
        },
        {'soal_id': 202, 'jawaban': null},
      ],
    });
  });

  test('soal ujian tidak memuat kunci jawaban', () async {
    final soal = ExamQuestion.fromJson({
      'id': 5,
      'soal': {'tipe': 'teks', 'isi': '4 + 6 = ?'},
      'pilihan': <Object>[],
      'maks_pilihan': 0,
      'input': 'angka',
      'jawaban': '10',
    });
    expect(soal.input, AnswerInput.number);
    expect((soal.savedAnswer! as TextAnswer).text, '10');
  });

  test('kesalahan jaringan & server dipetakan ke pesan berbahasa '
      'Indonesia', () async {
    serve((req) async => throw http.ClientException('putus'));
    await expectLater(
      client.get('peserta/ujian'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.isNetworkError, 'network', isTrue)
            .having((e) => e.message, 'message', contains('koneksi')),
      ),
    );

    serve(
      (req) async => _json({
        'message': 'The given data was invalid.',
        'errors': {
          'part': ['Part wajib diisi.'],
        },
      }, 422),
    );
    await expectLater(
      client.post('peserta/ujian/x/mulai', const {}),
      throwsA(
        isA<ApiException>().having((e) => e.message, 'm', 'Part wajib diisi.'),
      ),
    );

    serve((req) async => http.Response('<html>error</html>', 500));
    await expectLater(
      client.get('peserta/ujian'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 500)),
    );
  });
}
