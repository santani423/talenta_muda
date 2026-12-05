import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/models/question.dart';

/// Ikon untuk setiap kategori soal.
extension QuestionCategoryStyle on QuestionCategory {
  IconData get icon => switch (this) {
    QuestionCategory.logika => LucideIcons.brainCircuit,
    QuestionCategory.numerik => LucideIcons.calculator,
    QuestionCategory.verbal => LucideIcons.bookOpen,
    QuestionCategory.figural => LucideIcons.shapes,
  };
}
