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
                 Beranda → Riwayat → Detail
                 Beranda → Profil → Pengaturan / Bantuan / Tentang / Keluar
```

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
melalui tiga interface di `lib/data/repositories/`:

| Interface                | Metode                                                                              |
| ------------------------ | ----------------------------------------------------------------------------------- |
| `AuthRepository`         | `login`, `logout`                                                                   |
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
4. Kesalahan login dilempar sebagai `AuthException` dan pesannya sudah
   ditampilkan di halaman login.

## Pengujian

```bash
flutter analyze
flutter test
```

Test yang tersedia:

- `exam_controller_test.dart`: logika ujian (jawaban, ragu-ragu, navigasi,
  timer).
- `dummy_data_test.dart`: validitas bank soal, penilaian, dan login dummy.
- `app_flow_test.dart`: alur lengkap dari splash sampai logout pada beberapa
  ukuran layar (320×568, 411×731, 360×640 dengan teks 1.3×, tablet 800×1280).
  Error layout seperti overflow otomatis menggagalkan test.
- `exam_time_up_test.dart`: jawaban tersimpan otomatis saat waktu habis.
- `login_keyboard_test.dart`: halaman login tetap bisa digulir saat keyboard
  terbuka di layar kecil.

## Lisensi aset

- Font Poppins: SIL Open Font License (`assets/fonts/OFL.txt`).
- Ikon: [Lucide](https://lucide.dev) (ISC) melalui `lucide_icons_flutter`.
  Ikon launcher Android memakai path ikon Lucide "brain" dan "check".
