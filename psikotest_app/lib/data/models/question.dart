import 'package:flutter/painting.dart';

/// Kategori (subtes) soal psikotes.
enum QuestionCategory {
  logika('Tes Logika'),
  numerik('Tes Numerik'),
  verbal('Tes Verbal'),
  figural('Tes Figural');

  const QuestionCategory(this.label);

  final String label;
}

/// Jenis bentuk geometri untuk soal visual.
enum ShapeKind {
  square,
  circle,
  triangle,
  star,
  diamond,
  pentagon,
  hexagon,
  arrow,
}

/// Spesifikasi satu bentuk geometri yang digambar dengan CustomPainter.
class ShapeSpec {
  const ShapeSpec(
    this.kind, {
    required this.color,
    this.filled = true,
    this.rotation = 0,
  });

  final ShapeKind kind;
  final Color color;
  final bool filled;

  /// Rotasi dalam derajat (searah jarum jam).
  final double rotation;
}

/// Satu pilihan jawaban: berupa teks atau bentuk geometri.
class QuestionOption {
  const QuestionOption.text(String this.text) : shape = null;

  const QuestionOption.shape(ShapeSpec this.shape) : text = null;

  final String? text;
  final ShapeSpec? shape;

  bool get isVisual => shape != null;
}

/// Soal ujian. Kunci jawaban sengaja tidak disimpan di sini; penilaian
/// dilakukan oleh repository (nantinya oleh server).
class Question {
  const Question({
    required this.id,
    required this.category,
    required this.prompt,
    required this.options,
    this.figure,
  });

  final int id;
  final QuestionCategory category;
  final String prompt;
  final List<QuestionOption> options;

  /// Deret gambar pada soal pola. Elemen `null` ditampilkan sebagai "?".
  final List<ShapeSpec?>? figure;

  bool get hasVisualOptions => options.isNotEmpty && options.first.isVisual;

  static const List<String> optionLetters = ['A', 'B', 'C', 'D', 'E'];
}
