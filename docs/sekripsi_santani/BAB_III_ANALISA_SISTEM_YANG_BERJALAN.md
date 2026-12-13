# BAB III
# ANALISA SISTEM YANG BERJALAN

> Catatan penyusunan (hapus sebelum dicetak):
> 1. Subbab 3.1 wajib diisi dengan data resmi instansi. Jangan mengisi dengan perkiraan.
> 2. Subbab 3.2 memakai **aplikasi web Talenta Muda** sebagai sistem yang berjalan. Penyusun sudah mengonfirmasi bahwa aplikasi ini dipakai pada pelaksanaan psikotes 1 Juli 2026 melalui situs talenta-muda.id. Cara tertulis sebelum ada aplikasi diuraikan di BAB I subbab 1.1. Lengkapi rincian pelaksanaan 1 Juli 2026 dari catatan observasi (lihat `03_RANCANGAN_LAPORAN.md` bagian 9).
> 3. Tabel elisitasi pada subbab 3.5 berisi **draf usulan penyusun** yang disusun dari analisis kode dan temuan pengujian. Draf ini belum merupakan hasil kesepakatan dengan *stakeholder*. Setelah sesi elisitasi dilakukan, ganti isinya dengan hasil kesepakatan dan lengkapi tanda tangannya.

## 3.1 Gambaran Umum Talenta Muda

### 3.1.1 Sejarah Singkat

**[PERLU DATA INSTANSI: tahun berdiri, bidang layanan, dasar hukum/izin, alamat, layanan psikotes yang diselenggarakan, dan sasaran peserta.]**

### 3.1.2 Visi dan Misi

**[PERLU DATA INSTANSI: visi dan misi sesuai dokumen resmi.]**

### 3.1.3 Struktur Organisasi

**[PERLU GAMBAR: bagan struktur organisasi resmi instansi, minimal unit yang terlibat dalam pelaksanaan psikotes.]**

**Gambar 3.1 Struktur Organisasi Talenta Muda**
Sumber: Talenta Muda ([TAHUN]).

### 3.1.4 Wewenang dan Tanggung Jawab

Tabel 3.1 diisi sesuai struktur organisasi. Kolom "Peran dalam sistem" menunjukkan hubungan jabatan dengan aktor pada aplikasi.

**Tabel 3.1 Wewenang dan Tanggung Jawab**

| No | Jabatan | Wewenang dan tanggung jawab | Peran dalam sistem |
|---|---|---|---|
| 1 | [JABATAN PIMPINAN] | [PERLU DATA INSTANSI] | – |
| 2 | [JABATAN PENGELOLA SISTEM] | [PERLU DATA INSTANSI] | Admin |
| 3 | [JABATAN PSIKOLOG/PENGUJI] | [PERLU DATA INSTANSI] | User (penguji) |
| 4 | Peserta psikotes | Mengikuti psikotes sesuai jadwal | Peserta |

## 3.2 Tata Laksana Sistem yang Berjalan

Psikotes pada Talenta Muda dijalankan dengan aplikasi web psikotes yang dikembangkan penyusun dan dipasang pada situs talenta-muda.id. Aplikasi ini dipakai pada pelaksanaan psikotes calon peserta pelatihan Talenta Muda pada 1 Juli 2026. Pada pelaksanaan tersebut, peserta mengerjakan tes melalui peramban, karena fitur ujian pada aplikasi Android belum terhubung ke server.

Prosedur berikut disusun dari audit kode sumber dan pengujian pada salinan aplikasi di lingkungan lokal pada 7 Desember 2026. **[PERLU DATA OBSERVASI: cocokkan alur di bawah dengan pelaksanaan 1 Juli 2026, termasuk jumlah peserta, siapa yang menjalankan peran Admin dan User, dan cara pengawasan.]**

### 3.2.1 *Activity Diagram* Sistem yang Berjalan

Gambar 3.2 menunjukkan aktivitas Admin, User (penguji), dan Peserta pada sistem yang berjalan.

