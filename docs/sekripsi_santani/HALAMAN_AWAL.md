# HALAMAN AWAL

## SAMPUL

**RANCANG BANGUN SISTEM PSIKOTES BERBASIS WEB DAN ANDROID DENGAN PENILAIAN OTOMATIS MENGGUNAKAN FRAMEWORK LARAVEL DAN FLUTTER PADA TALENTA MUDA**

**SKRIPSI**

[MEMERLUKAN DATA: logo institusi]

Disusun oleh:

[MEMERLUKAN DATA: NIM] — [MEMERLUKAN DATA: nama lengkap penyusun]

**PROGRAM STUDI [MEMERLUKAN DATA]**

**FAKULTAS [MEMERLUKAN DATA]**

**[MEMERLUKAN DATA: nama institusi]**

**[MEMERLUKAN DATA: kota]**

**[MEMERLUKAN DATA: tahun]**

## LEMBAR PENGESAHAN SKRIPSI

| Keterangan | Isi |
|---|---|
| NIM | [MEMERLUKAN DATA] |
| Nama | [MEMERLUKAN DATA] |
| Program Studi | [MEMERLUKAN DATA] |
| Fakultas | [MEMERLUKAN DATA] |
| Jenjang | [MEMERLUKAN DATA] |
| Judul Skripsi | Rancang Bangun Sistem Psikotes Berbasis Web dan Android dengan Penilaian Otomatis Menggunakan Framework Laravel dan Flutter pada Talenta Muda |

Disahkan di [MEMERLUKAN DATA: kota], [MEMERLUKAN DATA: tanggal]

| Pengesah 1 | Pengesah 2 |
|---|---|
| [MEMERLUKAN DATA: jabatan] | [MEMERLUKAN DATA: jabatan] |
| (tanda tangan) | (tanda tangan) |
| [MEMERLUKAN DATA: nama dan NIDN/NIP] | [MEMERLUKAN DATA: nama dan NIDN/NIP] |

## LEMBAR PERSETUJUAN PEMBIMBING

| Keterangan | Isi |
|---|---|
| NIM | [MEMERLUKAN DATA] |
| Nama | [MEMERLUKAN DATA] |
| Program Studi | [MEMERLUKAN DATA] |
| Fakultas | [MEMERLUKAN DATA] |
| Jenjang | [MEMERLUKAN DATA] |
| Judul Skripsi | Rancang Bangun Sistem Psikotes Berbasis Web dan Android dengan Penilaian Otomatis Menggunakan Framework Laravel dan Flutter pada Talenta Muda |

Skripsi ini telah diperiksa dan disetujui untuk diajukan dalam sidang skripsi.

[MEMERLUKAN DATA: kota], [MEMERLUKAN DATA: tanggal]

| Dosen Pembimbing |
|---|
| (tanda tangan) |
| [MEMERLUKAN DATA: nama dosen pembimbing dan NIDN] |

## LEMBAR PERSETUJUAN PENGUJI

| Keterangan | Isi |
|---|---|
| NIM | [MEMERLUKAN DATA] |
| Nama | [MEMERLUKAN DATA] |
| Program Studi | [MEMERLUKAN DATA] |
| Fakultas | [MEMERLUKAN DATA] |
| Jenjang | [MEMERLUKAN DATA] |
| Judul Skripsi | Rancang Bangun Sistem Psikotes Berbasis Web dan Android dengan Penilaian Otomatis Menggunakan Framework Laravel dan Flutter pada Talenta Muda |

Skripsi ini telah diuji pada [MEMERLUKAN DATA: tanggal sidang] dan dinyatakan [MEMERLUKAN DATA: hasil sidang].

| Penguji I | Penguji II |
|---|---|
| (tanda tangan) | (tanda tangan) |
| [MEMERLUKAN DATA: nama dan NIDN] | [MEMERLUKAN DATA: nama dan NIDN] |

## LEMBAR KEASLIAN SKRIPSI

Yang bertanda tangan di bawah ini:

| Keterangan | Isi |
|---|---|
| NIM | [MEMERLUKAN DATA] |
| Nama | [MEMERLUKAN DATA] |
| Program Studi | [MEMERLUKAN DATA] |
| Fakultas | [MEMERLUKAN DATA] |
| Judul Skripsi | Rancang Bangun Sistem Psikotes Berbasis Web dan Android dengan Penilaian Otomatis Menggunakan Framework Laravel dan Flutter pada Talenta Muda |

menyatakan bahwa skripsi ini merupakan hasil karya saya sendiri. Setiap pendapat atau temuan orang lain yang terdapat dalam skripsi ini dikutip atau dirujuk sesuai kaidah penulisan ilmiah. Apabila di kemudian hari pernyataan ini terbukti tidak benar, saya bersedia menerima sanksi sesuai ketentuan yang berlaku.

