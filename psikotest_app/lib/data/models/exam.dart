/// Model ujian sesuai API `/api/peserta/ujian` (lihat UjianPesertaService di
/// Laravel). Semua aturan (urutan part, waktu, status) ditentukan server;
/// model ini hanya membaca hasilnya.
///
/// Sengaja tidak ada field nilai, skor, benar/salah atau kunci jawaban soal
/// ujian: server tidak mengirimkannya ke peserta.
library;

/// Jenis soal sebuah part (kolom `ujian.jenis` di website).
enum PartType {
  multipleChoice('pg'),
  visual('visual'),
  essay('essay'),
  questionnaire('kuesioner');

  const PartType(this.apiValue);

  final String apiValue;

  static PartType parse(Object? value) => PartType.values.firstWhere(
    (t) => t.apiValue == value,
    orElse: () => PartType.multipleChoice,
  );
}

/// Status part untuk peserta, ditentukan server dari `waktu_ujian`.
enum PartStatus {
  completed('selesai', 'Selesai'),
  inProgress('berlangsung', 'Sedang dikerjakan'),
  available('tersedia', 'Berikutnya'),
  locked('terkunci', 'Terkunci');

  const PartStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static PartStatus parse(Object? value) => PartStatus.values.firstWhere(
    (s) => s.apiValue == value,
    orElse: () => PartStatus.locked,
  );
}

/// Status keseluruhan ujian.
enum ExamStatus {
  notStarted('belum_mulai', 'Belum dimulai'),
  inProgress('berlangsung', 'Sedang berlangsung'),
  completed('selesai', 'Selesai');

  const ExamStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static ExamStatus parse(Object? value) => ExamStatus.values.firstWhere(
    (s) => s.apiValue == value,
    orElse: () => ExamStatus.notStarted,
  );
}

class ExamPart {
  const ExamPart({
    required this.code,
    required this.name,
    required this.order,
    required this.type,
    this.status = PartStatus.locked,
  });

  factory ExamPart.fromJson(Map<String, dynamic> json) => ExamPart(
    code: '${json['kode']}',
    name: '${json['nama'] ?? json['kode']}',
    order: (json['urutan'] as num?)?.toInt() ?? 0,
    type: PartType.parse(json['jenis']),
    status: PartStatus.parse(json['status']),
  );

  final String code;
  final String name;
  final int order;
  final PartType type;
  final PartStatus status;
}

/// Ringkasan satu ujian (merge ujian) beserta status setiap part.
class ExamOverview {
  const ExamOverview({
    required this.code,
    required this.title,
    required this.status,
    required this.parts,
    required this.completedParts,
    this.activePartCode,
  });

  factory ExamOverview.fromJson(Map<String, dynamic> json) {
    final parts = [
      for (final p in (json['parts'] as List? ?? const []))
        if (p is Map<String, dynamic>) ExamPart.fromJson(p),
    ];
    return ExamOverview(
      code: '${json['kode']}',
      title: '${json['nama'] ?? json['kode']}',
      status: ExamStatus.parse(json['status']),
      parts: parts,
      completedParts:
          (json['part_selesai'] as num?)?.toInt() ??
          parts.where((p) => p.status == PartStatus.completed).length,
      activePartCode: json['part_aktif'] as String?,
    );
  }

  final String code;
  final String title;
  final ExamStatus status;
  final List<ExamPart> parts;
  final int completedParts;
  final String? activePartCode;

  int get totalParts => parts.length;

  bool get isCompleted => status == ExamStatus.completed;

  ExamPart? get activePart {
    for (final p in parts) {
      if (p.code == activePartCode) return p;
    }
    return null;
  }

  /// Posisi part aktif (mulai 1), untuk teks "Bagian 3 dari 10".
  int? get activePartNumber {
    final index = parts.indexWhere((p) => p.code == activePartCode);
    return index < 0 ? null : index + 1;
  }
}

/// Isi soal/pilihan: gambar (URL) atau teks (boleh berisi HTML sederhana).
class ExamContent {
  const ExamContent.image(this.value) : isImage = true;

  const ExamContent.text(this.value) : isImage = false;

  static ExamContent? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final value = '${json['isi'] ?? ''}';
    return json['tipe'] == 'gambar'
        ? ExamContent.image(value)
        : ExamContent.text(value);
  }

  final String value;
  final bool isImage;
}