![Gambar 3.2 Activity Diagram Sistem yang Berjalan](diagram/png/g3_1_activity_sistem_berjalan.png)

**Gambar 3.2 *Activity Diagram* Sistem yang Berjalan**
Sumber: diolah penyusun dari kode sumber aplikasi web. Berkas sumber: `diagram/src/g3_1_activity_sistem_berjalan.mmd`.

### 3.2.2 Prosedur Sistem yang Berjalan

**A. Prosedur penyiapan data**

1. Admin membuat akun admin pertama melalui halaman instalasi, lalu login.
2. Admin membuat batch (kelompok peserta) dan mengatur statusnya menjadi aktif atau nonaktif. Hanya batch aktif yang dapat dipilih saat registrasi.
3. Admin mendaftarkan User (penguji) serta mengatur relasi User dengan batch dan psikotes. Relasi ini menentukan batch dan psikotes yang dapat dipilih User saat membuat tes.
4. Peserta didaftarkan dengan salah satu dari dua cara. Admin dapat menambahkan peserta satu per satu atau mengimpornya dari Excel, dengan password awal sama dengan nomor induk. Peserta juga dapat mendaftar sendiri melalui halaman registrasi web dengan memilih batch aktif.

**B. Prosedur penyusunan tes**

1. User membuat tes per part dengan jenis pilihan ganda bergambar, visual dua jawaban, isian, atau kuesioner, lalu mengisi butir soal dan kuncinya.
2. User menambahkan instruksi dan contoh soal (simulasi) untuk setiap part.
3. User menggabungkan beberapa part menjadi satu paket *merge tes* untuk batch tertentu dan menentukan urutan part.

**C. Prosedur pelaksanaan tes**

1. Peserta login dan membuka dashboard. Sistem menampilkan paket tes untuk batch peserta dan menyiapkan catatan waktu untuk setiap part.
2. Peserta menekan "Kerjakan". Sistem menampilkan instruksi dan contoh soal part pertama yang belum selesai.
3. Peserta membuka lembar soal. Peramban mengirim waktu mulai, dan server menetapkan waktu berakhir, yaitu waktu mulai ditambah durasi part. Waktu berakhir hanya ditetapkan satu kali.
4. Peserta menjawab soal. Jawaban pilihan ganda dan isian disimpan per soal melalui permintaan AJAX, sedangkan jawaban visual dan kuesioner disimpan saat formulir dikirim. Peserta dapat menandai soal sebagai ragu-ragu.
5. Ketika peserta menekan "Next" pada soal terakhir, atau ketika waktu habis, jawaban dikirim dan part ditandai selesai. Peserta diarahkan ke part berikutnya.
6. Setelah semua part selesai, sistem menampilkan halaman ucapan terima kasih.

**D. Prosedur penilaian dan pelaporan**

1. User membuka halaman laporan dan memilih batch.
2. Untuk setiap peserta, halaman meminta data nilai ke API. Sistem menilai jawaban yang belum dinilai, menghitung skor mentah CFIT, mencari skor IQ pada tabel norma sesuai usia peserta, menentukan kualifikasi, serta menghitung skor *facet*, domain, dan skala kepribadian.
3. User melihat tabel laporan, membuka rincian hasil dan grafik per peserta, lalu mencetak PDF atau mengunduh berkas Excel.
4. Catatan dan rekomendasi psikolog disusun di luar sistem, karena kolom CATATAN dan REKOMENDASI pada laporan belum dapat diisi.

**E. Prosedur pada aplikasi Android**

1. Peserta membuka aplikasi PsikoTest dan memilih "Daftar".
2. Aplikasi mengambil daftar batch aktif dari server, lalu peserta mengisi formulir registrasi.
3. Data dikirim ke server dan akun peserta dibuat.
4. Login, ujian, hasil, dan riwayat pada aplikasi Android masih memakai data contoh di perangkat. Akun hasil registrasi belum dapat dipakai untuk login di aplikasi Android dan hanya dapat dipakai di aplikasi web.

