# 01 — Analisis Sistem (Audit Kode Sumber dan Uji Jalan)

Dokumen ini merangkum hasil audit kode sumber aplikasi psikotes di repositori `talenta_muda` dan hasil uji jalan pada lingkungan lokal terisolasi. Semua pernyataan merujuk ke berkas kode atau ke bukti di folder `bukti_pengujian/`. Kode sumber, konfigurasi, dan berkas `.env` tidak diubah.

**Status kode yang diaudit.** Cabang `main` pada 7 Desember 2026, termasuk perubahan yang belum di-*commit* (fitur registrasi lewat API, layar registrasi Flutter, dan `HasilUjianSampelSeeder`). Riwayat Git berisi 175 *commit* sejak 24 Februari 2025. Hampir semuanya berasal dari akun `santani423`, ditambah 2 *commit* dari kontributor lain pada November 2025.

---

## 1. Gambaran umum

Sistem terdiri atas dua aplikasi yang berbagi satu basis data:

| Komponen | Nama di antarmuka | Lokasi kode | Peran |
|---|---|---|---|
| Aplikasi web | "Talenta Muda" | Akar repositori (Laravel) | Aplikasi utama: pengelolaan data, penyusunan tes, pelaksanaan tes berwaktu, penilaian, dan laporan |
| Aplikasi Android | "PsikoTest" | `psikotest_app/` (Flutter) | Klien seluler. Saat ini hanya **registrasi** yang terhubung ke server. Login, bank soal, ujian, hasil, dan riwayat masih memakai data *dummy* di perangkat |
| REST API | – | `routes/api.php` | Dipakai aplikasi Android (registrasi) dan halaman laporan web (data nilai) |

Istilah di antarmuka berbeda dengan nama tabel dan kode:

| Istilah antarmuka | Tabel/model di kode |
|---|---|
| Peserta | `siswa` / `Siswa` |
| User (penguji/pengelola tes) | `guru` / `Guru` |
| Batch | `kelas` / `Kelas` |
| Psikotes | `mapel` / `Mapel` |
| Tes (satu part) | `ujian` / `Ujian` |
| Merge Tes (paket berisi beberapa part berurutan) | `merge_ujian` + `relasi_ujian_merge` |

---

## 2. Teknologi

### 2.1 Aplikasi web dan API

| Lapisan | Teknologi (versi terkunci di `composer.lock` / `package.json`) | Keterangan |
|---|---|---|
| Bahasa | PHP `^8.1` (uji lokal: PHP 8.3.32) | – |
| *Framework* | Laravel 10 (`laravel/framework` v10.48.4) | Pola MVC, Eloquent ORM, Blade |
| Basis data | MySQL (uji lokal: MySQL 9.7.1) | 55 tabel hasil migrasi |
| Impor/ekspor Excel | `maatwebsite/excel` 3.1.55 (PhpSpreadsheet 1.29.0) | Impor peserta, user, soal PG; ekspor peserta, user, nilai |
| Token API | `laravel/sanctum` v3.3.3 | Terpasang, tetapi **tidak dipakai** untuk melindungi rute API |
| PDF sisi server | `barryvdh/laravel-dompdf` v3.1.0 | Terpasang, tetapi **tidak dipanggil** di kode |
| Antarmuka | Blade, jQuery, templat admin "CBT Malela", SweetAlert, DataTables, `examwizard.js`, Summernote | – |
| Grafik dan PDF laporan | Chart.js 4.4.0 dan html2pdf.js 0.9.2 (CDN) | PDF dibuat di peramban pengguna |
| Aset *front-end* | Vite 5, axios | – |

### 2.2 Aplikasi Android

| Lapisan | Teknologi | Keterangan |
|---|---|---|
| *Framework* | Flutter (uji lokal: Flutter 3.44.4), Dart SDK `^3.12.2` | Material 3 |
| Paket | `http` 1.6.0, `google_fonts` 8.2.1 (Poppins), `lucide_icons_flutter` 4.0.5, `flutter_localizations` | – |
| Identitas aplikasi | `applicationId` `id.talentamuda.psikotest`, label "PsikoTest", versi 1.0.0+1 | – |
| Izin | `INTERNET`. Lalu lintas HTTP tanpa TLS hanya diizinkan pada *build debug* | – |
| Alamat server | `--dart-define=API_BASE_URL=…`. Nilai bawaan menunjuk alamat IP jaringan lokal pengembang. *Timeout* 20 detik | `lib/core/config/api_config.dart` |
| Struktur kode | `core/` (konfigurasi, tema, *state*, utilitas, *widget*), `data/` (*dummy*, model, *repository*), `features/` (auth, dashboard, exam, history, profile, result, splash), `navigation/` | 72 berkas Dart, ±9.391 baris |