class ExamOption {
  const ExamOption({
    required this.code,
    required this.label,
    this.description,
    this.content,
  });

  factory ExamOption.fromJson(Map<String, dynamic> json) => ExamOption(
    code: '${json['kode']}',
    label: '${json['label'] ?? json['kode']}',
    description: json['keterangan'] as String?,
    content: ExamContent.fromJson(json['isi']),
  );

  /// Nilai yang dikirim ke server (huruf, atau id pilihan kuesioner).
  final String code;

  /// Label yang tampil (A, B, ... atau STS, TS, ...).
  final String label;

  /// Keterangan label (mis. "Sangat Tidak Setuju").
  final String? description;

  /// Gambar/teks pilihan; null untuk pilihan kuesioner.
  final ExamContent? content;
}

enum AnswerInput { choice, text, number }

/// Jawaban peserta: pilihan (satu atau dua kode) atau isian.
sealed class ExamAnswer {
  const ExamAnswer();

  /// Nilai JSON untuk server (`null` = belum dijawab).
  Object? toJson();

  bool get isEmpty;
}

class ChoiceAnswer extends ExamAnswer {
  const ChoiceAnswer(this.codes, {required this.multiple});

  final List<String> codes;
  final bool multiple;

  @override
  Object? toJson() => multiple ? codes : (codes.isEmpty ? null : codes.first);

  @override
  bool get isEmpty => codes.isEmpty;
}

class TextAnswer extends ExamAnswer {
  const TextAnswer(this.text);

  final String text;

  @override
  Object? toJson() => text.trim().isEmpty ? null : text.trim();

  @override
  bool get isEmpty => text.trim().isEmpty;
}

/// Satu soal (atau contoh soal). Tidak memuat kunci jawaban soal ujian.
class ExamQuestion {
  const ExamQuestion({
    required this.id,
    required this.options,
    required this.input,
    this.prompt,
    this.maxSelections = 1,
    this.savedAnswer,
  });

  factory ExamQuestion.fromJson(Map<String, dynamic> json) {
    final input = switch (json['input']) {
      'teks' => AnswerInput.text,
      'angka' => AnswerInput.number,
      _ => AnswerInput.choice,
    };
    final question = ExamQuestion(
      id: (json['id'] as num).toInt(),
      prompt: ExamContent.fromJson(json['soal']),
      options: [
        for (final o in (json['pilihan'] as List? ?? const []))
          if (o is Map<String, dynamic>) ExamOption.fromJson(o),
      ],
      input: input,
      maxSelections: (json['maks_pilihan'] as num?)?.toInt() ?? 1,
    );
    return question._withSaved(question.answerFromJson(json['jawaban']));
  }

  final int id;
  final ExamContent? prompt;
  final List<ExamOption> options;
  final AnswerInput input;

  /// 1 = pilih satu; 2 = pilih tepat dua (part visual).
  final int maxSelections;

  /// Jawaban yang sudah tersimpan di server.
  final ExamAnswer? savedAnswer;

  bool get isChoice => input == AnswerInput.choice;

  ExamQuestion _withSaved(ExamAnswer? answer) => ExamQuestion(
    id: id,
    prompt: prompt,
    options: options,
    input: input,
    maxSelections: maxSelections,
    savedAnswer: answer,
  );

  /// Mengubah nilai JSON (server/penyimpanan lokal) menjadi [ExamAnswer].
  ExamAnswer? answerFromJson(Object? value) {
    if (value == null) return null;
    if (!isChoice) return TextAnswer('$value');
    final codes = value is List
        ? [for (final v in value) '$v']
        : <String>['$value'];
    return ChoiceAnswer(codes, multiple: maxSelections > 1);
  }

  /// Dianggap terjawab bila lengkap (part visual: dua pilihan).
  bool isAnswered(ExamAnswer? answer) => switch (answer) {
    null => false,
    ChoiceAnswer(:final codes) => codes.length >= maxSelections,
    TextAnswer() => !answer.isEmpty,
  };
}

/// Contoh soal latihan sebelum part dimulai (sama dengan website).
class ExampleQuestion {
  const ExampleQuestion({required this.question, required this.key});

  factory ExampleQuestion.fromJson(Map<String, dynamic> json) =>
      ExampleQuestion(
        question: ExamQuestion.fromJson(json),
        key: [
          for (final k in (json['kunci_contoh'] as List? ?? const [])) '$k',
        ],
      );

