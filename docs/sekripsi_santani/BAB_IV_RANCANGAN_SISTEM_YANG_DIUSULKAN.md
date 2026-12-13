# BAB IV
# RANCANGAN SISTEM YANG DIUSULKAN


## 4.1 Usulan Prosedur yang Baru

Prosedur berikut menggambarkan sistem hasil rancang bangun, yaitu aplikasi web, REST API, dan aplikasi Android. Langkah yang sudah berjalan di kode ditulis biasa. Langkah yang merupakan usulan perbaikan dan **belum diimplementasikan** diberi tanda *(usulan)*.

### 4.1.1 Prosedur Registrasi Peserta

1. Calon peserta membuka halaman registrasi web atau memilih "Daftar" pada aplikasi Android.
2. Sistem menampilkan formulir beserta daftar batch berstatus aktif. Aplikasi Android mengambil daftar ini dari `GET /api/kelas`.
3. Calon peserta mengisi nama, jenis kelamin, batch, email, password, tempat lahir, dan tanggal lahir, lalu mengirim formulir.
4. Sistem memvalidasi data. Semua isian wajib diisi, format email harus valid dan domainnya memiliki catatan DNS, email belum terdaftar, dan tanggal lahir berformat tanggal. Sistem juga memeriksa bahwa batch yang dipilih ada dan berstatus aktif *(usulan, T-05)*.
5. Bila valid, sistem menyimpan akun dengan password ter-*hash*. Bila verifikasi email dinonaktifkan, akun langsung aktif. Bila diaktifkan, sistem mengirim tautan aktivasi yang berlaku 60 menit.
6. Sistem menampilkan pesan berhasil. Aplikasi Android menampilkan dialog "Registrasi Berhasil" dan mengarahkan peserta ke halaman masuk.

### 4.1.2 Prosedur Login

1. Pengguna membuka halaman login dan mengisi email serta password.
2. Sistem mencari email berturut-turut pada data Admin, User, dan Peserta.
3. Untuk User dan Peserta, sistem menolak akun yang tidak aktif.
4. Bila password cocok, sistem membuat *session* baru *(regenerasi session: usulan, T-10)*, lalu mengarahkan pengguna ke dashboard sesuai perannya.
5. Pada aplikasi Android, login dilakukan melalui REST API dengan token *(usulan, T-13)*. Saat ini login Android masih memakai akun contoh di perangkat.

### 4.1.3 Prosedur Pengelolaan Data oleh Admin

1. Admin mengelola batch dan statusnya. Hanya Admin yang login yang dapat mengubah status batch *(usulan, T-03)*.
2. Admin menambah peserta (satu per satu atau impor Excel, password awal sama dengan nomor induk), mengubah, menghapus, dan mengekspor data peserta. Penghapusan dilakukan dengan metode `DELETE` *(usulan, T-09)*.
3. Admin mengelola User (penguji), psikotes, serta relasi User dengan batch dan psikotes.

### 4.1.4 Prosedur Penyusunan Tes

1. User membuat tes per part, memilih jenisnya (pilihan ganda bergambar, visual dua jawaban, isian, atau kuesioner), lalu mengisi batch, psikotes, durasi, opsi acak, butir soal, dan kuncinya.
2. User mengisi instruksi dan contoh soal untuk setiap part.
3. User membuat paket *merge tes*. User memilih batch, memilih part-part yang akan digabung sesuai urutan, lalu menyimpan paket.

### 4.1.5 Prosedur Pelaksanaan Tes

1. Peserta login. Dashboard menampilkan paket tes untuk batch peserta dan menyiapkan catatan waktu setiap part.
2. Peserta menekan "Kerjakan", membaca instruksi, dan mencoba contoh soal.
3. Peserta membuka lembar soal. Server menetapkan waktu mulai dan waktu berakhir berdasarkan jam server *(usulan, T-08; saat ini waktu mulai berasal dari jam perangkat peserta)*.
4. Peserta menjawab dan dapat menandai ragu-ragu. Jawaban hanya dapat diubah oleh pemiliknya *(usulan, T-02)*.
5. Ketika peserta menyelesaikan soal terakhir atau waktu habis, jawaban dikirim dan part ditandai selesai. Peserta lanjut ke part berikutnya sampai semua part selesai.

### 4.1.6 Prosedur Penilaian dan Pelaporan

1. User membuka menu Laporan dan memilih batch. Data laporan hanya dapat diakses oleh User yang login *(usulan, T-01)*.
2. Sistem menilai jawaban, menghitung skor mentah CFIT, skor IQ berdasarkan norma usia, kualifikasi, serta skor *facet*, domain, dan skala.
3. User melihat tabel laporan, membuka rincian dan grafik per peserta, mencetak PDF, atau mengunduh Excel.
4. Psikolog menafsirkan hasil dan mencatat rekomendasi. Saat ini catatan dibuat di luar sistem. Penyimpanan catatan di sistem merupakan *(usulan, F-19)*.

## 4.2 Diagram Rancangan

### 4.2.1 *Use Case Diagram*

Gambar 4.1 menunjukkan aktor dan fungsi sistem. Aktor dijelaskan pada Tabel 4.1, dan *use case* dijelaskan pada Tabel 4.2.

![Gambar 4.1 Use Case Diagram](diagram/png/g4_1_use_case.png)

**Gambar 4.1 *Use Case Diagram* Sistem Psikotes**
Sumber: diolah penyusun dari `routes/web.php`, `routes/api.php`, menu *navbar*, dan aplikasi Flutter. Berkas sumber: `diagram/src/g4_1_use_case.svg`.

Diagram memuat empat aktor dan 17 *use case* di dalam satu batas sistem. Admin dan User berada di sisi kiri karena keduanya mengelola sistem, sedangkan Peserta (web) dan Peserta (aplikasi Android) berada di sisi kanan sebagai pengguna layanan tes. *Use case* Login, Logout, dan Kelola Profil dipakai bersama oleh Admin, User, dan Peserta (web). Pembagian *use case* lainnya mengikuti *middleware* pada `routes/web.php`: rute Admin dilindungi `is_admin`, rute User dilindungi `is_guru`, dan rute Peserta dilindungi `is_siswa`. *Use case* Simulasi Ujian dan Riwayat digambar dengan garis putus-putus karena masih memakai data contoh di perangkat dan belum terhubung ke server.

**Tabel 4.1 Deskripsi Aktor**

| No | Aktor | Deskripsi |
|---|---|---|
| 1 | Admin | Pengelola sistem. Mengelola peserta, User, batch, psikotes, dan relasi. Login dengan `role = 1` |
| 2 | User (penguji) | Pengelola tes. Menyusun tes dan paket tes, mereset tes, dan melihat laporan. Login dengan `role = 2` |
| 3 | Peserta (web) | Peserta psikotes. Mendaftar, login, dan mengerjakan tes melalui peramban. Login dengan `role = 3` |
| 4 | Peserta (aplikasi Android) | Peserta yang memakai aplikasi PsikoTest. Saat ini hanya registrasi yang terhubung ke server |

**Tabel 4.2 Deskripsi *Use Case***

| No | *Use case* | Aktor | Deskripsi | Status |
|---|---|---|---|---|
| UC-01 | Login | Admin, User, Peserta | Masuk ke sistem sesuai peran | Teruji |
| UC-02 | Logout | Admin, User, Peserta | Keluar dan menghapus *session* | Teruji |
| UC-03 | Kelola Peserta | Admin | Menambah, mengubah, menghapus, mengimpor, dan mengekspor data peserta | Sebagian teruji |
| UC-04 | Kelola User | Admin | Mengelola akun penguji | Halaman teruji |
| UC-05 | Kelola Batch | Admin | Mengelola batch dan status aktif | Teruji, ada temuan |
| UC-06 | Kelola Psikotes | Admin | Mengelola nama psikotes | Halaman teruji |
| UC-07 | Kelola Relasi User–Batch–Psikotes | Admin | Menentukan batch dan psikotes yang dapat dipakai User | Halaman teruji |
| UC-08 | Kelola Tes per Part | User | Menyusun part tes dan butir soalnya | Daftar teruji |
| UC-09 | Kelola Instruksi dan Simulasi | User | Menyusun instruksi dan contoh soal setiap part | Tampilan teruji dari sisi peserta |
| UC-10 | Kelola Merge Tes | User | Menyusun paket berisi beberapa part berurutan untuk satu batch | Daftar teruji |
| UC-11 | Reset Tes Peserta | User | Menghapus jawaban dan waktu satu part milik peserta | Teruji, gagal (T-04) |
| UC-12 | Lihat Laporan Hasil Tes | User | Melihat skor, grafik, PDF, dan Excel | Teruji |
| UC-13 | Registrasi Akun | Peserta (web) | Membuat akun peserta | Teruji |
| UC-14 | Mengerjakan Tes Berwaktu | Peserta (web) | Mengerjakan part tes berurutan dengan batas waktu | Teruji |
| UC-15 | Kelola Profil | Admin, User, Peserta | Mengubah data profil dan password | Belum diuji |
| UC-16 | Registrasi lewat REST API | Peserta (Android) | Membuat akun dari aplikasi Android | Teruji |
| UC-17 | Simulasi Ujian dan Riwayat | Peserta (Android) | Mengerjakan ujian contoh dan melihat riwayat | Dalam pengembangan (data contoh) |

Skenario setiap *use case* disajikan pada Tabel 4.3 sampai Tabel 4.19.

**Tabel 4.3 Skenario *Use Case* Login**

| Komponen | Uraian |
|---|---|
| Nama | Login |
| Aktor | Admin, User, Peserta |
| Deskripsi | Pengguna masuk ke sistem dengan email dan password |
| Prakondisi | Akun sudah terdaftar. Untuk User dan Peserta, akun berstatus aktif |
| Pascakondisi | *Session* berisi `id`, `email`, dan `role`; pengguna berada di dashboard sesuai perannya |
| Skenario | 1. Aktor membuka `/login`.<br>2. Sistem menampilkan formulir email dan password.<br>3. Aktor mengisi lalu mengirim formulir.<br>4. Sistem mencari email pada tabel `admins`, `guru`, lalu `siswa`.<br>5. Bila email tidak ditemukan, sistem menampilkan "Akun tidak ditemukan".<br>6. Untuk User dan Peserta yang tidak aktif, sistem menampilkan "akun tidak aktif".<br>7. Bila password salah, sistem menampilkan "Password salah".<br>8. Bila benar, sistem menyimpan *session* dan mengarahkan ke `/admin`, `/guru`, atau `/siswa`. |

**Tabel 4.4 Skenario *Use Case* Logout**

| Komponen | Uraian |
|---|---|
| Nama | Logout |
| Aktor | Admin, User, Peserta |
| Deskripsi | Pengguna keluar dari sistem |
| Prakondisi | Pengguna sudah login |
| Pascakondisi | *Session* dihapus; halaman yang dilindungi tidak dapat dibuka lagi |
| Skenario | 1. Aktor memilih menu Logout.<br>2. Sistem menghapus *session* dan mengarahkan ke `/login`. |

**Tabel 4.5 Skenario *Use Case* Kelola Peserta**

| Komponen | Uraian |
|---|---|
| Nama | Kelola Peserta |
| Aktor | Admin |
| Deskripsi | Admin mengelola data peserta |
| Prakondisi | Admin sudah login; batch sudah tersedia |
| Pascakondisi | Data peserta tersimpan, berubah, terhapus, atau terunduh |
| Skenario | 1. Admin membuka Master Data → Peserta.<br>2. Sistem menampilkan daftar peserta.<br>3. Untuk menambah, Admin mengisi nomor induk, nama, jenis kelamin, batch, dan email pada satu atau beberapa baris, lalu menyimpan. Sistem membuat akun dengan password awal sama dengan nomor induk.<br>4. Untuk mengimpor, Admin mengunggah berkas Excel.<br>5. Untuk mengubah atau menghapus, Admin memilih baris peserta.<br>6. Untuk mengekspor, Admin menekan tombol ekspor dan sistem mengirim berkas `.xlsx`. |

**Tabel 4.6 Skenario *Use Case* Kelola User**

| Komponen | Uraian |
|---|---|
| Nama | Kelola User |
| Aktor | Admin |
| Deskripsi | Admin mengelola akun penguji |
| Prakondisi | Admin sudah login |
| Pascakondisi | Data User tersimpan, berubah, terhapus, atau terunduh |
| Skenario | 1. Admin membuka Master Data → User.<br>2. Sistem menampilkan daftar User.<br>3. Admin menambah, mengubah, menghapus, mengimpor, atau mengekspor data User.<br>4. Sistem menyimpan perubahan dan menampilkan pesan. |

**Tabel 4.7 Skenario *Use Case* Kelola Batch**

| Komponen | Uraian |
|---|---|
| Nama | Kelola Batch |
| Aktor | Admin |
| Deskripsi | Admin mengelola batch peserta dan statusnya |
| Prakondisi | Admin sudah login |
| Pascakondisi | Batch tersimpan; hanya batch aktif yang muncul pada formulir registrasi |
| Skenario | 1. Admin membuka menu Batch.<br>2. Sistem menampilkan daftar batch beserta statusnya.<br>3. Admin menambah, mengubah nama, atau menghapus batch.<br>4. Admin menekan tombol status. Batch aktif menjadi nonaktif. Bila batch nonaktif diaktifkan, sistem menonaktifkan semua batch lain. |

**Tabel 4.8 Skenario *Use Case* Kelola Psikotes**

| Komponen | Uraian |
|---|---|
| Nama | Kelola Psikotes |
| Aktor | Admin |
| Deskripsi | Admin mengelola nama psikotes (tabel `mapel`) |
| Prakondisi | Admin sudah login |
| Pascakondisi | Data psikotes tersimpan, berubah, atau terhapus |
| Skenario | 1. Admin membuka menu Psikotes.<br>2. Sistem menampilkan daftar psikotes.<br>3. Admin menambah, mengubah, atau menghapus psikotes. |

**Tabel 4.9 Skenario *Use Case* Kelola Relasi User–Batch–Psikotes**

| Komponen | Uraian |
|---|---|
| Nama | Kelola Relasi User–Batch–Psikotes |
| Aktor | Admin |
| Deskripsi | Admin menentukan batch dan psikotes yang dapat dipilih seorang User saat membuat tes |
| Prakondisi | Admin sudah login; User, batch, dan psikotes sudah ada |
| Pascakondisi | Tabel `gurukelas` dan `gurumapel` diperbarui |
| Skenario | 1. Admin membuka menu Relasi dan memilih User.<br>2. Sistem menampilkan daftar batch dan psikotes.<br>3. Admin mencentang atau menghapus centang.<br>4. Sistem menambah atau menghapus relasi. |

**Tabel 4.10 Skenario *Use Case* Kelola Tes per Part**

| Komponen | Uraian |
|---|---|
| Nama | Kelola Tes per Part |
| Aktor | User |
| Deskripsi | User menyusun satu part tes beserta butir soalnya |
| Prakondisi | User sudah login; relasi User dengan batch dan psikotes sudah ada |
| Pascakondisi | Data `ujian` dan butir soal tersimpan |
| Skenario | 1. User membuka menu Tes dan memilih jenis tes.<br>2. Sistem menampilkan formulir.<br>3. User mengisi nama part, batch, psikotes, durasi (jam dan menit), dan opsi acak.<br>4. User mengisi butir soal. Pilihan ganda: soal dan enam opsi gambar beserta kunci. Visual: enam opsi dan dua kunci. Isian: soal, jenis kunci (teks/angka), dan daftar kunci bernilai. Kuesioner: pernyataan, jenis jawaban, dan arah butir.<br>5. Untuk pilihan ganda, User dapat mengimpor soal dari Excel.<br>6. Sistem menyimpan data dan menampilkan daftar tes. |

**Tabel 4.11 Skenario *Use Case* Kelola Instruksi dan Simulasi**

| Komponen | Uraian |
|---|---|
| Nama | Kelola Instruksi dan Simulasi |
| Aktor | User |
| Deskripsi | User menyusun instruksi dan contoh soal untuk satu part |
| Prakondisi | Part tes sudah ada |
| Pascakondisi | Data `intruksi_ujians` dan tabel simulasi tersimpan |
| Skenario | 1. User membuka detail part.<br>2. User menambah instruksi (label, urutan, teks).<br>3. User menambah contoh soal, baik dengan mengisi soal baru maupun menyalin soal yang ada.<br>4. Sistem menyimpan data. Instruksi dan contoh soal tampil kepada peserta sebelum part dimulai. |

**Tabel 4.12 Skenario *Use Case* Kelola Merge Tes**

| Komponen | Uraian |
|---|---|
| Nama | Kelola Merge Tes |
| Aktor | User |
| Deskripsi | User menggabungkan beberapa part menjadi satu paket tes berurutan untuk satu batch |
| Prakondisi | Part tes sudah ada |
| Pascakondisi | Data `merge_ujian` dan `relasi_ujian_merge` tersimpan; paket tampil pada dashboard peserta batch tersebut |
| Skenario | 1. User membuka menu Merge Tes.<br>2. Sistem menampilkan daftar paket.<br>3. User menekan tambah dan memilih batch pada jendela "Pilih Kelas".<br>4. Sistem menampilkan daftar part milik User.<br>5. User mengisi nama paket dan memilih part sesuai urutan.<br>6. Sistem menyimpan paket dengan kode acak 30 karakter, lalu halaman mengirim urutan part ke `POST /api/guru/merge_ujian/relasi_merge_ujian`. |

