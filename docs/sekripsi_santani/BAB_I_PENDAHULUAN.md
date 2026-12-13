# BAB I
# PENDAHULUAN

## 1.1 Latar Belakang

Tes psikologi dipakai untuk mengukur kemampuan dan karakteristik seseorang secara objektif melalui prosedur yang dibakukan. Menurut Anastasi dan Urbina (1997), tes psikologi pada dasarnya adalah pengukuran yang objektif dan terstandar terhadap sampel perilaku. Agar hasilnya dapat dibandingkan antarpeserta, pelaksanaan, penskoran, dan pelaporannya harus mengikuti prosedur yang sama (American Educational Research Association dkk., 2014). Di Indonesia, penggunaan alat tes psikologi juga diatur oleh kode etik profesi, termasuk kewajiban menjaga kerahasiaan materi tes dan data peserta (Himpunan Psikologi Indonesia, 2010).

Pelaksanaan tes dengan komputer dan jaringan internet (*computer-based testing*) memungkinkan soal disajikan, waktu dibatasi, dan jawaban dinilai secara otomatis. Pedoman International Test Commission (2006) menyatakan bahwa tes berbasis komputer perlu memperhatikan aspek teknologi, kualitas, kendali pelaksanaan, dan keamanan. Artinya, pemindahan tes ke komputer tidak cukup hanya memindahkan soal. Sistem juga harus menjamin bahwa penskoran benar, data terlindungi, dan pelaksanaannya terkendali.

Sistem informasi berperan mengumpulkan, mengolah, menyimpan, dan mendistribusikan informasi untuk mendukung pengambilan keputusan dan pengendalian dalam organisasi (Laudon & Laudon, 2020). Dalam konteks psikotes, sistem informasi membantu mengelola data peserta, menyusun paket tes, mencatat jawaban, menghitung skor, dan menyajikan laporan kepada penguji.

Talenta Muda menyelenggarakan psikotes bagi calon peserta pelatihan Talenta Muda. Sebelum ada aplikasi, psikotes dilaksanakan secara tertulis. Peserta mengerjakan soal pada buku soal dan menuliskan jawabannya pada lembar jawaban kertas, sedangkan waktu setiap subtes diatur oleh pengawas. Setelah tes selesai, lembar jawaban dikumpulkan dan diserahkan kepada petugas penilai. Petugas mencocokkan jawaban dengan kunci, menjumlahkan skor mentah setiap subtes, menghitung usia peserta, lalu mencari skor IQ dan kualifikasinya pada tabel norma sesuai usia. Skor kuesioner kepribadian dihitung dengan menjumlahkan nilai butir per aspek sesuai rumus yang sudah ditentukan. Hasil penilaian kemudian disalin ke lembar rekap dan diserahkan kepada pengelola.

Setiap periode seleksi diikuti sekitar 40 sampai 60 calon peserta. Koreksi dan penghitungan skor memerlukan sekitar 15 sampai 20 menit untuk setiap peserta, sehingga rekap hasil satu periode baru selesai dalam dua sampai tiga hari kerja setelah tes. Pengelola menyampaikan beberapa kendala. Pertama, lamanya koreksi dan rekap membuat pengumuman hasil seleksi tertunda. Kedua, sering terjadi kesalahan saat menjumlahkan skor, menghitung usia, dan membaca tabel norma, sehingga hasil harus diperiksa ulang. Ketiga, buku soal dan lembar jawaban harus dicetak untuk setiap periode dan disimpan secara fisik. Keempat, calon peserta harus datang ke lokasi untuk mendaftar dan mengikuti tes.

Untuk mendukung kegiatan tersebut, penyusun mengembangkan aplikasi web psikotes bernama "Talenta Muda" dengan *framework* Laravel sejak Februari 2025. Aplikasi ini menyediakan pengelolaan peserta dan batch, penyusunan tes per bagian (*part*), penggabungan part menjadi paket tes, pelaksanaan tes berwaktu, penilaian otomatis, dan laporan hasil. Aplikasi memuat sepuluh part tes: empat part bergambar yang strukturnya menyerupai *Culture Fair Intelligence Test* Skala 3 (Cattell, 1940; Cattell & Cattell, 1973), dua part isian, satu part pilihan ganda bergambar, dan tiga kuesioner kepribadian. Skor IQ dihitung dari tabel norma berdasarkan usia peserta. Aplikasi web ini dipasang pada situs talenta-muda.id dan dipakai untuk melaksanakan psikotes calon peserta pelatihan Talenta Muda pada 1 Juli 2026. Setelah pelaksanaan tersebut, ditambahkan REST API registrasi dan aplikasi Android "PsikoTest" berbasis Flutter agar peserta dapat mendaftar melalui ponsel.