## 3.3 Masalah yang Dihadapi

Berdasarkan analisis tata laksana dan hasil pengujian (rincian pada BAB IV subbab 4.8), masalah yang dihadapi adalah sebagai berikut:

1. **[PERLU DATA OBSERVASI/WAWANCARA]** Masalah yang muncul pada pelaksanaan 1 Juli 2026 atau yang disampaikan pengelola dan peserta, misalnya kendala akses ke situs, waktu rekap, atau kebutuhan laporan.
2. **Data nilai dapat diakses tanpa login.** *Endpoint* `/api/laporan/siswa/{id}/semua-nilai` mengembalikan identitas, jawaban, kunci jawaban, dan skor IQ peserta kepada siapa pun yang mengetahui alamatnya (T-01, BB-40). Pembacaan kode menunjukkan beberapa rute lain dengan pola serupa, misalnya rute nilai per part dan rute unggah gambar soal. Rute-rute ini belum diuji (T-14).
3. **Peserta dapat mengubah jawaban peserta lain.** Fungsi simpan jawaban tidak memeriksa pemilik jawaban (T-02, BB-39).
4. **Status batch dapat diubah tanpa login,** karena rute pengubah status tidak memakai *middleware* admin (T-03, BB-24).
5. **Fungsi reset tes gagal** dengan galat HTTP 500 (T-04, BB-30).
6. **Registrasi menerima batch yang tidak ada,** dan satu data seperti itu membuat halaman daftar dan ekspor peserta gagal (T-05, T-06, BB-42, BB-43). Basis data juga tidak memiliki *foreign key* (T-07).
7. **Waktu mulai tes diambil dari jam perangkat peserta** (T-08).
8. **Kesalahan perhitungan skor IQ untuk skor mentah 0.** Peserta dengan skor mentah 0 memperoleh IQ 168 dengan kualifikasi "VERY SUPERIOR" (P-12, VR-13).
9. **Sebagian aturan penilaian belum memiliki dasar teori yang terdokumentasi atau tidak konsisten,** misalnya arah penilaian butir, penghitungan ganda skala TRT, kolom "T-Score" yang tidak ternormakan, dan pencocokan jawaban isian yang terlalu longgar (P-01 s.d. P-05, P-13).
10. **Aplikasi Android belum terhubung ke server** selain pada fitur registrasi (T-13, FL-04).
11. **Pesan validasi tidak konsisten.** Registrasi web menampilkan pesan berbahasa Inggris, sedangkan API berbahasa Indonesia (T-11).
12. **Email aktivasi memuat password asli** bila verifikasi email diaktifkan. Temuan ini dibaca dari kode dan belum diuji (T-15).

**Kesimpulan masalah.** Sistem yang berjalan sudah mendukung seluruh alur psikotes dari penyiapan data sampai laporan dan sudah dipakai pada pelaksanaan 1 Juli 2026. Masalah utamanya ada pada tiga hal: pengendalian akses dan validasi data, ketepatan sebagian aturan penilaian, dan keterhubungan aplikasi Android dengan server.

## 3.4 Alternatif Pemecahan Masalah

Alternatif berikut berupa **usulan**. Perbaikan ini belum diterapkan pada kode dalam penelitian ini.

