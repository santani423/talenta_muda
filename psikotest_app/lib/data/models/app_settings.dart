/// Preferensi lokal aplikasi.
class AppSettings {
  const AppSettings({this.vibration = true});

  /// Getar saat hitung mundur waktu terakhir muncul.
  final bool vibration;

  AppSettings copyWith({bool? vibration}) =>
      AppSettings(vibration: vibration ?? this.vibration);
}