---

## 3. Aktor, hak akses, dan fitur

### 3.1 Mekanisme autentikasi dan otorisasi

- Login web memakai *session* kustom (`AuthController@login`). Email dicari berurutan di tabel `admins`, `guru`, lalu `siswa`. Password dicocokkan dengan `Hash::check` (bcrypt). Bila berhasil, *session* menyimpan `id`, `email`, dan `role` (1 admin, 2 user, 3 peserta).
- Akun `guru` dan `siswa` dengan `is_active = 0` ditolak dengan pesan "akun tidak aktif". Pemeriksaan ini tidak ada pada akun admin.
- *Middleware* `is_admin`, `is_guru`, dan `is_siswa` hanya memeriksa nilai `session('role')`. Bila tidak cocok, pengguna dialihkan ke `/`.
- Semua *form* web dilindungi token CSRF bawaan Laravel (BB-41).
- Admin pertama dibuat lewat `/install`. Pemulihan password dan aktivasi email memakai tabel `tokens`, dengan token aktivasi berlaku 60 menit.
- Verifikasi email saat registrasi dikendalikan `REGISTRATION_EMAIL_VERIFICATION` (`config/auth.php`). Konfigurasi saat ini bernilai `false`, sehingga akun hasil registrasi langsung aktif.

### 3.2 Daftar fitur dan statusnya

Keterangan status:

- **Teruji** — dijalankan pada uji lokal dan hasilnya sesuai harapan.
- **Teruji, ada temuan** — dijalankan, tetapi hasilnya tidak sesuai harapan.
- **Belum diuji** — kode tersedia, tetapi belum dijalankan dalam penelitian ini.
- **Dalam pengembangan** — antarmuka ada, tetapi data/logikanya masih tiruan.
- **Tersembunyi** — rute ada, tetapi menu dinonaktifkan dengan komentar HTML pada *navbar*.

#### Admin (menu: Dashboard, Master Data → Peserta & User, Batch, Psikotes, Relasi, Profile, Logout)

| Fitur | Rute/kode utama | Status | Bukti |
|---|---|---|---|
| Login, logout | `/login`, `/logout` | Teruji | BB-02, BB-09 |
| Dashboard | `/admin` | Teruji (halaman tampil) | BB-02, `web_03` |
| Daftar peserta | `/admin/siswa` | Teruji, ada temuan (HTTP 500 bila ada peserta dengan batch yang tidak ada) | BB-19, BB-43 |
| Tambah peserta (form multi-baris, password awal = NIS) | `POST /admin/tambah_siswa` | Teruji | BB-20 |
| Ubah, hapus, impor peserta | `/admin/edit_siswa`, `/admin/hapus_siswa/{nis}` (GET), `/admin/impor_siswa` | Belum diuji | – |
| Ekspor peserta (.xlsx) | `/admin/ekspor_siswa` | Teruji, ada temuan (ikut gagal pada kondisi BB-43) | BB-21, BB-43 |
| Kelola user (guru), impor/ekspor | `/admin/guru` … | Halaman tampil; operasi CRUD belum diuji | `web_05` |
| Kelola batch dan status aktif/nonaktif | `/admin/kelas`, `PUT /admin/kelas/toggleStatus/{kelas}` | Teruji, ada temuan (rute tanpa *middleware*) | BB-22, BB-23, BB-24 |
| Kelola psikotes (mapel) | `/admin/mapel` | Halaman tampil | BB-25 |
| Relasi user–batch dan user–psikotes | `/admin/relasi` | Halaman tampil; operasi belum diuji | `web_08` |
| Pengaturan SMTP email | `/admin/smtp_email` | Belum diuji | – |

Catatan: mengaktifkan satu batch yang berstatus nonaktif akan **menonaktifkan semua batch lain** (`AdminController@toggleStatus`). Akibatnya, hanya satu batch yang terbuka untuk registrasi setelah tombol aktivasi dipakai. Perilaku ini dibaca dari kode dan belum diuji.

