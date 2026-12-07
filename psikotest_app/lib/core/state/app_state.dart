import 'package:flutter/widgets.dart';

import '../../data/models/app_notification.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/exam_info.dart';
import '../../data/models/exam_result.dart';
import '../../data/models/participant.dart';
import '../../data/models/registration.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/exam_repository.dart';
import '../../data/repositories/notification_repository.dart';
import '../../data/repositories/registration_repository.dart';

/// State global aplikasi (sesi peserta, ujian aktif, riwayat, pengaturan).
///
/// Semua data berasal dari repository; saat ini memakai implementasi dummy.
class AppState extends ChangeNotifier {
  AppState({
    required this.authRepository,
    required this.examRepository,
    required this.notificationRepository,
    required this.registrationRepository,
  });

  final AuthRepository authRepository;
  final ExamRepository examRepository;
  final NotificationRepository notificationRepository;
  final RegistrationRepository registrationRepository;

  Participant? _participant;
  ExamInfo? _activeExam;
  ExamResult? _activeExamResult;
  List<ExamResult> _history = const [];
  List<AppNotification> _notifications = const [];
  AppSettings _settings = const AppSettings();

  Participant? get participant => _participant;
  ExamInfo? get activeExam => _activeExam;

  /// Hasil ujian aktif bila sudah dikerjakan (ujian tidak dapat diulang).
  ExamResult? get activeExamResult => _activeExamResult;
  bool get isActiveExamCompleted => _activeExamResult != null;

  List<ExamResult> get history => _history;
  List<AppNotification> get notifications => _notifications;
  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;
  AppSettings get settings => _settings;

  /// Melempar [AuthException] bila kredensial salah.
  Future<void> login(String identifier, String password) async {
    final participant = await authRepository.login(
      identifier: identifier,
      password: password,
    );
    final exam = await examRepository.getActiveExam();
    final results = await Future.wait([
      examRepository.getResultForExam(exam.id),
      examRepository.getHistory(),
      notificationRepository.getNotifications(),
    ]);
    _participant = participant;
    _activeExam = exam;
    _activeExamResult = results[0] as ExamResult?;
    _history = results[1] as List<ExamResult>;
    _notifications = results[2] as List<AppNotification>;
    notifyListeners();
  }

  Future<List<ClassGroup>> getClasses() => registrationRepository.getClasses();

  /// Melempar [AuthException] bila registrasi ditolak (mis. email terdaftar).
  Future<RegistrationResult> register(RegistrationRequest request) =>
      registrationRepository.register(request);

  Future<ExamResult> submitExam({
    required Map<int, int> answers,
    required Duration duration,
  }) async {
    final exam = _activeExam!;
    final result = await examRepository.submitExam(
      exam: exam,
      answers: answers,
      duration: duration,
    );
    _activeExamResult = result;
    _history = await examRepository.getHistory();
    notifyListeners();
    return result;
  }

  void markNotificationsRead() {
    if (unreadNotificationCount == 0) return;
    _notifications = [for (final n in _notifications) n.copyWith(isRead: true)];
    notifyListeners();
  }

  void updateSettings(AppSettings settings) {
    _settings = settings;
    notifyListeners();
  }

  Future<void> logout() async {
    await authRepository.logout();
    _participant = null;
    _activeExam = null;
    _activeExamResult = null;
    _history = const [];
    _notifications = const [];
    notifyListeners();
  }
}

/// Menyediakan [AppState] ke seluruh widget tree.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  /// Mengambil state dan ikut rebuild ketika state berubah.
  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope tidak ditemukan di widget tree');
    return scope!.notifier!;
  }

  /// Mengambil state tanpa berlangganan perubahan (untuk callback).
  static AppState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope tidak ditemukan di widget tree');
    return scope!.notifier!;
  }
}
