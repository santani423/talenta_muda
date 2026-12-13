# BAB III
# ANALISA SISTEM YANG BERJALAN

## 3.1 Gambaran Umum Talenta Muda

### 3.1.1 Profil Singkat

Talenta Muda menyelenggarakan program pelatihan bagi calon peserta yang lolos seleksi. Salah satu tahap seleksi tersebut adalah psikotes. Menurut keterangan Koordinator Program Talenta Muda, setiap periode seleksi diikuti sekitar 40 sampai 60 calon peserta (BAB I subbab 1.1). Sampai pertengahan 2026, psikotes dilaksanakan secara tertulis. Sejak pelaksanaan 1 Juli 2026, psikotes dilaksanakan melalui aplikasi web pada situs talenta-muda.id.

[MEMERLUKAN DATA: sejarah singkat Talenta Muda, yaitu tahun berdiri, bentuk lembaga, dasar hukum atau izin, alamat, dan jenis program pelatihan yang diselenggarakan. Data ini harus diambil dari dokumen resmi atau keterangan tertulis pengelola.]

### 3.1.2 Visi dan Misi

[MEMERLUKAN DATA: visi dan misi Talenta Muda sesuai dokumen resmi.]

### 3.1.3 Struktur Organisasi

[MEMERLUKAN DATA: bagan struktur organisasi resmi Talenta Muda, minimal unit yang terlibat dalam pelaksanaan psikotes. Setelah tersedia, bagan dimuat sebagai Gambar 3.1 dan nomor gambar sesudahnya bertambah satu.]

### 3.1.4 Pihak yang Terlibat dalam Pelaksanaan Psikotes

Tabel 3.1 merangkum pihak yang terlibat dalam pelaksanaan psikotes, baik pada cara tertulis maupun pada aplikasi web, beserta perannya dalam sistem. Tugas pada cara tertulis diambil dari keterangan pengelola (BAB I subbab 1.1), sedangkan peran dalam sistem diambil dari kode sumber aplikasi.

**Tabel 3.1 Pihak yang Terlibat dalam Pelaksanaan Psikotes**

| No | Pihak | Tugas dalam pelaksanaan psikotes | Peran dalam sistem |
|---|---|---|---|
| 1 | Pengelola program | Menerima rekap hasil psikotes dan menggunakannya untuk menetapkan hasil seleksi | Penerima laporan hasil |
| 2 | Pengawas | Pada cara tertulis, mengatur waktu setiap subtes dan mengumpulkan lembar jawaban | Pada aplikasi, waktu setiap part diatur oleh sistem |
| 3 | Petugas penilai | Pada cara tertulis, mencocokkan jawaban dengan kunci, menghitung skor, mencari skor IQ pada tabel norma, dan menyalin hasil ke lembar rekap | Pada aplikasi, tugas ini digantikan penilaian otomatis |
| 4 | Pengelola sistem | Mengelola batch, akun peserta, akun penguji, dan data psikotes | Admin (`role = 1`) |
| 5 | Penguji | Menyusun part tes dan paket tes, memantau pengerjaan, dan membuka laporan hasil | User (`role = 2`) |
| 6 | Calon peserta | Mendaftar dan mengerjakan psikotes | Peserta (`role = 3`) |

Sumber: keterangan Koordinator Program Talenta Muda (BAB I subbab 1.1) dan kode sumber aplikasi (`AuthController`, *middleware* `is_admin`, `is_guru`, `is_siswa`).

[MEMERLUKAN DATA: jabatan resmi di Talenta Muda yang menjalankan peran Admin dan User pada pelaksanaan 1 Juli 2026, serta pihak yang berwenang menafsirkan hasil psikotes.]

## 3.2 Tata Laksana Sistem yang Berjalan

Tata laksana psikotes pada Talenta Muda dianalisis dalam dua tahap. Tahap pertama adalah psikotes tertulis yang dipakai sebelum ada aplikasi. Tahap ini diuraikan dari keterangan pengelola dan dipakai sebagai pembanding. Tahap kedua adalah aplikasi web psikotes yang dikembangkan penyusun dan dipakai pada pelaksanaan 1 Juli 2026 melalui situs talenta-muda.id. Tahap kedua inilah yang dimaksud sebagai sistem yang berjalan dalam bab ini.

Prosedur aplikasi web disusun dari audit kode sumber dan pengujian pada salinan aplikasi di lingkungan lokal (7 dan 13 Desember 2026). Observasi pelaksanaan 1 Juli 2026 dipakai untuk memastikan bahwa alur tersebut memang dijalankan di Talenta Muda.

[MEMERLUKAN DATA: catatan observasi pelaksanaan 1 Juli 2026, yaitu jumlah peserta yang mengikuti tes, perangkat dan tempat pelaksanaan, pihak yang menjalankan peran Admin dan User, cara pengawasan, serta kendala yang terjadi.]

