# 03 — Rancangan Laporan Skripsi

Dokumen ini menetapkan judul, fokus, rumusan masalah, batasan, metode, dan peta isi skripsi berdasarkan hasil `00_ANALISIS_REFERENSI.md`, `01_ANALISIS_SISTEM.md`, dan `02_ANALISIS_ALGORITMA_PSIKOTES.md`. Hal yang memerlukan keputusan penyusun atau dosen pembimbing dikumpulkan di bagian 9.

---

## 1. Usulan judul

**Judul utama (dipakai di naskah):**

> RANCANG BANGUN SISTEM PSIKOTES BERBASIS WEB DAN ANDROID DENGAN PENILAIAN OTOMATIS MENGGUNAKAN FRAMEWORK LARAVEL DAN FLUTTER PADA TALENTA MUDA

Alternatif:

1. Sistem Informasi Pelaksanaan dan Pelaporan Psikotes Berbasis Web dan Android pada Talenta Muda.
2. Rancang Bangun Aplikasi *Computer-Based Test* Psikotes dengan Penilaian Otomatis Berbasis Laravel dan Flutter (Studi Kasus: Talenta Muda).

Alasan pemilihan judul utama:

- "Rancang bangun" sesuai dengan muatan skripsi: analisis, perancangan, implementasi, dan pengujian.
- "Web dan Android" sesuai dengan dua aplikasi di repositori. Naskah menjelaskan bahwa aplikasi Android baru terhubung ke server pada fitur registrasi (bagian 4 dokumen ini).
- "Penilaian otomatis" adalah fungsi yang benar-benar ada di kode (`LaporanApiController`) dan sudah diverifikasi (VR-01 s.d. VR-14).
- Judul tidak menyebut "valid", "akurat", atau "efektif" karena klaim tersebut belum diuji (lihat bagian 5).

## 2. Fokus penelitian

Penelitian berfokus pada **sistem informasi** yang mendukung siklus psikotes: pengelolaan peserta dan batch, penyusunan paket tes, pelaksanaan tes berwaktu, penilaian otomatis, dan pelaporan hasil kepada penguji. Aplikasi Android dibahas sebagai klien seluler yang terhubung ke server melalui REST API.

Hal berikut **bukan** fokus penelitian:

- Validitas dan reliabilitas psikometrik instrumen tes.
- Penafsiran klinis hasil tes.
- Penyusunan butir soal atau norma baru.

## 3. Identifikasi masalah

Butir 1–3 berasal dari konteks umum pelaksanaan tes psikologi dan **perlu dikonfirmasi** dengan hasil observasi dan wawancara di instansi. Butir 4–8 berasal dari audit kode dan uji jalan.

1. [PERLU DATA OBSERVASI] Pelaksanaan dan penilaian psikotes yang dilakukan dengan kertas memerlukan waktu koreksi dan rekap yang panjang.
2. [PERLU DATA OBSERVASI] Penghitungan skor yang melibatkan tabel norma usia rawan salah bila dilakukan manual.
3. [PERLU DATA OBSERVASI] Peserta belum dapat mendaftar dan mengakses layanan psikotes melalui perangkat seluler.
4. Aplikasi web yang ada sudah menyediakan pelaksanaan tes dan penilaian otomatis, tetapi beberapa endpoint dapat diakses tanpa login (T-01, T-03) dan satu endpoint memungkinkan peserta mengubah jawaban peserta lain (T-02).
5. Beberapa fungsi pengelolaan gagal pada kondisi tertentu (reset tes HTTP 500, daftar peserta HTTP 500 bila ada batch tidak valid) (T-04, T-05, T-06).
6. Satu kasus perhitungan menghasilkan skor IQ yang salah (skor mentah 0 → IQ 168) (P-12), dan beberapa aturan penilaian belum memiliki dasar teori yang terdokumentasi (P-01 s.d. P-05, P-13).
7. Aplikasi Android baru terhubung ke server pada fitur registrasi. Login dan ujian masih memakai data contoh (T-13).
8. Belum ada dokumentasi rancangan sistem (UML, rancangan basis data, algoritma penilaian) yang dapat dipakai untuk pemeliharaan.

## 4. Rumusan masalah

Mengikuti pola referensi (tiga pertanyaan, butir terakhir tentang pengujian):