**Tabel 4.13 Skenario *Use Case* Reset Tes Peserta**

| Komponen | Uraian |
|---|---|
| Nama | Reset Tes Peserta |
| Aktor | User |
| Deskripsi | User menghapus jawaban dan catatan waktu suatu part agar dapat dikerjakan ulang. Tersedia dua rute: reset per peserta (`/guru/ujian_reset/{kode}/{siswa_id}`) dan reset semua peserta pada satu part (`/guru/ujian_reset/{kode}`) |
| Prakondisi | Peserta sudah mengerjakan part tersebut |
| Pascakondisi | Jawaban part terhapus dan waktu dikosongkan. **Pada pengujian rute reset per peserta, pascakondisi ini tidak tercapai (HTTP 500, BB-30, T-04)** |
| Skenario | 1. User membuka detail tes (tombol reset tersedia pada halaman detail tes visual dan isian untuk semua peserta; tombol reset per peserta pada tampilan dinonaktifkan dengan komentar, tetapi rutenya tetap aktif).<br>2. User menekan tombol reset.<br>3. Sistem mengosongkan waktu part lalu menghapus jawaban. Kedua rute mengisi `selesai = null`, sehingga rute reset semua peserta diperkirakan gagal dengan cara yang sama. Rute ini belum diuji. |

**Tabel 4.14 Skenario *Use Case* Lihat Laporan Hasil Tes**

| Komponen | Uraian |
|---|---|
| Nama | Lihat Laporan Hasil Tes |
| Aktor | User |
| Deskripsi | User melihat hasil tes peserta per batch |
| Prakondisi | User sudah login; peserta sudah mengerjakan tes |
| Pascakondisi | Laporan tampil; nilai per butir tersimpan di basis data |
| Skenario | 1. User membuka menu Laporan.<br>2. Halaman memanggil `GET /api/laporan/batch` dan `GET /api/laporan/siswa`.<br>3. Untuk setiap peserta, halaman memanggil `GET /api/laporan/siswa/{id}/semua-nilai`.<br>4. Sistem menilai jawaban dan mengembalikan skor.<br>5. Halaman menampilkan tabel laporan.<br>6. User membuka jendela "Hasil Tes" untuk melihat rincian dan grafik, lalu dapat mencetak PDF.<br>7. User dapat mengunduh tabel sebagai berkas Excel. |

**Tabel 4.15 Skenario *Use Case* Registrasi Akun**

| Komponen | Uraian |
|---|---|
| Nama | Registrasi Akun |
| Aktor | Peserta (web) |
| Deskripsi | Calon peserta membuat akun melalui web |
| Prakondisi | Ada minimal satu batch aktif |
| Pascakondisi | Akun peserta tersimpan dengan password ter-*hash* |
| Skenario | 1. Calon peserta membuka `/register`.<br>2. Sistem menampilkan formulir dan daftar batch aktif.<br>3. Calon peserta mengisi formulir dan mengirimnya.<br>4. Bila data tidak valid, sistem kembali ke formulir dengan pesan di bawah isian.<br>5. Bila valid, sistem menyimpan akun dan mengarahkan ke `/login`. |

**Tabel 4.16 Skenario *Use Case* Mengerjakan Tes Berwaktu**

| Komponen | Uraian |
|---|---|
| Nama | Mengerjakan Tes Berwaktu |
| Aktor | Peserta (web) |
| Deskripsi | Peserta mengerjakan part-part dalam paket secara berurutan |
| Prakondisi | Peserta sudah login; ada paket tes untuk batch peserta |
| Pascakondisi | Jawaban tersimpan; `waktu_ujian.selesai = 1` untuk part yang dikerjakan |
| Skenario | 1. Peserta membuka dashboard. Sistem menyiapkan baris `waktu_ujian` untuk setiap part.<br>2. Peserta menekan "Kerjakan".<br>3. Sistem menampilkan instruksi dan contoh soal part pertama yang belum selesai.<br>4. Peserta membuka lembar soal. Sistem membuat lembar jawaban (diacak bila `acak = 1`) dan menetapkan waktu berakhir.<br>5. Peserta menjawab, menandai ragu-ragu, dan berpindah soal.<br>6. Ketika peserta menekan "Next" pada soal terakhir atau waktu habis, sistem menyimpan jawaban dan menandai part selesai.<br>7. Langkah 3–6 berulang sampai semua part selesai, lalu sistem menampilkan halaman ucapan terima kasih. |

**Tabel 4.17 Skenario *Use Case* Kelola Profil**

| Komponen | Uraian |
|---|---|
| Nama | Kelola Profil |
| Aktor | Admin, User, Peserta |
| Deskripsi | Pengguna mengubah data profil dan password |
| Prakondisi | Pengguna sudah login |
| Pascakondisi | Data profil atau password tersimpan |
| Skenario | 1. Aktor membuka menu Profile.<br>2. Sistem menampilkan data profil.<br>3. Aktor mengubah nama dan foto profil, atau mengubah password.<br>4. Sistem memvalidasi dan menyimpan perubahan. |

**Tabel 4.18 Skenario *Use Case* Registrasi lewat REST API**

| Komponen | Uraian |
|---|---|
| Nama | Registrasi lewat REST API |
| Aktor | Peserta (aplikasi Android) |
| Deskripsi | Calon peserta membuat akun dari aplikasi Android |
| Prakondisi | Ponsel terhubung ke server; ada minimal satu batch aktif |
| Pascakondisi | Akun peserta tersimpan di basis data server |
| Skenario | 1. Calon peserta menekan "Daftar" pada halaman masuk.<br>2. Aplikasi memanggil `GET /api/kelas` dan menampilkan batch aktif.<br>3. Calon peserta mengisi formulir dan menekan tombol daftar.<br>4. Aplikasi mengirim `POST /api/register` dalam format JSON.<br>5. Bila server mengembalikan 422, aplikasi menampilkan pesan validasi pertama dari server.<br>6. Bila server mengembalikan 201, aplikasi menampilkan dialog "Registrasi Berhasil". |

**Tabel 4.19 Skenario *Use Case* Simulasi Ujian dan Riwayat (Dalam Pengembangan)**

| Komponen | Uraian |
|---|---|
| Nama | Simulasi Ujian dan Riwayat |
| Aktor | Peserta (aplikasi Android) |
| Deskripsi | Peserta mengerjakan ujian contoh dan melihat hasil serta riwayat. **Semua data berasal dari data contoh di perangkat, belum dari server** |
| Prakondisi | Peserta login dengan akun contoh yang tertanam di aplikasi |
| Pascakondisi | Hasil ujian tersimpan di memori aplikasi selama aplikasi berjalan |
| Skenario | 1. Peserta membuka beranda dan memilih mulai ujian.<br>2. Aplikasi menampilkan petunjuk. Peserta mencentang persetujuan.<br>3. Aplikasi menampilkan soal (120 soal contoh, 90 menit) beserta sisa waktu.<br>4. Peserta menjawab, menandai ragu-ragu, dan membuka daftar soal.<br>5. Peserta menekan "Selesaikan" dan mengonfirmasi, atau waktu habis.<br>6. Aplikasi menghitung skor `round(benar / jumlah soal × 100)` dan menampilkan hasil.<br>7. Peserta membuka riwayat. |

### 4.2.2 *Activity Diagram*

*Activity diagram* disusun untuk lima proses utama.

1. **Login** (Gambar 4.2). Menggambarkan pencarian akun pada tiga tabel, pemeriksaan status aktif, pemeriksaan password, dan pengalihan sesuai peran.
2. **Registrasi peserta** (Gambar 4.3). Menggambarkan jalur web dan jalur Android yang memakai layanan registrasi yang sama (`RegistrasiSiswaService`).
3. **Pengelolaan tes dan merge tes** (Gambar 4.4). Menggambarkan penyusunan part, instruksi, contoh soal, dan paket.
4. **Pelaksanaan tes** (Gambar 4.5). Menggambarkan pembuatan catatan waktu di dashboard, instruksi, lembar soal, timer, dan perpindahan antar-part.
5. **Laporan hasil tes** (Gambar 4.6). Menggambarkan pemanggilan API, penilaian, dan penyajian laporan.

![Gambar 4.2](diagram/png/g4_2_activity_login.png)

**Gambar 4.2 *Activity Diagram* Login**
Sumber: diolah penyusun dari `AuthController@login`. Berkas sumber: `diagram/src/g4_2_activity_login.svg`.

Diagram ini memisahkan tindakan pengguna dan proses sistem. Sistem mencari email pada tabel `admins`, `guru`, lalu `siswa`, kemudian memeriksa tiga kondisi berurutan: akun ditemukan, akun aktif (hanya untuk User dan Peserta), dan password cocok. Kegagalan pada salah satu kondisi menghasilkan pesan kesalahan dan mengembalikan pengguna ke halaman login. Bila ketiga kondisi terpenuhi, sistem menyimpan *session* berisi `id`, `email`, dan `role`, lalu mengarahkan pengguna ke dashboard sesuai perannya.

![Gambar 4.3](diagram/png/g4_3_activity_registrasi.png)

**Gambar 4.3 *Activity Diagram* Registrasi Peserta (Web dan Android)**
Sumber: diolah penyusun dari `AuthController@register_`, `RegistrasiApiController`, dan `RegistrasiSiswaService`. Berkas sumber: `diagram/src/g4_3_activity_registrasi.svg`.

Jalur web dan jalur Android digambar dalam satu diagram karena keduanya memakai aturan validasi dan layanan penyimpanan yang sama, yaitu `RegistrasiSiswaService`. Simpul keputusan pertama menunjukkan validasi isian. Bila gagal, calon peserta memperbaiki isian dan mengirim ulang. Simpul keputusan kedua menunjukkan pengaturan `REGISTRATION_EMAIL_VERIFICATION` yang menentukan apakah akun langsung aktif atau menunggu aktivasi melalui email.

![Gambar 4.4](diagram/png/g4_4_activity_kelola_merge_tes.png)

**Gambar 4.4 *Activity Diagram* Pengelolaan Tes dan Merge Tes**
Sumber: diolah penyusun dari `UjianGuruController` dan `MergeUjianController`. Berkas sumber: `diagram/src/g4_4_activity_kelola_merge_tes.svg`.

Diagram ini menunjukkan alur bergantian antara User dan sistem. User menyusun part, instruksi, dan contoh soal, dan setiap langkah disimpan ke tabel yang berbeda. Paket *merge tes* disimpan dalam dua langkah: data paket disimpan ke `merge_ujian`, lalu halaman mengirim urutan part ke `POST /api/guru/merge_ujian/relasi_merge_ujian` untuk disimpan ke `relasi_ujian_merge`.

![Gambar 4.5](diagram/png/g4_5_activity_pelaksanaan_tes.png)

**Gambar 4.5 *Activity Diagram* Pelaksanaan Tes oleh Peserta**
Sumber: diolah penyusun dari `SiswaController@index`, `UjianSiswaController`, dan `UjianServiceController`. Berkas sumber: `diagram/src/g4_5_activity_pelaksanaan_tes.svg`.

Diagram ini memuat dua perulangan. Perulangan pertama terjadi di dalam satu part: peserta menjawab soal sampai menekan Next pada soal terakhir atau sampai waktu habis. Perulangan kedua terjadi antar-part: setelah satu part selesai, sistem memeriksa apakah masih ada part yang belum selesai, lalu mengulang dari pemeriksaan instruksi. Waktu berakhir ditetapkan sekali, saat lembar soal pertama kali dibuka, sehingga memuat ulang halaman tidak menambah waktu.

![Gambar 4.6](diagram/png/g4_6_activity_laporan.png)

**Gambar 4.6 *Activity Diagram* Laporan Hasil Tes**
Sumber: diolah penyusun dari `LaporanController`, `laporan_ujian_siswa.blade.php`, dan `LaporanApiController`. Berkas sumber: `diagram/src/g4_6_activity_laporan.svg`.

Penilaian tidak dijalankan saat peserta selesai mengerjakan tes, tetapi saat User membuka laporan. Untuk setiap peserta, halaman memanggil `GET /api/laporan/siswa/{id}/semua-nilai`, dan sistem menilai jawaban yang belum dinilai. Setelah tabel tampil, User dapat membuka rincian peserta, mencetak PDF, dan mengunduh Excel. Simpul *merge* menyatukan kembali cabang-cabang tersebut sebelum aktivitas berakhir.

### 4.2.3 *Sequence Diagram*

*Sequence diagram* menggambarkan urutan pesan antara aktor, antarmuka, *controller*, layanan, dan basis data untuk empat proses.

![Gambar 4.7](diagram/png/g4_7_sequence_login.png)

**Gambar 4.7 *Sequence Diagram* Login**
Sumber: diolah penyusun dari `AuthController@login`. Berkas sumber: `diagram/src/g4_7_sequence_login.mmd`.

Pesan dari formulir login dikirim ke `AuthController` dengan token CSRF. *Controller* mencari akun pada basis data, lalu fragmen `alt` membagi respons menjadi dua kemungkinan: *session* disimpan dan pengguna dialihkan ke dashboard, atau pengguna dikembalikan ke halaman login dengan pesan kesalahan.

![Gambar 4.8](diagram/png/g4_8_sequence_registrasi_api.png)

**Gambar 4.8 *Sequence Diagram* Registrasi melalui Aplikasi Android**
Sumber: diolah penyusun dari `register_screen.dart`, `registration_repository.dart`, dan `RegistrasiApiController`. Berkas sumber: `diagram/src/g4_8_sequence_registrasi_api.mmd`.

Aplikasi Android berkomunikasi dengan server hanya melalui dua *endpoint*, yaitu `GET /api/kelas` dan `POST /api/register`. Fragmen `alt` menunjukkan bahwa kegagalan validasi dikembalikan sebagai HTTP 422, sedangkan registrasi yang berhasil dikembalikan sebagai HTTP 201. Penyimpanan data dilakukan oleh `RegistrasiSiswaService`, yang juga dipakai oleh registrasi web.

![Gambar 4.9](diagram/png/g4_9_sequence_pelaksanaan_tes.png)

**Gambar 4.9 *Sequence Diagram* Pelaksanaan Tes Pilihan Ganda**
Sumber: diolah penyusun dari `UjianSiswaController` dan `UjianServiceController`. Berkas sumber: `diagram/src/g4_9_sequence_pelaksanaan_tes.mmd`.

Diagram ini menunjukkan pelaksanaan satu part pilihan ganda. Lembar jawaban dibuat oleh `UjianServiceController` saat soal pertama kali dibuka. Halaman kemudian mengirim waktu mulai, dan server menyimpan waktu berakhir bila nilainya masih kosong. Fragmen `loop` menggambarkan penyimpanan setiap jawaban melalui AJAX, sedangkan fragmen `alt` menggambarkan pengiriman part ketika peserta menekan Next pada soal terakhir atau ketika waktu habis.

![Gambar 4.10](diagram/png/g4_10_sequence_laporan.png)

**Gambar 4.10 *Sequence Diagram* Penilaian dan Laporan**
Sumber: diolah penyusun dari `LaporanApiController@semuaNilai`. Berkas sumber: `diagram/src/g4_10_sequence_laporan.mmd`.

Fragmen `loop` menunjukkan bahwa halaman laporan memanggil API satu kali untuk setiap peserta. Di dalam setiap pemanggilan, `LaporanApiController` menilai jawaban per jenis part, menyimpan nilai butir, lalu mencari skor IQ pada tabel norma dan kualifikasinya. Pada diagram juga terlihat bahwa permintaan GET laporan menulis ke basis data (temuan T-12).

### 4.2.4 *Class Diagram*

Gambar 4.11 menunjukkan kelas inti yang menjalankan alur registrasi, pelaksanaan tes, dan penilaian, beserta operasinya. Kelas *controller* dan *service* digambarkan dengan operasi publik (+) dan privat (−) sesuai kode. Kelas model digambarkan dengan atribut yang dipakai dalam alur tersebut. Struktur seluruh tabel disajikan pada ERD (Gambar 4.12–4.14) dan Tabel 4.20–4.51.

![Gambar 4.11](diagram/png/g4_11_class_diagram.png)

**Gambar 4.11 *Class Diagram* Model Utama**
Sumber: diolah penyusun dari `app/Http/Controllers`, `app/Services`, dan `app/Models`. Berkas sumber: `diagram/src/g4_11_class_diagram.mmd`.

Garis putus-putus berpanah menyatakan ketergantungan (*dependency*), yaitu kelas yang memakai kelas lain. Misalnya, `AuthController` dan `RegistrasiApiController` sama-sama memakai `RegistrasiSiswaService`, sehingga aturan registrasi web dan Android hanya ditulis satu kali. Garis penuh dengan multiplisitas "1" dan "\*" menyatakan asosiasi antarmodel. Operasi `calcTScore` pada `LaporanApiController` adalah operasi yang mencari skor IQ pada `SkorKalender` dan kualifikasinya pada `KlasifikasiIq`.

## 4.3 Rancangan Basis Data

### 4.3.1 *Entity Relationship Diagram*

Basis data terdiri atas 55 tabel. Tabel yang terlibat dalam alur psikotes digambarkan dalam tiga bagian ERD agar tetap terbaca: pengguna, batch, dan paket tes (Gambar 4.12); butir soal dan lembar jawaban (Gambar 4.13); serta skala kepribadian dan norma IQ (Gambar 4.14). Setiap entitas memuat kunci utama (PK), kolom unik yang menjadi rujukan (UK), dan kolom relasi (FK). Garis putus-putus menandai relasi logis tanpa *foreign key* fisik (temuan T-07), dengan notasi *crow's foot* untuk kardinalitas satu ke banyak.

