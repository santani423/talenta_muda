# BAB V
# PENUTUP

## 5.1 Simpulan

### 5.1.1 Simpulan terhadap Rumusan Masalah

1. **Proses psikotes yang berjalan.** Sebelum ada aplikasi, psikotes pada Talenta Muda dilaksanakan secara tertulis. Koreksi dan penghitungan skor memerlukan sekitar 15 sampai 20 menit per peserta, sehingga rekap 40 sampai 60 peserta baru selesai dua sampai tiga hari kerja setelah tes. Penghitungan skor, usia, dan pembacaan tabel norma juga rawan salah. Sejak 1 Juli 2026, psikotes dijalankan dengan aplikasi web pada situs talenta-muda.id. Aplikasi ini mendukung seluruh alur kerja, mulai dari penyiapan batch dan akun, penyusunan part dan paket tes, pelaksanaan tes berwaktu, penilaian otomatis, sampai laporan. Analisis kode dan pengujian menemukan tiga kelompok masalah pada aplikasi tersebut. Pertama, pengendalian akses dan validasi data belum lengkap. Data nilai, kunci jawaban, dan *hash* password peserta dapat diakses tanpa login; jawaban pilihan ganda dapat diubah oleh peserta lain; status batch dapat diubah tanpa login; dan batch yang tidak ada dapat tersimpan. Kedua, sebagian aturan penilaian keliru atau belum memiliki dasar teori yang terdokumentasi. Ketiga, aplikasi Android baru terhubung ke server pada fitur registrasi.

2. **Rancang bangun sistem.** Sistem dirancang dengan *use case diagram* (17 *use case*), lima *activity diagram*, empat *sequence diagram*, *class diagram*, ERD tiga bagian, rancangan 32 tabel utama, serta *flowchart* pelaksanaan tes dan penilaian yang ditelusuri sampai ke baris kode. Sistem dibangun sebagai aplikasi web Laravel 10 dengan MySQL, REST API, dan aplikasi Android berbasis Flutter. Aplikasi web menyediakan tes berwaktu dengan empat jenis butir serta penilaian otomatis berupa skor mentah, skor IQ berdasarkan norma usia, kualifikasi, dan skor *facet*, domain, serta skala kepribadian. Aplikasi Android sudah dapat mendaftarkan peserta ke server. Login, ujian, hasil, dan riwayat pada aplikasi Android masih berupa purwarupa dengan data contoh.

3. **Hasil pengujian.** Pengujian *black box* terhadap aplikasi web dan REST API menghasilkan 37 dari 43 kasus sesuai harapan. Enam kasus tidak sesuai: tiga terkait hak akses (BB-24, BB-39, BB-40), dua terkait validasi data (BB-42, BB-43), dan satu galat pada reset tes (BB-30). Pengujian fungsional aplikasi Android menghasilkan 9 dari 10 kasus sesuai, dan satu-satunya yang tidak sesuai adalah login dengan akun hasil registrasi (FL-04). Uji otomatis Flutter lulus 29 dari 29 tes. Verifikasi perhitungan dengan 14 peserta sintetis menunjukkan bahwa skor aplikasi sama dengan perhitungan independen pada 13 peserta. Peserta dengan skor mentah 0 memperoleh IQ 168, padahal seharusnya 38 (P-12). Pengujian ulang pada 13 Desember 2026 terhadap kode terkini menghasilkan status yang sama, dan pemeriksaan tambahan menemukan bahwa API daftar peserta mengirim *hash* password tanpa login (PT-01). Dengan demikian, fungsi utama sistem sudah berjalan dan sudah dipakai pada pelaksanaan 1 Juli 2026. Namun, temuan hak akses, validasi data, dan P-12 **perlu diperbaiki sebelum pelaksanaan psikotes berikutnya**, dan aturan penilaian perlu ditinjau oleh psikolog.

### 5.1.2 Simpulan terhadap Tujuan dan Manfaat Penelitian

1. **Tujuan pertama**, yaitu menganalisis proses yang berjalan, tercapai. Proses tertulis dan aplikasi web dibandingkan (Tabel 3.2), dan masalah pada keduanya diidentifikasi dari wawancara, kode, dan pengujian. Rincian pelaksanaan 1 Juli 2026 dari catatan observasi masih perlu dilengkapi pada BAB III subbab 3.2.
2. **Tujuan kedua**, yaitu merancang dan membangun sistem web dan Android, tercapai untuk aplikasi web dan REST API. Untuk aplikasi Android, tujuan ini tercapai sebagian karena hanya registrasi yang terhubung ke server. Dari sembilan kebutuhan fungsional pada *final draft*, enam terpenuhi, satu terpenuhi sebagian, satu belum terpenuhi, dan satu masih berupa usulan (Tabel 4.71).
3. **Tujuan ketiga**, yaitu mengetahui hasil pengujian dan kesesuaian perhitungan, tercapai. Hasil pengujian dilaporkan lengkap, termasuk kasus yang gagal dan batasan pengujiannya.
4. **Manfaat bagi Talenta Muda** berupa sistem yang sudah dipakai pada pelaksanaan psikotes 1 Juli 2026, daftar 15 temuan teknis (T-01 s.d. T-15), satu temuan tambahan (PT-01), dan 13 temuan penilaian (P-01 s.d. P-13) beserta usulan perbaikannya, serta dokumentasi rancangan. **Manfaat bagi akademik** berupa contoh pendokumentasian algoritma penilaian tes yang dapat ditelusuri ke kode, verifikasi perhitungan secara independen, dan pengujian *black box* yang mencakup kasus negatif dan dapat dijalankan ulang.