1. Bagaimana proses pelaksanaan psikotes yang berjalan pada Talenta Muda dan masalah apa yang dihadapi?
2. Bagaimana merancang dan membangun sistem psikotes berbasis web dan Android yang mendukung pengelolaan peserta, penyusunan paket tes, pelaksanaan tes berwaktu, penilaian otomatis, dan pelaporan hasil?
3. Bagaimana hasil pengujian *black box* dan verifikasi perhitungan skor terhadap sistem yang dibangun?

## 5. Tujuan dan manfaat

**Tujuan** (sejajar dengan rumusan):

1. Menganalisis proses psikotes yang berjalan dan masalahnya.
2. Merancang dan membangun sistem psikotes berbasis web (Laravel) dan Android (Flutter) yang terhubung melalui REST API.
3. Mengetahui hasil pengujian *black box* dan kesesuaian perhitungan skor dengan rumus yang didokumentasikan.

**Manfaat:**

- Bagi instansi: gambaran kondisi sistem, daftar temuan yang perlu diperbaiki sebelum pelaksanaan psikotes berikutnya, dan dokumentasi rancangan.
- Bagi penyusun: penerapan rekayasa perangkat lunak pada sistem nyata.
- Bagi akademik: contoh pendokumentasian algoritma penilaian tes yang dapat ditelusuri ke kode, beserta pengujian negatif.

## 6. Ruang lingkup (batasan)

| Aspek | Batasan |
|---|---|
| Pengguna | Admin, User (penguji), dan Peserta |
| Aplikasi web | Login, registrasi, pengelolaan peserta/user/batch/psikotes, penyusunan part tes dan *merge tes*, pelaksanaan tes (PG, visual, isian, kuesioner) dengan timer, penilaian otomatis, laporan (tabel, grafik, PDF, Excel) |
| REST API | `/api/kelas`, `/api/register`, `/api/laporan/*` |
| Aplikasi Android | Registrasi terhubung ke server. Login, ujian, hasil, dan riwayat masih berupa purwarupa dengan data contoh dan dibahas sebagai fitur **dalam pengembangan** |
| Instrumen | Sepuluh part yang dimuat *seeder*. Skripsi hanya membahas cara sistem menyajikan dan menghitung skornya |
| Teknologi | Laravel 10, PHP 8.1+, MySQL, Blade/jQuery, Flutter/Dart |
| Pengujian | *Black box* web/API (43 kasus), verifikasi perhitungan (14 peserta sintetis), uji otomatis Flutter (29 tes), uji fungsional Flutter pada peramban (10 kasus) |
| Tidak termasuk | Uji pada perangkat Android fisik/emulator, uji beban, uji penetrasi menyeluruh, uji penerimaan pengguna (UAT), validasi psikometrik, perbaikan kode |

## 7. Metode penelitian

### 7.1 Jenis penelitian

Penelitian terapan dengan pendekatan rekayasa perangkat lunak. Data dianalisis secara deskriptif kualitatif (proses, kebutuhan, rancangan), dan hasil uji disajikan secara kuantitatif sederhana (jumlah kasus sesuai/tidak sesuai, selisih skor).

### 7.2 Metode pengumpulan data

| Metode | Status | Sumber data |
|---|---|---|
| Observasi | **Sudah dilakukan** pada pelaksanaan psikotes 1 Juli 2026 melalui situs talenta-muda.id. Rincian (jumlah peserta, pembagian peran, pengawasan, kendala) masih perlu dituliskan di BAB III 3.2 dan 3.3 | Proses psikotes di instansi |
| Wawancara | **Belum ada data**. Templat pertanyaan disediakan di Lampiran | Pengelola/psikolog instansi |
| Studi dokumentasi | **Sudah dilakukan** | Kode sumber, migrasi, *seeder*, riwayat Git, `docs/metode-penilaian-psikotes.md` |
| Studi pustaka | **Sudah dilakukan** | Buku, jurnal, dan dokumentasi resmi pada `DAFTAR_PUSTAKA.md` |

### 7.3 Metode pengembangan

SDLC model *Waterfall* (Royce, 1970; Pressman & Maxim, 2020; Sommerville, 2016): analisis kebutuhan → desain → implementasi → pengujian → pemeliharaan.

Catatan kejujuran metodologis: riwayat Git (175 *commit*, Februari 2025 s.d. Desember 2026) menunjukkan pengembangan bertahap dan berulang. Bila pembimbing menghendaki, uraian metode dapat menyebutkan bahwa tahapan *Waterfall* diterapkan per siklus fitur. Pilihan ini perlu dikonfirmasi (bagian 9).

## 8. Peta isi naskah

