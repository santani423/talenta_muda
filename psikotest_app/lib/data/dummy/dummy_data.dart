import '../models/app_notification.dart';
import '../models/exam_info.dart';
import '../models/exam_result.dart';
import '../models/participant.dart';
import '../models/question.dart';
import '../models/registration.dart';
import 'dummy_questions.dart';

/// Seluruh data dummy aplikasi. Data peserta bersifat fiktif.
abstract final class DummyData {
  // ---------------------------------------------------------------------------
  // Akun demo
  // ---------------------------------------------------------------------------

  static const String demoEmail = 'andi.pratama@example.com';
  static const String demoParticipantNumber = 'PSK-2026-00123';
  static const String demoPassword = 'psiko123';

  static final Participant participant = Participant(
    id: 'p-001',
    name: 'Andi Pratama',
    participantNumber: demoParticipantNumber,
    email: demoEmail,
    phone: '0812-0000-1234',
    institution: 'Talenta Muda',
    birthDate: DateTime(2001, 3, 14),
  );

  /// Kelas aktif yang dapat dipilih saat registrasi.
  static const List<ClassGroup> classes = [
    ClassGroup(id: '1', name: 'Batch 1'),
    ClassGroup(id: '2', name: 'Batch 2'),
    ClassGroup(id: '3', name: 'Batch 3'),
  ];

  static const String adminEmail = 'admin@example.com';
  static const String adminPhone = '021-0000-0000';
  static const String adminHours = 'Senin–Jumat, 08.00–16.00 WIB';

  // ---------------------------------------------------------------------------
  // Ujian aktif
  // ---------------------------------------------------------------------------

  static final ExamInfo activeExam = ExamInfo(
    id: 'psikotes-2026',
    title: 'Ujian Psikotes',
    description: 'Tes psikologi untuk mengetahui potensi dan kepribadian Anda.',
    scheduledAt: DateTime(2026, 12, 23, 9),
    durationMinutes: 90,
    totalQuestions: DummyQuestionBank.questions.length,
    location: 'Online melalui aplikasi PsikoTest',
    subtests: [
      for (final category in QuestionCategory.values)
        SubtestInfo(
          category: category,
          questionCount: DummyQuestionBank.questions
              .where((q) => q.category == category)
              .length,
        ),
    ],
  );

  // ---------------------------------------------------------------------------
  // Riwayat ujian
  // ---------------------------------------------------------------------------

  static final List<ExamResult> history = [
    ExamResult(
      id: 'h-005',
      examId: 'tpa-2026',
      examTitle: 'Tes Potensi Akademik',
      takenAt: DateTime(2026, 11, 12, 10),
      status: ExamStatus.completed,
      totalQuestions: 60,
      answeredCount: 58,
      correctCount: 53,
      score: 88,
      duration: const Duration(minutes: 52, seconds: 18),
      categoryScores: const [
        CategoryScore(
          category: QuestionCategory.logika,
          correct: 14,
          total: 15,
        ),
        CategoryScore(
          category: QuestionCategory.numerik,
          correct: 13,
          total: 15,
        ),
        CategoryScore(
          category: QuestionCategory.verbal,
          correct: 14,
          total: 15,
        ),
        CategoryScore(
          category: QuestionCategory.figural,
          correct: 12,
          total: 15,
        ),
      ],
    ),
    ExamResult(
      id: 'h-004',
      examId: 'minat-bakat-2026',
      examTitle: 'Tes Minat dan Bakat',
      takenAt: DateTime(2026, 10, 28, 13, 30),
      status: ExamStatus.completed,
      totalQuestions: 50,
      answeredCount: 48,
      correctCount: 39,
      score: 78,
      duration: const Duration(minutes: 41, seconds: 5),
      categoryScores: const [
        CategoryScore(
          category: QuestionCategory.logika,
          correct: 10,
          total: 12,
        ),
        CategoryScore(
          category: QuestionCategory.numerik,
          correct: 9,
          total: 13,
        ),
        CategoryScore(
          category: QuestionCategory.verbal,
          correct: 11,
          total: 13,
        ),
        CategoryScore(
          category: QuestionCategory.figural,
          correct: 9,
          total: 12,
        ),
      ],
    ),
    ExamResult(
      id: 'h-003',
      examId: 'kecermatan-2026',
      examTitle: 'Tes Kecermatan',
      takenAt: DateTime(2026, 10, 15, 9),
      status: ExamStatus.incomplete,
      totalQuestions: 40,
      answeredCount: 18,
      duration: const Duration(minutes: 14, seconds: 40),
    ),
    ExamResult(
      id: 'h-002',
      examId: 'logika-dasar-2026',
      examTitle: 'Tes Logika Dasar',
      takenAt: DateTime(2026, 10, 2, 10, 15),
      status: ExamStatus.completed,
      totalQuestions: 30,
      answeredCount: 29,
      correctCount: 24,
      score: 80,
      duration: const Duration(minutes: 27, seconds: 52),
      categoryScores: const [
        CategoryScore(
          category: QuestionCategory.logika,
          correct: 24,
          total: 30,
        ),
      ],
    ),
    ExamResult(
      id: 'h-001',
      examId: 'simulasi-2026',
      examTitle: 'Simulasi Psikotes',
      takenAt: DateTime(2026, 9, 20, 15),
      status: ExamStatus.incomplete,
      totalQuestions: 50,
      answeredCount: 31,
      duration: const Duration(minutes: 22, seconds: 3),
    ),
  ];

  // ---------------------------------------------------------------------------
  // Notifikasi
  // ---------------------------------------------------------------------------

  static final List<AppNotification> notifications = [
    AppNotification(
      id: 'n-003',
      type: NotificationType.schedule,
      title: 'Jadwal Ujian Psikotes',
      message:
          'Ujian Psikotes Anda dijadwalkan pada 23 Desember 2026 pukul '
          '09:00 WIB. Persiapkan diri Anda dengan baik.',
      createdAt: DateTime(2026, 12, 4, 8),
    ),
    AppNotification(
      id: 'n-002',
      type: NotificationType.tips,
      title: 'Tips Persiapan Ujian',
      message:
          'Istirahat yang cukup sebelum ujian agar Anda lebih fokus saat '
          'mengerjakan soal.',
      createdAt: DateTime(2026, 12, 1, 19),
    ),
    AppNotification(
      id: 'n-001',
      type: NotificationType.result,
      title: 'Hasil Tes Potensi Akademik',
      message:
          'Hasil tes Anda sudah tersedia. Lihat selengkapnya di menu '
          'Riwayat.',
      createdAt: DateTime(2026, 11, 13, 9),
      isRead: true,
    ),
  ];
}