### 3.2.1 *Activity Diagram* Psikotes Tertulis

Gambar 3.1 menunjukkan alur psikotes tertulis sebelum aplikasi dipakai. Diagram dibagi menjadi empat *swimlane*, yaitu Calon Peserta, Pengawas, Petugas Penilai, dan Pengelola.

![Gambar 3.1 Activity Diagram Psikotes Tertulis](diagram/png/g3_1_activity_psikotes_tertulis.png)

**Gambar 3.1 *Activity Diagram* Psikotes Tertulis (Sebelum Aplikasi)**
Sumber: diolah penyusun dari keterangan Koordinator Program Talenta Muda (BAB I subbab 1.1). Berkas sumber: `diagram/src/g3_1_activity_psikotes_tertulis.mmd`.

Alur dimulai ketika calon peserta datang ke lokasi untuk mendaftar dan mengikuti tes. Pengelola menyiapkan buku soal dan lembar jawaban yang dicetak untuk setiap periode. Peserta mengerjakan setiap subtes pada lembar jawaban kertas, sedangkan pengawas mengatur waktu dan mengumpulkan lembar jawaban setelah subtes terakhir. Petugas penilai kemudian mencocokkan jawaban dengan kunci, menjumlahkan skor mentah, menghitung usia peserta, lalu membaca skor IQ dan kualifikasinya pada tabel norma usia. Skor kuesioner kepribadian dihitung dengan menjumlahkan nilai butir per aspek. Bila ditemukan kesalahan saat pemeriksaan, perhitungan diulang. Hasil akhirnya disalin ke lembar rekap dan diserahkan kepada pengelola.

Diagram ini menunjukkan bahwa seluruh pengolahan data pada cara tertulis dikerjakan manual oleh petugas penilai, dan hasilnya baru tersedia setelah koreksi semua peserta selesai.

### 3.2.2 *Activity Diagram* Sistem yang Berjalan

Gambar 3.2 menunjukkan aktivitas Admin, User (penguji), dan Peserta pada aplikasi web yang berjalan.

![Gambar 3.2 Activity Diagram Sistem yang Berjalan](diagram/png/g3_2_activity_sistem_berjalan.png)

**Gambar 3.2 *Activity Diagram* Sistem yang Berjalan (Aplikasi Web)**
Sumber: diolah penyusun dari kode sumber aplikasi web. Berkas sumber: `diagram/src/g3_2_activity_sistem_berjalan.mmd`.

*Swimlane* Admin memuat penyiapan data, yaitu batch, akun peserta, akun User, dan data psikotes. *Swimlane* User memuat penyusunan part tes dan paket tes. *Swimlane* Peserta memuat alur pengerjaan, yaitu login, memilih paket tes, membaca instruksi, dan mengerjakan part. Simpul keputusan "Masih ada part yang belum selesai?" membuat peserta mengerjakan part satu per satu sampai paket selesai. Setelah peserta selesai, User membuka laporan yang skornya dihitung otomatis oleh sistem. Penafsiran hasil dan rekomendasi masih disusun di luar sistem.

### 3.2.3 Prosedur Sistem yang Berjalan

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
4. Catatan dan rekomendasi disusun di luar sistem. Jendela "Hasil Tes" menyediakan kolom komentar yang ikut tercetak pada PDF, tetapi isinya tidak disimpan di basis data, dan kolom CATATAN dan REKOMENDASI pada tabel laporan tetap kosong.

**E. Prosedur pada aplikasi Android**

1. Peserta membuka aplikasi PsikoTest dan memilih "Daftar".
2. Aplikasi mengambil daftar batch aktif dari server, lalu peserta mengisi formulir registrasi.
3. Data dikirim ke server dan akun peserta dibuat.
4. Login, ujian, hasil, dan riwayat pada aplikasi Android masih memakai data contoh di perangkat. Akun hasil registrasi belum dapat dipakai untuk login di aplikasi Android dan hanya dapat dipakai di aplikasi web.

### 3.2.4 Perbandingan Psikotes Tertulis dan Sistem yang Berjalan

Perbandingan kedua cara pelaksanaan disajikan pada Tabel 3.2.

**Tabel 3.2 Perbandingan Psikotes Tertulis dan Sistem yang Berjalan**

