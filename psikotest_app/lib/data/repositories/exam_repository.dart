import '../../core/network/api_client.dart';
import '../models/exam.dart';

/// Penolakan aturan ujian dari server (HTTP 409), mis. part sudah ditutup
/// karena waktu habis atau part belum gilirannya. [session] berisi kondisi
/// terbaru di server agar aplikasi dapat menyesuaikan diri.
class ExamConflictException implements Exception {
  const ExamConflictException(this.message, {this.code, this.session});

  final String message;
  final String? code;
  final ExamSession? session;

  @override
  String toString() => message;
}

/// Hasil menyelesaikan part: kondisi ujian berikutnya.
class PartFinishResult {
  const PartFinishResult({required this.session, required this.wasClosed});

  final ExamSession session;

  /// True bila server sudah menutup part ini sebelumnya (mis. waktu habis).
  final bool wasClosed;
}

/// Kontrak data ujian. Seluruh aturan (urutan part, waktu, penyimpanan)
/// ditegakkan server; aplikasi hanya menampilkan dan mengirim jawaban.
abstract interface class ExamRepository {
  Future<List<ExamOverview>> getExams();

  Future<ExamSession> getSession(String examCode);

  /// Memulai/melanjutkan part aktif. Waktu dimulai oleh server sekali saja.
  Future<PartSheet> startPart(String examCode, String partCode);

  /// Menyimpan jawaban (autosave). Mengembalikan sisa waktu dari server.
  Future<ServerTime> saveAnswers(
    String examCode,
    String partCode,
    Map<int, Object?> answers,
  );

  Future<PartFinishResult> finishPart(
    String examCode,
    String partCode,
    Map<int, Object?> answers,
  );
}

/// Implementasi `GET/POST /api/peserta/ujian/...`.
class ApiExamRepository implements ExamRepository {
  ApiExamRepository({required this.client});

  final ApiClient client;

  String _path(String examCode, [String? action]) =>
      'peserta/ujian/${Uri.encodeComponent(examCode)}'
      '${action == null ? '' : '/$action'}';

  @override
  Future<List<ExamOverview>> getExams() async {
    final body = await client.get('peserta/ujian');
    return [
      for (final item in (body['data'] as List? ?? const []))
        if (item is Map<String, dynamic>) ExamOverview.fromJson(item),
    ];
  }

  @override
  Future<ExamSession> getSession(String examCode) async {
    final body = await _guard(() => client.get(_path(examCode)));
    return ExamSession.fromJson(body['data'] as Map<String, dynamic>);
  }

  @override
  Future<PartSheet> startPart(String examCode, String partCode) async {
    final body = await _guard(
      () => client.post(_path(examCode, 'mulai'), {'part': partCode}),
    );
    return PartSheet.fromJson(body['data'] as Map<String, dynamic>);
  }

  @override
  Future<ServerTime> saveAnswers(
    String examCode,
    String partCode,
    Map<int, Object?> answers,
  ) async {
    final body = await _guard(
      () => client.post(_path(examCode, 'jawaban'), {
        'part': partCode,
        'jawaban': _encode(answers),
      }),
    );
    final data = body['data'] as Map<String, dynamic>;
    return ServerTime.fromJson(data['waktu'] as Map<String, dynamic>);
  }

  @override
  Future<PartFinishResult> finishPart(
    String examCode,
    String partCode,
    Map<int, Object?> answers,
  ) async {
    final body = await _guard(
      () => client.post(_path(examCode, 'selesai'), {
        'part': partCode,
        'jawaban': _encode(answers),
      }),
    );
    final data = body['data'] as Map<String, dynamic>;
    return PartFinishResult(
      session: ExamSession.fromJson(data),
      wasClosed: data['sudah_selesai_sebelumnya'] == true,
    );
  }

  static List<Map<String, Object?>> _encode(Map<int, Object?> answers) => [
    for (final entry in answers.entries)
      {'soal_id': entry.key, 'jawaban': entry.value},
  ];

  /// Mengubah 409 menjadi [ExamConflictException] berisi status terbaru.
  Future<Map<String, dynamic>> _guard(
    Future<Map<String, dynamic>> Function() request,
  ) async {
    try {
      return await request();
    } on ApiException catch (e) {
      if (!e.isConflict) rethrow;
      final data = e.data;
      throw ExamConflictException(
        e.message,
        code: e.code,
        session: data != null && data['ujian'] is Map<String, dynamic>
            ? ExamSession.fromJson(data)
            : null,
      );
    }
  }
}