Audit kode sumber dan pengujian pada salinan aplikasi di lingkungan lokal yang dilakukan dalam penelitian ini menunjukkan bahwa fungsi utama aplikasi web sudah berjalan. Namun, ditemukan beberapa masalah. Data nilai dan kunci jawaban dapat diakses melalui API tanpa login, seorang peserta dapat mengubah jawaban peserta lain, dan status batch dapat diubah tanpa login. Pada perhitungan skor, peserta dengan skor mentah 0 memperoleh IQ 168 dengan kualifikasi "VERY SUPERIOR", padahal seharusnya 38. Sebagian aturan penilaian juga belum memiliki dasar teori yang terdokumentasi. Selain itu, aplikasi Android baru terhubung ke server pada fitur registrasi, sedangkan login dan ujian masih memakai data contoh. Rancangan sistem (diagram UML, rancangan basis data, dan algoritma penilaian) juga belum terdokumentasi, sehingga pemeliharaan dan perbaikan sulit dilakukan secara terarah. Karena aplikasi web sudah dipakai untuk psikotes pada situs talenta-muda.id, temuan tersebut perlu ditindaklanjuti sebelum pelaksanaan psikotes berikutnya.

Penelitian terdahulu menunjukkan bahwa aplikasi psikotes dan ujian daring sudah banyak dikembangkan, baik berbasis web (Andriansyah & Apriyanto, 2022; Zefanya dkk., 2025) maupun Android (Mulyono & Purnomo, 2024; Sugyanto dkk., 2022). Abstrak penelitian-penelitian tersebut belum melaporkan pengujian terhadap kebenaran perhitungan skor maupun pengujian akses tidak sah. Penelitian ini mengisi celah tersebut dengan mendokumentasikan algoritma penilaian sampai ke baris kode, memverifikasi hasilnya dengan perhitungan independen, dan menyertakan kasus uji negatif dalam pengujian *black box*.

Berdasarkan uraian tersebut, penyusun mengangkat judul **"Rancang Bangun Sistem Psikotes Berbasis Web dan Android dengan Penilaian Otomatis Menggunakan Framework Laravel dan Flutter pada Talenta Muda"**.

## 1.2 Identifikasi Masalah

Berdasarkan latar belakang, masalah yang diidentifikasi adalah sebagai berikut:

1. Koreksi dan rekap psikotes tertulis dilakukan manual dan memerlukan sekitar 15 sampai 20 menit per peserta, sehingga hasil satu periode seleksi baru tersedia dua sampai tiga hari kerja setelah tes.
2. Penghitungan skor secara manual, yaitu penjumlahan skor mentah, penghitungan usia, dan pembacaan tabel norma usia, rawan salah sehingga hasil harus diperiksa ulang.
3. Beberapa *endpoint* aplikasi web dapat diakses tanpa login atau tanpa pemeriksaan kepemilikan data, sehingga data nilai, kunci jawaban, dan jawaban peserta tidak terlindungi.
4. Beberapa fungsi pengelolaan gagal (galat HTTP 500) pada kondisi tertentu, yaitu reset tes dan daftar peserta yang memuat batch tidak valid.
5. Ditemukan kesalahan perhitungan skor IQ untuk skor mentah 0, dan beberapa aturan penilaian belum memiliki dasar teori yang terdokumentasi.
6. Aplikasi Android belum terhubung ke server selain pada fitur registrasi.
7. Rancangan sistem belum terdokumentasi.

## 1.3 Rumusan Masalah

1. Bagaimana proses pelaksanaan psikotes yang berjalan pada Talenta Muda dan masalah apa yang dihadapi?
2. Bagaimana merancang dan membangun sistem psikotes berbasis web dan Android yang mendukung pengelolaan peserta, penyusunan paket tes, pelaksanaan tes berwaktu, penilaian otomatis, dan pelaporan hasil?
3. Bagaimana hasil pengujian *black box* dan verifikasi perhitungan skor terhadap sistem yang dibangun?

## 1.4 Ruang Lingkup Penelitian

Ruang lingkup penelitian dirangkum pada Tabel 1.1.

**Tabel 1.1 Ruang Lingkup Penelitian**

