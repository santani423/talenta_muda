/// Nama-nama rute aplikasi.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';

  /// Alur ujian: instruksi & contoh soal part aktif. Argumen: kode ujian.
  static const String examSession = '/exam';

  /// Pengerjaan soal part aktif. Argumen: [PartRouteArgs].
  static const String examPart = '/exam/part';
  static const String settings = '/settings';
}

/// Argumen rute [AppRoutes.examPart].
class PartRouteArgs {
  const PartRouteArgs({required this.examCode, required this.partCode});

  final String examCode;
  final String partCode;
}
