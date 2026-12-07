/// Konfigurasi koneksi ke server Laravel (talenta_muda).
///
/// Alamat default adalah IP Mac pengembang di jaringan WiFi lokal. Ganti saat
/// menjalankan aplikasi tanpa mengubah kode:
///
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000
///
/// Server Laravel harus bisa diakses dari HP, misalnya:
///   php artisan serve --host=0.0.0.0 --port=8000
abstract final class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.100.235:8000',
  );

  static const Duration timeout = Duration(seconds: 20);
}