1. **Melindungi API laporan dan rute tanpa *middleware*.** Rute `/api/laporan/*` dan rute pada temuan T-14 hanya dapat diakses pengguna yang login sesuai perannya, dengan *middleware session* atau token API (misalnya Laravel Sanctum, yang sudah terpasang tetapi belum dipakai).
2. **Memeriksa kepemilikan jawaban.** Fungsi simpan jawaban hanya memperbarui baris yang `siswa_id`-nya sama dengan peserta yang login.
3. **Menambahkan *middleware* `is_admin`** pada rute pengubah status batch dan memindahkan fungsi hapus ke metode `DELETE` dengan token CSRF.
4. **Memperbaiki reset tes,** yaitu mengisi `selesai = 0`, bukan `null`.
5. **Memvalidasi batch saat registrasi** (`exists` pada tabel `kelas` dengan status aktif), menangani nilai kosong pada tampilan daftar peserta, dan menambahkan *foreign key* pada basis data.
6. **Menetapkan waktu mulai di server,** bukan dari jam perangkat peserta, dan memeriksa batas waktu saat jawaban diterima.
7. **Meregenerasi *session* setelah login,** menyeragamkan pesan validasi ke bahasa Indonesia, dan tidak mencantumkan password pada email aktivasi.
8. **Memperbaiki pencarian norma,** yaitu mengabaikan baris norma yang tidak berisi angka atau mengubah tipe kolomnya menjadi angka, sehingga skor mentah 0 dipetakan dengan benar.
9. **Meninjau aturan penilaian bersama psikolog** sebelum mengubah kode, termasuk arah butir, komposisi skala, nilai kunci isian, dan cara penyajian skor T. Penyusun tidak mengusulkan rumus baru tanpa dasar dari manual instrumen.
10. **Menghubungkan login, pengambilan soal, dan pengiriman jawaban aplikasi Android ke REST API** dengan autentikasi token.
11. **Mendokumentasikan rancangan sistem** dalam bentuk diagram UML, rancangan basis data, dan algoritma penilaian (BAB IV).

**Kesimpulan alternatif.** Usulan nomor 1–8 dan 11 dapat dikerjakan pada sisi perangkat lunak tanpa mengubah instrumen tes. Usulan nomor 9 memerlukan keputusan psikolog. Usulan nomor 10 merupakan pengembangan lanjutan aplikasi Android.

## 3.5 *User Requirement*

### 3.5.1 Elisitasi Tahap I

Elisitasi Tahap I memuat semua kebutuhan yang diidentifikasi. Status saat ini diambil dari audit kode (`01_ANALISIS_SISTEM.md`).

**Tabel 3.2 Elisitasi Tahap I — Kebutuhan Fungsional (Draf Usulan Penyusun)**

| No | Pernyataan kebutuhan: "Saya ingin sistem dapat …" | Pengguna | Status saat ini |
|---|---|---|---|
| F-01 | … memproses login dengan email dan password untuk Admin, User, dan Peserta | Semua | Ada |
| F-02 | … memproses logout | Semua | Ada |
| F-03 | … menerima registrasi peserta melalui web dengan memilih batch aktif | Peserta | Ada |
| F-04 | … menerima registrasi peserta melalui aplikasi Android | Peserta | Ada |
| F-05 | … mengelola data peserta (tambah, ubah, hapus, impor, ekspor) | Admin | Ada |
| F-06 | … mengelola data User (penguji) | Admin | Ada |
| F-07 | … mengelola batch beserta status aktif/nonaktif | Admin | Ada |
| F-08 | … mengelola psikotes dan relasi User–batch–psikotes | Admin | Ada |
| F-09 | … menyusun tes per part dengan jenis pilihan ganda, visual, isian, dan kuesioner | User | Ada |
| F-10 | … menyusun instruksi dan contoh soal per part | User | Ada |
| F-11 | … menyusun paket tes berisi beberapa part berurutan untuk satu batch | User | Ada |
| F-12 | … menyajikan tes berwaktu per part secara berurutan, dengan penanda ragu-ragu | Peserta | Ada |
| F-13 | … menyimpan jawaban setiap kali peserta menjawab | Peserta | Ada (pilihan ganda dan isian) |
| F-14 | … mengirim jawaban otomatis ketika waktu habis | Peserta | Ada |
| F-15 | … menilai jawaban secara otomatis dan menghitung skor IQ berdasarkan norma usia | User | Ada, dengan temuan P-12 |
| F-16 | … menghitung skor *facet*, domain, dan skala kepribadian | User | Ada, dengan temuan P-01 s.d. P-04 |
| F-17 | … menyajikan laporan per batch beserta grafik, PDF, dan Excel | User | Ada |
| F-18 | … mereset tes seorang peserta | User | Ada, gagal saat diuji (T-04) |
| F-19 | … mencatat catatan dan rekomendasi psikolog pada laporan | User | Belum ada |
| F-20 | … memproses login, pengambilan soal, dan pengiriman jawaban dari aplikasi Android | Peserta | Belum ada (purwarupa data contoh) |
| F-21 | … menampilkan riwayat tes kepada peserta | Peserta | Belum ada di web; data contoh di Android |

