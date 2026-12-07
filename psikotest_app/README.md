# PsikoTest

Aplikasi Android untuk ujian psikotes online, dibangun dengan Flutter
(Material 3).

> **Status: UI saja.** Belum ada backend, API, database, atau autentikasi
> sungguhan. Seluruh konten berasal dari data dummy dan semua interaksi
> berjalan dengan state lokal di memori. Data kembali ke kondisi awal setiap
> kali aplikasi ditutup.

## Menjalankan

Kebutuhan: Flutter 3.44 (Dart 3.12) dan Android SDK / emulator.

```bash
flutter pub get
flutter run                 # debug di emulator/perangkat
flutter build apk --release # APK rilis (ditandatangani dengan debug key)
```

Font Poppins dibundel di `assets/fonts/` sehingga aplikasi tidak
membutuhkan internet untuk memuat font.

### Akun demo

| Email / No. Peserta                                 | Password   |
| --------------------------------------------------- | ---------- |
| `andi.pratama@example.com` atau `PSK-2026-00123`    | `psiko123` |

Akun demo juga bisa diisi otomatis dari halaman login:
**Hubungi Administrator → Gunakan Akun Demo**.

## Alur aplikasi

```
Splash → Login → Beranda → Petunjuk Ujian → Ujian → Konfirmasi → Hasil → Detail Hasil
         Login → Daftar Akun → (verifikasi email) → Login
                 Beranda → Riwayat → Detail
                 Beranda → Profil → Pengaturan / Bantuan / Tentang / Keluar
```

- Form Daftar Akun memakai field yang sama dengan halaman daftar di web: nama,
  email, tempat & tanggal lahir, jenis kelamin, kelas, dan password. Ini
  satu-satunya fitur yang sudah tersambung ke Laravel (lihat di bawah): data
  masuk ke tabel `siswa`, dan pesan sukses mengikuti
  `REGISTRATION_EMAIL_VERIFICATION` di `.env` Laravel. Login masih dummy.

- Ujian berisi 120 soal dummy (logika, numerik, verbal, dan figural/visual)
  dengan durasi 90 menit. 16 soal ditulis manual, sisanya dibangkitkan secara
  deterministik dari seed tetap, jadi isinya selalu sama.
- Selama ujian tersedia timer hitung mundur, penanda ragu-ragu, daftar soal
  (terjawab/ragu-ragu/belum), peringatan 5 menit terakhir, dan penyimpanan
  otomatis saat waktu habis.
- Setelah diselesaikan, ujian tidak dapat diulang dan hasilnya muncul di
  Beranda serta Riwayat sampai aplikasi ditutup.

## Struktur folder

```
lib/
├── main.dart                 # entry point (orientasi portrait, edge-to-edge)
├── app.dart                  # MaterialApp, tema, locale id_ID, routing
├── core/
│   ├── constants/            # warna, ukuran/spacing/radius, teks
│   ├── theme/                # AppTheme (Material 3 + Poppins)
│   ├── state/                # AppState (ChangeNotifier) + AppScope
│   ├── utils/                # format tanggal/durasi, validasi form
│   └── widgets/              # komponen reusable: tombol, kartu, dialog, dll.
├── data/
│   ├── models/               # Participant, ExamInfo, Question, ExamResult, ...
│   ├── dummy/                # data dummy & bank soal
│   └── repositories/         # interface repository + implementasi dummy
├── features/                 # satu folder per halaman/fitur
│   ├── splash/  auth/  dashboard/  exam/  result/  history/  profile/
└── navigation/               # nama route, router, shell bottom navigation
```

State aplikasi memakai `ChangeNotifier` + `InheritedNotifier` bawaan Flutter,
tanpa package state management tambahan. Logika ujian (timer, jawaban,
ragu-ragu) ada di `features/exam/exam_controller.dart`, terpisah dari UI.

## Integrasi API (Laravel) nanti

Halaman tidak mengakses data dummy secara langsung. Semua data diambil
melalui interface di `lib/data/repositories/`:

| Interface                | Metode                                                                              |
| ------------------------ | ----------------------------------------------------------------------------------- |
| `AuthRepository`         | `login`, `logout`                                                                   |
| `RegistrationRepository` | `getClasses`, `register` (**sudah memakai API**: `ApiRegistrationRepository`)       |
| `ExamRepository`         | `getActiveExam`, `getQuestions`, `getResultForExam`, `submitExam`, `getHistory`     |
| `NotificationRepository` | `getNotifications`                                                                  |

Untuk menyambungkan ke backend:

1. Buat implementasi baru, misalnya `ApiExamRepository implements
   ExamRepository`, yang memanggil endpoint Laravel dan memetakan JSON ke
   model di `lib/data/models/`.
2. Ganti implementasi `Dummy...Repository` dengan implementasi API saat
   membuat `AppState` di `lib/app.dart`.
3. Penilaian jawaban saat ini dihitung lokal di `DummyExamRepository`. Pada
   versi API, kunci jawaban sebaiknya hanya ada di server, dan `submitExam`
   cukup mengirim jawaban lalu menerima `ExamResult`. Model `Question`
   sengaja tidak menyimpan kunci jawaban.
4. Kesalahan login dan registrasi dilempar sebagai `AuthException` dan
   pesannya sudah ditampilkan di halaman masing-masing.
5. Registrasi sudah tersambung: `ApiRegistrationRepository` memanggil
   `GET /api/kelas` dan `POST /api/register` (`RegistrasiApiController`,
   memakai `RegistrasiSiswaService` yang sama dengan form web). Respons 201
   berisi `verification_required`; error validasi 422 berisi `errors`.

### Menjalankan dengan server Laravel lokal

1. Jalankan Laravel agar bisa diakses dari HP (bukan hanya `127.0.0.1`):
   `php artisan serve --host=0.0.0.0 --port=8000`
2. HP dan komputer harus di WiFi yang sama. Alamat server default ada di
   `lib/core/config/api_config.dart`; ganti tanpa mengubah kode dengan
   `flutter run --dart-define=API_BASE_URL=http://<IP-komputer>:8000`
   (lihat IP dengan `ipconfig getifaddr en0` di Mac).
3. Build debug mengizinkan HTTP biasa (`android/app/src/debug/AndroidManifest.xml`).
   Untuk build release, gunakan server HTTPS.
