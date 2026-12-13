import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:psikotest/app.dart';
import 'package:psikotest/core/network/api_client.dart';
import 'package:psikotest/core/state/app_state.dart';
import 'package:psikotest/core/widgets/app_button.dart';
import 'package:psikotest/data/models/exam.dart';
import 'package:psikotest/data/models/participant.dart';
import 'package:psikotest/data/models/registration.dart';
import 'package:psikotest/data/repositories/auth_repository.dart';
import 'package:psikotest/data/repositories/exam_repository.dart';
import 'package:psikotest/data/repositories/registration_repository.dart';
import 'package:psikotest/data/storage/session_storage.dart';
import 'package:psikotest/features/exam/widgets/option_tile.dart';
import 'package:psikotest/features/splash/splash_screen.dart';

const demoEmail = 'andi@example.com';
const demoPassword = 'psiko123';

const demoParticipant = Participant(
  id: '1',
  name: 'Andi Pratama',
  email: demoEmail,
  participantNumber: 'PSK-001',
  className: 'Batch 1',
  gender: 'Laki - Laki',
  birthPlace: 'Bandung',
);

// -----------------------------------------------------------------------------
// Auth & registrasi palsu
// -----------------------------------------------------------------------------

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.restored});

  /// Peserta yang dipulihkan dari token tersimpan (null = belum login).
  Participant? restored;
  int logoutCalls = 0;

  @override
  Future<Participant> login({
    required String email,
    required String password,
  }) async {
    if (email.trim().toLowerCase() != demoEmail) {
      throw const AuthException('Akun tidak ditemukan.');
    }
    if (password != demoPassword) {
      throw const AuthException('Password salah.');
    }
    return restored = demoParticipant;
  }

  @override
  Future<Participant?> restoreSession() async => restored;

  @override
  Future<void> logout() async {
    logoutCalls++;
    restored = null;
  }
}

class FakeRegistrationRepository implements RegistrationRepository {
  FakeRegistrationRepository({this.verificationRequired = false});

  final bool verificationRequired;
  final Set<String> _registeredEmails = {demoEmail};

  @override
  Future<List<ClassGroup>> getClasses() async => const [
    ClassGroup(id: '1', name: 'Batch 1'),
    ClassGroup(id: '2', name: 'Batch 2'),
    ClassGroup(id: '3', name: 'Batch 3'),
  ];

