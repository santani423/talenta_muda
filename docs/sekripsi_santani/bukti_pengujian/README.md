# Bukti Pengujian

Folder ini berisi hasil, log, dan skrip pengujian yang dilaporkan pada BAB IV subbab 4.8. Semua pengujian dijalankan pada **7 Desember 2026** di komputer lokal (Apple M1, macOS 26.2) terhadap:

- server Laravel `php artisan serve` di `http://127.0.0.1:8765`, dengan variabel lingkungan dari `skrip/env.sh`;
- basis data uji baru `talenta_muda_skripsi_uji` di MySQL lokal. Basis data hosting yang tertulis di `.env` proyek **tidak** dipakai;
- salinan proyek Flutter untuk *build* web. Proyek asli `psikotest_app/` tidak diubah.

Kode sumber dan konfigurasi aplikasi tidak diubah selama pengujian.

## 1. Isi folder

| Berkas | Isi |
|---|---|
| `hasil_blackbox.json`, `log_blackbox.txt` | 43 kasus *black box* (BB-01 s.d. BB-43) |
| `hasil_verifikasi_rumus.json`, `log_verifikasi.txt` | Verifikasi perhitungan 14 peserta sintetis (VR-01 s.d. VR-14) |
| `log_flutter_test.txt`, `hasil_flutter_test.jsonl` | Keluaran `flutter test --no-pub` (29 tes) |
| `log_tangkapan_layar/_log_*.json` | Log langkah tangkapan layar web dan Android |
| `skrip/` | Skrip pengujian dan rencana langkah tangkapan layar |

## 2. Data uji

- Akun dan data dasar berasal dari *seeder* proyek: `DatabaseSeeder`, `SkorKalender`, `KlasifikasiIqSeeder`, dan `HasilUjianSampelSeeder`.
- `HasilUjianSampelSeeder` membuat 14 peserta **sintetis** (`SAMPEL-001` s.d. `SAMPEL-014`) dengan jawaban yang dibangkitkan secara acak terkendali. Nilai IQ yang dihasilkan tidak bermakna psikologis.
- Akun uji tambahan untuk registrasi memakai alamat email sintetis. Pengiriman surel dimatikan (`MAIL_MAILER=array`).

## 3. Kasus uji fungsional aplikasi Android (FL)

Kasus FL dijalankan dengan `skrip/flutter_shot.mjs` terhadap *build* web aplikasi Flutter pada Chrome dengan layar 411×731 (skala 2×), terhubung ke server uji. Tangkapan layarnya ada di `screenshots/android/`.

| Kode | Langkah | Hasil yang diharapkan | Hasil | Status | Bukti |
|---|---|---|---|---|---|
| FL-01 | Membuka aplikasi | Splash, lalu halaman masuk | Sesuai | Sesuai | `android_01`, `android_02` |
| FL-02 | Membuka "Daftar" dan pemilih batch | Batch aktif diambil dari server | Batch 1–6 dari `/api/kelas` | Sesuai | `android_03`, `android_04` |
| FL-03 | Mengisi formulir valid dan mendaftar | Akun tersimpan di server; dialog berhasil | Dialog "Registrasi Berhasil"; baris baru di tabel `siswa` (batch 1, aktif, password bcrypt) | Sesuai | `android_05`, `android_06`, `_log_flutter_registrasi.json` |
| FL-04 | Login dengan akun hasil FL-03 | Masuk ke beranda | Ditolak: "Email/No. Peserta atau password salah. Periksa kembali data Anda." | Tidak Sesuai | `android_07`, `_log_flutter_loginbaru.json` |
| FL-05 | Login dengan akun contoh | Masuk ke beranda | Beranda tampil | Sesuai | `android_08` |
| FL-06 | Membaca petunjuk, mencentang, memulai | Soal 1 dengan sisa waktu | "Sisa waktu 1 jam 30 menit" | Sesuai | `android_09`, `android_10` |
| FL-07 | Menjawab, menandai ragu-ragu, membuka daftar soal | Status soal tercatat | Terjawab 3, Ragu-ragu 1, Belum 117 | Sesuai | `android_11`, `android_12` |
| FL-08 | Menekan "Selesaikan" dan mengonfirmasi | Skor `round(benar/120 × 100)` | 1/100 (1 benar, 2 salah, 117 tidak dijawab) | Sesuai | `android_13`, `android_14` |
| FL-09 | Membuka detail hasil dan riwayat | Ujian baru tercatat | Entri baru "Skor 1 / 100" bersama data contoh | Sesuai | `android_15`, `android_16` |
| FL-10 | Membuka profil dan pengaturan | Layar tampil | Tampil dengan data contoh | Sesuai | `android_17`, `android_18` |

Catatan: pada percobaan pertama rencana `plan_flutter_registrasi.json`, langkah login setelah registrasi gagal karena isian email tidak ditemukan setelah kembali ke halaman masuk. Langkah tersebut dijalankan ulang secara terpisah dengan `plan_flutter_loginbaru.json`. FL-05 s.d. FL-10 menguji antarmuka yang masih memakai data contoh, bukan keterhubungan dengan server.

## 4. Menjalankan ulang pengujian

Jalankan hanya pada basis data uji yang terpisah. Jangan memakai `.env` proyek karena berkas itu menunjuk basis data hosting.

```bash
# 1. Siapkan basis data uji kosong lalu muat variabel lingkungan uji
mysql -uroot -e "CREATE DATABASE talenta_muda_skripsi_uji"
source docs/sekripsi_santani/bukti_pengujian/skrip/env.sh

# 2. Migrasi dan seeder (dari akar proyek)
php artisan migrate --seed
php artisan db:seed --class=SkorKalender
php artisan db:seed --class=KlasifikasiIqSeeder
php artisan db:seed --class=HasilUjianSampelSeeder

# 3. Jalankan server uji
php artisan serve --host=127.0.0.1 --port=8765

# 4. Di terminal lain: black box dan verifikasi perhitungan
python3 -I docs/sekripsi_santani/bukti_pengujian/skrip/blackbox.py hasil_blackbox_baru.json
python3 -I docs/sekripsi_santani/bukti_pengujian/skrip/verify_scoring.py hasil_verifikasi_baru.json

# 5. Uji otomatis Flutter (dari folder psikotest_app)
flutter test --no-pub
```

Catatan:

- `blackbox.py` mengubah data di basis data uji (menambah akun, menonaktifkan batch, dan sebagainya). Untuk hasil yang sebanding, mulai dari basis data uji yang baru.
- Perintah `mysql` pada skrip memakai pengguna `root` lokal. Sesuaikan bila konfigurasi MySQL berbeda.
- Hasil verifikasi bergantung pada tanggal saat skrip dijalankan, karena usia dihitung sampai hari itu.