![Gambar 4.12](diagram/png/g4_12_erd_pengguna_paket.png)

**Gambar 4.12 *Entity Relationship Diagram* Bagian 1: Pengguna, Batch, dan Paket Tes**
Sumber: diolah penyusun dari `database/migrations` dan skema basis data uji. Berkas sumber: `diagram/src/g4_12_erd_pengguna_paket.mmd`.

Bagian 1 berpusat pada entitas KELAS (batch) dan UJIAN (part tes). Seorang peserta (SISWA) tergabung dalam satu batch. Paket tes (MERGE_UJIAN) dibuat untuk satu batch dan berisi beberapa part melalui RELASI_UJIAN_MERGE. Relasi ini memakai kolom `kode`, bukan `id`. WAKTU_UJIAN mencatat waktu dan status selesai setiap part untuk setiap peserta.

![Gambar 4.13](diagram/png/g4_13_erd_soal_jawaban.png)

**Gambar 4.13 *Entity Relationship Diagram* Bagian 2: Butir Soal dan Lembar Jawaban**
Sumber: diolah penyusun dari `database/migrations` dan skema basis data uji. Berkas sumber: `diagram/src/g4_13_erd_soal_jawaban.mmd`.

Bagian 2 menunjukkan bahwa setiap jenis part memiliki tabel butir sendiri (DETAIL_UJIAN, DETAIL_VISUAL, DETAIL_ESSAY, dan DETAIL_KUISONER) dan tabel lembar jawaban sendiri (PG_SISWA, VISUAL_SISWA, ESSAY_SISWA, dan KUESIONER_SISWA). Setiap baris lembar jawaban merujuk ke satu peserta dan satu butir. Kunci isian disimpan terpisah di JAWABAN_ESSAYS karena satu butir dapat memiliki beberapa kunci bernilai berbeda.

![Gambar 4.14](diagram/png/g4_14_erd_skala_norma.png)

**Gambar 4.14 *Entity Relationship Diagram* Bagian 3: Skala Kepribadian dan Norma IQ**
Sumber: diolah penyusun dari `database/migrations` dan skema basis data uji. Berkas sumber: `diagram/src/g4_14_erd_skala_norma.mmd`.

Bagian 3 menunjukkan pemetaan butir kuesioner ke *facet* (DETAIL_KUISONER_FACETS), *facet* ke domain (DOMAIN_FACETS), dan butir ke skala (DETAIL_KUISONER_SEKALAS). SKOR_KALENDERS dan KLASIFIKASI_IQS tidak berelasi dengan tabel lain. Keduanya dibaca berdasarkan nilai, yaitu skor mentah dan usia untuk mencari IQ, lalu IQ untuk mencari kualifikasi.

### 4.3.2 Struktur Tabel

Struktur tabel diambil dari skema basis data uji hasil menjalankan seluruh migrasi. Setiap tabel juga memiliki kolom `created_at` dan `updated_at` (`timestamp`, boleh kosong) yang tidak dicantumkan ulang. Tabel soal simulasi (`simulai_ujan_pg`, `simulasi_ujian_visual`, `simulasi_ujian_essays`) strukturnya serupa dengan tabel soal dan tidak dicantumkan.

**Tabel 4.20 Struktur Tabel `admins` (Akun Admin)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `nama_admin` | `varchar(255)` | Nama admin |
| 3 | `email` | `varchar(255)` | Email login (unik) |
| 4 | `password` | `varchar(255)` | Password ter-hash bcrypt |
| 5 | `avatar` | `varchar(255)` | Nama berkas foto profil |
| 6 | `role` | `int` | Peran, bernilai 1 |
| 7 | `is_active` | `tinyint(1)` | Status akun |

**Tabel 4.21 Struktur Tabel `guru` (Akun User (penguji))**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `nama_guru` | `varchar(255)` | Nama User |
| 3 | `gender` | `varchar(255)` | Jenis kelamin |
| 4 | `email` | `varchar(255)` | Email login (unik) |
| 5 | `password` | `varchar(255)` | Password ter-hash bcrypt |
| 6 | `avatar` | `varchar(255)` | Nama berkas foto profil |
| 7 | `role` | `int` | Peran, bernilai 2 |
| 8 | `is_active` | `tinyint(1)` | Status akun |

**Tabel 4.22 Struktur Tabel `siswa` (Akun Peserta)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `nis` | `varchar(255)` | Nomor induk peserta; kosong untuk peserta hasil registrasi mandiri (unik, boleh kosong) |
| 3 | `nama_siswa` | `varchar(255)` | Nama peserta |
| 4 | `gender` | `varchar(255)` | Jenis kelamin |
| 5 | `kelas_id` | `bigint unsigned` | Batch peserta (relasi logis ke kelas.id) |
| 6 | `email` | `varchar(255)` | Email login (unik) |
| 7 | `password` | `varchar(255)` | Password ter-hash bcrypt |
| 8 | `avatar` | `varchar(255)` | Nama berkas foto profil |
| 9 | `role` | `int` | Peran, bernilai 3 |
| 10 | `is_active` | `tinyint(1)` | Status akun |
| 11 | `tempat_lahir` | `varchar(255)` | Tempat lahir (boleh kosong) |
| 12 | `tanggal_lahir` | `varchar(20)` | Tanggal lahir (teks), dipakai menghitung usia (boleh kosong) |

**Tabel 4.23 Struktur Tabel `kelas` (Batch peserta)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `nama_kelas` | `varchar(255)` | Nama batch |
| 3 | `status` | `enum('aktif','nonaktif')` | aktif atau nonaktif (bawaan `aktif`) |

**Tabel 4.24 Struktur Tabel `mapel` (Psikotes)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `nama_mapel` | `varchar(255)` | Nama psikotes |

**Tabel 4.25 Struktur Tabel `gurukelas` (Relasi User–batch)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `guru_id` | `bigint unsigned` | Relasi logis ke guru.id |
| 3 | `kelas_id` | `bigint unsigned` | Relasi logis ke kelas.id |

**Tabel 4.26 Struktur Tabel `gurumapel` (Relasi User–psikotes)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `guru_id` | `bigint unsigned` | Relasi logis ke guru.id |
| 3 | `mapel_id` | `bigint unsigned` | Relasi logis ke mapel.id |

**Tabel 4.27 Struktur Tabel `ujian` (Part tes)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `kode` | `varchar(255)` | Kode part (dipakai sebagai penghubung ke butir soal dan jawaban) |
| 3 | `nama` | `varchar(255)` | Nama part |
| 4 | `jenis` | `int` | 0 pilihan ganda, 1 isian, 2 kuesioner, 3 visual |
| 5 | `guru_id` | `bigint unsigned` | Pembuat (relasi logis ke guru.id) |
| 6 | `kelas_id` | `bigint unsigned` | Batch (relasi logis) |
| 7 | `mapel_id` | `bigint unsigned` | Psikotes (relasi logis) |
| 8 | `nilai_tambahan` | `int` | Nilai tambahan per part (boleh kosong) |
| 9 | `jam` | `int` | Durasi (jam) |
| 10 | `menit` | `int` | Durasi (menit) |
| 11 | `acak` | `int` | 1 bila urutan soal diacak (boleh kosong) |

**Tabel 4.28 Struktur Tabel `merge_ujian` (Paket tes (merge tes))**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `kode` | `varchar(255)` | Kode paket (acak 30 karakter) |
| 3 | `nama` | `varchar(255)` | Nama paket |
| 4 | `jenis` | `int` | Jenis paket (diisi 3) |
| 5 | `kelas_id` | `int` | Batch sasaran |
| 6 | `jam` | `int` | Tidak dipakai (0) (boleh kosong) |
| 7 | `menit` | `int` | Tidak dipakai (0) (boleh kosong) |
| 8 | `acak` | `int` | Tidak dipakai (0) (boleh kosong) |

**Tabel 4.29 Struktur Tabel `relasi_ujian_merge` (Isi dan urutan part dalam paket)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `kode_ujian` | `varchar(255)` | Relasi logis ke ujian.kode |
| 3 | `kode_merge_ujian` | `varchar(255)` | Relasi logis ke merge_ujian.kode |
| 4 | `banner` | `varchar(255)` | Gambar banner (opsional) (boleh kosong) |
| 5 | `instruksi_ujian` | `varchar(255)` | Instruksi tambahan (opsional) (boleh kosong) |
| 6 | `urutan` | `int` | Urutan part dalam paket (boleh kosong) |

**Tabel 4.30 Struktur Tabel `intruksi_ujians` (Instruksi per part)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `kode` | `varchar(255)` | Relasi logis ke ujian.kode |
| 3 | `label` | `varchar(255)` | Judul instruksi |
| 4 | `urutan` | `varchar(255)` | Urutan tampil (boleh kosong) |
| 5 | `intruksi` | `text` | Isi instruksi |

**Tabel 4.31 Struktur Tabel `detail_ujian` (Butir soal pilihan ganda)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `kode` | `varchar(255)` | Relasi logis ke ujian.kode |
| 3 | `soal` | `longtext` | Isi soal (HTML/gambar) |
| 4 | `pg_1` … `pg_6` | `varchar(255)` | Label opsi A–F |
| 5 | `file_pg_1` … `file_pg_6` | `varchar(255)` | Berkas gambar opsi (boleh kosong) |
| 6 | `jawaban` | `varchar(255)` | Kunci jawaban |

**Tabel 4.32 Struktur Tabel `detail_visual` (Butir soal visual dua jawaban)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `kode` | `varchar(255)` | Relasi logis ke ujian.kode |
| 3 | `soal` | `longtext` | Isi soal |
| 4 | `pg_1` … `pg_6` | `varchar(255)` | Label opsi A–F |
| 5 | `file_pg_1` … `file_pg_6` | `varchar(255)` | Berkas gambar opsi (boleh kosong) |
| 6 | `jawaban_1` | `varchar(255)` | Kunci pertama |
| 7 | `jawaban_2` | `varchar(255)` | Kunci kedua |

**Tabel 4.33 Struktur Tabel `detail_essay` (Butir soal isian)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `kode` | `varchar(255)` | Relasi logis ke ujian.kode |
| 3 | `soal` | `longtext` | Isi soal |
| 4 | `type_kunci_jawaban` | `varchar(255)` | text atau number (boleh kosong) |

**Tabel 4.34 Struktur Tabel `jawaban_essays` (Kunci jawaban isian beserta nilainya)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `detail_essay_id` | `bigint unsigned` | Relasi logis ke detail_essay.id |
| 3 | `jawaban` | `varchar(255)` | Teks kunci (boleh kosong) |
| 4 | `nilai` | `varchar(255)` | Nilai kunci (misalnya 2, 1, 0) (boleh kosong) |

**Tabel 4.35 Struktur Tabel `detail_kuisoner` (Butir kuesioner)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `kode` | `varchar(255)` | Relasi logis ke ujian.kode |
| 3 | `item` | `varchar(255)` | Arah butir (pos, neg, positif, negatif) atau kode skala (boleh kosong) |
| 4 | `jawaban` | `varchar(255)` | Kunci B/S (Part 5.3) (boleh kosong) |
| 5 | `jenis_jawaban_kuesioner_id` | `bigint unsigned` | Jenis pilihan jawaban |
| 6 | `soal` | `longtext` | Pernyataan |

**Tabel 4.36 Struktur Tabel `jenis_jawaban_kuesioner` (Jenis pilihan jawaban kuesioner)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `kode` | `varchar(255)` | Kode jenis |
| 3 | `nama_kuesioner` | `varchar(255)` | Nama jenis (misalnya Likert 5 atau B/S) |

**Tabel 4.37 Struktur Tabel `detail_jawaban_kuesioner` (Pilihan jawaban per jenis)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `kode` | `varchar(255)` | Kode pilihan (STS, TS, N, S, SS, B, S) |
| 3 | `jenis_jawaban_kuesioner_id` | `bigint unsigned` | Relasi logis ke jenis_jawaban_kuesioner.id |
| 4 | `pilihan_kuesioner` | `varchar(255)` | Teks pilihan |

**Tabel 4.38 Struktur Tabel `pg_siswa` (Lembar jawaban pilihan ganda peserta)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `detail_ujian_id` | `bigint unsigned` | Relasi logis ke detail_ujian.id |
| 3 | `kode` | `varchar(255)` | Kode part |
| 4 | `siswa_id` | `bigint unsigned` | Relasi logis ke siswa.id |
| 5 | `jawaban` | `varchar(255)` | Jawaban peserta (boleh kosong) |
| 6 | `benar` | `tinyint(1)` | 1 bila sama dengan kunci (peka huruf besar/kecil) (boleh kosong) |
| 7 | `ragu` | `tinyint(1)` | Penanda ragu-ragu (boleh kosong) |
| 8 | `nilai` | `varchar(255)` | Nilai butir hasil penilaian (boleh kosong) |

**Tabel 4.39 Struktur Tabel `visual_siswa` (Lembar jawaban visual peserta)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `siswa_id` | `bigint unsigned` | Relasi logis ke siswa.id |
| 3 | `detail_visual_id` | `bigint unsigned` | Relasi logis ke detail_visual.id |
| 4 | `kode` | `varchar(255)` | Kode part |
| 5 | `nilai` | `varchar(255)` | Nilai butir (boleh kosong) |
| 6 | `jawaban_1` | `varchar(255)` | Jawaban pertama (boleh kosong) |
| 7 | `jawaban_2` | `varchar(255)` | Jawaban kedua (boleh kosong) |

**Tabel 4.40 Struktur Tabel `essay_siswa` (Lembar jawaban isian peserta)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `detail_ujian_id` | `bigint unsigned` | Relasi logis ke detail_essay.id |
| 3 | `kode` | `varchar(255)` | Kode part |
| 4 | `siswa_id` | `bigint unsigned` | Relasi logis ke siswa.id |
| 5 | `jawaban` | `longtext` | Jawaban peserta (boleh kosong) |
| 6 | `ragu` | `tinyint(1)` | Penanda ragu-ragu (boleh kosong) |
| 7 | `nilai` | `int` | Nilai butir (boleh kosong) |

**Tabel 4.41 Struktur Tabel `kuesioner_siswa` (Lembar jawaban kuesioner peserta)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `siswa_id` | `bigint unsigned` | Relasi logis ke siswa.id |
| 3 | `kode` | `varchar(255)` | Kode part (boleh kosong) |
| 4 | `detail_kuisoner` | `varchar(255)` | Relasi logis ke detail_kuisoner.id (boleh kosong) |
| 5 | `nilai` | `varchar(255)` | Nilai butir (boleh kosong) |
| 6 | `jenis_jawaban_kuesioner_id` | `bigint unsigned` | Jenis pilihan jawaban (boleh kosong) |
| 7 | `detail_jawaban_kuesioner_id` | `bigint unsigned` | Pilihan jawaban peserta (boleh kosong) |

**Tabel 4.42 Struktur Tabel `waktu_ujian` (Catatan waktu per part per peserta)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `kode` | `varchar(255)` | Kode part |
| 3 | `siswa_id` | `bigint unsigned` | Relasi logis ke siswa.id |
| 4 | `waktu_mulai` | `varchar(255)` | Waktu mulai (teks, dari jam perangkat peserta) (boleh kosong) |
| 5 | `waktu_berakhir` | `varchar(255)` | Waktu berakhir = mulai + durasi (boleh kosong) |
| 6 | `selesai` | `tinyint` | 0 belum selesai, 1 selesai (tidak boleh kosong) (bawaan `0`) |

**Tabel 4.43 Struktur Tabel `domains` (Domain kepribadian)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `deskripsi` | `varchar(255)` | Nama domain (boleh kosong) |
| 3 | `kode` | `varchar(255)` | Kode domain (D1–D5) (boleh kosong) |

**Tabel 4.44 Struktur Tabel `facets` (Facet kepribadian)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `code` | `varchar(255)` | Kode facet, misalnya n1 (unik) |
| 3 | `deskripsi` | `varchar(255)` | Nama facet |

**Tabel 4.45 Struktur Tabel `domain_facets` (Relasi domain–facet)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `domain_id` | `int` | Relasi logis ke domains.id (boleh kosong) |
| 3 | `kode_facet` | `varchar(255)` | Relasi logis ke facets.code (boleh kosong) |

**Tabel 4.46 Struktur Tabel `detail_kuisoner_facets` (Relasi butir kuesioner–facet)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `detail_kuisoner_id` | `bigint unsigned` | Relasi logis ke detail_kuisoner.id |
| 3 | `kode_facet` | `varchar(255)` | Relasi logis ke facets.code |

**Tabel 4.47 Struktur Tabel `sekalas` (Skala kepribadian)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `sekala` | `varchar(255)` | Nama skala |
| 3 | `kode` | `varchar(255)` | Kode skala |
| 4 | `sekala_tinggi` | `text` | Deskripsi skor tinggi (tidak ditampilkan) |
| 5 | `sekala_rendah` | `text` | Deskripsi skor rendah (tidak ditampilkan) |

**Tabel 4.48 Struktur Tabel `detail_kuisoner_sekalas` (Relasi butir kuesioner–skala)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `detail_kuisoner_id` | `bigint unsigned` | Relasi logis ke detail_kuisoner.id |
| 3 | `kode_sekala` | `varchar(255)` | Relasi logis ke sekalas.kode |