| No | Aspek | Psikotes tertulis | Aplikasi web (sistem yang berjalan) |
|---|---|---|---|
| 1 | Pendaftaran | Calon peserta datang ke lokasi | Registrasi mandiri melalui web atau aplikasi Android, atau didaftarkan Admin |
| 2 | Materi tes | Buku soal dan lembar jawaban dicetak setiap periode | Butir soal disimpan di basis data dan disajikan di peramban |
| 3 | Pengaturan waktu | Diatur pengawas | Waktu berakhir setiap part ditetapkan sistem; jawaban dikirim otomatis saat waktu habis |
| 4 | Penilaian | Dicocokkan manual dengan kunci, sekitar 15–20 menit per peserta | Dinilai otomatis saat laporan dibuka |
| 5 | Skor IQ | Usia dihitung dan tabel norma dibaca manual | Usia dihitung dan tabel norma dicari oleh sistem |
| 6 | Rekap dan laporan | Disalin ke lembar rekap, selesai 2–3 hari kerja | Tabel laporan, grafik, PDF, dan Excel tersedia setelah peserta selesai |
| 7 | Penyimpanan | Arsip kertas | Basis data MySQL |
| 8 | Pengendalian akses | Akses fisik ke arsip | Login dan *middleware* per peran, dengan temuan pada subbab 3.3.2 |

Sumber: keterangan Koordinator Program Talenta Muda (BAB I subbab 1.1) dan audit kode sumber aplikasi.

## 3.3 Masalah yang Dihadapi

### 3.3.1 Masalah pada Psikotes Tertulis

Berdasarkan wawancara dengan Koordinator Program Talenta Muda, masalah pada psikotes tertulis adalah sebagai berikut:

1. **Koreksi dan rekap lama.** Koreksi dan penghitungan skor memerlukan sekitar 15 sampai 20 menit per peserta, sehingga rekap satu periode baru selesai dua sampai tiga hari kerja setelah tes dan pengumuman hasil seleksi tertunda.
2. **Perhitungan rawan salah.** Kesalahan sering terjadi saat menjumlahkan skor, menghitung usia, dan membaca tabel norma, sehingga hasil harus diperiksa ulang.
3. **Biaya cetak dan penyimpanan fisik.** Buku soal dan lembar jawaban harus dicetak setiap periode dan disimpan secara fisik.
4. **Kehadiran di lokasi.** Calon peserta harus datang ke lokasi untuk mendaftar dan mengikuti tes.

Masalah-masalah ini menjadi alasan aplikasi web dikembangkan dan dipakai pada pelaksanaan 1 Juli 2026.

### 3.3.2 Masalah pada Sistem yang Berjalan

Audit kode dan pengujian (rincian pada BAB IV subbab 4.8) menemukan masalah berikut pada aplikasi web yang berjalan. Daftar lengkap temuan teknis T-01 sampai T-15 disajikan pada Lampiran 4, dan temuan metode penilaian P-01 sampai P-13 pada Lampiran 5.

1. **Data nilai dapat diakses tanpa login.** *Endpoint* `/api/laporan/siswa/{id}/semua-nilai` mengembalikan identitas, jawaban, kunci jawaban, dan skor IQ peserta kepada siapa pun yang mengetahui alamatnya (T-01, BB-40). Pembacaan kode menunjukkan beberapa rute lain dengan pola serupa, misalnya rute nilai per part dan rute unggah gambar soal. Rute-rute ini belum diuji (T-14).
2. **Peserta dapat mengubah jawaban pilihan ganda peserta lain.** Fungsi `simpan_pg` tidak memeriksa pemilik jawaban (T-02, BB-39). Pada 13 Desember 2026, fungsi simpan dan tanda ragu-ragu untuk soal isian sudah dibatasi ke peserta yang login, tetapi fungsi untuk soal pilihan ganda belum diubah.
3. **Status batch dapat diubah tanpa login,** karena rute pengubah status tidak memakai *middleware* admin (T-03, BB-24).
4. **Fungsi reset tes gagal** dengan galat HTTP 500 (T-04, BB-30).
5. **Registrasi menerima batch yang tidak ada,** dan satu data seperti itu membuat halaman daftar dan ekspor peserta gagal (T-05, T-06, BB-42, BB-43). Basis data juga tidak memiliki *foreign key* (T-07).
6. **Waktu mulai tes diambil dari jam perangkat peserta** (T-08).
7. **Kesalahan perhitungan skor IQ untuk skor mentah 0.** Peserta dengan skor mentah 0 memperoleh IQ 168 dengan kualifikasi "VERY SUPERIOR", padahal seharusnya 38 (P-12, VR-13).
8. **Sebagian aturan penilaian belum memiliki dasar teori yang terdokumentasi atau tidak konsisten,** misalnya arah penilaian butir, penghitungan ganda skala TRT, kolom "T-Score" yang tidak ternormakan, dan pencocokan jawaban isian yang terlalu longgar (P-01 s.d. P-05, P-13).
9. **Aplikasi Android belum terhubung ke server** selain pada fitur registrasi (T-13, FL-04).
10. **Pesan validasi tidak konsisten.** Registrasi web menampilkan pesan berbahasa Inggris, sedangkan API berbahasa Indonesia (T-11).
11. **Email aktivasi memuat password asli** bila verifikasi email diaktifkan. Temuan ini dibaca dari kode dan belum diuji (T-15).

