# HALAMAN AWAL

> Catatan penyusunan (hapus sebelum dicetak):
> 1. Semua teks dalam kurung siku wajib diganti dengan data resmi. Format sampul, logo, dan lembar pengesahan mengikuti pedoman program studi.
> 2. Abstrak menyebut observasi dan wawancara. Observasi dilakukan pada pelaksanaan psikotes 1 Juli 2026 melalui situs talenta-muda.id. Bila wawancara tidak dilakukan, hapus dari abstrak dan BAB I.
> 3. Nomor halaman pada Daftar Isi diisi setelah naskah ditata di pengolah kata.

---

## SAMPUL

**RANCANG BANGUN SISTEM PSIKOTES BERBASIS WEB DAN ANDROID DENGAN PENILAIAN OTOMATIS MENGGUNAKAN FRAMEWORK LARAVEL DAN FLUTTER PADA TALENTA MUDA**

**SKRIPSI**

[LOGO INSTITUSI]

Disusun oleh:
[NIM] — [NAMA LENGKAP PENYUSUN]

PROGRAM STUDI [NAMA PROGRAM STUDI]
FAKULTAS [NAMA FAKULTAS]
[NAMA INSTITUSI]
[KOTA]
[TAHUN]

---

## LEMBAR PENGESAHAN SKRIPSI

| | |
|---|---|
| NIM | [NIM] |
| Nama | [NAMA LENGKAP PENYUSUN] |
| Program Studi | [NAMA PROGRAM STUDI] |
| Fakultas | [NAMA FAKULTAS] |
| Jenjang | [JENJANG, misalnya Strata 1] |
| Judul Skripsi | Rancang Bangun Sistem Psikotes Berbasis Web dan Android dengan Penilaian Otomatis Menggunakan Framework Laravel dan Flutter pada Talenta Muda |

Disahkan di [KOTA], [TANGGAL]

| [JABATAN PENGESAH 1] | [JABATAN PENGESAH 2] |
|---|---|
| (tanda tangan) | (tanda tangan) |
| [NAMA DAN NIDN/NIP] | [NAMA DAN NIDN/NIP] |

---

## LEMBAR PERSETUJUAN PEMBIMBING

| | |
|---|---|
| NIM | [NIM] |
| Nama | [NAMA LENGKAP PENYUSUN] |
| Program Studi | [NAMA PROGRAM STUDI] |
| Fakultas | [NAMA FAKULTAS] |
| Jenjang | [JENJANG] |
| Judul Skripsi | Rancang Bangun Sistem Psikotes Berbasis Web dan Android dengan Penilaian Otomatis Menggunakan Framework Laravel dan Flutter pada Talenta Muda |

Skripsi ini telah diperiksa dan disetujui untuk diajukan dalam sidang skripsi.

[KOTA], [TANGGAL]

Dosen Pembimbing,

(tanda tangan)

[NAMA DOSEN PEMBIMBING]
[NIDN]

---

## LEMBAR PERSETUJUAN PENGUJI

| | |
|---|---|
| NIM | [NIM] |
| Nama | [NAMA LENGKAP PENYUSUN] |
| Program Studi | [NAMA PROGRAM STUDI] |
| Fakultas | [NAMA FAKULTAS] |
| Jenjang | [JENJANG] |
| Judul Skripsi | Rancang Bangun Sistem Psikotes Berbasis Web dan Android dengan Penilaian Otomatis Menggunakan Framework Laravel dan Flutter pada Talenta Muda |

Skripsi ini telah diuji pada [TANGGAL SIDANG] dan dinyatakan [LULUS/LULUS DENGAN PERBAIKAN].

| Penguji I | Penguji II |
|---|---|
| (tanda tangan) | (tanda tangan) |
| [NAMA PENGUJI I], [NIDN] | [NAMA PENGUJI II], [NIDN] |

---

## LEMBAR KEASLIAN SKRIPSI

Yang bertanda tangan di bawah ini:

| | |
|---|---|
| NIM | [NIM] |
| Nama | [NAMA LENGKAP PENYUSUN] |
| Program Studi | [NAMA PROGRAM STUDI] |
| Fakultas | [NAMA FAKULTAS] |
| Judul Skripsi | Rancang Bangun Sistem Psikotes Berbasis Web dan Android dengan Penilaian Otomatis Menggunakan Framework Laravel dan Flutter pada Talenta Muda |

menyatakan bahwa skripsi ini merupakan hasil karya saya sendiri. Setiap pendapat atau temuan orang lain yang terdapat dalam skripsi ini dikutip atau dirujuk sesuai kaidah penulisan ilmiah. Apabila di kemudian hari pernyataan ini terbukti tidak benar, saya bersedia menerima sanksi sesuai ketentuan yang berlaku.

[KOTA], [TANGGAL]

[METERAI]

(tanda tangan)

[NAMA LENGKAP PENYUSUN]

---

## ABSTRAK

[NAMA LENGKAP PENYUSUN]. [TAHUN]. **Rancang Bangun Sistem Psikotes Berbasis Web dan Android dengan Penilaian Otomatis Menggunakan Framework Laravel dan Flutter pada Talenta Muda.** Skripsi. Program Studi [NAMA PROGRAM STUDI], [NAMA INSTITUSI].

Psikotes memerlukan prosedur penyajian, penskoran, dan pelaporan yang terstandar serta perlindungan data peserta dan materi tes. Penelitian ini bertujuan menganalisis proses psikotes yang berjalan pada Talenta Muda, merancang dan membangun sistem psikotes berbasis web dan Android dengan penilaian otomatis, serta mengetahui hasil pengujiannya. Pengembangan sistem menggunakan model *Waterfall*. Data dikumpulkan melalui observasi, wawancara, studi dokumentasi kode sumber, dan studi pustaka. Aplikasi web dan REST API dibangun dengan Laravel 10 dan MySQL, sedangkan aplikasi Android dibangun dengan Flutter. Sistem menyediakan pengelolaan peserta dan batch, penyusunan paket tes, pelaksanaan tes berwaktu, penilaian otomatis berupa skor mentah, skor IQ berdasarkan norma usia, dan skor kepribadian, serta laporan hasil. Aplikasi web dipasang pada situs talenta-muda.id dan telah dipakai untuk pelaksanaan psikotes pada 1 Juli 2026. Pengujian *black box* terhadap 43 kasus menghasilkan 37 kasus sesuai harapan. Enam kasus yang tidak sesuai berkaitan dengan hak akses, validasi data, dan reset tes. Pengujian fungsional aplikasi Android menghasilkan 9 dari 10 kasus sesuai, dan 29 uji otomatis Flutter lulus. Verifikasi perhitungan terhadap 14 peserta sintetis menunjukkan kesesuaian pada 13 peserta, sedangkan satu kesalahan ditemukan pada pemetaan skor mentah 0. Fungsi utama sistem telah berjalan, tetapi pengendalian akses dan validasi data perlu diperbaiki, dan aturan penilaian perlu ditinjau psikolog sebelum pelaksanaan psikotes berikutnya.

**Kata kunci:** psikotes, tes berbasis komputer, penilaian otomatis, Laravel, Flutter, *black box testing*

---

## *ABSTRACT*

[NAMA LENGKAP PENYUSUN]. [TAHUN]. ***Design and Development of a Web- and Android-Based Psychological Testing System with Automated Scoring Using the Laravel and Flutter Frameworks at Talenta Muda.*** *Undergraduate thesis. [NAMA PROGRAM STUDI], [NAMA INSTITUSI].*

*Psychological testing requires standardized administration, scoring, and reporting, as well as protection of examinee data and test materials. This study aims to analyze the current psychological testing process at Talenta Muda, to design and build a web- and Android-based testing system with automated scoring, and to evaluate it through testing. The system was developed using the Waterfall model. Data were collected through observation, interviews, documentation of the source code, and literature review. The web application and REST API were built with Laravel 10 and MySQL, and the Android application was built with Flutter. The system supports participant and batch management, test package assembly, timed test administration, automated scoring (raw scores, age-normed IQ scores, and personality scores), and result reports. The web application is deployed at talenta-muda.id and was used to administer the psychological test on 1 July 2026. Black box testing of 43 cases produced 37 cases that met expectations. The six failing cases concern access control, data validation, and test reset. Functional testing of the Android application passed 9 of 10 cases, and all 29 automated Flutter tests passed. Score verification on 14 synthetic participants matched for 13 participants, and one error was found in the mapping of a raw score of 0. The main functions work, but access control and data validation need to be fixed, and the scoring rules need review by a psychologist before the next test administration.*

