import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/html_text.dart';
import '../../../data/models/exam.dart';
import 'exam_image.dart';
import 'option_tile.dart';

/// Pesan yang sama dengan website saat peserta mencentang lebih dari dua
/// pilihan pada part visual.
const maxTwoChoicesMessage = 'Anda hanya dapat memilih maksimal dua jawaban.';

List<String> selectedCodesOf(ExamAnswer? answer) => switch (answer) {
  ChoiceAnswer(:final codes) => codes,
  _ => const [],
};

/// Satu soal pilihan ganda, visual, atau isian.
///
/// [onToggle] mengembalikan false bila pilihan ditolak (melebihi batas).
/// Bila [onToggle]/[onText] null, soal hanya dapat dibaca (terkunci).
class QuestionView extends StatelessWidget {
  const QuestionView({
    super.key,
    required this.question,
    required this.number,
    required this.answer,
    required this.onToggle,
    required this.onText,
    this.header,
  });

  final ExamQuestion question;
  final int number;
  final ExamAnswer? answer;
  final bool Function(String code)? onToggle;
  final ValueChanged<String>? onText;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final prompt = question.prompt;
    final multiple = question.maxSelections > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?header,
        Text('Soal $number', style: textTheme.titleMedium),
        if (prompt != null) ...[
          const SizedBox(height: AppSpacing.sm),
          if (prompt.isImage)
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: ExamImage(
                  url: prompt.value,
                  semanticLabel: 'Gambar soal $number',
                  zoomable: true,
                ),
              ),
            )
          else
            Text(
              htmlToPlainText(prompt.value),
              style: textTheme.bodyLarge?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
        const SizedBox(height: AppSpacing.lg),
        if (question.isChoice) ...[
          if (multiple)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Row(
                children: [
                  const Icon(
                    LucideIcons.listChecks,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Pilih ${question.maxSelections} jawaban.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          OptionGrid(
            question: question,
            selectedCodes: selectedCodesOf(answer),
            onToggle: onToggle == null
                ? null
                : (code) {
                    final messenger = ScaffoldMessenger.of(context);
                    if (onToggle!(code)) {
                      // Pilihan valid: peringatan tidak relevan lagi dan
                      // jangan sampai menutupi tombol di bawah.
                      if (multiple) messenger.hideCurrentSnackBar();
                      return;
                    }
                    messenger
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(content: Text(maxTwoChoicesMessage)),
                      );
                  },
          ),
        ] else
          AnswerField(
            key: ValueKey('jawaban-${question.id}'),
            numeric: question.input == AnswerInput.number,
            initialValue: switch (answer) {
              TextAnswer(:final text) => text,
              _ => '',
            },
            onChanged: onText,
          ),
      ],
    );
  }
}

/// Kolom jawaban isian (teks atau angka).
class AnswerField extends StatefulWidget {
  const AnswerField({
    super.key,
    required this.numeric,
    required this.initialValue,
    required this.onChanged,
  });

  final bool numeric;
  final String initialValue;
  final ValueChanged<String>? onChanged;

  @override
  State<AnswerField> createState() => _AnswerFieldState();
}

class _AnswerFieldState extends State<AnswerField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      enabled: widget.onChanged != null,
      onChanged: widget.onChanged,
      maxLength: 5000,
      maxLines: widget.numeric ? 1 : 4,
      minLines: 1,
      keyboardType: widget.numeric
          ? const TextInputType.numberWithOptions(decimal: true, signed: true)
          : TextInputType.text,
      inputFormatters: widget.numeric
          ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\-]'))]
          : null,
      textInputAction: TextInputAction.done,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: InputDecoration(
        labelText: 'Jawaban Anda',
        hintText: widget.numeric
            ? 'Tulis jawaban berupa angka'
            : 'Tulis jawaban',
        counterText: '',
        prefixIcon: Icon(
          widget.numeric ? LucideIcons.hash : LucideIcons.pencil,
          size: 20,
        ),
      ),
    );
  }
}

/// Satu pernyataan kuesioner beserta pilihan skalanya.
class QuestionnaireItem extends StatelessWidget {
  const QuestionnaireItem({
    super.key,
    required this.question,
    required this.number,
    required this.answer,
    required this.onSelect,
  });

  final ExamQuestion question;
  final int number;
  final ExamAnswer? answer;
  final ValueChanged<String>? onSelect;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final selected = selectedCodesOf(answer);
    final answered = selected.isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      decoration: BoxDecoration(
        color: answered ? AppColors.lavenderSoft : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: answered ? AppColors.lavenderMuted : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 34,
                child: Text(
                  '$number.',
                  style: textTheme.titleSmall?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  htmlToPlainText(question.prompt?.value ?? ''),
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ScaleOptions(
            options: question.options,
            selectedCode: answered ? selected.first : null,
            onSelect: onSelect,
          ),
        ],
      ),
    );
  }
}

/// Keterangan singkatan skala kuesioner (mis. STS = Sangat Tidak Setuju).
class ScaleLegend extends StatelessWidget {
  const ScaleLegend({super.key, required this.options});

  final List<ExamOption> options;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final described = [
      for (final o in options)
        if (o.description?.trim().isNotEmpty == true) o,
    ];
    if (described.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Wrap(
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.xs,
        children: [
          for (final o in described)
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${o.label} ',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  TextSpan(text: '= ${o.description!.trim()}'),
                ],
              ),
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
        ],
      ),
    );
  }
}
