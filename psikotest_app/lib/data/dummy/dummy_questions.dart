import 'dart:math';
import 'dart:ui';

import '../../core/constants/app_colors.dart';
import '../models/question.dart';

/// Bank soal dummy (120 soal).
///
/// 16 soal pertama ditulis manual untuk mewakili semua variasi (teks, numerik,
/// logika, visual). Sisanya dibangkitkan dari template dengan seed tetap,
/// sehingga urutan dan isi soal selalu sama di setiap kali aplikasi dijalankan.
abstract final class DummyQuestionBank {
  static final _Bank _bank = _Bank.build();

  static List<Question> get questions => _bank.questions;

  /// Kunci jawaban: id soal -> index pilihan yang benar.
  /// Hanya dipakai oleh repository dummy untuk penilaian lokal.
  static Map<int, int> get answerKey => _bank.answerKey;
}

class _Bank {
  _Bank._(this.questions, this.answerKey);

  factory _Bank.build() {
    final builder = _BankBuilder(Random(2026));
    builder
      ..addHandcrafted()
      ..addGenerated(26);
    return _Bank._(
      List.unmodifiable(builder.questions),
      Map.unmodifiable(builder.answerKey),
    );
  }

  final List<Question> questions;
  final Map<int, int> answerKey;
}

const _blue = AppColors.shapeBlue;
const _purple = AppColors.shapePurple;
const _orange = AppColors.shapeOrange;
const _green = AppColors.shapeGreen;
const _pink = AppColors.shapePink;
const _palette = [_blue, _purple, _orange, _green, _pink];

const _closedShapes = [
  ShapeKind.square,
  ShapeKind.circle,
  ShapeKind.triangle,
  ShapeKind.star,
  ShapeKind.diamond,
  ShapeKind.pentagon,
  ShapeKind.hexagon,
];

ShapeSpec _shape(ShapeKind kind, [Color color = _blue, double rotation = 0]) =>
    ShapeSpec(kind, color: color, rotation: rotation);

ShapeSpec _arrow(double rotation, [Color color = _purple]) =>
    ShapeSpec(ShapeKind.arrow, color: color, rotation: rotation % 360);

class _BankBuilder {
  _BankBuilder(this._rnd);

  final Random _rnd;
  final List<Question> questions = [];
  final Map<int, int> answerKey = {};

  int get _nextId => questions.length + 1;

  // ---------------------------------------------------------------------------
  // Helper penambahan soal
  // ---------------------------------------------------------------------------

  void _addText(
    QuestionCategory category,
    String prompt,
    List<String> options,
    int answerIndex,
  ) {
    final id = _nextId;
    questions.add(
      Question(
        id: id,
        category: category,
        prompt: prompt,
        options: [for (final o in options) QuestionOption.text(o)],
      ),
    );
    answerKey[id] = answerIndex;
  }

  /// Mengacak pilihan; [fixedLast] (mis. "Tidak dapat disimpulkan") tetap di E.
  void _addShuffledText(
    QuestionCategory category,
    String prompt,
    String correct,
    List<String> distractors, {
    String? fixedLast,
  }) {
    final options = [correct, ...distractors]..shuffle(_rnd);
    if (fixedLast != null) options.add(fixedLast);
    _addText(category, prompt, options, options.indexOf(correct));
  }

  void _addVisual(
    String prompt,
    List<ShapeSpec> options,
    int answerIndex, {
    List<ShapeSpec?>? figure,
  }) {
    final id = _nextId;
    questions.add(
      Question(
        id: id,
        category: QuestionCategory.figural,
        prompt: prompt,
        figure: figure,
        options: [for (final o in options) QuestionOption.shape(o)],
      ),
    );
    answerKey[id] = answerIndex;
  }

  T _pick<T>(List<T> items) => items[_rnd.nextInt(items.length)];

  // ---------------------------------------------------------------------------
  // Soal manual
  // ---------------------------------------------------------------------------