**Tabel 3.3 Elisitasi Tahap I — Kebutuhan Nonfungsional (Draf Usulan Penyusun)**

| No | Pernyataan kebutuhan: "Saya ingin sistem …" | Karakteristik (ISO/IEC 25010) | Status saat ini |
|---|---|---|---|
| NF-01 | … hanya memberikan data nilai dan kunci jawaban kepada User yang login | Keamanan | Belum terpenuhi (T-01) |
| NF-02 | … hanya mengizinkan peserta mengubah jawabannya sendiri | Keamanan | Belum terpenuhi (T-02) |
| NF-03 | … menjalankan fungsi Admin hanya untuk Admin yang login | Keamanan | Sebagian (T-03) |
| NF-04 | … menyimpan password dalam bentuk *hash* | Keamanan | Terpenuhi (bcrypt, BB-12) |
| NF-05 | … melindungi formulir dari CSRF | Keamanan | Terpenuhi (BB-41) |
| NF-06 | … meregenerasi *session* setelah login | Keamanan | Belum terpenuhi (T-10) |
| NF-07 | … menolak data yang merujuk ke data induk yang tidak ada | Keandalan | Belum terpenuhi (T-05, T-07) |
| NF-08 | … menentukan waktu tes berdasarkan jam server | Keandalan | Belum terpenuhi (T-08) |
| NF-09 | … menghitung skor sesuai pedoman instrumen | Kesesuaian fungsional | Sebagian (P-01 s.d. P-13) |
| NF-10 | … menampilkan antarmuka dan pesan dalam bahasa Indonesia yang konsisten | Kebergunaan | Sebagian (T-11) |
| NF-11 | … dapat dipakai di peramban modern dan di ponsel Android | Kompatibilitas, portabilitas | Web teruji di Chrome; Android belum diuji di perangkat fisik |
| NF-12 | … memiliki dokumentasi rancangan untuk pemeliharaan | Kemudahan pemeliharaan | Disusun dalam penelitian ini (BAB IV) |

| | Penyusun | *Stakeholder* | Pembimbing |
|---|---|---|---|
| Nama | [NAMA PENYUSUN] | [NAMA STAKEHOLDER] | [NAMA PEMBIMBING] |
| Tanda tangan | | | |
| Tanggal | | | |

### 3.5.2 Elisitasi Tahap II

Tahap II mengklasifikasikan kebutuhan dengan metode MDI. Kriteria yang dipakai penyusun dalam draf ini adalah sebagai berikut:

- **M (*Mandatory*)**: diperlukan agar alur psikotes dapat berjalan, atau diperlukan untuk melindungi data peserta dan materi tes.
- **D (*Desirable*)**: meningkatkan mutu atau kenyamanan, tetapi alur psikotes tetap dapat berjalan tanpanya.
- **I (*Inessential*)**: tidak diperlukan untuk tujuan sistem saat ini.

**Tabel 3.4 Elisitasi Tahap II — Klasifikasi MDI (Draf Usulan Penyusun)**