#### User/penguji (menu: Dashboard, Tes, Merge Tes, Laporan, Profile, Logout)

| Fitur | Rute/kode utama | Status | Bukti |
|---|---|---|---|
| Login | `/login` | Teruji | BB-06 |
| Daftar tes (part) | `/guru/ujian` | Teruji | BB-26, `web_10` |
| Buat tes PG bergambar (soal + 6 opsi gambar A–F) | `POST /guru/ujian` | Belum diuji | – |
| Buat tes visual (dua jawaban benar), isian (essay), kuesioner | `store_visual`, `store_essay`, `store_kuesioner` | Belum diuji | – |
| Impor soal PG dari Excel | `/guru/pg_excel` | Belum diuji | – |
| Instruksi dan soal simulasi per part | `create/store_ujian_intruksi`, `create/store_ujian_simulator` | Belum diuji (data contoh dari *seeder* tampil ke peserta) | BB-33 |
| Merge tes (paket per batch, urutan part) | `/guru/merge_ujian`, `POST /api/guru/merge_ujian/relasi_merge_ujian` | Daftar teruji; pembuatan belum diuji | BB-27, `web_12`, `web_13` |
| Reset tes per peserta dan semua peserta | `/guru/ujian_reset/{kode}/{siswa_id}`, `/guru/ujian_reset/{kode}` | Per peserta teruji, ada temuan (HTTP 500); tombolnya di tampilan dinonaktifkan. Semua peserta belum diuji | BB-30 |
| Nilai essay manual | `/guru/nilai_essay` | Belum diuji | – |
| Hasil tes per peserta | `/guru/hasil_ujian_siswa/{kode}/{id}` | Teruji (halaman tampil) | BB-31 |
| Laporan hasil tes per batch (tabel, modal "Hasil Tes", grafik, Print PDF, Download Excel) | `/guru/laporan_ujian_siswa` + `/api/laporan/*` | Teruji (tampil); perhitungan diverifikasi | BB-28, BB-29, VR-xx, `web_14`–`web_16c` |
| Materi, tugas, bank soal | `/guru/materi`, `/guru/tugas`, `/guru/bank_soal` | Tersembunyi | `resources/views/template/navbar/guru.blade.php` |

"Download Excel" pada laporan menyalin tabel HTML ke berkas `Data_Ujian_Siswa.xls` di peramban. Berkas ini bukan format `.xlsx` asli.

#### Peserta — aplikasi web (menu: Dashboard, Profile, Logout)

| Fitur | Rute/kode utama | Status | Bukti |
|---|---|---|---|
| Registrasi mandiri | `/register` | Teruji | BB-11 s.d. BB-13 |
| Dashboard paket tes (dibuat otomatis per part untuk batch peserta) | `/siswa` | Teruji | BB-32, `web_18` |
| Instruksi dan simulasi | `/siswa/instruksi/{kode_merge}` | Teruji | BB-33, `web_19`, `web_21`, `web_23`, `web_25` |
| Lembar soal PG, visual, isian, kuesioner | `/siswa/ujian`, `/siswa/ujian_visual`, `/siswa/ujian_essay`, `/siswa/ujian_kuesioner` | PG teruji, tiga jenis lain tampil | BB-34, `web_20`–`web_26` |
| Timer per part | `POST /siswa/ujian/simulasi-finish` | Teruji | BB-35, BB-36 |
| Simpan jawaban per soal (AJAX), ragu-ragu | `/siswa/simpan_pg`, `/siswa/ragu_pg`, `simpan_essay`, `ragu_essay` | Simpan PG teruji, ada temuan (BB-39) | BB-37, BB-39 |
| Kirim part, lanjut ke part berikutnya | `POST /siswa/ujian` dst. | Teruji | BB-38 |
| Halaman selesai | `/siswa/slide/{kode}` | Tampil | `web_27` |
| Materi, tugas, menu "Tes" | `/siswa/materi`, `/siswa/tugas`, `/siswa/ujian` | Tersembunyi | `navbar/siswa.blade.php` |

#### Peserta — aplikasi Android

