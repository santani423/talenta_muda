import 'package:flutter_test/flutter_test.dart';
import 'package:psikotest/data/dummy/dummy_data.dart';
import 'package:psikotest/data/dummy/dummy_questions.dart';
import 'package:psikotest/data/models/exam_result.dart';
import 'package:psikotest/data/models/question.dart';
import 'package:psikotest/data/repositories/auth_repository.dart';
import 'package:psikotest/data/repositories/exam_repository.dart';

void main() {
  final questions = DummyQuestionBank.questions;
  final key = DummyQuestionBank.answerKey;

  group('Bank soal dummy', () {
    test('berisi 120 soal dengan nomor berurutan', () {
      expect(questions, hasLength(120));
      expect(DummyData.activeExam.totalQuestions, 120);
      for (var i = 0; i < questions.length; i++) {
        expect(questions[i].id, i + 1);
      }
    });

    test('setiap soal punya 5 pilihan dan kunci jawaban yang valid', () {
      for (final q in questions) {
        expect(q.options, hasLength(5), reason: 'soal ${q.id}');
        expect(key[q.id], inInclusiveRange(0, 4), reason: 'soal ${q.id}');
      }
    });

    test('pilihan teks dalam satu soal tidak duplikat', () {
      for (final q in questions.where((q) => !q.hasVisualOptions)) {
        final texts = q.options.map((o) => o.text).toSet();
        expect(texts, hasLength(5), reason: 'soal ${q.id}: ${q.prompt}');
      }
    });

    test('mencakup semua kategori termasuk soal visual', () {
      for (final category in QuestionCategory.values) {
        expect(
          questions.where((q) => q.category == category),
          isNotEmpty,
          reason: category.label,
        );
      }
      expect(questions.where((q) => q.hasVisualOptions), isNotEmpty);
      expect(questions.where((q) => q.figure != null), isNotEmpty);
    });

    test('isi soal deterministik di setiap kali dijalankan', () {
      expect(questions.first.prompt, 'Gambar manakah yang paling berbeda?');
      expect(key[1], 2);
    });
  });

  group('DummyExamRepository', () {
    test('semua jawaban benar menghasilkan skor 100', () async {
      final repo = DummyExamRepository(latency: Duration.zero);
      final result = await repo.submitExam(
        exam: DummyData.activeExam,
        answers: Map.of(key),
        duration: const Duration(minutes: 40),
      );
      expect(result.score, 100);
      expect(result.correctCount, 120);
      expect(result.wrongCount, 0);
      expect(result.unansweredCount, 0);
      expect(result.outcomes, everyElement(AnswerOutcome.correct));
      expect(
        result.categoryScores.fold<int>(0, (sum, c) => sum + c.total),
        120,
      );
    });

    test('jawaban salah dan kosong dihitung terpisah', () async {
      final repo = DummyExamRepository(latency: Duration.zero);
      final wrong = (key[1]! + 1) % 5;
      final result = await repo.submitExam(
        exam: DummyData.activeExam,
        answers: {1: wrong, 2: key[2]!},
        duration: const Duration(minutes: 5),
      );
      expect(result.correctCount, 1);
      expect(result.wrongCount, 1);
      expect(result.unansweredCount, 118);
      expect(result.score, 1);
      expect(result.outcomes![0], AnswerOutcome.wrong);
      expect(result.outcomes![1], AnswerOutcome.correct);
      expect(result.outcomes![2], AnswerOutcome.unanswered);
    });

    test('hasil tersimpan sebagai hasil ujian dan masuk riwayat', () async {
      final repo = DummyExamRepository(latency: Duration.zero);
      final before = await repo.getHistory();
      expect(await repo.getResultForExam(DummyData.activeExam.id), isNull);

      final result = await repo.submitExam(
        exam: DummyData.activeExam,
        answers: const {},
        duration: const Duration(minutes: 1),
      );
      final after = await repo.getHistory();
      expect(after, hasLength(before.length + 1));
      expect(after.first, same(result));
      expect(
        await repo.getResultForExam(DummyData.activeExam.id),
        same(result),
      );
    });
  });

  group('DummyAuthRepository', () {
    const repo = DummyAuthRepository(latency: Duration.zero);

    test('menerima email maupun nomor peserta', () async {
      final byEmail = await repo.login(
        identifier: DummyData.demoEmail,
        password: DummyData.demoPassword,
      );
      final byNumber = await repo.login(
        identifier: DummyData.demoParticipantNumber.toLowerCase(),
        password: DummyData.demoPassword,
      );
      expect(byEmail.name, 'Andi Pratama');
      expect(byNumber.participantNumber, DummyData.demoParticipantNumber);
    });

    test('menolak password yang salah', () {
      expect(
        repo.login(identifier: DummyData.demoEmail, password: 'salah123'),
        throwsA(isA<AuthException>()),
      );
    });
  });
}
