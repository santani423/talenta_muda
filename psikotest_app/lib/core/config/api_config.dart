/// Konfigurasi koneksi ke server Laravel (talenta_muda).
///
/// Alamat default adalah IP Mac pengembang di jaringan WiFi lokal. Ganti saat
/// menjalankan aplikasi tanpa mengubah kode:
///
///   flutter run --dart-define=API_BASE_URL=https://talenta-muda.ranselpro.com
///
/// Server Laravel harus bisa diakses dari HP, misalnya:
///   php artisan serve --host=0.0.0.0 --port=8000
abstract final class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://talenta-muda.ranselpro.com',
  );

  static const Duration timeout = Duration(seconds: 20);
}