| No | Aspek | Batasan |
|---|---|---|
| 1 | Objek | Proses psikotes pada Talenta Muda yang dilaksanakan melalui situs talenta-muda.id |
| 2 | Pengguna | Admin, User (penguji/pengelola tes), dan Peserta |
| 3 | Aplikasi web | Login, registrasi, pengelolaan peserta, user, batch, dan psikotes; penyusunan tes per part (pilihan ganda bergambar, visual dua jawaban, isian, kuesioner); penyusunan paket *merge tes*; pelaksanaan tes berwaktu; penilaian otomatis; laporan hasil (tabel, grafik, PDF, Excel) |
| 4 | REST API | Daftar batch aktif, registrasi peserta, dan data laporan nilai |
| 5 | Aplikasi Android | Registrasi peserta yang terhubung ke server. Login, ujian, hasil, riwayat, dan profil masih berupa purwarupa dengan data contoh dan dibahas sebagai fitur dalam pengembangan |
| 6 | Instrumen tes | Sepuluh part yang dimuat dalam aplikasi. Penelitian ini tidak menguji validitas dan reliabilitas psikometrik instrumen, dan tidak menafsirkan hasil tes |
| 7 | Teknologi | Laravel 10 (PHP 8.1 ke atas), MySQL, Blade dan jQuery, Flutter dan Dart |
| 8 | Pengujian | *Black box* aplikasi web dan API, verifikasi perhitungan skor dengan data sintetis, uji otomatis Flutter, dan uji fungsional aplikasi Flutter pada peramban. Semua pengujian dijalankan pada salinan aplikasi di lingkungan lokal |
| 9 | Di luar cakupan | Pengujian langsung pada situs talenta-muda.id, uji pada perangkat Android fisik, uji beban, uji penetrasi menyeluruh, uji penerimaan pengguna, serta perbaikan kode atas temuan pengujian |

## 1.5 Tujuan dan Manfaat Penelitian

### 1.5.1 Tujuan Penelitian

1. Menganalisis proses pelaksanaan psikotes yang berjalan pada Talenta Muda beserta masalahnya.
2. Merancang dan membangun sistem psikotes berbasis web dengan Laravel dan aplikasi Android dengan Flutter yang terhubung melalui REST API, dilengkapi penilaian otomatis dan laporan hasil.
3. Mengetahui hasil pengujian *black box* dan kesesuaian perhitungan skor dengan rumus yang didokumentasikan.

### 1.5.2 Manfaat Penelitian

1. **Bagi Talenta Muda:** memperoleh sistem yang mendukung pelaksanaan dan pelaporan psikotes, daftar temuan yang perlu diperbaiki sebelum pelaksanaan psikotes berikutnya, serta dokumentasi rancangan untuk pemeliharaan.
2. **Bagi penyusun:** menerapkan ilmu analisis, perancangan, implementasi, dan pengujian perangkat lunak pada sistem nyata.
3. **Bagi akademik:** menjadi rujukan penelitian sejenis, khususnya dalam mendokumentasikan algoritma penilaian tes yang dapat ditelusuri ke kode dan dalam menyusun kasus uji negatif.

## 1.6 Metode Penelitian

### 1.6.1 Jenis Penelitian

Penelitian ini merupakan penelitian terapan dengan pendekatan rekayasa perangkat lunak. Data tentang proses, kebutuhan, dan rancangan dianalisis secara deskriptif kualitatif. Hasil pengujian disajikan secara kuantitatif sederhana, yaitu jumlah kasus uji yang sesuai dan tidak sesuai harapan, serta selisih antara skor hasil aplikasi dan skor hasil perhitungan independen.

### 1.6.2 Metode Pengumpulan Data

Metode pengumpulan data dirangkum pada Tabel 1.2.

**Tabel 1.2 Metode Pengumpulan Data**

| No | Metode | Pelaksanaan | Data yang diperoleh |
|---|---|---|---|
| 1 | Observasi | Mengamati pelaksanaan psikotes calon peserta pelatihan Talenta Muda pada 1 Juli 2026 melalui situs talenta-muda.id | Alur pelaksanaan psikotes dengan aplikasi web di Talenta Muda |
| 2 | Wawancara | Mewawancarai Egi Suni, Koordinator Program Talenta Muda. Daftar pertanyaan ada di Lampiran 2 | Kebutuhan pengguna dan masalah yang dihadapi |
| 3 | Studi dokumentasi | Menelaah kode sumber aplikasi web dan Android, berkas migrasi dan *seeder* basis data, riwayat Git (175 *commit*, 24 Februari 2025 s.d. 5 Desember 2026), serta dokumen metode penilaian yang sudah ada | Fitur, struktur data, algoritma penilaian, dan riwayat pengembangan |
| 4 | Studi pustaka | Menelaah buku, artikel jurnal, dan dokumentasi resmi teknologi | Landasan teori dan penelitian terdahulu |