**Tabel 4.49 Struktur Tabel `skor_kalenders` (Tabel norma IQ CFIT)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `total_raw_score` | `varchar(255)` | Skor mentah (teks; sebagian baris berisi '-') |
| 3 | `usia_dari_tahun` | `varchar(255)` | Batas bawah usia (tahun) |
| 4 | `usia_dari_bulan` | `varchar(255)` | Batas bawah usia (bulan) |
| 5 | `usia_sampai_tahun` | `varchar(255)` | Batas atas usia (tahun) |
| 6 | `usia_sampai_bulan` | `varchar(255)` | Batas atas usia (bulan) |
| 7 | `nilai` | `varchar(255)` | Skor IQ |

**Tabel 4.50 Struktur Tabel `klasifikasi_iqs` (Kategori kualifikasi IQ)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `iq_min` | `tinyint unsigned` | Batas bawah IQ |
| 3 | `iq_max` | `tinyint unsigned` | Batas atas IQ (kosong = tanpa batas) (boleh kosong) |
| 4 | `klasifikasi` | `varchar(255)` | Nama kualifikasi |

**Tabel 4.51 Struktur Tabel `tokens` (Token aktivasi akun dan pemulihan password)**

| No | *Field* | *Type* | Keterangan |
|---|---|---|---|
| 1 | `id` | `bigint unsigned` | Kunci utama (PK) |
| 2 | `token` | `varchar(255)` | Token acak (unik) |
| 3 | `email` | `varchar(255)` | Email pemilik (boleh kosong) |
| 4 | `key` | `varchar(255)` | Jenis token, misalnya aktivasi (boleh kosong) |
| 5 | `role` | `bigint unsigned` | Peran pemilik (boleh kosong) |
| 6 | `expires_at` | `timestamp` | Waktu kedaluwarsa (boleh kosong) |

### 4.3.3 Rancangan Algoritma Pelaksanaan Tes

Algoritma pelaksanaan tes ditunjukkan pada Gambar 4.15. Hal-hal penting dalam algoritma ini adalah sebagai berikut:

1. Part yang dikerjakan selalu part dengan urutan terkecil yang belum selesai. Peserta tidak dapat memilih part.
2. Lembar jawaban dibuat satu kali. Untuk part pilihan ganda, visual, dan kuesioner, bila `ujian.acak = 1`, urutan soal diacak saat lembar dibuat (fungsi `createOrRetrievePgSiswa`, `createOrRetrieveVisualSiswa`, dan `createOrRetrieveKuesionerSiswa` pada `UjianServiceController` baris 486, 522, dan 563), sehingga urutannya tetap ketika halaman dimuat ulang.
3. Waktu berakhir dihitung sebagai waktu mulai ditambah durasi part, dan hanya diisi bila masih kosong (`UjianServiceController::startUjian`, baris 403). Karena itu, memuat ulang halaman tidak mengatur ulang waktu (BB-36).
4. Peramban menghitung mundur setiap detik. Ketika waktu habis, peramban mengirim jawaban secara otomatis.

![Gambar 4.15](diagram/png/g4_15_flowchart_ujian.png)

**Gambar 4.15 *Flowchart* Alur Pelaksanaan Tes per Part**
Sumber: diolah penyusun dari `UjianSiswaController` dan `UjianServiceController`. Berkas sumber: `diagram/src/g4_15_flowchart_ujian.svg`.

**Tabel 4.52 Struktur Part Tes pada Aplikasi**

| Part | Jenis (`ujian.jenis`) | Butir dinilai | Bentuk jawaban | Durasi pada *seeder* |
|---|---|---|---|---|
| 1.1 | Pilihan ganda gambar (0) | 13 | Pilih 1 dari 6 gambar | 1 jam 30 menit |
| 1.2 | Visual (3) | 14 | Pilih 2 gambar | 1 jam 30 menit |
| 1.3 | Pilihan ganda gambar (0) | 13 | Pilih 1 dari 6 | 1 jam 30 menit |
| 1.4 | Pilihan ganda gambar (0) | 10 | Pilih 1 dari 6 | 1 jam 30 menit |
| 2 | Pilihan ganda gambar (0) | 26 | Pilih 1 | 1 jam 30 menit |
| 3 | Isian angka (1) | 17 | Angka | 1 jam 30 menit |
| 4 | Isian teks (1) | 18 | Kata atau frasa; kunci bernilai 2/1/0 | 1 jam 30 menit |
| 5.1 | Kuesioner Likert (2) | 240 | STS, TS, N, S, SS | 45 menit |
| 5.2 | Kuesioner Likert (2) | 70 | STS, TS, N, S, SS | 1 jam 30 menit |
| 5.3 | Kuesioner Benar/Salah (2) | 81 | B atau S | 1 jam 30 menit |

Sumber: `database/seeders/Part*Seeder.php`.

### 4.3.4 Rancangan Algoritma Penilaian

Penilaian dijalankan ketika halaman laporan memanggil `GET /api/laporan/siswa/{id}/semua-nilai` (`LaporanApiController::semuaNilai`, baris 60). Nilai per butir yang masih kosong atau bernilai 0 dihitung lalu disimpan. Alurnya ditunjukkan pada Gambar 4.16, dan rumusnya diuraikan di bawah ini. Rumus ditulis sesuai kode. Penyusun tidak menambah atau memperbaiki rumus.

![Gambar 4.16](diagram/png/g4_16_flowchart_penilaian.png)

**Gambar 4.16 *Flowchart* Algoritma Penilaian**
Sumber: diolah penyusun dari `LaporanApiController`. Berkas sumber: `diagram/src/g4_16_flowchart_penilaian.svg`.

**a. Pilihan ganda (Part 1.1, 1.3, 1.4, 2)** — `scorePg`, baris 141.

```
nilai_butir = 1 jika lower(jawaban) = lower(kunci), selain itu 0
skor_part   = Σ nilai_butir
```

**b. Visual dua jawaban (Part 1.2)** — `scoreVisual`, baris 174.

```
K = {lower(kunci_1), lower(kunci_2)}
nilai_butir = 1 jika lower(jawaban_1) ∈ K dan lower(jawaban_2) ∈ K, selain itu 0
```

**c. Isian (Part 3 dan 4)** — `scoreEssay`, baris 208.

```
jika jawaban kosong                    : nilai_butir = 0
jika type_kunci_jawaban = 'number'     : nilai_butir = nilai kunci yang teksnya sama dengan jawaban, selain itu 0
jika type_kunci_jawaban = 'text'       : nilai_butir = nilai tertinggi dari kunci yang memuat teks jawaban
                                         (LOWER(kunci) LIKE '%jawaban%'), selain itu 0
```

**d. Skor mentah CFIT, skor IQ, dan kualifikasi** — `semuaNilai`.

```
skor_mentah = skor_part(1.1) + skor_part(1.2) + skor_part(1.3) + skor_part(1.4)      // 0–50
usia        = tahun_penuh + (bulan_penuh mod 12) / 12                                // sampai tanggal laporan dibuka
IQ          = skor_kalenders.nilai pada baris dengan total_raw_score = skor_mentah
              dan usia di dalam rentang usia baris tersebut; 0 bila tidak ditemukan
kualifikasi = klasifikasi_iqs dengan iq_min ≤ IQ ≤ iq_max (atau iq_max kosong)
```

**Tabel 4.53 Kelompok Usia pada Tabel Norma**

| Kelompok | Rentang usia | Jumlah baris |
|---|---|---|
| 1 | 0 th 0 bl – 13 th 4 bl | 85 |
| 2 | 13 th 5 bl – 13 th 11 bl | 85 |
| 3 | 14 th 0 bl – 14 th 11 bl | 85 |
| 4 | 15 th 0 bl – 15 th 11 bl | 85 |
| 5 | 16 th 0 bl – 16 th 11 bl | 85 |
| 6 | 17 th 0 bl – 100 th 0 bl | 85 |

Sumber: `database/seeders/SkorKalender.php`. Dari 510 baris, 210 baris berisi `total_raw_score = '-'` (lihat temuan P-12).

**Tabel 4.54 Klasifikasi IQ pada Aplikasi**

| IQ | Kualifikasi |
|---|---|
| ≥ 170 | GENIUS |
| 140–169 | VERY SUPERIOR |
| 120–139 | SUPERIOR |
| 110–119 | HIGH AVERAGE |
| 90–109 | AVERAGE |
| 80–89 | LOW AVERAGE |
| 70–79 | BORDERLINE |
| 30–69 | MENTALLY DEFECTIVE |

Sumber: `database/seeders/KlasifikasiIqSeeder.php`. Asal angka norma dan batas kualifikasi tidak tercantum di kode dan perlu diverifikasi (lihat BAB II subbab 2.2.4).

**e. Kuesioner *facet* dan domain (Part 5.1)** — `calcFacet`, baris 301.

**Tabel 4.55 Skor Butir Likert pada Perhitungan *Facet***

| Jawaban | Butir `pos` | Butir lainnya |
|---|---|---|
| STS | 0 | 4 |
| TS | 1 | 3 |
| N | 2 | 2 |
| S | 3 | 1 |
| SS | 4 | 0 |

```
skor_facet  = Σ skor butir dalam facet                  // 8 butir, 0–32
skor_domain = Σ skor butir pada 6 facet dalam domain    // 48 butir, 0–192
```

**f. Kuesioner skala (Part 5.2 dan 5.3)** — `calcSekala`, baris 379.

```
jika butir memiliki kunci (Part 5.3, B/S): skor_butir = 1 jika jawaban = kunci, selain itu 0
jika tidak (Part 5.2, Likert)          : butir 'pos'  STS=5, TS=4, N=3, S=2, SS=1
                                          butir lain   STS=1, TS=2, N=3, S=4, SS=5
per skala: total = Σ skor_butir; rata-rata = total / banyak butir (2 desimal)
```

Laporan menampilkan rata-rata per skala untuk Part 5.2, dan skor mentah serta "T-Score" `round(rata-rata × 100)` untuk Part 5.3.

**Tabel 4.56 Isi Kolom Laporan menurut Kode**

| Kolom laporan | Isi |
|---|---|
| IQ CFIT | Skor mentah CFIT |
| Score IQ, Norma | Skor IQ dan kualifikasi |
| MR | Skor mentah CFIT (sama dengan kolom IQ CFIT) |
| ARTH | Skor Part 1.3 |
| SIM | Skor Part 4 |
| Norma setelah MR/ARTH/SIM, CATATAN, REKOMENDASI | Kosong |
| Lima domain dan 30 *facet* | Skor Part 5.1 |
| CRUD … SPITE | Rata-rata skala Part 5.2 |
| Mt, L, TRT, TRT1, TRT2 | Skor skala Part 5.3 |

Sumber: `resources/views/guru/laporan/laporan_ujian_siswa.blade.php`.

**g. Catatan atas algoritma penilaian.** Penelaahan kode dan verifikasi perhitungan menghasilkan 13 temuan (P-01 s.d. P-13). Rinciannya disajikan pada Lampiran 5. Temuan yang paling berpengaruh adalah sebagai berikut:

1. **P-12.** Skor mentah 0 menghasilkan IQ 168 karena baris norma berisi `'-'` dianggap bernilai 0 oleh MySQL.
2. **P-03.** Skala TRT terhitung dua kali, sedangkan TRT1 dan TRT2 tidak terhitung karena kode skalanya tidak cocok.
3. **P-04.** Kolom "T-Score" bukan skor T ternormakan, melainkan persentase jawaban yang sesuai kunci.
4. **P-01 dan P-02.** Arah penilaian butir Part 5.2 tidak dikenali kode, dan arah skor Likert pada skala berlawanan dengan arah pada *facet*.
5. **P-05.** Pencocokan jawaban isian teks terlalu longgar.
6. **P-13.** Satu nilai kunci Part 3 berbeda dengan hasil perhitungan dari data soal.
7. **P-07.** Kolom MR berisi duplikat skor mentah CFIT, dan kolom ARTH berisi Part 1.3, bukan Part 3.

Usia dihitung sampai tanggal laporan dibuka, bukan sampai tanggal tes. Akibatnya, skor IQ dapat berubah bila laporan dibuka setelah peserta berpindah kelompok usia. Misalnya, laporan psikotes 1 Juli 2026 yang dibuka pada Desember 2026 menghitung usia peserta sampai Desember 2026, bukan sampai hari tes.

## 4.4 Rancangan *Prototype*

### 4.4.1 Rancangan Arsitektur Sistem

Arsitektur sistem ditunjukkan pada Gambar 4.17. Peramban dan aplikasi Android berkomunikasi dengan satu server Laravel yang terhubung ke satu basis data MySQL. Pada lingkungan produksi, server tersebut diakses melalui situs talenta-muda.id. Aplikasi Android saat ini hanya memakai REST API untuk registrasi. Fitur lainnya masih memakai data contoh di perangkat.

![Gambar 4.17](diagram/png/g4_17_arsitektur.png)

**Gambar 4.17 Arsitektur Sistem**
Sumber: diolah penyusun dari struktur proyek Laravel dan Flutter. Berkas sumber: `diagram/src/g4_17_arsitektur.mmd`.

Arsitektur ini mengikuti pola *client–server*. Seluruh logika bisnis, yaitu hak akses, penyimpanan jawaban, dan penilaian, berada di server Laravel. Klien web memakai dua jalur: halaman dan formulir melalui `routes/web.php` dengan *session* dan CSRF, serta data laporan dalam format JSON melalui `routes/api.php`. Aplikasi Android hanya memakai jalur JSON. Garis putus-putus ke data contoh menandai fitur Android yang belum terhubung ke server.

### 4.4.2 Rancangan Struktur Tampilan

Rancangan tampilan disusun dari struktur halaman Blade dan layar Flutter. Tabel 4.57 dan Tabel 4.58 memuat komponen utama setiap halaman. Tampilan jadi setiap halaman ditunjukkan pada subbab 4.5.

**Tabel 4.57 Rancangan Struktur Halaman Aplikasi Web**

| No | Halaman | Pengguna | Komponen utama |
|---|---|---|---|
| 1 | Login | Semua | Isian email dan password, tombol masuk, tautan daftar dan lupa password |
| 2 | Registrasi | Calon peserta | Isian nama, jenis kelamin, batch, email, password, tempat dan tanggal lahir |
| 3 | Dashboard Admin | Admin | Menu samping (Dashboard, Master Data, Batch, Psikotes, Relasi, Profile, Logout) dan ringkasan |
| 4 | Data Peserta / User | Admin | Tabel data, tombol tambah, impor, ekspor, ubah, dan hapus |
| 5 | Batch | Admin | Tabel batch, status aktif/nonaktif, tombol ubah status |
| 6 | Psikotes, Relasi | Admin | Tabel psikotes; daftar User beserta centang batch dan psikotes |
| 7 | Dashboard User | User | Menu samping (Dashboard, Tes, Merge Tes, Laporan, Profile, Logout) |
| 8 | Daftar Tes, Detail Tes | User | Tabel part tes; detail butir, instruksi, contoh soal |
| 9 | Merge Tes | User | Tabel paket; jendela "Pilih Kelas"; daftar part untuk dipilih |
| 10 | Laporan | User | Pilihan batch, pencarian, tabel skor, tombol Download Excel; jendela "Hasil Tes" dengan grafik dan tombol Print PDF |
| 11 | Dashboard Peserta | Peserta | Kartu paket tes dan tombol "Kerjakan" |
| 12 | Instruksi | Peserta | Teks instruksi dan contoh soal |
| 13 | Lembar Soal | Peserta | Sisa waktu, nomor soal, soal, pilihan jawaban, tanda ragu-ragu, tombol Back/Next |
| 14 | Selesai | Peserta | Pesan "Selamat! Terimakasih!" |

**Tabel 4.58 Rancangan Struktur Layar Aplikasi Android**

| No | Layar | Komponen utama | Sumber data |
|---|---|---|---|
| 1 | Splash | Logo dan nama aplikasi | – |
| 2 | Masuk | Isian email/nomor peserta dan password, tombol Masuk, tautan Daftar, bantuan | Data contoh |
| 3 | Daftar | Isian identitas, pemilih batch, tombol daftar, dialog hasil | Server (`/api/kelas`, `/api/register`) |
| 4 | Beranda | Sapaan, kartu ujian, navigasi bawah | Data contoh |
| 5 | Petunjuk | Daftar petunjuk, centang persetujuan, tombol mulai | Data contoh |
| 6 | Soal | Sisa waktu, nomor soal, pilihan jawaban, tombol ragu-ragu, navigasi, daftar soal | Data contoh |
| 7 | Hasil, Detail Hasil | Skor 0–100, jumlah benar/salah/tidak dijawab, rincian per kategori | Dihitung di perangkat |
| 8 | Riwayat, Profil, Pengaturan | Daftar riwayat, data profil, pengaturan | Data contoh |

## 4.5 Tampilan yang Diusulkan

Tangkapan layar berikut diambil dari aplikasi yang dijalankan pada lingkungan uji lokal (basis data uji dengan data sintetis) pada 7 Desember 2026, bukan dari situs talenta-muda.id, agar data peserta yang sebenarnya tidak tampil.

### 4.5.1 Tampilan Aplikasi Web

![Halaman Login](screenshots/web/web_01_login.png)

**Gambar 4.18 Tampilan Web — Halaman Login**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_01_login.png`.

Gambar 4.18 menunjukkan halaman login yang dipakai bersama oleh Admin, User, dan Peserta. Halaman memuat isian email dan password, pilihan *Show Password*, tautan *Lupa Password*, dan tautan ke halaman registrasi. Formulir tidak memuat pilihan peran karena peran ditentukan sistem dari tabel tempat akun ditemukan.

![Halaman Registrasi Peserta](screenshots/web/web_02_registrasi.png)

**Gambar 4.19 Tampilan Web — Halaman Registrasi Peserta**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_02_registrasi.png`.