| Fitur | Sumber data | Status | Bukti |
|---|---|---|---|
| Splash, login | `DummyAuthRepository` (akun demo di kode) | Dalam pengembangan. Akun hasil registrasi **ditolak** saat login | FL-04, `android_07` |
| Registrasi (daftar batch dari server, kirim data ke server) | `ApiRegistrationRepository` → `/api/kelas`, `/api/register` | Teruji, terhubung ke server | FL-02, FL-03, `android_03`–`android_06` |
| Beranda, petunjuk, ujian (timer, ragu-ragu, navigator soal, kirim otomatis saat waktu habis) | `DummyExamRepository` (120 soal contoh buatan aplikasi, 90 menit) | Dalam pengembangan (logika teruji dengan uji otomatis) | FL-05 s.d. FL-08, uji Flutter |
| Hasil dan detail hasil (skor 0–100, per kategori) | Dihitung di perangkat | Dalam pengembangan | FL-08, `android_14`, `android_15` |
| Riwayat, profil, pengaturan | Data *dummy* | Dalam pengembangan | `android_16`–`android_18` |

---

## 4. Sistem psikotes yang diimplementasikan

Ringkasan berikut dirinci di `02_ANALISIS_ALGORITMA_PSIKOTES.md`.

| Part | Jenis (`ujian.jenis`) | Butir dinilai | Bentuk jawaban | Durasi di *seeder* |
|---|---|---|---|---|
| 1.1 | PG gambar (0) | 13 | Pilih 1 dari 6 gambar | 1 jam 30 menit |
| 1.2 | Visual (3) | 14 | Pilih 2 gambar | 1 jam 30 menit |
| 1.3 | PG gambar (0) | 13 | Pilih 1 dari 6 | 1 jam 30 menit |
| 1.4 | PG gambar (0) | 10 | Pilih 1 dari 6 | 1 jam 30 menit |
| 2 | PG gambar (0) | 26 | Pilih 1 | 1 jam 30 menit |
| 3 | Isian angka (1) | 17 | Angka | 1 jam 30 menit |
| 4 | Isian teks (1) | 18 | Kata/frasa, kunci bernilai 2/1/0 | 1 jam 30 menit |
| 5.1 | Kuesioner Likert 5 pilihan (2) | 240 | STS, TS, N, S, SS | 45 menit |
| 5.2 | Kuesioner Likert 5 pilihan (2) | 70 | STS, TS, N, S, SS | 1 jam 30 menit |
| 5.3 | Kuesioner Benar/Salah (2) | 81 | B / S | 1 jam 30 menit |

- Butir contoh tidak dihitung dan disimpan terpisah di tabel simulasi (`simulai_ujan_pg`, `simulasi_ujian_visual`, `simulasi_ujian_essays`).
- **Pengacakan.** Bila `ujian.acak = 1`, urutan soal diacak (`collect()->shuffle()`) satu kali saat lembar jawaban peserta pertama kali dibuat. Semua part di *seeder* memakai `acak = 0`.
- **Penyimpanan jawaban.** Jawaban disimpan per peserta per butir di `pg_siswa`, `visual_siswa`, `essay_siswa`, dan `kuesioner_siswa`.
- **Penilaian otomatis** dijalankan saat laporan dibuka (`LaporanApiController@semuaNilai`). Hasilnya adalah skor mentah CFIT, skor IQ dari tabel norma usia, kualifikasi IQ, skor domain/facet, dan skor skala.
- **Interpretasi.** Sistem hanya menampilkan label kualifikasi IQ. Kolom "Norma" untuk MR/ARTH/SIM, "CATATAN", dan "REKOMENDASI" pada laporan selalu kosong. Deskripsi skala tinggi/rendah tersimpan di tabel `sekalas`, tetapi tidak pernah ditampilkan.
- **Riwayat.** Tidak ada halaman riwayat untuk peserta web. Penguji melihat hasil per peserta lewat laporan.

---

## 5. Basis data

### 5.1 Ringkasan

- 57 berkas migrasi, menghasilkan 55 tabel pada basis data uji (termasuk tabel bawaan Laravel `migrations`, `users`, `failed_jobs`, `jobs`, `password_reset_tokens`, `personal_access_tokens`).
- 51 berkas model Eloquent di `app/Models`.
- **Tidak ada *foreign key* fisik.** Relasi hanya dinyatakan di model Eloquent dan dijalankan lewat kolom `id` atau kolom `kode` bertipe string. Deklarasi *foreign key* pada migrasi `essay_siswa` dan `relasi_ujian_merge` sengaja dijadikan komentar. Akibatnya, integritas referensial tidak dijaga basis data (lihat temuan T-07).
- Beberapa kolom berisi angka bertipe `varchar`, misalnya `skor_kalenders.*`, `pg_siswa.nilai`, dan `siswa.tanggal_lahir`. Hal ini berpengaruh pada perbandingan nilai (lihat temuan P-12).