### 1.6.3 Metode Pengembangan Sistem

#### 1.6.3.1 *System Development Life Cycle* (SDLC)

*System Development Life Cycle* (SDLC) adalah rangkaian tahapan untuk mengembangkan sistem informasi, mulai dari identifikasi masalah dan kebutuhan sampai implementasi dan evaluasi (Kendall & Kendall, 2019). Pressman dan Maxim (2020) menyebut model proses sebagai kerangka kerja yang menentukan urutan aktivitas rekayasa perangkat lunak. Dengan demikian, SDLC memberi urutan kerja yang jelas sehingga setiap hasil tahap dapat diperiksa sebelum tahap berikutnya dimulai.

#### 1.6.3.2 Model *Waterfall*

Model *Waterfall* pertama kali diuraikan oleh Royce (1970) sebagai rangkaian tahap pengembangan berurutan. Royce sendiri sudah mengingatkan perlunya umpan balik antartahap. Sommerville (2016) menguraikan tahapan model ini sebagai berikut:

1. **Analisis dan definisi kebutuhan.** Layanan, batasan, dan tujuan sistem ditetapkan bersama pengguna. Pada penelitian ini, tahap ini menghasilkan analisis sistem berjalan dan elisitasi kebutuhan (BAB III).
2. **Desain sistem dan perangkat lunak.** Arsitektur sistem dan rancangan perangkat lunak disusun. Pada penelitian ini, tahap ini menghasilkan diagram UML, rancangan basis data, dan rancangan algoritma penilaian (BAB IV 4.1–4.4).
3. **Implementasi dan pengujian unit.** Rancangan diwujudkan menjadi program. Pada penelitian ini, tahap ini menghasilkan aplikasi web Laravel, REST API, dan aplikasi Flutter beserta uji otomatisnya (BAB IV 4.5, 4.6, dan 4.8.3).
4. **Integrasi dan pengujian sistem.** Unit-unit digabungkan dan diuji sebagai satu sistem. Pada penelitian ini, tahap ini berupa pengujian *black box*, verifikasi perhitungan skor, dan uji fungsional aplikasi Android (BAB IV 4.8).
5. **Operasi dan pemeliharaan.** Sistem dipakai dan diperbaiki. Pada penelitian ini, tahap ini berupa usulan perbaikan atas temuan pengujian (BAB V).

![Gambar 1.1 Tahapan Model Waterfall](diagram/png/g1_1_waterfall.png)

**Gambar 1.1 Tahapan Model *Waterfall***
Sumber: diolah penyusun berdasarkan Sommerville (2016) dan Royce (1970). Berkas sumber: `diagram/src/g1_1_waterfall.mmd`.

> Catatan penyusunan: riwayat Git menunjukkan bahwa aplikasi dikembangkan bertahap per fitur. Bila pembimbing meminta uraian yang lebih sesuai, tambahkan kalimat bahwa tahapan *Waterfall* dijalankan untuk setiap kelompok fitur (lihat `03_RANCANGAN_LAPORAN.md` bagian 9).

## 1.7 Sistematika Penulisan

Sistematika penulisan skripsi ini disajikan pada Tabel 1.3.

**Tabel 1.3 Sistematika Penulisan**

| Bab | Uraian |
|---|---|
| BAB I PENDAHULUAN | Latar belakang, identifikasi masalah, rumusan masalah, ruang lingkup, tujuan dan manfaat, metode penelitian, dan sistematika penulisan |
| BAB II LANDASAN TEORI | Teori umum tentang sistem, sistem informasi, SDLC, UML, basis data, dan pengujian perangkat lunak; teori khusus tentang tes psikologi, tes berbasis komputer, instrumen yang dimuat aplikasi, dan teknologi yang digunakan; penelitian terdahulu dan *literature review* |
| BAB III ANALISA SISTEM YANG BERJALAN | Gambaran umum Talenta Muda, tata laksana sistem yang berjalan, masalah yang dihadapi, alternatif pemecahan masalah, dan elisitasi kebutuhan pengguna |
| BAB IV RANCANGAN SISTEM YANG DIUSULKAN | Usulan prosedur, diagram rancangan (*use case, activity, sequence, class*), rancangan basis data dan algoritma penilaian, rancangan dan tampilan antarmuka, implementasi, jadwal, hasil pengujian, dan pembahasan |
| BAB V PENUTUP | Simpulan terhadap rumusan masalah, simpulan terhadap tujuan dan manfaat, kelebihan dan keterbatasan sistem, serta saran |