| No | Kebutuhan (ringkas) | M | D | I | Alasan |
|---|---|:-:|:-:|:-:|---|
| F-01 | Login | ✓ | | | Dasar hak akses |
| F-02 | Logout | ✓ | | | Dasar hak akses |
| F-03 | Registrasi web | ✓ | | | Jalur pendaftaran peserta |
| F-04 | Registrasi Android | | ✓ | | Registrasi web sudah tersedia |
| F-05 | Kelola peserta | ✓ | | | Data inti |
| F-06 | Kelola User | ✓ | | | Data inti |
| F-07 | Kelola batch | ✓ | | | Pengelompokan peserta |
| F-08 | Kelola psikotes dan relasi | ✓ | | | Menentukan batch dan psikotes yang dapat dipilih User saat membuat tes |
| F-09 | Susun tes per part | ✓ | | | Inti layanan |
| F-10 | Instruksi dan contoh soal | ✓ | | | Bagian dari prosedur tes terstandar |
| F-11 | Paket tes berurutan | ✓ | | | Inti layanan |
| F-12 | Tes berwaktu | ✓ | | | Inti layanan |
| F-13 | Simpan jawaban per soal | ✓ | | | Mencegah kehilangan jawaban |
| F-14 | Kirim otomatis saat waktu habis | ✓ | | | Batas waktu standar |
| F-15 | Penilaian otomatis dan skor IQ | ✓ | | | Inti layanan |
| F-16 | Skor kepribadian | ✓ | | | Inti layanan |
| F-17 | Laporan, grafik, PDF, Excel | ✓ | | | Keluaran bagi penguji |
| F-18 | Reset tes | | ✓ | | Dibutuhkan bila ada kendala teknis |
| F-19 | Catatan dan rekomendasi psikolog | | ✓ | | Saat ini dapat dibuat di luar sistem |
| F-20 | Ujian lewat Android | | ✓ | | Tes dapat dikerjakan lewat web |
| F-21 | Riwayat tes bagi peserta | | | ✓ | Hasil tes ditafsirkan dan disampaikan oleh psikolog |
| NF-01 s.d. NF-03 | Pengendalian akses | ✓ | | | Kerahasiaan data dan materi tes |
| NF-04, NF-05 | *Hash* password, CSRF | ✓ | | | Keamanan dasar |
| NF-06 | Regenerasi *session* | ✓ | | | Keamanan dasar |
| NF-07 | Integritas referensial | ✓ | | | Mencegah galat seperti T-06 |
| NF-08 | Waktu dari server | ✓ | | | Kesetaraan waktu antarpeserta |
| NF-09 | Skor sesuai pedoman | ✓ | | | Ketepatan hasil |
| NF-10 | Bahasa konsisten | | ✓ | | Kenyamanan |
| NF-11 | Kompatibilitas | | ✓ | | Kenyamanan |
| NF-12 | Dokumentasi | | ✓ | | Pemeliharaan |

### 3.5.3 Elisitasi Tahap III

Tahap III menilai kebutuhan berkategori M dan D dengan metode TOE. Kriteria penilaian dalam draf ini adalah sebagai berikut:

- **T (*Technical*)**: tingkat kesulitan teknis pengerjaan. H = perlu perubahan rancangan atau komponen baru; M = perubahan pada beberapa berkas; L = perubahan kecil pada satu bagian.
- **O (*Operational*)**: dampak pada operasional. H = alur psikotes atau keamanan data terganggu bila tidak ada; M = sebagian pekerjaan menjadi lebih lama; L = kecil.
- **E (*Economic*)**: biaya pengerjaan relatif. H = memerlukan sumber daya tambahan (misalnya pengembang atau lisensi); M = dapat dikerjakan dengan sumber daya yang ada dalam beberapa minggu; L = dalam beberapa hari.

Untuk kebutuhan yang sudah ada, nilai T dan E menggambarkan pengerjaan yang telah dilakukan.

**Tabel 3.5 Elisitasi Tahap III — Penilaian TOE (Draf Usulan Penyusun)**