[MEMERLUKAN DATA: kota], [MEMERLUKAN DATA: tanggal]

| Yang menyatakan |
|---|
| (meterai dan tanda tangan) |
| [MEMERLUKAN DATA: nama lengkap penyusun] |

## ABSTRAK

[MEMERLUKAN DATA: nama lengkap penyusun]. [MEMERLUKAN DATA: tahun]. **Rancang Bangun Sistem Psikotes Berbasis Web dan Android dengan Penilaian Otomatis Menggunakan Framework Laravel dan Flutter pada Talenta Muda.** Skripsi. Program Studi [MEMERLUKAN DATA], [MEMERLUKAN DATA: nama institusi].

Psikotes tertulis pada Talenta Muda memerlukan koreksi manual sekitar 15 sampai 20 menit per peserta, dan penghitungan skor berdasarkan norma usia rawan salah. Penelitian ini bertujuan menganalisis proses psikotes yang berjalan, merancang dan membangun sistem psikotes berbasis web dan Android dengan penilaian otomatis, serta mengetahui hasil pengujiannya. Pengembangan sistem menggunakan model *Waterfall*. Data dikumpulkan melalui observasi, wawancara, studi dokumentasi kode sumber, dan studi pustaka. Aplikasi web dan REST API dibangun dengan Laravel 10 dan MySQL, sedangkan aplikasi Android dibangun dengan Flutter. Sistem menyediakan pengelolaan peserta dan batch, penyusunan paket tes, pelaksanaan tes berwaktu, penilaian otomatis berupa skor mentah, skor IQ berdasarkan norma usia, dan skor kepribadian, serta laporan hasil. Aplikasi web dipasang pada situs talenta-muda.id dan dipakai untuk pelaksanaan psikotes pada 1 Juli 2026. Pengujian *black box* terhadap 43 kasus menghasilkan 37 kasus sesuai harapan. Enam kasus yang tidak sesuai berkaitan dengan hak akses, validasi data, dan reset tes. Pengujian fungsional aplikasi Android menghasilkan 9 dari 10 kasus sesuai, dan 29 uji otomatis Flutter lulus. Verifikasi perhitungan terhadap 14 peserta sintetis menunjukkan kesesuaian pada 13 peserta, sedangkan pemetaan skor mentah 0 menghasilkan IQ yang salah. Pengujian ulang terhadap kode terkini memberikan hasil yang sama. Fungsi utama sistem telah berjalan, tetapi pengendalian akses dan validasi data perlu diperbaiki, dan aturan penilaian perlu ditinjau psikolog sebelum pelaksanaan psikotes berikutnya.

**Kata kunci:** psikotes, tes berbasis komputer, penilaian otomatis, Laravel, Flutter, *black box testing*

## *ABSTRACT*

[MEMERLUKAN DATA: nama lengkap penyusun]. [MEMERLUKAN DATA: tahun]. ***Design and Development of a Web- and Android-Based Psychological Testing System with Automated Scoring Using the Laravel and Flutter Frameworks at Talenta Muda.*** *Undergraduate thesis. [MEMERLUKAN DATA: study program], [MEMERLUKAN DATA: institution].*

*Paper-based psychological testing at Talenta Muda required about 15 to 20 minutes of manual scoring per examinee, and age-normed scoring was prone to errors. This study aims to analyze the current testing process, to design and build a web- and Android-based testing system with automated scoring, and to evaluate it through testing. The system was developed using the Waterfall model. Data were collected through observation, interviews, documentation of the source code, and literature review. The web application and REST API were built with Laravel 10 and MySQL, and the Android application was built with Flutter. The system supports participant and batch management, test package assembly, timed test administration, automated scoring (raw scores, age-normed IQ scores, and personality scores), and result reports. The web application is deployed at talenta-muda.id and was used to administer the psychological test on 1 July 2026. Black box testing of 43 cases produced 37 cases that met expectations. The six failing cases concern access control, data validation, and test reset. Functional testing of the Android application passed 9 of 10 cases, and all 29 automated Flutter tests passed. Score verification on 14 synthetic participants matched for 13 participants, and the mapping of a raw score of 0 produced an incorrect IQ. Retesting on the latest code gave the same results. The main functions work, but access control and data validation need to be fixed, and the scoring rules need review by a psychologist before the next test administration.*

***Keywords:*** *psychological testing, computer-based testing, automated scoring, Laravel, Flutter, black box testing*

## KATA PENGANTAR

Puji syukur penyusun panjatkan kepada [MEMERLUKAN DATA: sesuaikan dengan keyakinan penyusun] karena skripsi berjudul "Rancang Bangun Sistem Psikotes Berbasis Web dan Android dengan Penilaian Otomatis Menggunakan Framework Laravel dan Flutter pada Talenta Muda" dapat diselesaikan. Skripsi ini disusun untuk memenuhi salah satu syarat memperoleh gelar [MEMERLUKAN DATA: gelar] pada Program Studi [MEMERLUKAN DATA], [MEMERLUKAN DATA: nama institusi].