  void addHandcrafted() {
    const logika = QuestionCategory.logika;
    const numerik = QuestionCategory.numerik;
    const verbal = QuestionCategory.verbal;

    // 1 — visual
    _addVisual('Gambar manakah yang paling berbeda?', [
      _shape(ShapeKind.square),
      _shape(ShapeKind.triangle),
      _shape(ShapeKind.circle),
      _shape(ShapeKind.pentagon),
      _shape(ShapeKind.hexagon),
    ], 2);

    // 2 — logika
    _addText(
      logika,
      'Semua peserta ujian wajib membawa kartu identitas. Rani adalah peserta '
      'ujian. Kesimpulan yang tepat adalah ...',
      [
        'Rani mungkin membawa kartu identitas',
        'Rani wajib membawa kartu identitas',
        'Rani tidak perlu membawa kartu identitas',
        'Sebagian peserta tidak membawa kartu identitas',
        'Tidak dapat disimpulkan',
      ],
      1,
    );

    // 3 — numerik (deret)
    _addText(numerik, 'Lanjutkan deret angka berikut:\n2, 4, 8, 16, 32, ...', [
      '48',
      '56',
      '64',
      '72',
      '128',
    ], 2);

    // 4 — verbal (sinonim)
    _addText(verbal, 'Sinonim dari kata CERMAT adalah ...', [
      'Teliti',
      'Cepat',
      'Ceroboh',
      'Cerdas',
      'Rajin',
    ], 0);

    // 5 — visual (pola)
    _addVisual(
      'Lanjutkan pola gambar berikut:',
      [
        _shape(ShapeKind.triangle, _purple),
        _shape(ShapeKind.square, _purple),
        _shape(ShapeKind.star, _purple),
        _shape(ShapeKind.circle, _purple),
        _shape(ShapeKind.diamond, _purple),
      ],
      3,
      figure: [
        _shape(ShapeKind.triangle, _purple),
        _shape(ShapeKind.square, _purple),
        _shape(ShapeKind.circle, _purple),
        _shape(ShapeKind.triangle, _purple),
        _shape(ShapeKind.square, _purple),
        null,
      ],
    );

    // 6 — numerik (soal cerita)
    _addText(
      numerik,
      'Sebuah baju seharga Rp150.000 mendapat diskon 20%. Berapakah harga baju '
      'setelah diskon?',
      ['Rp100.000', 'Rp110.000', 'Rp120.000', 'Rp125.000', 'Rp130.000'],
      2,
    );

    // 7 — logika (kondisional)
    _addText(
      logika,
      'Jika hari ini hujan, maka jalanan basah. Hari ini jalanan tidak basah. '
      'Kesimpulan yang tepat adalah ...',
      [
        'Hari ini hujan',
        'Hari ini tidak hujan',
        'Jalanan akan basah besok',
        'Hari ini mungkin hujan',
        'Tidak dapat disimpulkan',
      ],
      1,
    );

    // 8 — verbal (analogi)
    _addText(verbal, 'DOKTER : RUMAH SAKIT = GURU : ...', [
      'Murid',
      'Buku',
      'Sekolah',
      'Pelajaran',
      'Kapur',
    ], 2);

    // 9 — visual (rotasi)
    _addVisual(
      'Lanjutkan pola arah panah berikut:',
      [_arrow(0), _arrow(90), _arrow(180), _arrow(270), _arrow(45)],
      3,
      figure: [_arrow(0), _arrow(90), _arrow(180), null],
    );

    // 10 — numerik (aljabar)
    _addText(numerik, 'Jika 3x + 5 = 26, maka nilai x adalah ...', [
      '3',
      '4',
      '5',
      '6',
      '7',
    ], 4);

    // 11 — logika (urutan)
    _addText(
      logika,
      'Rina lebih tinggi daripada Sari. Sari lebih tinggi daripada Tia. Dewi '
      'lebih pendek daripada Tia. Siapakah yang paling pendek?',
      ['Rina', 'Sari', 'Tia', 'Dewi', 'Tidak dapat ditentukan'],
      3,
    );

    // 12 — verbal (antonim)
    _addText(verbal, 'Antonim dari kata OPTIMIS adalah ...', [
      'Pesimis',
      'Realistis',
      'Agresif',
      'Dinamis',
      'Kritis',
    ], 0);

    // 13 — visual (pola warna)
    _addVisual(
      'Lanjutkan pola warna berikut:',
      [
        _shape(ShapeKind.circle, _green),
        _shape(ShapeKind.circle, _blue),
        _shape(ShapeKind.circle, _purple),
        _shape(ShapeKind.circle, _pink),
        _shape(ShapeKind.circle, _orange),
      ],
      4,
      figure: [
        _shape(ShapeKind.circle, _blue),
        _shape(ShapeKind.circle, _purple),
        _shape(ShapeKind.circle, _orange),
        _shape(ShapeKind.circle, _blue),
        _shape(ShapeKind.circle, _purple),
        null,
      ],
    );

    // 14 — numerik (deret kuadrat)
    _addText(numerik, 'Lanjutkan deret angka berikut:\n1, 4, 9, 16, 25, ...', [
      '30',
      '32',
      '35',
      '36',
      '49',
    ], 3);

    // 15 — logika (posisi)
    _addText(
      logika,
      'Dalam sebuah antrean, Budi berada di depan Joko. Ani berada di belakang '
      'Joko. Siapakah yang berada paling depan?',
      ['Budi', 'Joko', 'Ani', 'Joko dan Ani', 'Tidak dapat ditentukan'],
      0,
    );

    // 16 — visual (jumlah sisi)
    _addVisual('Manakah bentuk yang memiliki jumlah sisi paling banyak?', [
      _shape(ShapeKind.triangle, _orange),
      _shape(ShapeKind.square, _orange),
      _shape(ShapeKind.pentagon, _orange),
      _shape(ShapeKind.hexagon, _orange),
      _shape(ShapeKind.diamond, _orange),
    ], 3);
  }