***Keywords:*** *psychological testing, computer-based testing, automated scoring, Laravel, Flutter, black box testing*

---

## KATA PENGANTAR

Puji syukur penyusun panjatkan kepada [SESUAIKAN DENGAN KEYAKINAN PENYUSUN] karena skripsi berjudul "Rancang Bangun Sistem Psikotes Berbasis Web dan Android dengan Penilaian Otomatis Menggunakan Framework Laravel dan Flutter pada Talenta Muda" dapat diselesaikan. Skripsi ini disusun untuk memenuhi salah satu syarat memperoleh gelar [GELAR] pada Program Studi [NAMA PROGRAM STUDI], [NAMA INSTITUSI].

Penyusun menyampaikan terima kasih kepada:

1. [NAMA], selaku [JABATAN PIMPINAN INSTITUSI].
2. [NAMA], selaku Dekan Fakultas [NAMA FAKULTAS].
3. [NAMA], selaku Ketua Program Studi [NAMA PROGRAM STUDI].
4. [NAMA], selaku Dosen Pembimbing yang telah memberikan arahan selama penyusunan skripsi.
5. [NAMA], selaku [JABATAN] pada Talenta Muda yang telah memberikan izin dan data penelitian.
6. [KELUARGA DAN PIHAK LAIN YANG INGIN DISEBUT].

Penyusun menyadari bahwa skripsi ini masih memiliki keterbatasan, sebagaimana diuraikan pada BAB IV subbab 4.8.5 dan BAB V. Kritik dan saran untuk perbaikan sangat penyusun harapkan.

[KOTA], [TANGGAL]

Penyusun

---

## DAFTAR ISI

