import 'package:flutter/widgets.dart';

import '../../data/models/app_settings.dart';
import '../../data/models/exam.dart';
import '../../data/models/participant.dart';
import '../../data/models/registration.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/exam_repository.dart';
import '../../data/repositories/registration_repository.dart';
import '../../data/storage/session_storage.dart';
import '../network/api_client.dart';

/// State global aplikasi: sesi peserta dan daftar ujian dari server.
///
/// Status ujian selalu diambil ulang dari server; aplikasi tidak menyimpan
/// salinan aturan ujian sendiri.
class AppState extends ChangeNotifier {
  AppState({
    required this.authRepository,
    required this.examRepository,
    required this.registrationRepository,
    required this.storage,
  });

  final AuthRepository authRepository;
  final ExamRepository examRepository;
  final RegistrationRepository registrationRepository;
  final SessionStorage storage;

  Participant? _participant;
  List<ExamOverview> _exams = const [];
  bool _examsLoading = false;
  bool _examsLoaded = false;
  String? _examsError;
  AppSettings _settings = const AppSettings();

  Participant? get participant => _participant;
  List<ExamOverview> get exams => _exams;
  bool get examsLoading => _examsLoading;

  /// True setelah daftar ujian pernah berhasil dimuat.
  bool get examsLoaded => _examsLoaded;
  String? get examsError => _examsError;
  AppSettings get settings => _settings;

  /// Memulihkan sesi dari token tersimpan. Mengembalikan true bila peserta
  /// masih login.
  Future<bool> restoreSession() async {
    try {
      _participant = await authRepository.restoreSession();
    } on ApiException {
      _participant = null;
    }
    notifyListeners();
    return _participant != null;
  }

  /// Melempar [AuthException] bila login ditolak.
  Future<void> login(String email, String password) async {
    _participant = await authRepository.login(email: email, password: password);
    _exams = const [];
    _examsLoaded = false;
    notifyListeners();
  }

  /// Memuat ulang daftar ujian & status part dari server.
  Future<void> refreshExams() async {
    if (_examsLoading) return;
    _examsLoading = true;
    _examsError = null;
    notifyListeners();
    try {
      _exams = await examRepository.getExams();
      _examsLoaded = true;
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await expireSession();
        return;
      }
      _examsError = e.message;
    } finally {
      _examsLoading = false;
      notifyListeners();
    }
  }

  /// Memperbarui satu ujian di daftar dengan status terbaru dari server.
  void updateExam(ExamOverview overview) {
    _exams = [
      for (final exam in _exams) exam.code == overview.code ? overview : exam,
    ];
    notifyListeners();
  }

  Future<List<ClassGroup>> getClasses() => registrationRepository.getClasses();

  /// Melempar [AuthException] bila registrasi ditolak (mis. email terdaftar).
  Future<RegistrationResult> register(RegistrationRequest request) =>
      registrationRepository.register(request);

  void updateSettings(AppSettings settings) {
    _settings = settings;
    notifyListeners();
  }

  Future<void> logout() async {
    await authRepository.logout();
    _reset();
  }

  /// Dipanggil saat server menolak token (401): sesi dihapus dari perangkat.
  Future<void> expireSession() async {
    await storage.clear();
    _reset();
  }

  void _reset() {
    _participant = null;
    _exams = const [];
    _examsLoaded = false;
    _examsError = null;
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