Gambar 4.19 menunjukkan formulir registrasi peserta dengan isian nama, email, tempat lahir, tanggal lahir, jenis kelamin, password, dan pilihan batch. Pilihan batch hanya memuat batch berstatus aktif (BB-11).

![Dashboard Admin](screenshots/web/web_03_admin_dashboard.png)

**Gambar 4.20 Tampilan Web — Dashboard Admin**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_03_admin_dashboard.png`.

Gambar 4.20 menunjukkan dashboard Admin yang menampilkan jumlah User, peserta, batch, dan psikotes beserta jumlah yang aktif. Menu samping memuat Master Data (User dan Peserta), Batch, Psikotes, Relasi, Profile, dan Logout.

![Halaman Data Peserta](screenshots/web/web_04_admin_peserta.png)

**Gambar 4.21 Tampilan Web — Halaman Data Peserta**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_04_admin_peserta.png`.

Gambar 4.21 menunjukkan halaman data peserta dengan tombol Tambah, Impor Excel, dan Ekspor Excel, kolom pencarian, serta tombol ubah dan hapus pada setiap baris. Data yang tampil adalah data sintetis.

![Halaman Data User](screenshots/web/web_05_admin_user.png)

**Gambar 4.22 Tampilan Web — Halaman Data User**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_05_admin_user.png`.

Gambar 4.22 menunjukkan halaman data User (penguji) dengan susunan yang sama seperti halaman peserta. Alamat email pada gambar disamarkan untuk melindungi data pribadi.

![Halaman Batch](screenshots/web/web_06_admin_batch.png)

**Gambar 4.23 Tampilan Web — Halaman Batch**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_06_admin_batch.png`.

Gambar 4.23 menunjukkan daftar batch dengan tombol Tambah serta tombol ubah dan hapus pada setiap baris.

![Halaman Psikotes](screenshots/web/web_07_admin_psikotes.png)

**Gambar 4.24 Tampilan Web — Halaman Psikotes**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_07_admin_psikotes.png`.

Gambar 4.24 menunjukkan daftar psikotes yang dikelola Admin. Psikotes dipakai untuk mengelompokkan part tes yang disusun User.

![Halaman Relasi User–Batch–Psikotes](screenshots/web/web_08_admin_relasi.png)

**Gambar 4.25 Tampilan Web — Halaman Relasi User–Batch–Psikotes**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_08_admin_relasi.png`.

Gambar 4.25 menunjukkan halaman Relasi User. Tombol pada kolom Opsi membuka pengaturan batch dan psikotes yang dapat dipakai setiap User saat menyusun tes.

![Dashboard User](screenshots/web/web_09_user_dashboard.png)

**Gambar 4.26 Tampilan Web — Dashboard User**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_09_user_dashboard.png`.

Gambar 4.26 menunjukkan dashboard User yang menampilkan batch dan psikotes yang ditetapkan Admin untuk User tersebut. Menu User terdiri atas Tes, Merge Tes, Laporan, Profile, dan Logout.

![Halaman Daftar Tes](screenshots/web/web_10_user_daftar_tes.png)

**Gambar 4.27 Tampilan Web — Halaman Daftar Tes**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_10_user_daftar_tes.png`.

Gambar 4.27 menunjukkan daftar part tes beserta psikotes dan batch-nya, dengan tombol lihat, ubah, dan hapus pada setiap baris.

![Halaman Detail Tes Pilihan Ganda](screenshots/web/web_11_user_detail_tes_pg.png)

**Gambar 4.28 Tampilan Web — Halaman Detail Tes Pilihan Ganda**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_11_user_detail_tes_pg.png`. Butir soal disamarkan.

Gambar 4.28 menunjukkan detail Part 1.1, yaitu batch, psikotes, jumlah soal (13), waktu tes (1 jam 30 menit), tombol untuk membuat contoh soal dan instruksi, serta daftar soal dan kunci jawaban.

![Halaman Daftar Merge Tes](screenshots/web/web_12_user_merge_tes.png)

**Gambar 4.29 Tampilan Web — Halaman Daftar Merge Tes**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_12_user_merge_tes.png`.

Gambar 4.29 menunjukkan daftar paket *merge tes* beserta batch sasarannya.

![Jendela Pilih Batch saat Membuat Merge Tes](screenshots/web/web_13_user_buat_merge_tes.png)

**Gambar 4.30 Tampilan Web — Jendela Pilih Batch saat Membuat Merge Tes**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_13_user_buat_merge_tes.png`.

Gambar 4.30 menunjukkan jendela Pilih Kelas yang muncul saat User menambah paket. Setelah batch dipilih, sistem menampilkan daftar part yang dapat dimasukkan ke paket.

![Halaman Laporan Hasil Tes](screenshots/web/web_14_user_laporan.png)

**Gambar 4.31 Tampilan Web — Halaman Laporan Hasil Tes**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_14_user_laporan.png`.

Gambar 4.31 menunjukkan halaman laporan dengan pilihan batch, pencarian nama, tombol Download Excel, dan tabel berisi identitas peserta, IQ CFIT (skor mentah), skor IQ, dan norma (kualifikasi). Kolom Usia berisi tanda "-" karena data peserta dari `GET /api/laporan/siswa` tidak memuat usia. Usia tetap dihitung saat skor IQ dicari dan ditampilkan pada jendela Hasil Tes.

![Kolom Kepribadian pada Laporan Hasil Tes](screenshots/web/web_14b_user_laporan_kolom_kepribadian.png)

**Gambar 4.32 Tampilan Web — Kolom Kepribadian pada Laporan Hasil Tes**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_14b_user_laporan_kolom_kepribadian.png`.

Gambar 4.32 menunjukkan bagian kanan tabel laporan yang memuat skor lima domain dan *facet* Part 5.1.

![Jendela Hasil Tes](screenshots/web/web_15_user_laporan_hasil_tes.png)

**Gambar 4.33 Tampilan Web — Jendela Hasil Tes**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_15_user_laporan_hasil_tes.png`. Tabel jawaban disamarkan.

Gambar 4.33 menunjukkan jendela Hasil Tes yang berisi identitas peserta, skor IQ dan kualifikasinya, serta tabel jawaban dengan tanda benar dan salah.

![Grafik Skor Facet per Domain (Part 5.1)](screenshots/web/web_16_user_laporan_grafik_1.png)

**Gambar 4.34 Tampilan Web — Grafik Skor Facet per Domain (Part 5.1)**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_16_user_laporan_grafik_1.png`. Tabel skor disamarkan.

Gambar 4.34 menunjukkan grafik garis skor *facet* untuk satu domain Part 5.1. Contoh pada gambar adalah domain *Openness to Experience*.

![Grafik Radar Skala Part 5.2](screenshots/web/web_16b_user_laporan_grafik_2.png)

**Gambar 4.35 Tampilan Web — Grafik Radar Skala Part 5.2**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_16b_user_laporan_grafik_2.png`. Tabel jawaban disamarkan.

Gambar 4.35 menunjukkan grafik batang skor skala dan grafik radar rata-rata skala Part 5.2.

![Profil Skala Part 5.3 dan Kolom Komentar](screenshots/web/web_16c_user_laporan_grafik_3.png)

**Gambar 4.36 Tampilan Web — Profil Skala Part 5.3 dan Kolom Komentar**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_16c_user_laporan_grafik_3.png`. Grafik profil disamarkan.

Gambar 4.36 menunjukkan profil skala Part 5.3, kolom komentar, dan tombol Print PDF. Isi kolom komentar ikut tercetak pada PDF, tetapi tidak disimpan di basis data.

![Dashboard Peserta](screenshots/web/web_18_peserta_dashboard.png)

**Gambar 4.37 Tampilan Web — Dashboard Peserta**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_18_peserta_dashboard.png`.

Gambar 4.37 menunjukkan dashboard Peserta. Paket tes untuk batch peserta tampil pada bagian Notifikasi Ujian.

![Halaman Instruksi Tes Pilihan Ganda](screenshots/web/web_19_peserta_instruksi_pg.png)

**Gambar 4.38 Tampilan Web — Halaman Instruksi Tes Pilihan Ganda**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_19_peserta_instruksi_pg.png`. Contoh soal disamarkan.

Gambar 4.38 menunjukkan halaman pembuka paket tes yang tampil sebelum part pertama dimulai.

![Lembar Soal Pilihan Ganda](screenshots/web/web_20_peserta_soal_pg.png)

**Gambar 4.39 Tampilan Web — Lembar Soal Pilihan Ganda**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_20_peserta_soal_pg.png`. Butir soal disamarkan.

Gambar 4.39 menunjukkan lembar soal pilihan ganda bergambar. Peserta memilih satu opsi dan berpindah soal dengan tombol Back dan Next. Posisi soal ditampilkan di antara kedua tombol (1 dari 13).

![Halaman Instruksi Tes Visual](screenshots/web/web_21_peserta_instruksi_visual.png)

**Gambar 4.40 Tampilan Web — Halaman Instruksi Tes Visual**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_21_peserta_instruksi_visual.png`. Contoh soal disamarkan.

Gambar 4.40 menunjukkan instruksi Part 1.2, yaitu memilih dua jawaban yang paling sepadan, dengan tombol untuk membuka contoh soal.

![Lembar Soal Visual](screenshots/web/web_22_peserta_soal_visual.png)

**Gambar 4.41 Tampilan Web — Lembar Soal Visual**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_22_peserta_soal_visual.png`. Butir soal disamarkan.

Gambar 4.41 menunjukkan lembar soal visual. Pada setiap soal, peserta memilih dua gambar.

![Halaman Instruksi Tes Isian](screenshots/web/web_23_peserta_instruksi_essay.png)

**Gambar 4.42 Tampilan Web — Halaman Instruksi Tes Isian**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_23_peserta_instruksi_essay.png`. Contoh soal disamarkan.

Gambar 4.42 menunjukkan instruksi Part 3 beserta tombol Mulai Ujian.

![Lembar Soal Isian](screenshots/web/web_24_peserta_soal_essay.png)

**Gambar 4.43 Tampilan Web — Lembar Soal Isian**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_24_peserta_soal_essay.png`. Butir soal disamarkan.

Gambar 4.43 menunjukkan lembar soal isian dengan satu kolom jawaban per soal (1 dari 17).

![Halaman Instruksi Kuesioner](screenshots/web/web_25_peserta_instruksi_kuesioner.png)

**Gambar 4.44 Tampilan Web — Halaman Instruksi Kuesioner**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_25_peserta_instruksi_kuesioner.png`. Contoh butir disamarkan.

Gambar 4.44 menunjukkan petunjuk Part 5.1, yaitu 240 pernyataan dengan lima pilihan jawaban dari Sangat Tidak Setuju (STS) sampai Sangat Setuju (SS) dan waktu 45 menit.

![Lembar Kuesioner](screenshots/web/web_26_peserta_soal_kuesioner.png)

**Gambar 4.45 Tampilan Web — Lembar Kuesioner**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_26_peserta_soal_kuesioner.png`. Butir pernyataan disamarkan.

Gambar 4.45 menunjukkan lembar kuesioner. Pernyataan ditampilkan dalam tabel, sepuluh pernyataan per halaman (halaman 1 dari 24), dengan lima pilihan jawaban pada setiap baris.

![Halaman Selesai Tes](screenshots/web/web_27_peserta_selesai.png)

**Gambar 4.46 Tampilan Web — Halaman Selesai Tes**
Sumber: aplikasi web pada lingkungan uji, berkas `screenshots/web/web_27_peserta_selesai.png`.

Gambar 4.46 menunjukkan halaman yang tampil setelah semua part dalam paket selesai, dengan tombol untuk kembali ke dashboard.


### 4.5.2 Tampilan Aplikasi Android

Tangkapan layar berikut dirender dengan Flutter Web pada ukuran layar ponsel 411×731 piksel logis, dengan aplikasi terhubung ke server uji. Tangkapan layar ini tidak diambil dari perangkat Android fisik.

![Layar Splash](screenshots/android/android_01_splash.png)

**Gambar 4.47 Tampilan Android — Layar Splash**
Sumber: aplikasi Android (dirender Flutter Web 411×731) pada lingkungan uji, berkas `screenshots/android/android_01_splash.png`.

Gambar 4.47 menunjukkan layar pembuka aplikasi PsikoTest sebelum berpindah ke layar masuk (FL-01).

![Layar Masuk](screenshots/android/android_02_login.png)

**Gambar 4.48 Tampilan Android — Layar Masuk**
Sumber: aplikasi Android (dirender Flutter Web 411×731) pada lingkungan uji, berkas `screenshots/android/android_02_login.png`.

Gambar 4.48 menunjukkan layar masuk dengan isian email atau nomor peserta dan password, tombol Masuk, tombol Daftar Akun Baru, dan tautan Hubungi Administrator.

![Layar Daftar](screenshots/android/android_03_registrasi.png)

**Gambar 4.49 Tampilan Android — Layar Daftar**
Sumber: aplikasi Android (dirender Flutter Web 411×731) pada lingkungan uji, berkas `screenshots/android/android_03_registrasi.png`.

Gambar 4.49 menunjukkan formulir Daftar Akun dengan isian yang sama dengan registrasi web.

![Pemilih Batch dari Server](screenshots/android/android_04_registrasi_pilih_batch.png)

**Gambar 4.50 Tampilan Android — Pemilih Batch dari Server**
Sumber: aplikasi Android (dirender Flutter Web 411×731) pada lingkungan uji, berkas `screenshots/android/android_04_registrasi_pilih_batch.png`.

Gambar 4.50 menunjukkan pemilih batch yang diisi dari `GET /api/kelas` (FL-02). Batch 1 sampai Batch 6 tampil karena keenamnya berstatus aktif di basis data uji.

![Formulir Daftar Terisi](screenshots/android/android_05_registrasi_terisi.png)

**Gambar 4.51 Tampilan Android — Formulir Daftar Terisi**
Sumber: aplikasi Android (dirender Flutter Web 411×731) pada lingkungan uji, berkas `screenshots/android/android_05_registrasi_terisi.png`. Data sintetis.

Gambar 4.51 menunjukkan formulir yang sudah diisi data sintetis sebelum dikirim.

![Dialog Registrasi Berhasil](screenshots/android/android_06_registrasi_berhasil.png)

**Gambar 4.52 Tampilan Android — Dialog Registrasi Berhasil**
Sumber: aplikasi Android (dirender Flutter Web 411×731) pada lingkungan uji, berkas `screenshots/android/android_06_registrasi_berhasil.png`.

Gambar 4.52 menunjukkan dialog Registrasi Berhasil setelah server mengembalikan HTTP 201 (FL-03).

![Login Akun Hasil Registrasi Ditolak (FL-04)](screenshots/android/android_07_login_akun_baru_ditolak.png)

**Gambar 4.53 Tampilan Android — Login Akun Hasil Registrasi Ditolak (FL-04)**
Sumber: aplikasi Android (dirender Flutter Web 411×731) pada lingkungan uji, berkas `screenshots/android/android_07_login_akun_baru_ditolak.png`.

Gambar 4.53 menunjukkan bahwa akun hasil registrasi ditolak saat login di aplikasi (FL-04), karena login aplikasi masih memeriksa akun contoh di perangkat.

![Layar Beranda](screenshots/android/android_08_beranda.png)

**Gambar 4.54 Tampilan Android — Layar Beranda**
Sumber: aplikasi Android (dirender Flutter Web 411×731) pada lingkungan uji, berkas `screenshots/android/android_08_beranda.png`. Data contoh.

Gambar 4.54 sampai Gambar 4.63 menunjukkan fitur yang masih memakai data contoh. Gambar 4.54 menunjukkan beranda dengan kartu ujian, informasi jadwal, durasi, dan jumlah soal.

![Layar Petunjuk Ujian](screenshots/android/android_09_petunjuk.png)

**Gambar 4.55 Tampilan Android — Layar Petunjuk Ujian**
Sumber: aplikasi Android (dirender Flutter Web 411×731) pada lingkungan uji, berkas `screenshots/android/android_09_petunjuk.png`. Data contoh.

Gambar 4.55 menunjukkan petunjuk ujian. Tombol Mulai Ujian aktif setelah peserta mencentang pernyataan telah membaca petunjuk.

![Layar Soal](screenshots/android/android_10_soal.png)

**Gambar 4.56 Tampilan Android — Layar Soal**
Sumber: aplikasi Android (dirender Flutter Web 411×731) pada lingkungan uji, berkas `screenshots/android/android_10_soal.png`. Soal contoh buatan aplikasi.

Gambar 4.56 menunjukkan layar soal dengan sisa waktu, nomor soal, jumlah soal terjawab, dan penanda bahwa jawaban tersimpan.

![Soal Ditandai Ragu-ragu](screenshots/android/android_11_soal_ragu.png)

**Gambar 4.57 Tampilan Android — Soal Ditandai Ragu-ragu**
Sumber: aplikasi Android (dirender Flutter Web 411×731) pada lingkungan uji, berkas `screenshots/android/android_11_soal_ragu.png`. Soal contoh buatan aplikasi.

Gambar 4.57 menunjukkan soal yang ditandai ragu-ragu.

![Daftar Soal](screenshots/android/android_12_daftar_soal.png)