### 5.1.3 Kelebihan dan Keterbatasan Sistem

**Kelebihan sistem:**

1. Penilaian dihitung otomatis dan konsisten dengan rumus yang didokumentasikan, sehingga koreksi manual sekitar 15 sampai 20 menit per peserta tidak lagi diperlukan.
2. Waktu setiap part ditetapkan sekali dan jawaban dikirim otomatis saat waktu habis.
3. Aplikasi web dan Android memakai satu layanan registrasi dan satu basis data.
4. Laporan bagi penguji tersedia dalam bentuk tabel, grafik, PDF, dan Excel.
5. Rancangan, rumus penilaian, dan kasus uji dapat ditelusuri ke kode, dan pengujian dapat dijalankan ulang.

**Keterbatasan sistem:**

1. Pengendalian akses dan validasi data belum lengkap (T-01 s.d. T-07, T-14, PT-01).
2. Waktu mulai tes diambil dari jam perangkat peserta (T-08).
3. Skor mentah 0 dipetakan ke IQ yang salah (P-12), dan asal tabel norma serta sebagian aturan penilaian belum terdokumentasi.
4. Penilaian dijalankan saat laporan dibuka, dan usia dihitung sampai tanggal laporan dibuka.
5. Catatan dan rekomendasi psikolog belum tersimpan di sistem.
6. Aplikasi Android baru terhubung ke server pada fitur registrasi.
7. Pengujian dijalankan pada lingkungan lokal dengan data sintetis, tanpa perangkat Android fisik, uji beban, dan uji penerimaan pengguna.

### 5.1.4 Saran

**Saran perbaikan yang perlu diprioritaskan**

Situs talenta-muda.id sudah menyimpan data peserta pelaksanaan 1 Juli 2026. Karena itu, saran nomor 1 dan 2 perlu dikerjakan lebih dahulu, lalu versi perbaikannya dipasang di situs sebelum pelaksanaan berikutnya.

1. Lindungi rute `/api/laporan/*` dan rute lain tanpa *middleware* (T-01, T-14) dengan autentikasi, dan sembunyikan kolom `password` serta data pribadi yang tidak diperlukan pada respons API, misalnya dengan properti `$hidden` pada model `Siswa` (PT-01). Tambahkan juga *middleware* Admin pada rute pengubah status batch (T-03), dan periksa kepemilikan jawaban pada fungsi `simpan_pg` seperti yang sudah diterapkan pada `simpan_essay` (T-02). Setelah itu, jalankan ulang BB-24, BB-39, BB-40, dan PT-01.
2. Perbaiki pencarian tabel norma agar skor mentah 0 dipetakan dengan benar (P-12), lalu jalankan ulang verifikasi perhitungan dengan kasus batas skor mentah 0. Periksa juga laporan pelaksanaan 1 Juli 2026. Bila ada peserta dengan skor mentah 0, IQ-nya tercatat 168 pada laporan tersebut. Selain itu, usia semua peserta dihitung sampai tanggal laporan dibuka, bukan sampai hari tes (subbab 4.3.4).
3. Validasi batch pada registrasi dengan aturan `exists` dan status aktif (T-05), tangani data kosong pada daftar peserta (T-06), dan tambahkan *foreign key* (T-07).
4. Perbaiki reset tes dengan mengisi `selesai = 0` (T-04).

**Saran pengembangan**

5. Tinjau aturan penilaian bersama psikolog yang berwenang, termasuk identitas dan lisensi instrumen, tabel norma, arah butir, komposisi skala, nilai kunci isian, dan penyajian skor T (P-01 s.d. P-11, P-13). Perubahan rumus sebaiknya hanya dilakukan berdasarkan manual instrumen.
6. Tetapkan waktu tes berdasarkan jam server dan periksa batas waktu saat jawaban diterima (T-08).
7. Pisahkan proses penilaian dari permintaan GET laporan, misalnya dengan menilai saat part selesai dikerjakan, dan hitung usia sampai tanggal tes (T-12).
8. Regenerasi *session* setelah login (T-10), ubah penghapusan data ke metode `DELETE` (T-09), seragamkan pesan validasi ke bahasa Indonesia (T-11), dan jangan cantumkan password pada email aktivasi (T-15).
9. Hubungkan login, pengambilan soal, pengiriman jawaban, dan riwayat pada aplikasi Android ke REST API dengan autentikasi token (T-13). Laravel Sanctum sudah terpasang di proyek dan dapat dipakai untuk keperluan ini.
10. Sediakan kolom catatan dan rekomendasi psikolog yang tersimpan di sistem, serta tampilkan usia peserta pada tabel laporan.

**Saran untuk penelitian berikutnya**

11. Lakukan pengujian pada perangkat Android fisik, uji beban saat banyak peserta mengerjakan tes bersamaan, uji keamanan yang lebih menyeluruh, dan uji penerimaan pengguna (UAT) dengan *stakeholder*.
12. Tambahkan kasus uji untuk fungsi yang belum tercakup, yaitu `simpan_essay`, ubah dan hapus data, penyusunan butir soal baru, layar pengaturan Android, dan rute pada temuan T-14.
13. Lakukan studi kesetaraan antara hasil tes berbasis komputer dan versi kertas, sesuai pedoman International Test Commission (2006), bila instrumen yang dipakai telah mendapat izin dari pemiliknya.