| Bagian | Halaman |
|---|---|
| LEMBAR PENGESAHAN SKRIPSI | – |
| LEMBAR PERSETUJUAN PEMBIMBING | – |
| LEMBAR PERSETUJUAN PENGUJI | – |
| LEMBAR KEASLIAN SKRIPSI | – |
| ABSTRAK | i |
| *ABSTRACT* | ii |
| KATA PENGANTAR | iii |
| DAFTAR ISI | [hlm] |
| DAFTAR GAMBAR | [hlm] |
| DAFTAR TABEL | [hlm] |
| DAFTAR SIMBOL | [hlm] |
| DAFTAR LAMPIRAN | [hlm] |
| **BAB I PENDAHULUAN** | [hlm] |
| 1.1 Latar Belakang | [hlm] |
| 1.2 Identifikasi Masalah | [hlm] |
| 1.3 Rumusan Masalah | [hlm] |
| 1.4 Ruang Lingkup Penelitian | [hlm] |
| 1.5 Tujuan dan Manfaat Penelitian | [hlm] |
| 1.5.1 Tujuan Penelitian | [hlm] |
| 1.5.2 Manfaat Penelitian | [hlm] |
| 1.6 Metode Penelitian | [hlm] |
| 1.6.1 Jenis Penelitian | [hlm] |
| 1.6.2 Metode Pengumpulan Data | [hlm] |
| 1.6.3 Metode Pengembangan Sistem | [hlm] |
| 1.7 Sistematika Penulisan | [hlm] |
| **BAB II LANDASAN TEORI** | [hlm] |
| 2.1 Teori-Teori Dasar atau Umum | [hlm] |
| 2.1.1 Konsep Sistem | [hlm] |
| 2.1.2 Konsep Informasi | [hlm] |
| 2.1.3 Sistem Informasi | [hlm] |
| 2.1.4 Analisis dan Perancangan Sistem | [hlm] |
| 2.1.5 *System Development Life Cycle* dan Model *Waterfall* | [hlm] |
| 2.1.6 Kebutuhan Perangkat Lunak dan Elisitasi | [hlm] |
| 2.1.7 *Unified Modeling Language* (UML) | [hlm] |
| 2.1.8 *Flowchart* | [hlm] |
| 2.1.9 Basis Data dan *Entity Relationship Diagram* | [hlm] |
| 2.1.10 Pengujian Perangkat Lunak dan *Black Box Testing* | [hlm] |
| 2.2 Teori Khusus | [hlm] |
| 2.2.1 Tes Psikologi (Psikotes) | [hlm] |
| 2.2.2 Tes Berbasis Komputer | [hlm] |
| 2.2.3 Skor Mentah, Norma, dan Skor Standar | [hlm] |
| 2.2.4 *Culture Fair Intelligence Test* (CFIT) | [hlm] |
| 2.2.5 Subtes Skala Kecerdasan Wechsler | [hlm] |
| 2.2.6 Model Lima Faktor dan NEO PI-R | [hlm] |
| 2.2.7 *Dark Factor of Personality* | [hlm] |
| 2.2.8 Skala pada MMPI-2 | [hlm] |
| 2.2.9 Skala Likert | [hlm] |
| 2.2.10 Aplikasi Web, Laravel, dan Pola MVC | [hlm] |
| 2.2.11 REST API dan JSON | [hlm] |
| 2.2.12 Android, Flutter, dan Dart | [hlm] |
| 2.2.13 MySQL dan Konversi Tipe Data | [hlm] |
| 2.2.14 Keamanan Aplikasi Web | [hlm] |
| 2.2.15 Penelitian Terdahulu | [hlm] |
| 2.2.16 Landasan Variabel Penelitian | [hlm] |
| 2.3 *Literature Review* | [hlm] |
| **BAB III ANALISA SISTEM YANG BERJALAN** | [hlm] |
| 3.1 Gambaran Umum Talenta Muda | [hlm] |
| 3.2 Tata Laksana Sistem yang Berjalan | [hlm] |
| 3.3 Masalah yang Dihadapi | [hlm] |
| 3.4 Alternatif Pemecahan Masalah | [hlm] |
| 3.5 *User Requirement* | [hlm] |
| **BAB IV RANCANGAN SISTEM YANG DIUSULKAN** | [hlm] |
| 4.1 Usulan Prosedur yang Baru | [hlm] |
| 4.2 Diagram Rancangan | [hlm] |
| 4.3 Rancangan Basis Data | [hlm] |
| 4.4 Rancangan *Prototype* | [hlm] |
| 4.5 Tampilan yang Diusulkan | [hlm] |
| 4.6 Implementasi | [hlm] |
| 4.7 Tabel Jadwal Implementasi | [hlm] |
| 4.8 Hasil Pengujian | [hlm] |
| **BAB V PENUTUP** | [hlm] |
| 5.1 Simpulan | [hlm] |
| 5.1.1 Simpulan terhadap Rumusan Masalah | [hlm] |
| 5.1.2 Simpulan terhadap Tujuan dan Manfaat Penelitian | [hlm] |
| 5.1.3 Saran | [hlm] |
| **DAFTAR PUSTAKA** | [hlm] |
| **LAMPIRAN** | [hlm] |

Daftar gambar dan daftar tabel terdapat pada berkas `DAFTAR_GAMBAR_DAN_TABEL.md`.

---

## DAFTAR SIMBOL

Simbol diolah penyusun berdasarkan Object Management Group (2017), Rosa dan Shalahuddin (2018), Chen (1976), dan International Organization for Standardization (1985). Kolom "Gambar" diisi dengan simbol grafis saat naskah ditata.

### Simbol *Use Case Diagram*

| No | Gambar | Nama | Keterangan |
|---|---|---|---|
| 1 | [simbol orang] | Aktor | Pengguna atau sistem lain yang berinteraksi dengan sistem |
| 2 | [elips] | *Use case* | Fungsi yang disediakan sistem bagi aktor |
| 3 | [garis] | Asosiasi | Hubungan antara aktor dan *use case* |
| 4 | [garis putus-putus berpanah, «include»] | *Include* | *Use case* yang selalu memanggil *use case* lain |
| 5 | [garis putus-putus berpanah, «extend»] | *Extend* | *Use case* tambahan yang dijalankan pada kondisi tertentu |
| 6 | [persegi panjang] | Batas sistem | Ruang lingkup sistem |