### 5.2 Kelompok tabel

| Kelompok | Tabel |
|---|---|
| Pengguna | `admins`, `guru`, `siswa`, `tokens`, `email_settings` |
| Master | `kelas` (batch), `mapel` (psikotes), `gurukelas`, `gurumapel` |
| Tes dan paket | `ujian`, `merge_ujian`, `relasi_ujian_merge`, `intruksi_ujians` |
| Butir soal | `detail_ujian` (PG), `detail_visual`, `detail_essay` + `jawaban_essays`, `detail_kuisoner`, `jenis_jawaban_kuesioner`, `detail_jawaban_kuesioner` |
| Soal simulasi | `simulai_ujan_pg`, `simulasi_ujian_visual`, `simulasi_ujian_essays` |
| Jawaban dan waktu peserta | `pg_siswa`, `visual_siswa`, `essay_siswa`, `kuesioner_siswa`, `waktu_ujian` |
| Penilaian kepribadian | `facets`, `domains`, `domain_facets`, `detail_kuisoner_facets`, `sekalas`, `detail_kuisoner_sekalas` |
| Norma IQ | `skor_kalenders`, `klasifikasi_iqs` |
| Tidak dipakai di alur psikotes | `interpretasis`, `mmpis`, `t_scores`, `type_essays`, `bank_soal`, `detail_bank_pg`, `detail_bank_essay`, `materi`, `tugas`, `tugas_siswa`, `notifications`, `userchat`, `files` |

Rincian kolom ada di BAB IV 4.3, dan ERD di `diagram/src/g4_12_erd.mmd`.

### 5.3 *Seeder*

- `DatabaseSeeder` mengisi akun admin dan dua user, 6 batch, data psikotes, jenis jawaban kuesioner, skala, *facet*, domain, paket "Tes Kepribadian" (`merge_ujian_1`, batch 1), dan soal Part 1.1 sampai 5.3.
- `SkorKalender` (tabel norma IQ, 510 baris), `KlasifikasiIqSeeder` (8 kategori), dan `HasilUjianSampelSeeder` **tidak** dipanggil oleh `DatabaseSeeder`, sehingga harus dijalankan terpisah. Tanpa tabel norma, skor IQ selalu "-" (temuan P-10).
- Setiap *seeder* part memasukkan dua baris `ujian` dengan kode yang sama (untuk dua user). Kode yang tidak unik ini membuat sebagian kueri memakai `first()` atau `unique('kode')`.
- `HasilUjianSampelSeeder` membuat 14 peserta **sintetis** (NIS `SAMPEL-001` s.d. `SAMPEL-014`) dengan pola jawaban yang dibangkitkan acak terkendali (*seed* 2026) untuk menguji fungsi. Data ini **bukan data penelitian** dan tidak boleh disajikan sebagai hasil psikotes orang sungguhan.

---

## 6. REST API

| Metode | Rute | Pengendali | Perlindungan | Fungsi |
|---|---|---|---|---|
| GET | `/api/kelas` | `RegistrasiApiController@kelas` | Tanpa autentikasi (wajar untuk registrasi) | Daftar batch berstatus aktif |
| POST | `/api/register` | `RegistrasiApiController@register` | `throttle:10,1` | Registrasi peserta. Respons 201 berisi `{message, verification_required}`; 422 bila validasi gagal |
| GET | `/api/laporan/siswa` | `LaporanApiController@siswa` | **Tanpa autentikasi** | Daftar peserta per batch (paginasi, pencarian) |
| GET | `/api/laporan/batch` | `LaporanApiController@batch` | **Tanpa autentikasi** | Daftar batch |
| GET | `/api/laporan/siswa/{id}/semua-nilai` | `LaporanApiController@semuaNilai` | **Tanpa autentikasi** | Seluruh jawaban, kunci, dan nilai seorang peserta. Juga **menulis** nilai ke basis data |
| GET | `/api/siswa/ujian/IQCFIT` | `UjianSiswaController@IQCFIT` | Tanpa autentikasi | Jumlah nilai CFIT |
| POST | `/api/guru/merge_ujian/relasi_merge_ujian` | `MergeUjianController` | Tanpa autentikasi | Menyimpan urutan part dalam paket |

