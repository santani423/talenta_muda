# BAB V
# PENUTUP

> Catatan penyusunan (hapus sebelum dicetak): simpulan nomor 1 masih bergantung pada rincian observasi pelaksanaan 1 Juli 2026 dan data wawancara. Sesuaikan setelah BAB III subbab 3.1–3.2 diisi. Bila temuan diperbaiki sebelum sidang, perbarui simpulan nomor 3 dengan hasil pengujian ulang.

## 5.1 Simpulan

### 5.1.1 Simpulan terhadap Rumusan Masalah

1. **Proses psikotes yang berjalan.** Psikotes pada Talenta Muda dijalankan dengan aplikasi web psikotes yang dikembangkan penyusun pada situs talenta-muda.id dan sudah dipakai pada pelaksanaan psikotes 1 Juli 2026. Aplikasi ini mendukung seluruh alur kerja: penyiapan batch dan akun, penyusunan part dan paket tes, pelaksanaan tes berwaktu, penilaian otomatis, dan laporan. Analisis kode dan pengujian menemukan tiga kelompok masalah. Pertama, pengendalian akses dan validasi data belum lengkap: data nilai dapat diakses tanpa login, jawaban dapat diubah oleh peserta lain, status batch dapat diubah tanpa login, dan batch yang tidak ada dapat tersimpan. Kedua, sebagian aturan penilaian keliru atau belum memiliki dasar teori yang terdokumentasi. Ketiga, aplikasi Android baru terhubung ke server pada fitur registrasi. **[PERLU DATA OBSERVASI/WAWANCARA: tambahkan masalah yang disampaikan pengelola.]**

2. **Rancang bangun sistem.** Sistem dirancang dengan *use case*, *activity*, *sequence*, dan *class diagram*, rancangan basis data 32 tabel utama, serta rancangan algoritma pelaksanaan tes dan penilaian yang ditelusuri sampai ke baris kode. Sistem dibangun dalam bentuk aplikasi web Laravel 10 dengan MySQL, REST API, dan aplikasi Android berbasis Flutter. Sistem memiliki 17 *use case*: 15 pada aplikasi web bagi Admin, User, dan Peserta, serta 2 pada aplikasi Android. Aplikasi web menyediakan tes berwaktu dengan empat jenis butir serta penilaian otomatis berupa skor mentah, skor IQ berdasarkan norma usia, kualifikasi, dan skor *facet*, domain, serta skala kepribadian. Aplikasi Android sudah dapat mendaftarkan peserta ke server. Login, ujian, hasil, dan riwayat pada aplikasi Android masih berupa purwarupa dengan data contoh.

3. **Hasil pengujian.** Pengujian *black box* terhadap aplikasi web dan REST API menghasilkan 37 dari 43 kasus sesuai harapan. Enam kasus tidak sesuai: tiga terkait hak akses (BB-24, BB-39, BB-40), dua terkait validasi data (BB-42, BB-43), dan satu galat pada reset tes (BB-30). Pengujian fungsional aplikasi Android menghasilkan 9 dari 10 kasus sesuai. Kasus yang tidak sesuai adalah login dengan akun hasil registrasi (FL-04). Uji otomatis Flutter lulus 29 dari 29 tes. Verifikasi perhitungan dengan 14 peserta sintetis menunjukkan bahwa skor aplikasi sama dengan perhitungan independen pada 13 peserta. Satu peserta dengan skor mentah 0 memperoleh IQ 168, padahal seharusnya 38 (P-12). Dengan demikian, fungsi utama sistem sudah berjalan dan sudah dipakai pada pelaksanaan 1 Juli 2026, tetapi temuan hak akses, validasi data, dan P-12 **perlu diperbaiki sebelum pelaksanaan psikotes berikutnya**, dan aturan penilaian perlu ditinjau oleh psikolog.

### 5.1.2 Simpulan terhadap Tujuan dan Manfaat Penelitian