### Simbol *Activity Diagram*

| No | Gambar | Nama | Keterangan |
|---|---|---|---|
| 1 | [lingkaran hitam] | Status awal | Titik mulai aktivitas |
| 2 | [persegi bersudut bulat] | Aktivitas | Kegiatan yang dilakukan aktor atau sistem |
| 3 | [belah ketupat] | Keputusan | Percabangan berdasarkan kondisi |
| 4 | [garis tebal] | *Fork/Join* | Pemisahan atau penggabungan aktivitas paralel |
| 5 | [lingkaran hitam bercincin] | Status akhir | Titik selesai aktivitas |
| 6 | [kolom] | *Swimlane* | Pemisah tanggung jawab antaraktor |

### Simbol *Sequence Diagram*

| No | Gambar | Nama | Keterangan |
|---|---|---|---|
| 1 | [simbol orang] | Aktor | Pengguna yang memulai interaksi |
| 2 | [persegi panjang dengan garis putus-putus] | *Lifeline* | Objek yang terlibat beserta masa hidupnya |
| 3 | [persegi panjang sempit] | Aktivasi | Periode objek menjalankan proses |
| 4 | [panah garis penuh] | Pesan | Pemanggilan dari satu objek ke objek lain |
| 5 | [panah garis putus-putus] | Pesan balasan | Nilai atau respons yang dikembalikan |
| 6 | [kotak bertanda alt/opt/loop] | Fragmen | Percabangan, kondisi opsional, atau perulangan |

### Simbol *Class Diagram*

| No | Gambar | Nama | Keterangan |
|---|---|---|---|
| 1 | [persegi panjang tiga bagian] | Kelas | Nama kelas, atribut, dan operasi |
| 2 | [garis] | Asosiasi | Hubungan antarkelas, dilengkapi multiplisitas (1, *) |
| 3 | [garis berpanah segitiga] | Generalisasi | Hubungan pewarisan |
| 4 | [garis berujung belah ketupat] | Agregasi/komposisi | Hubungan bagian dan keseluruhan |

### Simbol *Entity Relationship Diagram*

| No | Gambar | Nama | Keterangan |
|---|---|---|---|
| 1 | [persegi panjang] | Entitas | Tabel atau objek data |
| 2 | [daftar dalam entitas] | Atribut | Kolom pada entitas; PK menandai kunci utama |
| 3 | [garis dengan notasi *crow's foot*] | Relasi | Hubungan antarentitas dengan kardinalitas satu atau banyak |
| 4 | [garis putus-putus] | Relasi logis | Relasi yang tidak dijaga *foreign key* fisik (konvensi penyusun pada penelitian ini) |

### Simbol *Flowchart*

| No | Gambar | Nama | Keterangan |
|---|---|---|---|
| 1 | [oval] | Terminal | Awal atau akhir proses |
| 2 | [persegi panjang] | Proses | Langkah pengolahan |
| 3 | [belah ketupat] | Keputusan | Percabangan berdasarkan kondisi |
| 4 | [jajaran genjang] | Masukan/keluaran | Data masuk atau keluar |
| 5 | [panah] | Garis alir | Arah urutan proses |

---

## DAFTAR LAMPIRAN

| Lampiran | Judul |
|---|---|
| Lampiran 1 | Surat Keterangan Penelitian **[PERLU DOKUMEN]** |
| Lampiran 2 | Pedoman dan Hasil Wawancara |
| Lampiran 3 | Lembar Elisitasi Kebutuhan |
| Lampiran 4 | Bukti Pengujian |
| Lampiran 5 | Potongan Kode Program Utama |
| Lampiran 6 | Kartu Bimbingan **[PERLU DOKUMEN]** |
| Lampiran 7 | Hasil Pemeriksaan Kemiripan (Plagiarisme) **[PERLU DOKUMEN]** |
| Lampiran 8 | Daftar Riwayat Hidup **[PERLU DOKUMEN]** |