---

## 7. Alur sistem

1. Admin menyiapkan batch dan akun (atau peserta mendaftar sendiri lewat web/Android).
2. User menyusun part tes beserta instruksi dan simulasinya, lalu menggabungkannya menjadi paket *merge tes* untuk satu batch.
3. Peserta login di web. Dashboard membuat baris `waktu_ujian` untuk setiap part di paket batch-nya.
4. Peserta menekan "Kerjakan", membaca instruksi/simulasi, lalu mengerjakan part pertama yang belum selesai. Waktu mulai dikirim dari jam perangkat peserta, sedangkan waktu berakhir dihitung server (mulai + durasi part) dan hanya diisi satu kali.
5. Jawaban disimpan per butir. Ketika peserta menekan "Next" pada soal terakhir, atau waktu habis, part ditandai selesai dan peserta diarahkan ke part berikutnya. Setelah semua part selesai, muncul halaman "Selamat!".
6. User membuka laporan. Untuk setiap baris, halaman memanggil API nilai yang menghitung skor dan menampilkan tabel, modal hasil, grafik, PDF, dan berkas Excel.

Diagram: `diagram/src/g4_5_activity_pelaksanaan_tes.mmd`, `g4_13_flowchart_ujian.mmd`, `g4_14_flowchart_penilaian.mmd`, `g4_15_arsitektur.mmd`.

---

## 8. Pengujian yang telah dilakukan

| Jenis | Lingkungan | Hasil | Bukti |
|---|---|---|---|
| *Black box* aplikasi web dan API (43 kasus, kode BB-01 s.d. BB-43) | Server lokal `127.0.0.1:8765`, basis data uji baru `talenta_muda_skripsi_uji` (bukan basis data hosting di `.env`) | 37 sesuai, 6 tidak sesuai | `bukti_pengujian/hasil_blackbox.json`, `log_blackbox.txt`, `skrip/blackbox.py` |
| Verifikasi rumus penilaian (14 peserta sintetis, kode VR-xx) | Sama | 13 peserta cocok penuh. 1 peserta (skor mentah 0) berbeda pada skor IQ dan kualifikasi | `hasil_verifikasi_rumus.json`, `log_verifikasi.txt`, `skrip/verify_scoring.py` |
| Uji otomatis Flutter (`flutter test --no-pub`) | Flutter 3.44.4 | 29 dari 29 lulus | `log_flutter_test.txt`, `hasil_flutter_test.jsonl` |
| Uji fungsional aplikasi Flutter (kode FL-01 s.d. FL-10) | *Build* web dari **salinan** proyek, dijalankan di Chrome dengan layar 411×731, terhubung ke server uji | 9 sesuai, 1 tidak sesuai (FL-04) | `screenshots/android/`, `log_tangkapan_layar/_log_flutter_*.json` |

Batasan pengujian:

- Belum ada pengujian pada perangkat Android fisik atau emulator. Tangkapan layar Android dirender oleh Flutter Web pada ukuran layar ponsel.
- Belum ada uji beban, uji keamanan menyeluruh, maupun uji penerimaan pengguna (UAT) dengan *stakeholder*.
- Data uji bersifat sintetis.
- Tes otomatis bawaan Laravel (`tests/`) hanya berisi contoh dan tidak dijalankan, karena `phpunit.xml` tidak memakai basis data terpisah sehingga berisiko mengenai basis data hosting.

---

## 9. Temuan

Kode temuan: **T** = teknis/keamanan, **P** = penilaian (P-01 s.d. P-11 mengikuti `docs/metode-penilaian-psikotes.md`; P-12 dan P-13 ditemukan dalam penyusunan skripsi ini).