[MEMERLUKAN DATA: kendala yang dialami pengelola, penguji, atau peserta pada pelaksanaan 1 Juli 2026, bila ada. Bila tidak ada kendala yang dilaporkan, nyatakan hal tersebut.]

**Kesimpulan masalah.** Masalah utama psikotes tertulis adalah lamanya koreksi dan rekap serta risiko salah hitung. Aplikasi web sudah mengatasi masalah tersebut dengan penilaian otomatis dan sudah dipakai pada pelaksanaan 1 Juli 2026. Namun, aplikasi web masih memiliki masalah pada tiga hal: pengendalian akses dan validasi data, ketepatan sebagian aturan penilaian, dan keterhubungan aplikasi Android dengan server.

## 3.4 Alternatif Pemecahan Masalah

Alternatif berikut berupa **usulan**. Kecuali perubahan pada fungsi simpan jawaban isian (13 Desember 2026), perbaikan ini belum diterapkan pada kode dalam penelitian ini.

1. **Melindungi API laporan dan rute tanpa *middleware*.** Rute `/api/laporan/*` dan rute pada temuan T-14 hanya dapat diakses pengguna yang login sesuai perannya, dengan *middleware session* atau token API (misalnya Laravel Sanctum, yang sudah terpasang tetapi belum dipakai).
2. **Memeriksa kepemilikan jawaban.** Fungsi `simpan_pg` hanya memperbarui baris yang `siswa_id`-nya sama dengan peserta yang login, seperti yang sudah diterapkan pada `simpan_essay`.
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

Elisitasi kebutuhan disusun dalam tiga tahap dan satu *final draft* sesuai uraian pada BAB II subbab 2.1.6. Isi tabel elisitasi pada subbab ini merupakan **draf usulan penyusun** yang disusun dari analisis kode, temuan pengujian, dan keterangan pengelola. Draf ini belum merupakan hasil kesepakatan dengan *stakeholder*. Lembar yang sudah dibahas dan ditandatangani dilampirkan pada Lampiran 3.

### 3.5.1 Elisitasi Tahap I

Elisitasi Tahap I memuat semua kebutuhan yang diidentifikasi. Kolom "Status saat ini" diambil dari audit kode dan hasil pengujian.

**Tabel 3.3 Elisitasi Tahap I — Kebutuhan Fungsional (Draf Usulan Penyusun)**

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
| F-19 | … menyimpan catatan dan rekomendasi psikolog pada laporan | User | Belum ada (komentar hanya ikut tercetak, tidak disimpan) |
| F-20 | … memproses login, pengambilan soal, dan pengiriman jawaban dari aplikasi Android | Peserta | Belum ada (purwarupa data contoh) |
| F-21 | … menampilkan riwayat tes kepada peserta | Peserta | Belum ada di web; data contoh di Android |

**Tabel 3.4 Elisitasi Tahap I — Kebutuhan Nonfungsional (Draf Usulan Penyusun)**

| No | Pernyataan kebutuhan: "Saya ingin sistem …" | Karakteristik (ISO/IEC 25010) | Status saat ini |
|---|---|---|---|
| NF-01 | … hanya memberikan data nilai dan kunci jawaban kepada User yang login | Keamanan | Belum terpenuhi (T-01) |
| NF-02 | … hanya mengizinkan peserta mengubah jawabannya sendiri | Keamanan | Sebagian: isian sudah, pilihan ganda belum (T-02) |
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

### 3.5.2 Elisitasi Tahap II

Tahap II mengklasifikasikan kebutuhan dengan metode MDI. Kriteria yang dipakai dalam draf ini adalah sebagai berikut:

- **M (*Mandatory*)**: diperlukan agar alur psikotes dapat berjalan, atau diperlukan untuk melindungi data peserta dan materi tes.
- **D (*Desirable*)**: meningkatkan mutu atau kenyamanan, tetapi alur psikotes tetap dapat berjalan tanpanya.
- **I (*Inessential*)**: tidak diperlukan untuk tujuan sistem saat ini.

**Tabel 3.5 Elisitasi Tahap II — Klasifikasi MDI (Draf Usulan Penyusun)**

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

**Tabel 3.6 Elisitasi Tahap III — Penilaian TOE (Draf Usulan Penyusun)**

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

**Tabel 3.7 *Final Draft* Elisitasi Kebutuhan Fungsional (Draf Usulan Penyusun)**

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

**Tabel 3.8 *Final Draft* Elisitasi Kebutuhan Nonfungsional (Draf Usulan Penyusun)**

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

Lembar *final draft* ditandatangani oleh penyusun, *stakeholder* dari Talenta Muda, dan dosen pembimbing setelah isinya disepakati. Lembar tanda tangan disediakan pada Lampiran 3.