  // ---------------------------------------------------------------------------
  // Soal hasil generator
  // ---------------------------------------------------------------------------

  void addGenerated(int rounds) {
    for (var i = 0; i < rounds; i++) {
      _generateLogika(i);
      _generateNumerik(i);
      _generateVerbal(i);
      _generateFigural(i);
    }
  }

  // ----- Numerik -------------------------------------------------------------

  void _generateNumerik(int i) {
    switch (i % 4) {
      case 0:
        final a = 2 + _rnd.nextInt(29);
        final d = 2 + _rnd.nextInt(11);
        final terms = [for (var t = 0; t < 5; t++) a + t * d];
        _addNumeric(
          'Lanjutkan deret angka berikut:\n${terms.join(', ')}, ...',
          a + 5 * d,
          1 + _rnd.nextInt(4),
        );
      case 1:
        final a = 1 + _rnd.nextInt(4);
        final r = 2 + _rnd.nextInt(2);
        final terms = [for (var t = 0; t < 5; t++) a * pow(r, t).toInt()];
        final answer = a * pow(r, 5).toInt();
        _addNumeric(
          'Lanjutkan deret angka berikut:\n${terms.map(_fmt).join(', ')}, ...',
          answer,
          max(1, answer ~/ 4),
        );
      case 2:
        final x = 12 + _rnd.nextInt(38);
        final y = 3 + _rnd.nextInt(17);
        _addNumeric('Berapakah hasil dari $x × $y?', x * y, x);
      default:
        const percents = [10, 15, 20, 25, 30, 40, 50, 60, 75];
        final p = _pick(percents);
        final base = 100 + _rnd.nextInt(41) * 20;
        _addNumeric(
          'Berapakah $p% dari ${_fmt(base)}?',
          p * base ~/ 100,
          base ~/ 20,
        );
    }
  }

  /// Membuat 5 pilihan angka berjarak [step] dengan posisi jawaban acak.
  void _addNumeric(String prompt, int answer, int step) {
    final maxRank = (answer - 1) ~/ step;
    final rank = min(_rnd.nextInt(5), maxRank);
    final options = [
      for (var j = 0; j < 5; j++) _fmt(answer + (j - rank) * step),
    ];
    _addText(QuestionCategory.numerik, prompt, options, rank);
  }