  final ExamQuestion question;

  /// Jawaban contoh. Website menampilkannya bila jawaban latihan salah.
  final List<String> key;

  /// Pemeriksaan latihan sama dengan website (tanpa membedakan huruf besar).
  bool check(ExamAnswer? answer) {
    final wanted = {for (final k in key) k.trim().toLowerCase()};
    return switch (answer) {
      null => false,
      ChoiceAnswer(:final codes) =>
        codes.length == question.maxSelections &&
            wanted.every((k) => codes.map((c) => c.toLowerCase()).contains(k)),
      TextAnswer(:final text) => wanted.contains(text.trim().toLowerCase()),
    };
  }

  String get keyLabel => key.map((k) => k.toUpperCase()).join(' dan ');
}

class PartInstruction {
  const PartInstruction({required this.title, required this.body});

  factory PartInstruction.fromJson(Map<String, dynamic> json) =>
      PartInstruction(
        title: '${json['judul'] ?? ''}',
        body: '${json['isi'] ?? ''}',
      );

  final String title;

  /// Teks instruksi (HTML sederhana dari website).
  final String body;
}

/// Part yang sedang/akan dikerjakan beserta instruksi dan contoh soal.
class ActivePart {
  const ActivePart({
    required this.part,
    required this.started,
    required this.instructions,
    required this.examples,
  });

  factory ActivePart.fromJson(Map<String, dynamic> json) => ActivePart(
    part: ExamPart.fromJson(json),
    started: json['sudah_dimulai'] == true,
    instructions: [
      for (final i in (json['instruksi'] as List? ?? const []))
        if (i is Map<String, dynamic>) PartInstruction.fromJson(i),
    ],
    examples: [
      for (final e in (json['contoh_soal'] as List? ?? const []))
        if (e is Map<String, dynamic>) ExampleQuestion.fromJson(e),
    ],
  );

  final ExamPart part;

  /// True bila waktu part sudah berjalan (lanjutkan tanpa instruksi ulang).
  final bool started;
  final List<PartInstruction> instructions;
  final List<ExampleQuestion> examples;
}

/// Kondisi terakhir ujian di server.
class ExamSession {
  const ExamSession({required this.overview, this.activePart});

  factory ExamSession.fromJson(Map<String, dynamic> json) => ExamSession(
    overview: ExamOverview.fromJson(json['ujian'] as Map<String, dynamic>),
    activePart: json['part'] is Map<String, dynamic>
        ? ActivePart.fromJson(json['part'] as Map<String, dynamic>)
        : null,
  );

  final ExamOverview overview;
  final ActivePart? activePart;

  bool get isFinished => activePart == null;
}

/// Informasi waktu dari server. Durasi total tidak pernah dikirim.
class ServerTime {
  const ServerTime({required this.remaining, required this.revealThreshold});

  factory ServerTime.fromJson(Map<String, dynamic> json) => ServerTime(
    remaining: Duration(seconds: (json['sisa_detik'] as num?)?.toInt() ?? 0),
    revealThreshold: Duration(
      seconds: (json['tampilkan_sisa_waktu_detik'] as num?)?.toInt() ?? 10,
    ),
  );

  final Duration remaining;

  /// Hitung mundur hanya ditampilkan saat sisa waktu <= nilai ini.
  final Duration revealThreshold;
}

/// Soal-soal part yang sedang dikerjakan (POST .../mulai).
class PartSheet {
  const PartSheet({
    required this.overview,
    required this.part,
    required this.questions,
    required this.perPage,
    required this.time,
  });

  factory PartSheet.fromJson(Map<String, dynamic> json) => PartSheet(
    overview: ExamOverview.fromJson(json['ujian'] as Map<String, dynamic>),
    part: ExamPart.fromJson(json['part'] as Map<String, dynamic>),
    questions: [
      for (final q in (json['soal'] as List? ?? const []))
        if (q is Map<String, dynamic>) ExamQuestion.fromJson(q),
    ],
    perPage: (json['per_halaman'] as num?)?.toInt() ?? 1,
    time: ServerTime.fromJson(json['waktu'] as Map<String, dynamic>),
  );

  final ExamOverview overview;
  final ExamPart part;
  final List<ExamQuestion> questions;

  /// Jumlah soal per halaman (kuesioner: 10, seperti website).
  final int perPage;
  final ServerTime time;
}