1. Tujuan pertama, yaitu menganalisis proses yang berjalan, tercapai pada sisi sistem: alur dan masalah sistem berhasil diidentifikasi dari kode dan pengujian. Pada sisi organisasi, observasi dilakukan pada pelaksanaan psikotes 1 Juli 2026 melalui situs talenta-muda.id, sedangkan data wawancara masih perlu dilengkapi.
2. Tujuan kedua, yaitu merancang dan membangun sistem web dan Android, tercapai untuk aplikasi web dan REST API. Untuk aplikasi Android, tujuan ini tercapai sebagian karena hanya registrasi yang terhubung ke server.
3. Tujuan ketiga, yaitu mengetahui hasil pengujian dan kesesuaian perhitungan, tercapai. Hasil pengujian dilaporkan lengkap, termasuk kasus yang gagal.
4. Manfaat bagi instansi berupa sistem yang sudah dipakai pada pelaksanaan psikotes 1 Juli 2026, daftar 15 temuan teknis (T-01 s.d. T-15) dan 13 temuan penilaian (P-01 s.d. P-13) beserta usulan perbaikannya, serta dokumentasi rancangan. Manfaat bagi akademik berupa contoh pendokumentasian algoritma penilaian tes yang dapat ditelusuri ke kode, verifikasi perhitungan secara independen, dan pengujian *black box* yang mencakup kasus negatif.

### 5.1.3 Saran

**Saran perbaikan yang perlu diprioritaskan**

Situs talenta-muda.id sudah menyimpan data peserta pelaksanaan 1 Juli 2026. Karena itu, saran nomor 1 dan 2 perlu dikerjakan lebih dahulu, lalu versi perbaikannya dipasang di situs sebelum pelaksanaan berikutnya.

1. Lindungi rute `/api/laporan/*` dan rute lain tanpa *middleware* (T-01, T-14) dengan autentikasi, tambahkan *middleware* Admin pada rute pengubah status batch (T-03), dan periksa kepemilikan jawaban pada fungsi simpan jawaban (T-02). Setelah itu, jalankan ulang BB-24, BB-39, dan BB-40.
2. Perbaiki pencarian tabel norma agar skor mentah 0 dipetakan dengan benar (P-12), lalu jalankan ulang verifikasi perhitungan. Periksa juga laporan pelaksanaan 1 Juli 2026. Bila ada peserta dengan skor mentah 0, IQ-nya tercatat 168 pada laporan tersebut. Selain itu, usia semua peserta dihitung sampai tanggal laporan dibuka, bukan sampai hari tes (subbab 4.3.4).
3. Validasi batch pada registrasi dengan aturan `exists` dan status aktif (T-05), tangani data kosong pada daftar peserta (T-06), dan tambahkan *foreign key* (T-07).
4. Perbaiki reset tes dengan mengisi `selesai = 0` (T-04).

**Saran pengembangan**

5. Tinjau aturan penilaian bersama psikolog yang berwenang, termasuk identitas dan lisensi instrumen, tabel norma, arah butir, komposisi skala, nilai kunci isian, dan penyajian skor T (P-01 s.d. P-11, P-13). Perubahan rumus sebaiknya hanya dilakukan berdasarkan manual instrumen.
6. Tetapkan waktu tes berdasarkan jam server dan periksa batas waktu saat jawaban diterima (T-08).
7. Pisahkan proses penilaian dari permintaan GET laporan, misalnya dengan menilai saat part selesai dikerjakan (T-12).
8. Regenerasi *session* setelah login (T-10), ubah penghapusan data ke metode `DELETE` (T-09), seragamkan pesan validasi ke bahasa Indonesia (T-11), dan jangan cantumkan password pada email aktivasi (T-15).
9. Hubungkan login, pengambilan soal, pengiriman jawaban, dan riwayat pada aplikasi Android ke REST API dengan autentikasi token (T-13). Laravel Sanctum sudah terpasang di proyek dan dapat dipakai untuk keperluan ini.
10. Sediakan kolom catatan dan rekomendasi psikolog yang tersimpan di sistem.

**Saran untuk penelitian berikutnya**

11. Lakukan pengujian pada perangkat Android fisik, uji beban saat banyak peserta mengerjakan tes bersamaan, uji keamanan yang lebih menyeluruh, dan uji penerimaan pengguna (UAT) dengan *stakeholder*.
12. Lakukan studi kesetaraan antara hasil tes berbasis komputer dan versi kertas, sesuai pedoman International Test Commission (2006), bila instrumen yang dipakai telah mendapat izin dari pemiliknya.