**Gambar 4.58 Tampilan Android — Daftar Soal**
Sumber: aplikasi Android (dirender Flutter Web 411×731) pada lingkungan uji, berkas `screenshots/android/android_12_daftar_soal.png`. Data contoh.

Gambar 4.58 menunjukkan daftar soal dengan status terjawab, ragu-ragu, dan belum dijawab (FL-07).

![Konfirmasi Selesai Ujian](screenshots/android/android_13_konfirmasi_selesai.png)

**Gambar 4.59 Tampilan Android — Konfirmasi Selesai Ujian**
Sumber: aplikasi Android (dirender Flutter Web 411×731) pada lingkungan uji, berkas `screenshots/android/android_13_konfirmasi_selesai.png`.

Gambar 4.59 menunjukkan dialog konfirmasi sebelum ujian diselesaikan, beserta ringkasan jumlah soal terjawab, ragu-ragu, dan belum dijawab.

![Layar Hasil](screenshots/android/android_14_hasil.png)

**Gambar 4.60 Tampilan Android — Layar Hasil**
Sumber: aplikasi Android (dirender Flutter Web 411×731) pada lingkungan uji, berkas `screenshots/android/android_14_hasil.png`. Dihitung di perangkat.

Gambar 4.60 menunjukkan layar hasil dengan skor `round(benar / 120 × 100)` yang dihitung di perangkat (FL-08).

![Layar Detail Hasil](screenshots/android/android_15_detail_hasil.png)

**Gambar 4.61 Tampilan Android — Layar Detail Hasil**
Sumber: aplikasi Android (dirender Flutter Web 411×731) pada lingkungan uji, berkas `screenshots/android/android_15_detail_hasil.png`. Dihitung di perangkat.

Gambar 4.61 menunjukkan rincian hasil per kategori soal contoh.

![Layar Riwayat](screenshots/android/android_16_riwayat.png)

**Gambar 4.62 Tampilan Android — Layar Riwayat**
Sumber: aplikasi Android (dirender Flutter Web 411×731) pada lingkungan uji, berkas `screenshots/android/android_16_riwayat.png`. Data contoh ditambah hasil uji.

Gambar 4.62 menunjukkan riwayat ujian yang memuat hasil uji bersama data contoh (FL-09).

![Layar Profil](screenshots/android/android_17_profil.png)

**Gambar 4.63 Tampilan Android — Layar Profil**
Sumber: aplikasi Android (dirender Flutter Web 411×731) pada lingkungan uji, berkas `screenshots/android/android_17_profil.png`. Data contoh.

Gambar 4.63 menunjukkan layar profil dengan data contoh (FL-10).


## 4.6 Implementasi

Sistem diimplementasikan sesuai arsitektur pada Gambar 4.17 (subbab 4.4.1). Aplikasi web dipasang pada server produksi dengan alamat talenta-muda.id dan dipakai untuk pelaksanaan psikotes pada 1 Juli 2026. *Endpoint* REST API yang tersedia ditunjukkan pada Tabel 4.59.

**Tabel 4.59 *Endpoint* REST API**

| Metode | Rute | Fungsi | Perlindungan saat ini |
|---|---|---|---|
| GET | `/api/kelas` | Daftar batch aktif untuk registrasi | Tanpa autentikasi (sesuai kebutuhan registrasi) |
| POST | `/api/register` | Registrasi peserta; 201 bila berhasil, 422 bila validasi gagal | Pembatasan 10 permintaan per menit |
| GET | `/api/laporan/batch` | Daftar batch untuk laporan | Tanpa autentikasi (T-01) |
| GET | `/api/laporan/siswa` | Daftar peserta per batch | Tanpa autentikasi; ikut mengirim email, tanggal lahir, dan *hash* password peserta (T-01, PT-01) |
| GET | `/api/laporan/siswa/{id}/semua-nilai` | Jawaban, kunci, dan skor seorang peserta | Tanpa autentikasi (T-01) |
| GET | `/api/siswa/ujian/IQCFIT` | Jumlah nilai CFIT | Tanpa autentikasi |
| POST | `/api/guru/merge_ujian/relasi_merge_ujian` | Menyimpan urutan part dalam paket | Tanpa autentikasi |

Sumber: `routes/api.php`.

### 4.6.1 Implementasi *Hardware*

**Tabel 4.60 Spesifikasi *Hardware***

| No | Keterangan | Spesifikasi | Fungsi |
|---|---|---|---|
| 1 | Komputer pengembangan dan pengujian | Apple M1 (arm64), RAM 8 GB, macOS 26.2 | Menjalankan server lokal, basis data uji, *build* Flutter, dan skrip pengujian |
| 2 | Server produksi (situs talenta-muda.id) | [MEMERLUKAN DATA: penyedia hosting, CPU, RAM, penyimpanan, dan sistem operasi server] | Menjalankan aplikasi web, REST API, dan basis data yang dipakai pada pelaksanaan psikotes |
| 3 | Komputer klien | Komputer dengan peramban modern (pengujian memakai Google Chrome) | Akses Admin, User, dan Peserta |
| 4 | Ponsel Android | Belum diuji pada perangkat fisik. Batas minimum versi Android mengikuti bawaan Flutter (`flutter.minSdkVersion`) | Menjalankan aplikasi PsikoTest |

### 4.6.2 Implementasi *Software*

**Tabel 4.61 Spesifikasi *Software***

| No | Keterangan | Spesifikasi | Fungsi |
|---|---|---|---|
| 1 | Bahasa pemrograman server | PHP 8.3.32 (batas proyek `^8.1`) | Menjalankan Laravel |
| 2 | *Framework* web | Laravel v10.48.4 | Perutean, *controller*, Eloquent, Blade, validasi |
| 3 | Basis data | MySQL 9.7.1 (uji lokal) | Penyimpanan data |
| 4 | Pustaka server | maatwebsite/excel 3.1.55, laravel/sanctum v3.3.3 (terpasang, belum dipakai), barryvdh/laravel-dompdf v3.1.0 (terpasang, belum dipakai) | Impor/ekspor Excel |
| 5 | Pustaka antarmuka web | Blade, jQuery, templat CBT Malela, SweetAlert, DataTables, Chart.js 4.4.0, html2pdf.js 0.9.2 | Tampilan, grafik, PDF |
| 6 | Alat *build* aset | Node.js 24.18.0, npm 11.16.0, Vite 5 | Kompilasi aset *front-end* |
| 7 | Pengelola paket PHP | Composer 2.10.2 | Instalasi dependensi |
| 8 | *Framework* seluler | Flutter 3.44.4 (Dart 3.12.2) | Aplikasi Android |
| 9 | Pustaka Flutter | http 1.6.0, google_fonts 8.2.1, lucide_icons_flutter 4.0.5 | Komunikasi API, huruf, ikon |
| 10 | Editor kode | Visual Studio Code 1.138.0 | Penulisan kode |
| 11 | Kontrol versi | Git 2.50.1 | Riwayat perubahan |
| 12 | Peramban | Google Chrome 158 | Menjalankan aplikasi web dan Flutter Web saat pengujian |
| 13 | Bahasa skrip pengujian | Python 3.9.6, Node.js | Menjalankan skrip *black box*, verifikasi, dan tangkapan layar |

### 4.6.3 Implementasi *Brainware*

**Tabel 4.62 Kebutuhan *Brainware***

| No | Pengguna | Kemampuan yang dibutuhkan | Tugas |
|---|---|---|---|
| 1 | Admin | Mengoperasikan komputer dan peramban; memahami data peserta | Mengelola peserta, User, batch, psikotes, dan relasi |
| 2 | User (penguji) | Memahami susunan tes dan membaca laporan | Menyusun tes dan paket, memantau hasil |
| 3 | Psikolog | Kewenangan menafsirkan hasil tes psikologi | Menafsirkan laporan dan menyusun rekomendasi |
| 4 | Peserta | Mengoperasikan peramban atau ponsel Android | Mendaftar dan mengerjakan tes |
| 5 | Pengembang/pemelihara | PHP/Laravel, MySQL, Flutter/Dart | Memelihara sistem dan memperbaiki temuan |

### 4.6.4 Implementasi Program

Implementasi program dirangkum pada Tabel 4.63 dan diuraikan per bagian sesudahnya. Potongan kode yang penting disajikan pada Lampiran 8.

**Tabel 4.63 Komponen Program Utama**

| No | Bagian | Komponen dan berkas | Fungsi |
|---|---|---|---|
| 1 | Struktur aplikasi web | 40 *controller* dan 2 *service controller* di `app/Http/Controllers`, 51 model di `app/Models`, 109 *view* Blade di `resources/views`, 147 rute web dan 7 rute API | Pola MVC Laravel |
| 2 | Basis data | 57 berkas migrasi di `database/migrations`; *seeder* `Part1_1Seeder` s.d. `Part5_3Seeder`, `SkorKalender`, dan `KlasifikasiIqSeeder` | Struktur tabel, butir soal, tabel norma, dan kualifikasi IQ |
| 3 | Autentikasi dan hak akses | `AuthController`, *middleware* `IsAdmin`, `IsGuru`, `IsSiswa`, `VerifyCsrfToken` | Login berbasis *session*, pembatasan rute per peran, perlindungan CSRF |
| 4 | Registrasi | `AuthController@register_`, `RegistrasiApiController`, `RegistrasiSiswaService` | Registrasi web dan API dengan aturan validasi yang sama |
| 5 | Pengelolaan data | `AdminController`, `SiswaImport`, `SiswaExport`, `GuruImport`, `GuruExport` | Kelola peserta, User, batch, psikotes, dan relasi; impor dan ekspor Excel |
| 6 | Pengelolaan soal | `UjianGuruController`, `MergeUjianController`, `PgImport` | Penyusunan part, butir, instruksi, contoh soal, dan paket tes |
| 7 | Pengerjaan tes | `SiswaController`, `UjianSiswaController`, `UjianServiceController`, *view* `merge-ujian-*.blade.php` | Lembar jawaban, waktu berakhir, penyimpanan jawaban, perpindahan part |
| 8 | Penilaian dan laporan | `LaporanApiController`, `laporan_ujian_siswa.blade.php`, Chart.js, html2pdf.js | Penilaian otomatis, tabel laporan, grafik, PDF, dan Excel |
| 9 | Aplikasi Android | 72 berkas Dart di `psikotest_app/lib` (`core`, `data`, `features`, `navigation`) dan 8 berkas uji | Layar aplikasi, repositori API registrasi, dan repositori data contoh |

Sumber: struktur repositori pada *commit* a211c62 (13 Desember 2026).

**A. Arsitektur dan basis data.** Aplikasi web mengikuti pola MVC Laravel. Rute menentukan *controller* yang dipanggil, *controller* mengolah data melalui model Eloquent, dan hasilnya ditampilkan melalui *view* Blade. Struktur basis data dibuat dengan migrasi, sedangkan butir soal, tabel norma, dan kualifikasi IQ dimuat dengan *seeder*. Relasi antartabel dijalankan oleh model melalui kolom `id` atau `kode` tanpa *foreign key* fisik (temuan T-07).

**B. Autentikasi dan hak akses.** `AuthController@login` mencari email pada tabel `admins`, `guru`, lalu `siswa`, memeriksa password dengan `Hash::check`, lalu menyimpan `id`, `email`, dan `role` ke *session*. *Middleware* `IsAdmin`, `IsGuru`, dan `IsSiswa` memeriksa nilai `role` pada *session* (1, 2, atau 3) dan mengalihkan pengguna tanpa hak ke halaman awal. Password disimpan dengan *hash* bcrypt, dan formulir dilindungi token CSRF. *Endpoint* registrasi API dibatasi 10 permintaan per menit. Rute yang belum memakai *middleware* tercatat sebagai temuan T-01, T-03, dan T-14.

**C. Pengelolaan soal dan paket tes.** `UjianGuruController` menyimpan part tes beserta butirnya ke tabel yang sesuai dengan jenis part, yaitu `detail_ujian`, `detail_visual`, `detail_essay`, dan `detail_kuisoner`. Butir pilihan ganda dapat diimpor dari Excel dengan kelas `PgImport`. `MergeUjianController` menyimpan paket tes dengan kode acak 30 karakter, dan urutan part disimpan melalui `POST /api/guru/merge_ujian/relasi_merge_ujian`.

**D. Pengerjaan tes.** `SiswaController@index` menyiapkan baris `waktu_ujian` untuk setiap part dalam paket. `UjianServiceController` membuat lembar jawaban satu kali, dengan urutan acak bila `ujian.acak = 1`. Fungsi `startUjian` menetapkan `waktu_berakhir = waktu_mulai + jam + menit` hanya bila nilainya masih kosong. *View* soal menghitung mundur di peramban dan mengirim formulir otomatis saat waktu habis. Jawaban pilihan ganda dan isian disimpan per soal melalui AJAX (`simpan_pg`, `simpan_essay`).

**E. Penilaian otomatis.** `LaporanApiController@semuaNilai` menilai jawaban dengan fungsi `scorePg`, `scoreVisual`, `scoreEssay`, dan `scoreKuisoner`, menghitung skor *facet* dan domain dengan `calcFacet`, menghitung skor skala dengan `calcSekala`, lalu mencari skor IQ dan kualifikasinya dengan `calcTScore`. Rumusnya diuraikan pada subbab 4.3.4.

**F. Laporan hasil.** Halaman `laporan_ujian_siswa.blade.php` mengambil data dari API laporan, menampilkan tabel skor, dan menyusun jendela "Hasil Tes" berisi tabel jawaban serta grafik garis, radar, dan batang dengan Chart.js 4.4.0. PDF dibuat di peramban dengan html2pdf.js 0.9.2. Tombol "Download Excel" membuat berkas Excel di peramban dari tabel HTML. Ekspor data peserta oleh Admin memakai pustaka maatwebsite/excel.

**G. Aplikasi Android.** Aplikasi Flutter disusun per fitur (`auth`, `dashboard`, `exam`, `history`, `profile`, `result`, dan `splash`). Akses data dipisahkan ke kelas repositori. `ApiRegistrationRepository` memanggil `/api/kelas` dan `/api/register` dengan paket `http`, dan alamat server diatur melalui `--dart-define=API_BASE_URL`. Repositori untuk login, ujian, dan riwayat masih memakai data contoh (`DummyAuthRepository` dan sejenisnya), sehingga layar tersebut belum terhubung ke server.

## 4.7 Tabel Jadwal Implementasi

Tabel 4.64 menyajikan kegiatan pengembangan per bulan. Kegiatan disimpulkan dari bagian kode yang berubah pada riwayat Git, dan jumlah *commit* adalah data nyata dari repositori.

**Tabel 4.64 Jadwal Implementasi**

| No | Bulan | Jumlah *commit* | Bagian kode yang paling banyak berubah | Kegiatan (tahap *Waterfall*) |
|---|---|---:|---|---|
| 1 | Februari 2025 | 14 | Migrasi, model, *seeder*, *controller*, tampilan User | Analisis dan desain basis data; implementasi awal |
| 2 | Maret 2025 | 12 | Tampilan User dan Peserta | Implementasi penyusunan dan pelaksanaan tes |
| 3 | April 2025 | 5 | *Seeder* | Pengisian data soal |
| 4 | Mei 2025 | 24 | *Controller*, *seeder*, tampilan User, rute | Implementasi penilaian dan data soal |
| 5 | Juni 2025 | 4 | Tampilan Peserta | Perbaikan tampilan tes |
| 6 | Juli 2025 | 25 | Tampilan Peserta, *controller*, autentikasi | Implementasi alur peserta dan autentikasi |
| 7 | Agustus 2025 | 14 | Tampilan User (laporan) | Implementasi laporan |
| 8 | September 2025 | 7 | Tampilan User, *controller* | Penyempurnaan laporan |
| 9 | Oktober 2025 | 1 | Tampilan User | Perbaikan kecil |
| 10 | November 2025 | 14 | Tampilan Peserta, *controller*, konfigurasi | Perbaikan alur tes |
| 11 | Maret 2026 | 2 | Tampilan Peserta | Perbaikan kecil |
| 12 | Mei 2026 | 45 | Tampilan Peserta dan User, *controller* | Penyempurnaan tes dan laporan |
| 13 | Juni 2026 | 7 | Tampilan User (laporan) | Penyempurnaan grafik laporan menjelang pelaksanaan psikotes |
| 14 | Juli 2026 | 0 | – | Operasi: pelaksanaan psikotes calon peserta pelatihan pada situs talenta-muda.id (1 Juli 2026) |
| 15 | Desember 2026 | 4 | Aplikasi Flutter, registrasi API, `UjianSiswaController`, tampilan | Implementasi Android dan REST API (5–7 Desember); pengujian (7 Desember); perbaikan simpan jawaban isian dan pengujian ulang (13 Desember) |

Sumber: riwayat Git repositori (178 *commit*, 24 Februari 2025 s.d. 13 Desember 2026). Bulan tanpa *commit* tidak dicantumkan, kecuali Juli 2026 yang memuat pelaksanaan psikotes. Dua *commit* pada 7 Desember 2026 juga memuat naskah skripsi.

Perbaikan atas temuan pengujian, uji penerimaan pengguna, dan pemasangan versi perbaikan di situs talenta-muda.id belum dijadwalkan. [MEMERLUKAN DATA: rencana waktu perbaikan dan pemasangan, bila sudah ditetapkan bersama Talenta Muda.]

## 4.8 Hasil Pengujian