  @override
  Future<RegistrationResult> register(RegistrationRequest request) async {
    if (!_registeredEmails.add(request.email.trim().toLowerCase())) {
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

// -----------------------------------------------------------------------------
// Server ujian palsu: meniru aturan UjianPesertaService (urutan part, 409,
// waktu dari server, jawaban tanpa kunci) agar alur aplikasi dapat diuji.
// -----------------------------------------------------------------------------

Map<String, dynamic> _image(String name) => {
  'tipe': 'gambar',
  'isi': 'http://server.test/ujian_seeder/$name.png',
};

List<Map<String, dynamic>> _pgOptions(String prefix) => [
  for (final c in ['a', 'b', 'c', 'd', 'e'])
    {'kode': c, 'label': c.toUpperCase(), 'isi': _image('$prefix-$c')},
];

List<Map<String, dynamic>> _visualOptions(String prefix) => [
  for (final c in ['A', 'B', 'C', 'D', 'E'])
    {'kode': c, 'label': c, 'isi': _image('$prefix-$c')},
];

const _scale = [
  {'kode': '1', 'label': 'STS', 'keterangan': 'Sangat Tidak Setuju'},
  {'kode': '2', 'label': 'TS', 'keterangan': 'Tidak Setuju'},
  {'kode': '3', 'label': 'N', 'keterangan': 'Netral'},
  {'kode': '4', 'label': 'S', 'keterangan': 'Setuju'},
  {'kode': '5', 'label': 'SS', 'keterangan': 'Sangat Setuju'},
];

class FakePart {
  FakePart({
    required this.code,
    required this.name,
    required this.type,
    required this.questions,
    this.examples = const [],
    this.instructions = const [],
    this.perPage = 1,
    this.duration = const Duration(minutes: 10),
  });

  final String code;
  final String name;
  final String type;
  final List<Map<String, dynamic>> questions;
  final List<Map<String, dynamic>> examples;
  final List<Map<String, String>> instructions;
  final int perPage;
  final Duration duration;

  bool completed = false;

  /// Sisa waktu di server; null bila part belum dimulai.
  Duration? remaining;
  final Map<int, Object?> saved = {};
}

/// Empat part yang mewakili semua jenis soal website (PG, visual, essay,
/// kuesioner).
List<FakePart> defaultParts() => [
  FakePart(
    code: 'part1_1',
    name: 'Part 1.1',
    type: 'pg',
    instructions: const [
      {'judul': 'Selamat datang', 'isi': 'Talenta Muda <br> Rangkaian test'},
      {'judul': 'part 1.1.', 'isi': 'Pilih satu jawaban yang tepat.'},
    ],
    examples: [
      {
        'id': 1,
        'soal': _image('contoh1'),
        'pilihan': _pgOptions('contoh1'),
        'maks_pilihan': 1,
        'input': 'pilihan',
        'kunci_contoh': ['b'],
      },
    ],
    questions: [
      for (final id in [101, 102])
        {
          'id': id,
          'soal': _image('soal$id'),
          'pilihan': _pgOptions('soal$id'),
          'maks_pilihan': 1,
          'input': 'pilihan',
          'jawaban': null,
        },
    ],
  ),
  FakePart(
    code: 'part1_2',
    name: 'Part 1.2',
    type: 'visual',
    instructions: const [
      {'judul': 'part 1.2.', 'isi': 'Pilih dua gambar yang sesuai.'},
    ],
    examples: [
      {
        'id': 2,
        'soal': null,
        'pilihan': _visualOptions('contoh2'),
        'maks_pilihan': 2,
        'input': 'pilihan',
        'kunci_contoh': ['A', 'C'],
      },
    ],
    questions: [
      {
        'id': 201,
        'soal': null,
        'pilihan': _visualOptions('soal201'),
        'maks_pilihan': 2,
        'input': 'pilihan',
        'jawaban': <String>[],
      },
    ],
  ),
  FakePart(
    code: 'part3',
    name: 'Part 3',
    type: 'essay',
    instructions: const [
      {'judul': 'part 3', 'isi': 'Jawablah dengan angka.'},
    ],
    questions: [
      {
        'id': 301,
        'soal': {
          'tipe': 'teks',
          'isi': 'Ali memiliki 4 bantal. Ia membeli 6 bantal lagi.',
        },
        'pilihan': <Map<String, dynamic>>[],
        'maks_pilihan': 0,
        'input': 'angka',
        'jawaban': null,
      },
    ],
  ),
  FakePart(
    code: 'part5_1',
    name: 'Part 5.1',
    type: 'kuesioner',
    perPage: 10,
    questions: [
      for (var i = 1; i <= 12; i++)
        {
          'id': 500 + i,
          'soal': {'tipe': 'teks', 'isi': 'Pernyataan nomor $i'},
          'pilihan': _scale,
          'maks_pilihan': 1,
          'input': 'pilihan',
          'jawaban': null,
        },
    ],
  ),
];

class FakeExamRepository implements ExamRepository {
  FakeExamRepository({List<FakePart>? parts}) : parts = parts ?? defaultParts();

  static const examCode = 'merge_ujian_1';
  static const examTitle = 'Tes Kepribadian';

  final List<FakePart> parts;

  /// Simulasi koneksi terputus.
  bool offline = false;

  /// Simulasi token kedaluwarsa.
  bool unauthorized = false;

  int startCalls = 0;
  int saveCalls = 0;
  int finishCalls = 0;
  final List<Map<int, Object?>> savedBatches = [];

  FakePart? get active {
    for (final p in parts) {
      if (!p.completed) return p;
    }
    return null;
  }

  FakePart part(String code) => parts.firstWhere((p) => p.code == code);

  void _checkConnection() {
    if (unauthorized) {
      throw const ApiException(
        'Sesi Anda telah berakhir. Silakan masuk kembali.',
        statusCode: 401,
      );
    }
    if (offline) {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
        isNetworkError: true,
      );
    }
  }

  String _status(FakePart p) {
    if (p.completed) return 'selesai';
    if (p == active) return p.remaining == null ? 'tersedia' : 'berlangsung';
    return 'terkunci';
  }

  Map<String, dynamic> _partJson(FakePart p) => {
    'kode': p.code,
    'nama': p.name,
    'urutan': parts.indexOf(p) + 1,
    'jenis': p.type,
  };

  Map<String, dynamic> overviewJson() {
    final done = parts.where((p) => p.completed).length;
    final current = active;
    return {
      'kode': examCode,
      'nama': examTitle,
      'status': current == null
          ? 'selesai'
          : done > 0 || current.remaining != null
          ? 'berlangsung'
          : 'belum_mulai',
      'jumlah_part': parts.length,
      'part_selesai': done,
      'part_aktif': current?.code,
      'parts': [
        for (final p in parts) {..._partJson(p), 'status': _status(p)},
      ],
    };
  }

  Map<String, dynamic> sessionJson() {
    final current = active;
    return {
      'ujian': overviewJson(),
      'part': current == null
          ? null
          : {
              ..._partJson(current),
              'status': _status(current),
              'sudah_dimulai': current.remaining != null,
              'instruksi': current.instructions,
              'contoh_soal': current.remaining != null
                  ? const []
                  : current.examples,
            },
    };
  }

  Map<String, dynamic> _timeJson(FakePart p) => {
    'sisa_detik': p.remaining?.inSeconds ?? 0,
    'tampilkan_sisa_waktu_detik': 10,
  };

  ExamConflictException _conflict(FakePart? p) => ExamConflictException(
    p != null && p.completed
        ? 'Bagian ini sudah selesai dan tidak dapat dikerjakan ulang.'
        : 'Bagian ini belum dapat dikerjakan. Selesaikan bagian sebelumnya '
              'terlebih dahulu.',
    code: p != null && p.completed ? 'part_selesai' : 'part_terkunci',
    session: ExamSession.fromJson(sessionJson()),
  );

  @override
  Future<List<ExamOverview>> getExams() async {
    _checkConnection();
    return [ExamOverview.fromJson(overviewJson())];
  }

  @override
  Future<ExamSession> getSession(String examCode) async {
    _checkConnection();
    return ExamSession.fromJson(sessionJson());
  }

  @override
  Future<PartSheet> startPart(String examCode, String partCode) async {
    startCalls++;
    _checkConnection();
    final p = parts.where((p) => p.code == partCode).firstOrNull;
    if (p == null || p != active) throw _conflict(p);
    p.remaining ??= p.duration;
    return PartSheet.fromJson({
      'ujian': overviewJson(),
      'part': _partJson(p),
      'soal': [
        for (final q in p.questions)
          {...q, 'jawaban': p.saved[q['id']] ?? q['jawaban']},
      ],
      'per_halaman': p.perPage,
      'waktu': _timeJson(p),
    });
  }

  @override
  Future<ServerTime> saveAnswers(
    String examCode,
    String partCode,
    Map<int, Object?> answers,
  ) async {
    saveCalls++;
    _checkConnection();
    final p = parts.firstWhere((p) => p.code == partCode);
    if (p != active || p.remaining == null) throw _conflict(p);
    p.saved.addAll(answers);
    savedBatches.add(Map.of(answers));
    return ServerTime.fromJson(_timeJson(p));
  }

  @override
  Future<PartFinishResult> finishPart(
    String examCode,
    String partCode,
    Map<int, Object?> answers,
  ) async {
    finishCalls++;
    _checkConnection();
    final p = parts.firstWhere((p) => p.code == partCode);
    if (p.completed) {
      return PartFinishResult(
        session: ExamSession.fromJson(sessionJson()),
        wasClosed: true,
      );
    }
    if (p != active || p.remaining == null) throw _conflict(p);
    p.saved.addAll(answers);
    p.completed = true;
    return PartFinishResult(
      session: ExamSession.fromJson(sessionJson()),
      wasClosed: false,
    );
  }
}

// -----------------------------------------------------------------------------
// Helper widget test
// -----------------------------------------------------------------------------

AppState buildTestState({
  FakeAuthRepository? authRepository,
  ExamRepository? examRepository,
  RegistrationRepository? registrationRepository,
  SessionStorage? storage,
}) => AppState(
  authRepository: authRepository ?? FakeAuthRepository(),
  examRepository: examRepository ?? FakeExamRepository(),
  registrationRepository:
      registrationRepository ?? FakeRegistrationRepository(),
  storage: storage ?? MemorySessionStorage(),
);

Finder buttonWithLabel(String label) => find.widgetWithText(AppButton, label);

/// Huruf pilihan (A–E) di dalam kartu pilihan. Gambar soal tidak dimuat di
/// test (tombol "Muat ulang gambar" berada di tengah kartu), jadi pilihan
/// diketuk pada hurufnya.
Finder optionLetter(String label) => find.descendant(
  of: find.widgetWithText(OptionTile, label),
  matching: find.byType(LetterBadge),
);

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Menjalankan aplikasi dan melewati splash.
Future<void> pumpApp(WidgetTester tester, AppState state) async {
  await tester.pumpWidget(PsikoTestApp(state: state));
  expect(find.byType(SplashScreen), findsOneWidget);
  await tester.pump();
  await tester.pump(SplashScreen.displayDuration);
  await tester.pumpAndSettle();
}

/// Menjalankan aplikasi hingga halaman login.
Future<void> pumpToLogin(WidgetTester tester, AppState state) async {
  await pumpApp(tester, state);
  expect(find.text('Selamat Datang'), findsOneWidget);
}

Future<void> loginAsDemo(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), demoEmail);
  await tester.enterText(find.byType(TextFormField).at(1), demoPassword);
  await tapAndSettle(tester, buttonWithLabel('Masuk'));
  expect(find.text('Halo, Andi 👋'), findsOneWidget);
}

/// Teks yang tidak boleh muncul di aplikasi peserta (hasil/nilai ujian).
const forbiddenResultTexts = [
  'Lihat Hasil',
  'Hasil Ujian',
  'Riwayat',
  'Nilai',
  'Skor',
  'Benar',
  'Salah',
  'Kunci Jawaban',
];

/// Memastikan tidak ada teks hasil/nilai di layar.
void expectNoResultTexts() {
  for (final text in forbiddenResultTexts) {
    expect(find.text(text), findsNothing, reason: '"$text" tidak boleh ada');
    expect(
      find.textContaining(RegExp('\\b$text\\b')),
      findsNothing,
      reason: '"$text" tidak boleh ada',
    );
  }
}