Penyusun menyampaikan terima kasih kepada:

1. [MEMERLUKAN DATA: nama], selaku [MEMERLUKAN DATA: jabatan pimpinan institusi].
2. [MEMERLUKAN DATA: nama], selaku Dekan Fakultas [MEMERLUKAN DATA].
3. [MEMERLUKAN DATA: nama], selaku Ketua Program Studi [MEMERLUKAN DATA].
4. [MEMERLUKAN DATA: nama], selaku Dosen Pembimbing yang telah memberikan arahan selama penyusunan skripsi.
5. Egi Suni, selaku Koordinator Program Talenta Muda yang telah memberikan keterangan dan data penelitian.
6. [MEMERLUKAN DATA: keluarga dan pihak lain yang ingin disebut].

Penyusun menyadari bahwa skripsi ini masih memiliki keterbatasan, sebagaimana diuraikan pada BAB IV subbab 4.8.7 dan BAB V subbab 5.1.3. Kritik dan saran untuk perbaikan sangat penyusun harapkan.

[MEMERLUKAN DATA: kota], [MEMERLUKAN DATA: tanggal]

Penyusun

## DAFTAR SIMBOL

Simbol diolah penyusun berdasarkan Object Management Group (2017), Rosa dan Shalahuddin (2018), Chen (1976), dan International Organization for Standardization (1985).

**Simbol *Use Case Diagram***

| No | Gambar | Nama | Keterangan |
|---|---|---|---|
| 1 | {sym:actor} | Aktor | Pengguna atau sistem lain yang berinteraksi dengan sistem |
| 2 | {sym:usecase} | *Use case* | Fungsi yang disediakan sistem bagi aktor |
| 3 | {sym:assoc} | Asosiasi | Hubungan antara aktor dan *use case* |
| 4 | {sym:boundary} | Batas sistem | Ruang lingkup sistem |

**Simbol *Activity Diagram***

| No | Gambar | Nama | Keterangan |
|---|---|---|---|
| 1 | {sym:initial} | Status awal | Titik mulai aktivitas |
| 2 | {sym:activity} | Aktivitas | Kegiatan yang dilakukan aktor atau sistem |
| 3 | {sym:decision} | Keputusan | Percabangan berdasarkan kondisi |
| 4 | {sym:merge} | *Merge* | Penggabungan beberapa alur menjadi satu |
| 5 | {sym:final} | Status akhir | Titik selesai aktivitas |
| 6 | {sym:swimlane} | *Swimlane* | Pemisah tanggung jawab antaraktor |

**Simbol *Sequence Diagram***

| No | Gambar | Nama | Keterangan |
|---|---|---|---|
| 1 | {sym:actor} | Aktor | Pengguna yang memulai interaksi |
| 2 | {sym:lifeline} | *Lifeline* | Objek yang terlibat beserta masa hidupnya |
| 3 | {sym:message} | Pesan | Pemanggilan dari satu objek ke objek lain |
| 4 | {sym:reply} | Pesan balasan | Nilai atau respons yang dikembalikan |
| 5 | {sym:fragment} | Fragmen | Percabangan (`alt`) atau perulangan (`loop`) |

**Simbol *Class Diagram***

| No | Gambar | Nama | Keterangan |
|---|---|---|---|
| 1 | {sym:class} | Kelas | Nama kelas, atribut, dan operasi |
| 2 | {sym:association} | Asosiasi | Hubungan antarkelas, dilengkapi multiplisitas (1, \*) |
| 3 | {sym:dependency} | Ketergantungan | Kelas yang memakai kelas lain |

**Simbol *Entity Relationship Diagram***

| No | Gambar | Nama | Keterangan |
|---|---|---|---|
| 1 | {sym:entity} | Entitas | Tabel beserta kolom kuncinya (PK, UK, FK) |
| 2 | {sym:crowsfoot} | Relasi satu ke banyak | Notasi *crow's foot*: satu data induk berelasi dengan nol atau banyak data anak |
| 3 | {sym:logical} | Relasi logis | Relasi yang tidak dijaga *foreign key* fisik (konvensi penyusun pada penelitian ini) |

**Simbol *Flowchart***

| No | Gambar | Nama | Keterangan |
|---|---|---|---|
| 1 | {sym:terminal} | Terminal | Awal atau akhir proses |
| 2 | {sym:process} | Proses | Langkah pengolahan |
| 3 | {sym:decision} | Keputusan | Percabangan berdasarkan kondisi |
| 4 | {sym:io} | Masukan/keluaran | Data masuk atau keluar |
| 5 | {sym:flow} | Garis alir | Arah urutan proses |