| Kode | Temuan | Dampak | Bukti |
|---|---|---|---|
| T-01 | API laporan (`/api/laporan/*`) dapat diakses tanpa login dan mengembalikan nama, tanggal lahir, jawaban, kunci, dan skor IQ peserta | Kebocoran data pribadi dan kunci jawaban tes | BB-40 |
| T-02 | `simpan_pg` memperbarui jawaban berdasarkan `id_pg` tanpa memeriksa pemiliknya | Peserta dapat mengubah jawaban peserta lain | BB-39 |
| T-03 | Rute `PUT /admin/kelas/toggleStatus/{kelas}` tidak memakai *middleware* `is_admin` | Siapa pun dapat menonaktifkan batch | BB-24 |
| T-04 | Reset tes mengisi `waktu_ujian.selesai = null`, padahal kolom itu `NOT NULL default 0` dan Laravel memakai mode *strict*. Pola yang sama ada pada reset semua peserta (`ujian_reset_all`) | Reset tes per peserta gagal (HTTP 500). Reset semua peserta belum diuji | BB-30, `UjianGuruController` baris 1910 dan 1962 |
| T-05 | Validasi registrasi tidak memeriksa keberadaan dan status batch (`kelas_id` hanya `required`) | Akun dapat tersimpan dengan batch fiktif | BB-42 |
| T-06 | Halaman daftar dan ekspor peserta membaca `$siswa->kelas->nama_kelas` tanpa pemeriksaan `null` | Satu data tidak valid membuat seluruh halaman admin gagal (HTTP 500) | BB-43 |
| T-07 | Tidak ada *foreign key* fisik | Data yatim (*orphan*) mungkin tersimpan, seperti pada T-05 | Migrasi |
| T-08 | Waktu mulai tes diambil dari jam perangkat peserta | Peserta dapat memperpanjang waktu dengan mengubah jam perangkat sebelum part dimulai | `UjianServiceController::startUjian`, `merge-ujian-show.blade.php` |
| T-09 | Hapus peserta memakai metode GET (`/admin/hapus_siswa/{nis}`) | Rentan dipicu tautan (CSRF lewat GET) | `routes/web.php` |
| T-10 | Login tidak meregenerasi ID *session* | Risiko *session fixation* | `AuthController@login` |
| T-11 | Registrasi web memakai pesan validasi bawaan berbahasa Inggris, sedangkan API berbahasa Indonesia | Pesan tidak konsisten | BB-13, BB-17 |
| T-12 | Endpoint GET nilai menulis ke basis data (efek samping) | Membuka laporan mengubah data | `LaporanApiController::scorePg` dst. |
| T-13 | Login aplikasi Android belum terhubung ke server | Akun hasil registrasi Android tidak dapat dipakai login di aplikasi | FL-04 |
| T-14 | Rute lain juga tidak memakai *middleware*: `POST /upload-soal` dan `/upload-soal-visual` (menyimpan gambar ke `storage`), `GET /siswa/pg/…`, `/siswa/visual/…`, `/siswa/essay/…`, dan `/siswa/kuisoner/…` dengan parameter `{siswa_id}/{kode}` (menilai dan mengembalikan nilai peserta), `GET /siswa/cek-waktu-ujian`, `POST /siswa/ujian/simulasi-finish`, dan `GET /tscore` | Rute dapat dipanggil tanpa login. Rute nilai per part mengembalikan JSON nilai dan menulis nilai ke basis data; rute unggah menyimpan berkas ke server. Dampak setiap rute dibaca dari kode dan **belum diuji** | `routes/web.php` baris 245–277 |
| T-15 | Bila verifikasi email diaktifkan, email aktivasi memuat password asli peserta | Password terkirim dalam bentuk teks biasa. Dibaca dari kode; **belum diuji** karena verifikasi email nonaktif pada konfigurasi saat ini | `RegistrasiSiswaService::daftar`, `resources/views/emails/verifikasi-akun.blade.php` baris 29 |
| P-01 s.d. P-11 | Lihat `02_ANALISIS_ALGORITMA_PSIKOTES.md` bagian 6 | – | Kode |
| P-12 | Skor mentah 0 dipetakan ke IQ 168 "VERY SUPERIOR" karena tabel norma berisi 210 baris dengan `total_raw_score = '-'`, dan MySQL mengonversi `'-'` menjadi 0 saat dibandingkan dengan angka | Peserta yang belum mengerjakan atau seluruh jawabannya salah tampil sebagai sangat superior | VR SAMPEL-013, `hasil_verifikasi_rumus.json` |
| P-13 | Satu kunci Part 3 (`detail_essay` id 14) bernilai 48.5, sedangkan perhitungan dari data soal menghasilkan 49,5 | Jawaban benar dapat dinilai salah | `database/seeders/Part3Seeder.php` |

Usulan perbaikan dibahas di BAB III 3.4 dan BAB V. Perbaikan tersebut belum diterapkan pada kode, sesuai batasan tugas ini.