| Berkas | Isi utama | Sumber bahan |
|---|---|---|
| `HALAMAN_AWAL.md` | Sampul, lembar pengesahan dan persetujuan, keaslian, abstrak, *abstract*, kata pengantar, daftar isi, daftar simbol, daftar lampiran | Placeholder identitas; ringkasan dari BAB I–V |
| `BAB_I_PENDAHULUAN.md` | 1.1–1.7 sesuai referensi | Dokumen ini |
| `BAB_II_LANDASAN_TEORI.md` | 2.1 teori umum (sistem, SI, SDLC, UML, ERD, *black box*); 2.2 teori khusus (psikotes, CBT, instrumen, skor norma, Laravel, Flutter, REST, MySQL, keamanan aplikasi web); penelitian terdahulu; 2.3 *literature review* | `DAFTAR_PUSTAKA.md` |
| `BAB_III_ANALISA_SISTEM_YANG_BERJALAN.md` | 3.1 gambaran instansi (placeholder); 3.2 tata laksana sistem berjalan; 3.3 masalah; 3.4 alternatif pemecahan; 3.5 elisitasi Tahap I–III dan *final draft* | 01, 02, observasi (placeholder) |
| `BAB_IV_RANCANGAN_SISTEM_YANG_DIUSULKAN.md` | 4.1 prosedur; 4.2 UML; 4.3 basis data + algoritma penilaian; 4.4 rancangan tampilan; 4.5 tampilan; 4.6 implementasi; 4.7 jadwal; 4.8 pengujian | Kode, `diagram/`, `screenshots/`, `bukti_pengujian/` |
| `BAB_V_PENUTUP.md` | Simpulan per rumusan masalah, simpulan tujuan dan manfaat, saran | BAB III–IV |
| `DAFTAR_PUSTAKA.md` | APA edisi 7, urut abjad | Sumber yang sudah diperiksa |
| `DAFTAR_GAMBAR_DAN_TABEL.md` | Nomor dan judul gambar/tabel | Naskah |
| `LAMPIRAN.md` | Templat wawancara, surat, bukti uji, kode skrip uji | `bukti_pengujian/` |

## 9. Asumsi yang perlu dikonfirmasi penyusun atau pembimbing

1. **Objek penelitian.** Sudah dikonfirmasi penyusun: instansi objek penelitian adalah Talenta Muda, sama dengan nama sistem. Jenis instansi tidak dicantumkan. Sasaran peserta adalah calon peserta pelatihan Talenta Muda.
2. **Sistem yang berjalan (BAB III).** Sudah dikonfirmasi penyusun: aplikasi web Talenta Muda dipasang pada situs talenta-muda.id dan dipakai untuk pelaksanaan psikotes pada 1 Juli 2026. Karena itu, BAB III 3.2 tetap memakai aplikasi web sebagai sistem yang berjalan. Cara tertulis sebelum ada aplikasi diuraikan di BAB I 1.1 sebagai latar belakang.
3. **Metode pengembangan.** *Waterfall* dipilih untuk mengikuti referensi. Lihat catatan bagian 7.3.
4. **Instrumen tes.** Dugaan nama instrumen (CFIT, NEO PI-R, D70, skala MMPI-2) berasal dari struktur data, bukan dari dokumen resmi. Konfirmasi dengan pemilik soal/psikolog, termasuk izin penggunaan.
5. **Data penelitian.** Semua data uji bersifat sintetis. Data peserta pelaksanaan 1 Juli 2026 di situs talenta-muda.id tidak dipakai dalam pengujian. Bila skripsi memerlukan data peserta nyata, diperlukan izin instansi dan persetujuan peserta, serta anonimisasi.
6. **Status fitur Android.** Naskah menyatakan login dan ujian Android masih dalam pengembangan. Bila fitur tersebut dihubungkan ke API sebelum sidang, BAB IV 4.5, 4.8 dan BAB V perlu diperbarui dan diuji ulang.
7. **Temuan keamanan.** Naskah melaporkan temuan apa adanya dan menempatkan perbaikan sebagai saran. Bila perbaikan dilakukan sebelum sidang, pengujian *black box* perlu dijalankan ulang dengan skrip yang sama (`bukti_pengujian/skrip/blackbox.py`).
8. **Versi yang terpasang di talenta-muda.id.** Audit dan pengujian memakai kode cabang `main` per 7 Desember 2026 pada salinan lokal, bukan pada situs. Pastikan versi di situs sama dengan versi yang diuji, terutama untuk temuan T-01 s.d. T-03, karena situs tersebut menyimpan data peserta yang sebenarnya.