Pengujian utama dilakukan pada 7 Desember 2026 di lingkungan lokal terisolasi: server Laravel `127.0.0.1:8765` dengan basis data uji baru `talenta_muda_skripsi_uji`, bukan server dan basis data situs talenta-muda.id. Lingkungan terpisah ini dipakai agar pengujian, termasuk kasus negatif yang membuka dan mengubah data, tidak mengenai data peserta pelaksanaan 1 Juli 2026. Data uji bersifat sintetis. Skrip dan log pengujian disimpan di folder `bukti_pengujian/` (Lampiran 7). Pada 13 Desember 2026, setelah ada perubahan kode, pengujian *black box* dan verifikasi perhitungan dijalankan ulang dengan skrip yang sama pada basis data uji baru (subbab 4.8.5).

### 4.8.1 Pengujian *Black Box* Aplikasi Web dan REST API

Pengujian dijalankan dengan skrip `bukti_pengujian/skrip/blackbox.py`, yang mengirim permintaan HTTP dan memeriksa respons serta isi basis data. Kasus uji dikelompokkan menjadi: A autentikasi dan hak akses, B registrasi web dan API, C fungsi Admin, D fungsi User, E pelaksanaan tes, dan F keamanan serta validasi data.

**Tabel 4.65 Hasil Pengujian *Black Box* Aplikasi Web dan REST API**

| No | Fitur | Aktivitas pengujian | Hasil yang diharapkan | Hasil pengujian | Status |
|---|---|---|---|---|---|
| | **A. Autentikasi dan hak akses** | | | | |
| BB-01 | Halaman login | Membuka /login | Form email dan password tampil | HTTP 200; form email dan password ditemukan | Sesuai |
| BB-02 | Login admin | Email admin dan password benar | Masuk ke dashboard admin (/admin) | HTTP 302 redirect ke /admin; GET /admin HTTP 200 | Sesuai |
| BB-03 | Login | Email benar, password salah | Kembali ke /login dengan pesan 'Password salah' | redirect ke /login; pesan: 'Password salah' | Sesuai |
| BB-04 | Login | Email tidak terdaftar | Kembali ke /login dengan pesan 'Akun tidak ditemukan' | redirect ke /login; pesan: 'Akun tidak ditemukan' | Sesuai |
| BB-05 | Hak akses | Membuka /admin, /guru, /siswa tanpa login | Dialihkan ke halaman awal (/) | /admin: HTTP 302 -> /; /guru: HTTP 302 -> /; /siswa: HTTP 302 -> / | Sesuai |
| BB-06 | Login user (guru) | Email dan password user benar | Masuk ke dashboard user (/guru) | redirect ke /guru; GET /guru HTTP 200 | Sesuai |
| BB-07 | Login peserta | Email peserta dan password benar | Masuk ke dashboard peserta (/siswa) | redirect ke /siswa; GET /siswa HTTP 200 | Sesuai |
| BB-08 | Hak akses | Peserta membuka /admin dan /guru | Akses ditolak (dialihkan) | /admin: HTTP 302 -> /; /guru: HTTP 302 -> / | Sesuai |
| BB-09 | Logout | Peserta logout lalu membuka /siswa | Session dihapus; /siswa dialihkan | /logout HTTP 302 -> /login; setelah logout GET /siswa HTTP 302 -> / | Sesuai |
| BB-10 | Login | Akun peserta berstatus nonaktif | Ditolak dengan pesan 'akun tidak aktif' | redirect ke /login; pesan: 'akun tidak aktif' | Sesuai |
| | **B. Registrasi web dan API** | | | | |
| BB-11 | Registrasi web | Membuka /register | Form tampil dengan pilihan batch aktif | HTTP 200; 6 opsi batch pada form | Sesuai |
| BB-12 | Registrasi web | Mengisi semua field dengan data valid | Akun tersimpan, aktif, password ter-hash; dialihkan ke /login | HTTP 302 -> /login; data tersimpan: ya (is_active=1, role=3, password ter-hash bcrypt=True) | Sesuai |
| BB-13 | Registrasi web | Mendaftar dengan email yang sudah dipakai | Ditolak dengan pesan email sudah terdaftar | HTTP 302 -> /register; jumlah akun dengan email itu tetap 1 (tidak terduplikasi); pesan yang tampil di bawah field: ['The email has already been taken.'] | Sesuai |
| BB-14 | API daftar batch | GET /api/kelas | JSON berisi batch berstatus aktif saja | HTTP 200; 6 batch dikirim, sama dengan batch berstatus aktif di DB: True | Sesuai |
| BB-15 | API registrasi | POST /api/register data valid | HTTP 201 | HTTP 201; respons: {"message":"Registrasi berhasil. Akun Anda sudah aktif, silakan login.","verification_required":false} | Sesuai |
| BB-16 | API registrasi | POST /api/register tanpa isi | HTTP 422 dengan pesan untuk 7 field | HTTP 422; field yang ditolak: email, gender, kelas_id, nama, password, tanggal_lahir, tempat_lahir; contoh pesan: 'Nama wajib diisi.' | Sesuai |
| BB-17 | API registrasi | POST /api/register email terdaftar | HTTP 422 | HTTP 422; pesan email: 'Email sudah terdaftar. Gunakan email lain atau masuk dengan email tersebut.' | Sesuai |
| BB-18 | API registrasi | POST /api/register format email salah | HTTP 422 | HTTP 422; pesan email: 'Email tidak valid. Periksa kembali alamat email Anda.' | Sesuai |
| | **C. Fungsi Admin** | | | | |
| BB-19 | Kelola peserta | Admin membuka daftar peserta | Daftar peserta tampil | HTTP 200; baris peserta sampel yang tampil: 42 | Sesuai |
| BB-20 | Kelola peserta | Admin menambah satu peserta | Data peserta tersimpan | HTTP 302 -> /admin/siswa; tersimpan: ['Peserta Tambahan Admin', '2', '1'] | Sesuai |
| BB-21 | Ekspor peserta | Admin mengunduh ekspor peserta | File Excel (.xlsx) terunduh | HTTP 200; Content-Type: application/vnd.openxmlformats-officedocument.spreadsheetml.sheet; attachment; filename=data-siswa.xlsx | Sesuai |
| BB-22 | Kelola batch | Admin membuka halaman batch | Daftar batch tampil | HTTP 200; halaman memuat 'Batch 1': True | Sesuai |
| BB-23 | Kelola batch | Admin menonaktifkan batch 6 | Status menjadi nonaktif dan batch hilang dari /api/kelas | HTTP 302; status batch 6: aktif -> nonaktif; /api/kelas sekarang: [1, 2, 3, 4, 5] | Sesuai |
| BB-24 | Hak akses | Mengubah status batch tanpa login | Ditolak; status tidak berubah | tanpa login: HTTP 302 -> /login; status batch 5 setelah permintaan: nonaktif | **Tidak Sesuai** |
| BB-25 | Kelola psikotes | Admin membuka halaman psikotes (mapel) | Halaman tampil | HTTP 200 | Sesuai |
| | **D. Fungsi User** | | | | |
| BB-26 | Kelola tes | User membuka daftar tes | Part 1.1 s.d. Part 5.3 tampil | HTTP 200; nama part yang ditemukan: 3/3 | Sesuai |
| BB-27 | Merge tes | User membuka daftar merge tes | Paket 'Tes Kepribadian' tampil | HTTP 200; memuat 'Tes Kepribadian': True | Sesuai |
| BB-28 | Laporan | User membuka halaman laporan | Tabel laporan tampil | HTTP 200; memuat tabel laporan (IQ CFIT): True | Sesuai |
| BB-29 | API laporan | GET /api/laporan/siswa?kelas_id=1 | JSON daftar peserta batch 1 | HTTP 200; jumlah baris peserta: 10 | Sesuai |
| BB-30 | Reset tes | User mereset Part 1.1 milik seorang peserta | Jawaban part itu terhapus dan waktu dikosongkan | HTTP 500; jawaban part1_1: 13 -> 13 baris; waktu_ujian: [['2026-11-11 09:21:00', '2026-11-11 10:51:00', '1']] | **Tidak Sesuai** |
| BB-31 | Hasil tes peserta | User membuka hasil tes seorang peserta | Halaman hasil tampil | HTTP 200 | Sesuai |
| | **E. Pelaksanaan tes** | | | | |
| BB-32 | Dashboard peserta | Peserta yang belum mulai membuka dashboard | Paket tes tampil | HTTP 200; paket 'Tes Kepribadian' tampil: True | Sesuai |
| BB-33 | Instruksi tes | Peserta membuka instruksi paket tes | Halaman instruksi/simulasi Part 1.1 tampil | HTTP 200; halaman instruksi tampil: True; baris waktu_ujian peserta: 10 | Sesuai |
| BB-34 | Lembar soal | Peserta membuka soal Part 1.1 | Lembar jawaban dibuat sebanyak jumlah soal | HTTP 200; lembar jawaban dibuat: 13 baris (soal part1_1 = 13) | Sesuai |
| BB-35 | Timer | Halaman soal mengirim waktu mulai | waktu_berakhir = waktu_mulai + durasi part (90 menit) | HTTP 200; waktu_mulai=2026-12-07 01:53:06; waktu_berakhir=2026-12-07 03:23:06; selisih 90 menit (ujian.jam=1, menit=30) | Sesuai |
| BB-36 | Timer | Waktu mulai dikirim ulang 30 menit kemudian | waktu_berakhir tidak berubah | HTTP 200; waktu_berakhir sebelum=2026-12-07 03:23:06, sesudah=2026-12-07 03:23:06 | Sesuai |
| BB-37 | Simpan jawaban | Peserta menyimpan satu jawaban benar dan satu salah | Kolom benar bernilai 1 dan 0 | HTTP 200; jawaban benar tersimpan ['B', '1'] ; jawaban salah tersimpan ['F', '0'] (format [jawaban, benar]) | Sesuai |
| BB-38 | Selesai part | Peserta mengirim Part 1.1 | Part ditandai selesai; peserta diarahkan ke Part 1.2 | HTTP 302 -> /siswa/instruksi/merge_ujian_1; waktu_ujian.selesai=1; langkah berikutnya mengarah ke Part 1.2: True | Sesuai |
| | **F. Keamanan dan validasi data** | | | | |
| BB-39 | Keamanan | Peserta mengirim simpan_pg dengan id jawaban milik peserta lain | Ditolak; jawaban peserta lain tidak berubah | jawaban milik peserta lain sebelum='c', sesudah permintaan='x' (dipulihkan setelah uji) | **Tidak Sesuai** |
| BB-40 | Keamanan | Membuka /api/laporan/siswa/1/semua-nilai tanpa login | Ditolak (401/403) | tanpa login: HTTP 200; data nilai peserta dikirim: True | **Tidak Sesuai** |
| BB-41 | Keamanan | Login dengan token CSRF palsu | Ditolak (HTTP 419) | token CSRF salah: HTTP 419 | Sesuai |
| BB-42 | Validasi data | POST /api/register dengan kelas_id yang tidak ada (999) | HTTP 422 (batch harus valid) | HTTP 201; akun tersimpan dengan kelas_id 999 | **Tidak Sesuai** |
| BB-43 | Validasi data | Admin membuka daftar dan ekspor peserta setelah kasus sebelumnya | Halaman tetap tampil (HTTP 200) | setelah ada peserta dengan kelas_id 999: GET /admin/siswa HTTP 500; GET /admin/ekspor_siswa HTTP 500 | **Tidak Sesuai** |

Sumber: `bukti_pengujian/hasil_blackbox.json` dan `log_blackbox.txt`. Pada BB-39, jawaban peserta lain dipulihkan setelah pengujian.

### 4.8.2 Pengujian Fungsional Aplikasi Android

Pengujian dijalankan pada *build* web dari salinan proyek Flutter, di Chrome dengan ukuran layar 411×731, dan terhubung ke server uji. Langkahnya dijalankan dengan skrip `bukti_pengujian/skrip/flutter_shot.mjs`.

**Tabel 4.66 Hasil Pengujian Fungsional Aplikasi Android**

| No | Fitur | Aktivitas pengujian | Hasil yang diharapkan | Hasil pengujian | Status |
|---|---|---|---|---|---|
| FL-01 | Splash | Membuka aplikasi | Splash tampil lalu berpindah ke halaman masuk | Splash tampil, kemudian halaman masuk tampil | Sesuai |
| FL-02 | Registrasi | Membuka halaman daftar dan pemilih batch | Batch aktif diambil dari server | Batch 1–6 tampil dari `/api/kelas` | Sesuai |
| FL-03 | Registrasi | Mengisi data valid dan mendaftar | Akun tersimpan di server dan dialog berhasil tampil | Dialog "Registrasi Berhasil" tampil; akun tersimpan di basis data uji (batch 1, aktif, password bcrypt) | Sesuai |
| FL-04 | Login | Login dengan akun hasil registrasi | Masuk ke beranda | Ditolak: "Email/No. Peserta atau password salah. Periksa kembali data Anda." karena login masih memakai data contoh | Tidak Sesuai |
| FL-05 | Login | Login dengan akun contoh | Masuk ke beranda | Beranda tampil | Sesuai |
| FL-06 | Ujian | Membaca petunjuk, mencentang, dan memulai | Soal 1 tampil dengan sisa waktu | Soal 1 tampil; "Sisa waktu 1 jam 30 menit" | Sesuai |
| FL-07 | Ujian | Menjawab, menandai ragu-ragu, membuka daftar soal | Status soal tercatat | Terjawab 3, Ragu-ragu 1, Belum 117 | Sesuai |
| FL-08 | Ujian | Menekan "Selesaikan" dan mengonfirmasi | Hasil tampil dengan skor `round(benar/120 × 100)` | Skor 1/100 (1 benar, 2 salah, 117 tidak dijawab) | Sesuai |
| FL-09 | Hasil dan riwayat | Membuka detail hasil dan riwayat | Ujian baru tercatat di riwayat | Entri baru "Skor 1 / 100" tampil bersama data contoh | Sesuai |
| FL-10 | Profil | Membuka layar profil | Layar tampil | Layar profil tampil dengan data contoh | Sesuai |

Sumber: `bukti_pengujian/log_tangkapan_layar/_log_flutter_*.json` dan tangkapan layar Gambar 4.47 s.d. 4.63.

Pada laporan pengujian 7 Desember 2026, FL-10 juga mencakup layar pengaturan. Pemeriksaan ulang menunjukkan bahwa tangkapan layar setelah menekan Pengaturan Aplikasi (`android_18_pengaturan.png`) identik dengan layar riwayat (`android_16_riwayat.png`). Artinya, layar pengaturan tidak terbukti tampil, sehingga layar tersebut dikeluarkan dari FL-10 dan dicatat sebagai belum diuji.

FL-05 sampai FL-10 menguji antarmuka yang masih memakai data contoh. Hasil "Sesuai" pada kasus-kasus ini berarti antarmuka bekerja sesuai rancangannya, **bukan** bahwa fitur tersebut sudah terhubung ke server.

### 4.8.3 Uji Otomatis Aplikasi Flutter

Uji otomatis dijalankan dengan perintah `flutter test --no-pub`. Hasilnya, 29 dari 29 tes lulus.

**Tabel 4.67 Hasil Uji Otomatis Flutter**

| No | Berkas uji | Jumlah tes | Cakupan | Hasil |
|---|---|---:|---|---|
| 1 | `dummy_data_test.dart` | 10 | Bank soal contoh (120 soal, 5 pilihan, kunci valid, tidak ada pilihan ganda, deterministik); perhitungan skor; login contoh | Lulus |
| 2 | `exam_controller_test.dart` | 5 | Memilih jawaban, ragu-ragu, batas navigasi, timer dan penguncian jawaban saat waktu habis, durasi pengerjaan | Lulus |
| 3 | `api_registration_repository_test.dart` | 5 | Membaca `/api/kelas`, isian registrasi, `verification_required`, pesan validasi 422, galat server dan koneksi (memakai *mock* HTTP) | Lulus |
| 4 | `register_flow_test.dart` | 3 | Alur daftar lalu kembali ke login, pesan verifikasi email, formulir tidak terpotong di layar kecil | Lulus |
| 5 | `app_flow_test.dart` | 4 | Alur lengkap pada layar 320×568, 411×731, teks 1,3×, dan tablet 800×1280 | Lulus |
| 6 | `exam_time_up_test.dart` | 1 | Jawaban tersimpan otomatis dan hasil tampil saat waktu habis | Lulus |
| 7 | `login_keyboard_test.dart` | 1 | Halaman login tetap dapat digulir saat papan ketik terbuka | Lulus |
| | **Jumlah** | **29** | | **29 lulus** |

Sumber: `bukti_pengujian/log_flutter_test.txt` dan `hasil_flutter_test.jsonl`.

### 4.8.4 Verifikasi Perhitungan Skor

Rumus pada subbab 4.3.4 diimplementasikan ulang secara independen dengan skrip `bukti_pengujian/skrip/verify_scoring.py`. Skrip ini menghitung skor langsung dari jawaban mentah di basis data, lalu hasilnya dibandingkan dengan keluaran API aplikasi untuk 14 peserta sintetis (`SAMPEL-001` s.d. `SAMPEL-014`). Usia dihitung sampai 7 Desember 2026.

**Tabel 4.68 Hasil Verifikasi Perhitungan Skor**

