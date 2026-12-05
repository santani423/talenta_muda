/// Pengaturan aplikasi yang disimpan di state lokal.
class AppSettings {
  const AppSettings({
    this.examNotifications = true,
    this.timeWarning = true,
    this.vibration = true,
  });

  /// Tampilkan notifikasi jadwal & hasil ujian (badge lonceng di beranda).
  final bool examNotifications;

  /// Tampilkan peringatan saat sisa waktu ujian 5 menit.
  final bool timeWarning;

  /// Getar saat peringatan waktu muncul.
  final bool vibration;

  AppSettings copyWith({
    bool? examNotifications,
    bool? timeWarning,
    bool? vibration,
  }) => AppSettings(
    examNotifications: examNotifications ?? this.examNotifications,
    timeWarning: timeWarning ?? this.timeWarning,
    vibration: vibration ?? this.vibration,
  );
}