  static String _fmt(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  // ----- Logika --------------------------------------------------------------

  static const _names = [
    'Andi',
    'Bayu',
    'Citra',
    'Dewi',
    'Eko',
    'Fajar',
    'Gita',
    'Hana',
    'Indra',
    'Joko',
    'Kiki',
    'Lina',
    'Maya',
    'Nina',
    'Oki',
    'Putri',
    'Rudi',
    'Sari',
    'Tono',
    'Wati',
  ];

  static const _comparisons = [
    ('lebih tinggi daripada', 'paling tinggi', 'paling pendek'),
    ('lebih tua daripada', 'paling tua', 'paling muda'),
    ('berlari lebih cepat daripada', 'paling cepat', 'paling lambat'),
    ('lebih berat daripada', 'paling berat', 'paling ringan'),
  ];

  static const _syllogisms = [
    ('peserta pelatihan', 'menerima sertifikat', 'Dimas'),
    ('karyawan bagian keuangan', 'menguasai aplikasi akuntansi', 'Laras'),
    ('siswa kelas XII', 'mengikuti ujian akhir', 'Bima'),
    ('anggota tim inti', 'hadir dalam rapat evaluasi', 'Nadia'),
    ('pengemudi bus pariwisata', 'memiliki SIM B', 'Pak Harun'),
    ('mahasiswa tingkat akhir', 'menyusun skripsi', 'Yoga'),
    ('perawat di klinik itu', 'mengikuti pelatihan P3K', 'Suster Rina'),
    ('atlet nasional', 'menjalani tes kebugaran', 'Raka'),
    ('pegawai baru', 'mengikuti masa orientasi', 'Tiara'),
  ];

  /// (p, bukan p, q, bukan q)
  static const _conditionals = [
    (
      'Rani berangkat pagi',
      'Rani tidak berangkat pagi',
      'Rani tiba tepat waktu',
      'Rani tidak tiba tepat waktu',
    ),
    (
      'Doni rajin berlatih',
      'Doni tidak rajin berlatih',
      'Doni lolos seleksi',
      'Doni tidak lolos seleksi',
    ),
    (
      'Maya menyelesaikan laporan',
      'Maya tidak menyelesaikan laporan',
      'Maya mendapat bonus',
      'Maya tidak mendapat bonus',
    ),
    (
      'Tim Garuda memenangkan final',
      'Tim Garuda tidak memenangkan final',
      'Tim Garuda menerima trofi',
      'Tim Garuda tidak menerima trofi',
    ),
    (
      'Sinta lulus ujian',
      'Sinta tidak lulus ujian',
      'Sinta melanjutkan kuliah',
      'Sinta tidak melanjutkan kuliah',
    ),
    (
      'Arif membeli mobil',
      'Arif tidak membeli mobil',
      'Arif menjual motornya',
      'Arif tidak menjual motornya',
    ),
    (
      'Lia terlambat bangun',
      'Lia tidak terlambat bangun',
      'Lia ketinggalan kereta',
      'Lia tidak ketinggalan kereta',
    ),
    (
      'Pak Rahmat memenangkan tender',
      'Pak Rahmat tidak memenangkan tender',
      'Pak Rahmat membangun gudang baru',
      'Pak Rahmat tidak membangun gudang baru',
    ),
  ];

  void _generateLogika(int i) {
    const category = QuestionCategory.logika;
    switch (i % 3) {
      case 0:
        final people = [..._names]..shuffle(_rnd);
        final ranked = people.take(4).toList();
        final (comparative, top, bottom) = _pick(_comparisons);
        final statements = [
          for (var j = 0; j < 3; j++)
            '${ranked[j]} $comparative ${ranked[j + 1]}.',
        ]..shuffle(_rnd);
        final askTop = _rnd.nextBool();
        _addShuffledText(
          category,
          '${statements.join(' ')} Siapakah yang ${askTop ? top : bottom}?',
          askTop ? ranked.first : ranked.last,
          askTop ? ranked.sublist(1) : ranked.sublist(0, 3),
          fixedLast: 'Tidak dapat ditentukan',
        );
      case 1:
        final (group, property, person) = _syllogisms[(i ~/ 3) % 9];
        _addShuffledText(
          category,
          'Semua $group $property. $person adalah $group. '
              'Kesimpulan yang tepat adalah ...',
          '$person $property',
          [
            '$person tidak $property',
            '$person belum tentu $property',
            'Sebagian $group tidak $property',
          ],
          fixedLast: 'Tidak dapat disimpulkan',
        );
      default:
        final (p, notP, q, notQ) = _conditionals[(i ~/ 3) % 8];
        final modusTollens = (i ~/ 3).isEven;
        final premise = 'Jika $p, maka $q.';
        if (modusTollens) {
          _addShuffledText(
            category,
            '$premise $notQ. Kesimpulan yang tepat adalah ...',
            notP,
            [p, q, 'Belum tentu $notP'],
            fixedLast: 'Tidak dapat disimpulkan',
          );
        } else {
          _addShuffledText(
            category,
            '$premise $p. Kesimpulan yang tepat adalah ...',
            q,
            [notQ, notP, 'Belum tentu $q'],
            fixedLast: 'Tidak dapat disimpulkan',
          );
        }
    }
  }

  // ----- Verbal --------------------------------------------------------------

  static const _synonyms = [
    ('AKURAT', 'Tepat', ['Cepat', 'Lambat', 'Kuat', 'Rapi']),
    ('KENDALA', 'Hambatan', ['Kendaraan', 'Tujuan', 'Bantuan', 'Peluang']),
    (
      'ESTIMASI',
      'Perkiraan',
      ['Kepastian', 'Pengumuman', 'Penjelasan', 'Penundaan'],
    ),
    (
      'MODIFIKASI',
      'Perubahan',
      ['Penghapusan', 'Pembelian', 'Penyimpanan', 'Pengulangan'],
    ),
    ('KOMPETEN', 'Cakap', ['Bersaing', 'Lemah', 'Ragu', 'Lambat']),
    (
      'RELEVAN',
      'Berkaitan',
      ['Bertentangan', 'Berlebihan', 'Berbeda', 'Berjauhan'],
    ),
    ('SIGAP', 'Cekatan', ['Lamban', 'Ceroboh', 'Gagah', 'Malas']),
    (
      'ABSURD',
      'Tidak masuk akal',
      ['Masuk akal', 'Menarik', 'Nyata', 'Sederhana'],
    ),
    (
      'INTEGRITAS',
      'Kejujuran',
      ['Kecerdasan', 'Kekuatan', 'Keberanian', 'Kerajinan'],
    ),
  ];

  static const _antonyms = [
    ('PROGRESIF', 'Regresif', ['Agresif', 'Produktif', 'Positif', 'Kreatif']),
    ('STATIS', 'Dinamis', ['Tetap', 'Diam', 'Stabil', 'Pasif']),
    (
      'SUBJEKTIF',
      'Objektif',
      ['Selektif', 'Relatif', 'Kualitatif', 'Kolektif'],
    ),
    ('KONKRET', 'Abstrak', ['Nyata', 'Padat', 'Jelas', 'Tegas']),
    (
      'MAYORITAS',
      'Minoritas',
      ['Prioritas', 'Kualitas', 'Popularitas', 'Totalitas'],
    ),
    ('EFISIEN', 'Boros', ['Hemat', 'Tepat', 'Cepat', 'Efektif']),
    ('AMATIR', 'Profesional', ['Pemula', 'Awam', 'Biasa', 'Sukarela']),
    ('SEMENTARA', 'Permanen', ['Sesaat', 'Singkat', 'Darurat', 'Sebentar']),
    ('EKSPOR', 'Impor', ['Kirim', 'Jual', 'Dagang', 'Muat']),
  ];

  static const _analogies = [
    ('PANAS : API = DINGIN : ...', 'Es', ['Uap', 'Asap', 'Lilin', 'Kayu']),
    (
      'PENA : MENULIS = GUNTING : ...',
      'Memotong',
      ['Kertas', 'Tajam', 'Menjahit', 'Melipat'],
    ),
    (
      'PETANI : SAWAH = NELAYAN : ...',
      'Laut',
      ['Ikan', 'Jaring', 'Perahu', 'Pasar'],
    ),
    (
      'KAKI : SEPATU = TANGAN : ...',
      'Sarung tangan',
      ['Jari', 'Kuku', 'Lengan', 'Telapak'],
    ),
    (
      'MATAHARI : SIANG = BULAN : ...',
      'Malam',
      ['Bintang', 'Gelap', 'Langit', 'Purnama'],
    ),
    (
      'BUKU : PERPUSTAKAAN = OBAT : ...',
      'Apotek',
      ['Dokter', 'Pasien', 'Resep', 'Sakit'],
    ),
    (
      'PILOT : PESAWAT = MASINIS : ...',
      'Kereta api',
      ['Kapal', 'Bus', 'Stasiun', 'Rel'],
    ),
    (
      'AIR : HAUS = MAKANAN : ...',
      'Lapar',
      ['Kenyang', 'Nasi', 'Piring', 'Dapur'],
    ),
  ];

  void _generateVerbal(int i) {
    const category = QuestionCategory.verbal;
    final index = i ~/ 3;
    switch (i % 3) {
      case 0:
        final (word, answer, distractors) = _synonyms[index % 9];
        _addShuffledText(
          category,
          'Sinonim dari kata $word adalah ...',
          answer,
          distractors,
        );
      case 1:
        final (word, answer, distractors) = _antonyms[index % 9];
        _addShuffledText(
          category,
          'Antonim dari kata $word adalah ...',
          answer,
          distractors,
        );
      default:
        final (prompt, answer, distractors) = _analogies[index % 8];
        _addShuffledText(category, prompt, answer, distractors);
    }
  }

  // ----- Figural -------------------------------------------------------------

  static const _oddOneOutPrompt = 'Gambar manakah yang paling berbeda?';

  void _generateFigural(int i) {
    switch (i % 5) {
      case 0: // bentuk berbeda
        final kinds = [..._closedShapes]..shuffle(_rnd);
        final color = _pick(_palette);
        final odd = _rnd.nextInt(5);
        _addVisual(_oddOneOutPrompt, [
          for (var j = 0; j < 5; j++)
            _shape(j == odd ? kinds[1] : kinds[0], color),
        ], odd);
      case 1: // warna berbeda
        final kind = _pick(_closedShapes);
        final colors = [..._palette]..shuffle(_rnd);
        final odd = _rnd.nextInt(5);
        _addVisual(_oddOneOutPrompt, [
          for (var j = 0; j < 5; j++)
            _shape(kind, j == odd ? colors[1] : colors[0]),
        ], odd);
      case 2: // arah berbeda
        final base = 90.0 * _rnd.nextInt(4);
        final color = _pick(_palette);
        final odd = _rnd.nextInt(5);
        _addVisual('Gambar manakah yang arahnya paling berbeda?', [
          for (var j = 0; j < 5; j++)
            _arrow(j == odd ? base + 180 : base, color),
        ], odd);
      case 3: // pola urutan bentuk
        const patterns = [
          ([0, 1, 2, 0, 1], 2),
          ([0, 1, 0, 1, 0], 1),
          ([0, 0, 1, 0, 0], 1),
          ([0, 1, 1, 0, 1], 1),
          ([0, 1, 2, 2, 1], 0),
        ];
        final (sequence, answerSlot) = patterns[(i ~/ 5) % patterns.length];
        final kinds = ([..._closedShapes]..shuffle(_rnd)).take(5).toList();
        final color = _pick(_palette);
        final answerKind = kinds[answerSlot];
        final options = [...kinds]..shuffle(_rnd);
        _addVisual(
          'Lanjutkan pola gambar berikut:',
          [for (final k in options) _shape(k, color)],
          options.indexOf(answerKind),
          figure: [for (final s in sequence) _shape(kinds[s], color), null],
        );
      default: // pola rotasi
        final start = 90.0 * _rnd.nextInt(4);
        final step = _pick(const [45.0, 90.0, -45.0, -90.0, 135.0]);
        final answer = (start + 3 * step) % 360;
        final others = [for (var d = 0.0; d < 360; d += 45) d]
          ..remove(answer)
          ..shuffle(_rnd);
        final rotations = [answer, ...others.take(4)]..shuffle(_rnd);
        final color = _pick(_palette);
        _addVisual(
          'Lanjutkan pola arah panah berikut:',
          [for (final r in rotations) _arrow(r, color)],
          rotations.indexOf(answer),
          figure: [
            for (var t = 0; t < 3; t++) _arrow(start + t * step, color),
            null,
          ],
        );
    }
  }
}