| No | Kebutuhan (ringkas) | T | O | E |
|---|---|:-:|:-:|:-:|
| F-01, F-02 | Login, logout | L | H | L |
| F-03 | Registrasi web | L | H | L |
| F-04 | Registrasi Android | M | M | M |
| F-05 s.d. F-07 | Kelola peserta, User, batch | M | H | M |
| F-08 | Kelola psikotes dan relasi | L | M | L |
| F-09 s.d. F-11 | Susun tes dan paket | H | H | M |
| F-12 s.d. F-14 | Tes berwaktu, simpan, kirim otomatis | H | H | M |
| F-15, F-16 | Penilaian otomatis | H | H | M |
| F-17 | Laporan | M | H | M |
| F-18 | Reset tes | L | M | L |
| F-19 | Catatan dan rekomendasi | M | M | L |
| F-20 | Ujian lewat Android | H | M | H |
| NF-01 s.d. NF-03 | Pengendalian akses | L | H | L |
| NF-04 s.d. NF-06 | *Hash*, CSRF, regenerasi *session* | L | H | L |
| NF-07 | Integritas referensial | M | H | L |
| NF-08 | Waktu dari server | M | H | L |
| NF-09 | Skor sesuai pedoman | M | H | H (memerlukan psikolog) |
| NF-10 | Bahasa konsisten | L | L | L |
| NF-11 | Kompatibilitas | M | M | M |
| NF-12 | Dokumentasi | M | M | L |

### 3.5.4 *Final Draft* Elisitasi

Kebutuhan yang dipertahankan adalah kebutuhan berkategori M, ditambah kebutuhan D yang nilai O-nya H atau M dan nilai E-nya bukan H. Kebutuhan F-20 dicatat sebagai pengembangan lanjutan karena nilai E-nya H.

**Tabel 3.6 *Final Draft* Elisitasi (Draf Usulan Penyusun)**

| No | Kebutuhan fungsional | Status |
|---|---|---|
| 1 | Login dan logout untuk tiga peran | Ada |
| 2 | Registrasi peserta melalui web dan Android | Ada |
| 3 | Pengelolaan peserta, User, batch, psikotes, dan relasi | Ada |
| 4 | Penyusunan tes per part, instruksi, contoh soal, dan paket tes | Ada |
| 5 | Pelaksanaan tes berwaktu, penyimpanan jawaban, dan pengiriman otomatis | Ada |
| 6 | Penilaian otomatis (skor mentah, IQ berdasarkan norma usia, *facet*, domain, skala) | Ada, perlu perbaikan (P-12) dan peninjauan psikolog |
| 7 | Laporan hasil, grafik, PDF, dan Excel | Ada |
| 8 | Reset tes peserta | Ada, perlu perbaikan (T-04) |
| 9 | Catatan dan rekomendasi psikolog pada laporan | Usulan |

| No | Kebutuhan nonfungsional | Status |
|---|---|---|
| 1 | Data nilai, kunci, dan jawaban hanya dapat diakses oleh pihak berwenang | Perlu perbaikan (T-01, T-02, T-03) |
| 2 | Password di-*hash*, formulir dilindungi CSRF, *session* diregenerasi | Sebagian (T-10) |
| 3 | Integritas data dijaga basis data dan validasi | Perlu perbaikan (T-05, T-07) |
| 4 | Waktu tes ditentukan server | Perlu perbaikan (T-08) |
| 5 | Skor sesuai pedoman instrumen | Perlu peninjauan psikolog |
| 6 | Bahasa antarmuka konsisten | Perlu perbaikan (T-11) |
| 7 | Dokumentasi rancangan tersedia | Disusun pada BAB IV |

Pengembangan lanjutan: login dan ujian melalui aplikasi Android yang terhubung ke server (F-20).

| | Penyusun | *Stakeholder* | Pembimbing |
|---|---|---|---|
| Nama | [NAMA PENYUSUN] | [NAMA STAKEHOLDER] | [NAMA PEMBIMBING] |
| Tanda tangan | | | |
| Tanggal | | | |