| No | Peserta | Usia | Skor mentah CFIT (independen / aplikasi) | IQ (independen / aplikasi) | Kualifikasi (independen / aplikasi) | Part 3, Part 4, domain, skala | Status |
|---|---|---|---|---|---|---|---|
| VR-01 | SAMPEL-001 | 23,75 | 47 / 47 | 176 / 176 | GENIUS / GENIUS | Sama | Sesuai |
| VR-02 | SAMPEL-002 | 22,33 | 49 / 49 | 183 / 183 | GENIUS / GENIUS | Sama | Sesuai |
| VR-03 | SAMPEL-003 | 24,00 | 36 / 36 | 142 / 142 | VERY SUPERIOR / VERY SUPERIOR | Sama | Sesuai |
| VR-04 | SAMPEL-004 | 23,50 | 39 / 39 | 152 / 152 | VERY SUPERIOR / VERY SUPERIOR | Sama | Sesuai |
| VR-05 | SAMPEL-005 | 22,83 | 33 / 33 | 133 / 133 | SUPERIOR / SUPERIOR | Sama | Sesuai |
| VR-06 | SAMPEL-006 | 23,25 | 26 / 26 | 113 / 113 | HIGH AVERAGE / HIGH AVERAGE | Sama | Sesuai |
| VR-07 | SAMPEL-007 | 24,58 | 10 / 10 | 63 / 63 | MENTALLY DEFECTIVE / MENTALLY DEFECTIVE | Sama | Sesuai |
| VR-08 | SAMPEL-008 | 21,92 | 1 / 1 | 40 / 40 | MENTALLY DEFECTIVE / MENTALLY DEFECTIVE | Sama | Sesuai |
| VR-09 | SAMPEL-009 | 23,25 | 25 / 25 | 109 / 109 | AVERAGE / AVERAGE | Sama | Sesuai |
| VR-10 | SAMPEL-010 | 24,42 | 31 / 31 | 128 / 128 | SUPERIOR / SUPERIOR | Sama | Sesuai |
| VR-11 | SAMPEL-011 | 22,67 | 32 / 32 | 131 / 131 | SUPERIOR / SUPERIOR | Sama | Sesuai |
| VR-12 | SAMPEL-012 | 23,17 | 30 / 30 | 124 / 124 | SUPERIOR / SUPERIOR | Sama | Sesuai |
| VR-13 | SAMPEL-013 | 24,83 | 0 / 0 | **38 / 168** | **MENTALLY DEFECTIVE / VERY SUPERIOR** | Sama | **Tidak Sesuai** |
| VR-14 | SAMPEL-014 | 22,17 | 5 / 5 | 48 / 48 | MENTALLY DEFECTIVE / MENTALLY DEFECTIVE | Sama | Sesuai |

Sumber: `bukti_pengujian/hasil_verifikasi_rumus.json` dan `log_verifikasi.txt`. Rincian skor Part 3, Part 4, domain, dan skala per peserta disajikan pada Lampiran 6.

Angka IQ pada tabel ini berasal dari data sintetis dan **tidak bermakna psikologis**. "Sesuai" berarti aplikasi konsisten dengan rumus yang didokumentasikan, bukan bahwa rumusnya benar secara psikometrik.

### 4.8.5 Pengujian Ulang setelah Perubahan Kode

Pada 13 Desember 2026 dilakukan perubahan kode (*commit* a211c62). Fungsi `simpan_essay` dan `ragu_essay` diubah agar hanya memperbarui jawaban milik peserta yang login dan mencocokkan baris berdasarkan `detail_ujian_id`. Alamat penyimpanan jawaban pada halaman soal isian mandiri juga diperbaiki, dan ringkasan jumlah data pada dashboard Admin ditata ulang. Untuk memastikan hasil pengujian masih berlaku pada kode terkini, pengujian *black box* dan verifikasi perhitungan dijalankan ulang dengan skrip yang sama. Pengujian ulang memakai basis data uji baru (`talenta_muda_skripsi_regresi`) yang disiapkan dengan migrasi dan *seeder* yang sama. Sebelum pengujian, dipastikan bahwa server uji membaca basis data lokal, bukan basis data situs talenta-muda.id. Hasilnya ditunjukkan pada Tabel 4.69.

**Tabel 4.69 Hasil Pengujian Ulang 13 Desember 2026**

| No | Pengujian | 7 Desember 2026 | 13 Desember 2026 (*commit* a211c62) | Keterangan |
|---|---|---|---|---|
| 1 | *Black box* aplikasi web dan REST API (43 kasus) | 37 sesuai, 6 tidak sesuai | 37 sesuai, 6 tidak sesuai | Status setiap kasus sama. Kasus yang tidak sesuai tetap BB-24, BB-30, BB-39, BB-40, BB-42, dan BB-43 |
| 2 | Verifikasi perhitungan dengan data *seeder* apa adanya | 13 dari 14 sesuai | 14 dari 14 sesuai | Pada data 13 Desember, tidak ada peserta sintetis dengan skor mentah 0 (SAMPEL-013 memperoleh skor mentah 1) |
| 3 | Verifikasi perhitungan dengan nilai batas skor mentah 0 | – | 13 dari 14 sesuai | Jawaban CFIT SAMPEL-013 dibuat salah semua. Aplikasi memberi IQ 168, sedangkan perhitungan independen memberi 38 (P-12) |
| 4 | Pemeriksaan tambahan PT-01: `GET /api/laporan/siswa` tanpa login | – | HTTP 200; respons memuat kolom `email`, `tanggal_lahir`, dan `password` (*hash* bcrypt) | Memperluas temuan T-01. Model `Siswa` tidak menyembunyikan kolom tersebut (`$hidden`) |

Sumber: `bukti_pengujian/regresi_20261213/` (`hasil_blackbox_regresi.json`, `log_blackbox_regresi.txt`, `hasil_verifikasi_regresi.json`, `log_verifikasi_regresi.txt`, `cek_api_laporan_siswa.txt`). Nilai *hash* dan data peserta tidak dicatat dalam berkas bukti.

Baris kedua dan ketiga menunjukkan bahwa data sintetis tidak selalu memuat kasus batas. Karena itu, skor mentah 0 diuji secara eksplisit dengan teknik analisis nilai batas (Myers dkk., 2011). Hasilnya, temuan P-12 masih ada pada kode terkini. Perubahan fungsi `simpan_essay` tidak tercakup oleh 43 kasus *black box* yang ada, karena BB-39 menguji fungsi `simpan_pg`, yang tidak berubah. Kode aplikasi Flutter tidak berubah sejak 7 Desember 2026, sehingga uji fungsional dan uji otomatis Flutter tidak diulang.

Baris keempat berasal dari pemeriksaan tambahan yang dilakukan setelah penyusun mendapati bahwa kolom Usia pada laporan selalu kosong (Gambar 4.31). Penelusuran respons `GET /api/laporan/siswa` menunjukkan bahwa *endpoint* ini mengembalikan seluruh kolom tabel `siswa`, termasuk *hash* password, kepada siapa pun tanpa login. *Hash* bcrypt tidak dapat dibalik secara langsung, tetapi tetap memungkinkan penebakan password secara luring, sehingga temuan ini memperberat T-01.

### 4.8.6 Rekapitulasi Hasil Pengujian

**Tabel 4.70 Rekapitulasi Hasil Pengujian**

| No | Jenis pengujian | Jumlah kasus | Sesuai | Tidak sesuai |
|---|---|---:|---:|---:|
| 1 | *Black box* aplikasi web dan REST API | 43 | 37 | 6 |
| 2 | Fungsional aplikasi Android | 10 | 9 | 1 |
| 3 | Uji otomatis Flutter | 29 | 29 | 0 |
| 4 | Verifikasi perhitungan skor | 14 | 13 | 1 |

Sumber: Tabel 4.65 s.d. Tabel 4.68. Pengujian ulang pada 13 Desember 2026 menghasilkan status yang sama (Tabel 4.69).

Hasil pengujian dapat diringkas sebagai berikut:

1. **Fungsi utama berjalan.** Login, pembatasan menu berdasarkan peran, registrasi web dan API, pengelolaan data, penyusunan paket, pelaksanaan tes berwaktu, penyimpanan jawaban, dan laporan berjalan sesuai harapan (BB-01 s.d. BB-23, BB-25 s.d. BB-29, BB-31 s.d. BB-38, BB-41).
2. **Pengendalian akses belum lengkap.** Ketiga kasus keamanan yang gagal (BB-24, BB-39, BB-40) termasuk kategori *Broken Access Control* (OWASP Foundation, 2021). Kasus ini tidak akan terdeteksi bila pengujian hanya memakai kasus positif.
3. **Validasi dan penanganan data tidak valid lemah.** BB-42 dan BB-43 menunjukkan bahwa satu data dengan batch fiktif membuat halaman admin gagal. Tidak adanya *foreign key* (T-07) membuat basis data tidak dapat mencegah keadaan ini.
4. **Reset tes gagal** (BB-30) karena kolom yang tidak boleh kosong diisi `null`.
5. **Perhitungan skor konsisten dengan rumus,** kecuali untuk skor mentah 0 (VR-13, P-12). Konsistensi ini tidak menjawab apakah rumusnya sesuai pedoman instrumen. Hal tersebut memerlukan peninjauan psikolog (P-01 s.d. P-05, P-13).
6. **Aplikasi Android** sudah terhubung ke server untuk registrasi (FL-02, FL-03), tetapi akun hasil registrasi belum dapat dipakai login di aplikasi (FL-04).

### 4.8.7 Pembahasan

**A. Kesesuaian hasil implementasi dengan kebutuhan sistem**

Tabel 4.71 membandingkan *final draft* kebutuhan (Tabel 3.7 dan Tabel 3.8) dengan bukti implementasi dan hasil pengujian.

**Tabel 4.71 Kesesuaian Hasil Implementasi dengan Kebutuhan**

| No | Kebutuhan (*final draft*) | Bukti | Status |
|---|---|---|---|
| 1 | Login dan logout untuk tiga peran | BB-01 s.d. BB-10 | Terpenuhi |
| 2 | Registrasi peserta melalui web dan Android | BB-11 s.d. BB-18, FL-02, FL-03 | Terpenuhi, tetapi batch belum divalidasi (BB-42) |
| 3 | Pengelolaan peserta, User, batch, psikotes, dan relasi | BB-19 s.d. BB-25, Gambar 4.20–4.25 | Terpenuhi sebagian: status batch dapat diubah tanpa login (BB-24) dan daftar peserta gagal bila ada batch tidak valid (BB-43) |
| 4 | Penyusunan tes per part, instruksi, contoh soal, dan paket tes | BB-26, BB-27, Gambar 4.27–4.30 | Terpenuhi; penyusunan butir baru belum diuji dengan kasus *black box* |
| 5 | Pelaksanaan tes berwaktu, penyimpanan jawaban, dan pengiriman otomatis | BB-32 s.d. BB-38, Gambar 4.37–4.46 | Terpenuhi; waktu mulai masih dari jam perangkat (T-08) |
| 6 | Penilaian otomatis | VR-01 s.d. VR-14, Tabel 4.69 | Terpenuhi kecuali skor mentah 0 (P-12); aturan penilaian perlu peninjauan psikolog |
| 7 | Laporan hasil, grafik, PDF, dan Excel | BB-28, BB-29, BB-31, Gambar 4.31–4.36 | Terpenuhi |
| 8 | Reset tes peserta | BB-30 | Belum terpenuhi (HTTP 500) |
| 9 | Catatan dan rekomendasi psikolog | – | Belum diimplementasikan (usulan) |
| 10 | Akses data hanya untuk pihak berwenang | BB-24, BB-39, BB-40, PT-01 | Belum terpenuhi |
| 11 | *Hash* password, CSRF, regenerasi *session* | BB-12, BB-41, T-10 | Sebagian; *session* belum diregenerasi |
| 12 | Integritas data | BB-42, BB-43, T-07 | Belum terpenuhi |
| 13 | Waktu tes ditentukan server | T-08 | Belum terpenuhi |
| 14 | Skor sesuai pedoman instrumen | P-01 s.d. P-13 | Perlu peninjauan psikolog |
| 15 | Bahasa antarmuka konsisten | BB-13, T-11 | Sebagian |
| 16 | Dokumentasi rancangan | Subbab 4.2 s.d. 4.4 | Terpenuhi |

Sumber: Tabel 3.7, Tabel 3.8, dan hasil pengujian subbab 4.8.1 s.d. 4.8.5.

Dari sembilan kebutuhan fungsional, enam terpenuhi (empat di antaranya dengan catatan), satu terpenuhi sebagian, satu belum terpenuhi, dan satu masih berupa usulan. Dari tujuh kebutuhan nonfungsional, satu terpenuhi, dua terpenuhi sebagian, tiga belum terpenuhi, dan satu memerlukan peninjauan psikolog. Pola ini menunjukkan bahwa fungsi pelaksanaan psikotes sudah tersedia, sedangkan kekurangan utamanya ada pada aspek keamanan dan kendali, sesuai pengelompokan aspek tes berbasis komputer oleh International Test Commission (2006).

**B. Kelebihan sistem**

Berdasarkan hasil implementasi dan pengujian, kelebihan sistem adalah sebagai berikut:

1. **Penilaian otomatis yang konsisten.** Skor mentah, skor IQ berdasarkan norma usia, kualifikasi, serta skor *facet*, domain, dan skala dihitung oleh sistem dan sama dengan perhitungan independen untuk semua peserta sintetis, kecuali kasus skor mentah 0. Pekerjaan yang pada cara tertulis memerlukan sekitar 15 sampai 20 menit per peserta tidak lagi dikerjakan manual.
2. **Waktu setiap part terkendali.** Waktu berakhir ditetapkan sekali dan tidak berubah saat halaman dimuat ulang (BB-35, BB-36), dan jawaban dikirim otomatis saat waktu habis.
3. **Satu sumber data untuk web dan Android.** Registrasi web dan Android memakai layanan yang sama dan tersimpan di basis data yang sama (BB-12, BB-15, FL-03).
4. **Laporan lengkap bagi penguji.** Laporan menyajikan tabel skor, grafik, PDF, dan Excel dari satu halaman.
5. **Rancangan dan pengujian dapat ditelusuri dan diulang.** Diagram, rumus penilaian, dan kasus uji dirujuk ke kode, dan skrip pengujian terbukti dapat dijalankan ulang pada kode yang berubah (subbab 4.8.5).

**C. Keterbatasan sistem**

1. Pengendalian akses belum lengkap pada API laporan, yang juga mengirim *hash* password peserta (PT-01), pada penyimpanan jawaban pilihan ganda, dan pada pengubah status batch (T-01 s.d. T-03), serta pada beberapa rute lain yang belum diuji (T-14).
2. Validasi batch dan integritas referensial belum dijaga (T-05 s.d. T-07).
3. Waktu mulai tes masih diambil dari jam perangkat peserta (T-08).
4. Skor mentah 0 dipetakan ke IQ yang salah (P-12), dan sebagian aturan penilaian serta asal tabel norma belum terdokumentasi (P-01 s.d. P-11, P-13).
5. Penilaian dijalankan saat laporan dibuka, dan usia dihitung sampai tanggal laporan dibuka, bukan sampai tanggal tes (subbab 4.3.4).
6. Catatan dan rekomendasi psikolog belum tersimpan di sistem.
7. Aplikasi Android baru terhubung ke server pada fitur registrasi (T-13).

**D. Kendala selama pengembangan dan penelitian**

1. **Data produksi tidak dapat dipakai untuk pengujian.** Basis data situs talenta-muda.id memuat data peserta pelaksanaan 1 Juli 2026, sedangkan beberapa kasus uji mengubah data. Karena itu, pengujian dijalankan pada lingkungan lokal dengan data sintetis.
2. **Rancangan tidak terdokumentasi sejak awal.** Diagram dan rancangan basis data dalam bab ini disusun ulang dari kode sumber dan riwayat Git, yang menunjukkan pengembangan bertahap per kelompok fitur.
3. **Dokumen sumber instrumen tidak tersedia.** Identitas instrumen, asal tabel norma, dan pedoman skoring tidak tercantum di kode maupun dokumen proyek, sehingga ketepatan norma tidak dapat dinilai (BAB II subbab 2.2.4).
4. **Perangkat Android fisik tidak dipakai.** Pengujian aplikasi Android dijalankan pada *build* web Flutter dengan ukuran layar ponsel.
5. **Data sintetis tidak selalu memuat kasus batas.** Pada pengujian ulang, kasus skor mentah 0 harus dibuat secara eksplisit (subbab 4.8.5).

**E. Hubungan hasil penelitian dengan tujuan penelitian**

Tujuan pertama, yaitu menganalisis proses yang berjalan dan masalahnya, dijawab pada BAB III melalui perbandingan psikotes tertulis dengan aplikasi web serta daftar masalah pada subbab 3.3. Tujuan kedua, yaitu merancang dan membangun sistem web dan Android, dijawab pada subbab 4.1 sampai 4.7. Pada subbab tersebut, aplikasi web dan REST API terbangun lengkap, sedangkan aplikasi Android baru terhubung pada fitur registrasi. Tujuan ketiga, yaitu mengetahui hasil pengujian dan kesesuaian perhitungan, dijawab pada subbab 4.8, termasuk kasus yang tidak sesuai harapan dan batasan pengujiannya.

**F. Batasan pengujian**

Belum ada pengujian pada perangkat Android fisik, uji beban, uji penetrasi menyeluruh, maupun uji penerimaan pengguna. Beberapa fungsi pengelolaan juga belum diuji, misalnya ubah dan hapus data, penyusunan butir soal baru, dan pengaturan email. Rute yang tercatat pada temuan T-14 juga belum diuji. Pengujian tidak dijalankan langsung pada situs talenta-muda.id, sehingga kesamaan versi kode di situs dengan versi yang diuji perlu dipastikan.
