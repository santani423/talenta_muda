# Tangkapan Layar

Tangkapan layar diambil pada **7 Desember 2026** dari aplikasi yang dijalankan di lingkungan uji lokal dengan basis data uji `talenta_muda_skripsi_uji`. Semua nama dan data peserta yang terlihat adalah **data sintetis**.

## Ketentuan

1. **Kerahasiaan alat tes.** Butir soal, contoh soal, opsi gambar, dan tabel jawaban disamarkan dengan efek kabur (*blur*) saat pengambilan, sehingga materi tes tidak terbaca. Jangan mengganti berkas ini dengan versi tanpa samaran.
2. **Aplikasi web** diambil dengan Chrome *headless* pada ukuran jendela desktop. Skrip: `bukti_pengujian/skrip/shot.mjs`.
3. **Aplikasi Android** dirender dengan **Flutter Web** dari salinan proyek pada ukuran layar ponsel 411×731 piksel logis (skala 2×). Gambar ini **bukan** tangkapan layar perangkat Android fisik atau emulator. Skrip: `bukti_pengujian/skrip/flutter_shot.mjs`.
4. Pada aplikasi Android, hanya layar registrasi (`android_03` s.d. `android_06`) yang memakai data dari server. Layar lain memakai data contoh yang tertanam di aplikasi.

## Daftar berkas

| Berkas | Gambar di BAB IV | Keterangan |
|---|---|---|
| `web/web_01_login.png` | 4.16 | Halaman login |
| `web/web_02_registrasi.png` | 4.17 | Halaman registrasi peserta |
| `web/web_03_admin_dashboard.png` | 4.18 | Dashboard Admin |
| `web/web_04_admin_peserta.png` | 4.19 | Data peserta |
| `web/web_05_admin_user.png` | 4.20 | Data User |
| `web/web_06_admin_batch.png` | 4.21 | Batch |
| `web/web_07_admin_psikotes.png` | 4.22 | Psikotes |
| `web/web_08_admin_relasi.png` | 4.23 | Relasi User–batch–psikotes |
| `web/web_09_user_dashboard.png` | 4.24 | Dashboard User |
| `web/web_10_user_daftar_tes.png` | 4.25 | Daftar tes |
| `web/web_11_user_detail_tes_pg.png` | 4.26 | Detail tes pilihan ganda (soal disamarkan) |
| `web/web_12_user_merge_tes.png` | 4.27 | Daftar merge tes |
| `web/web_13_user_buat_merge_tes.png` | 4.28 | Jendela "Pilih Kelas" |
| `web/web_14_user_laporan.png` | 4.29 | Laporan hasil tes |
| `web/web_14b_user_laporan_kolom_kepribadian.png` | 4.30 | Kolom kepribadian laporan |
| `web/web_15_user_laporan_hasil_tes.png` | 4.31 | Jendela "Hasil Tes" (tabel jawaban disamarkan) |
| `web/web_16_user_laporan_grafik_1.png` | 4.32 | Grafik *facet* per domain (tabel disamarkan) |
| `web/web_16b_user_laporan_grafik_2.png` | 4.33 | Grafik radar Part 5.2 (tabel disamarkan) |
| `web/web_16c_user_laporan_grafik_3.png` | 4.34 | Profil Part 5.3 (disamarkan) dan kolom komentar |
| `web/web_18_peserta_dashboard.png` | 4.35 | Dashboard peserta |
| `web/web_19_peserta_instruksi_pg.png` | 4.36 | Instruksi pilihan ganda (contoh soal disamarkan) |
| `web/web_20_peserta_soal_pg.png` | 4.37 | Lembar soal pilihan ganda (disamarkan) |
| `web/web_21_peserta_instruksi_visual.png` | 4.38 | Instruksi visual (disamarkan) |
| `web/web_22_peserta_soal_visual.png` | 4.39 | Lembar soal visual (disamarkan) |
| `web/web_23_peserta_instruksi_essay.png` | 4.40 | Instruksi isian (disamarkan) |
| `web/web_24_peserta_soal_essay.png` | 4.41 | Lembar soal isian (disamarkan) |
| `web/web_25_peserta_instruksi_kuesioner.png` | 4.42 | Instruksi kuesioner (disamarkan) |
| `web/web_26_peserta_soal_kuesioner.png` | 4.43 | Lembar kuesioner (disamarkan) |
| `web/web_27_peserta_selesai.png` | 4.44 | Halaman selesai |
| `android/android_01_splash.png` | 4.45 | Splash |
| `android/android_02_login.png` | 4.46 | Masuk |
| `android/android_03_registrasi.png` | 4.47 | Daftar (server) |
| `android/android_04_registrasi_pilih_batch.png` | 4.48 | Pemilih batch (server) |
| `android/android_05_registrasi_terisi.png` | 4.49 | Formulir terisi (data sintetis) |
| `android/android_06_registrasi_berhasil.png` | 4.50 | Dialog registrasi berhasil (server) |
| `android/android_07_login_akun_baru_ditolak.png` | 4.51 | Login akun baru ditolak (FL-04) |
| `android/android_08_beranda.png` | 4.52 | Beranda (data contoh) |
| `android/android_09_petunjuk.png` | 4.53 | Petunjuk (data contoh) |
| `android/android_10_soal.png` | 4.54 | Soal contoh |
| `android/android_11_soal_ragu.png` | 4.55 | Soal ditandai ragu-ragu |
| `android/android_12_daftar_soal.png` | 4.56 | Daftar soal |
| `android/android_13_konfirmasi_selesai.png` | 4.57 | Konfirmasi selesai |
| `android/android_14_hasil.png` | 4.58 | Hasil (dihitung di perangkat) |
| `android/android_15_detail_hasil.png` | 4.59 | Detail hasil |
| `android/android_16_riwayat.png` | 4.60 | Riwayat (data contoh dan hasil uji) |
| `android/android_17_profil.png` | 4.61 | Profil (data contoh) |
| `android/android_18_pengaturan.png` | 4.62 | Pengaturan |

Tidak ada berkas `web_17`. Nomor tersebut tidak dipakai saat pengambilan.

## Pembaruan 13 Desember 2026

- `web/web_05_admin_user.png`: kolom email disamarkan karena berisi alamat email akun User dari *seeder* proyek.
- `android/android_18_pengaturan.png` identik dengan `android/android_16_riwayat.png`, karena ketukan otomatis ke menu Pengaturan tidak membuka layar pengaturan. Berkas ini tidak dimuat di naskah.
- Nomor gambar di naskah bergeser: tangkapan layar web kini Gambar 4.18–4.46 dan Android Gambar 4.47–4.63.
