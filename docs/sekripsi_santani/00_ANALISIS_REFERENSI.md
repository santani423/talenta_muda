# 00 — Analisis Dokumen Referensi (Skripsi Sari)

Dokumen ini mencatat hasil pembacaan seluruh berkas di `docs/refrensi_laporan/skripsi_sari`. Skripsi tersebut dipakai **hanya** sebagai acuan struktur dan sistematika penulisan. Judul, tema, latar belakang, rumusan masalah, landasan teori, metode, data, pembahasan, kesimpulan, dan kalimatnya tidak diambil untuk skripsi Santani. Data pribadi penulis referensi (riwayat hidup, kontak, nilai, identitas pada sertifikat) juga tidak dikutip di sini.

Berkas referensi tidak diubah. Pembacaan dilakukan dengan mengekstrak teks PDF ke folder sementara di luar proyek, sedangkan halaman bergambar (diagram, tangkapan layar, lampiran pindaian) dilihat per halaman.

---

## 1. Cakupan berkas yang dibaca

| Folder | Isi | Catatan pembacaan |
|---|---|---|
| FOLDER 1 | Sampul, lembar pengesahan pembimbing, lembar pengesahan penguji, lembar keaslian, abstrak, *abstract*, kata pengantar, daftar gambar, daftar tabel, daftar simbol, daftar lampiran (11 PDF) | Dibaca seluruhnya untuk format halaman depan |
| FOLDER 2 | Daftar isi, BAB I–V, daftar pustaka, lampiran (8 PDF) | Dibaca seluruhnya. Diagram dan tangkapan layar BAB III–IV serta lampiran dilihat per halaman |
| FOLDER 3 | Naskah jurnal, salindia presentasi, portofolio/poster (3 PDF) | Dibaca untuk mengetahui luaran pendamping skripsi |
| FOLDER 4 | Arsip kode sumber aplikasi referensi (`.zip`, CodeIgniter 3) | Daftar berkas dan nama *controller* diperiksa. Isinya tidak relevan dengan aplikasi psikotes |
| Akar `refrensi_laporan/` | `drive-download-…zip` | Isinya sama dengan keempat folder di atas (23 berkas). Tidak diekstrak ke proyek |

---

## 2. Struktur lengkap skripsi referensi

### 2.1 Bagian awal

| Urutan | Bagian | Nomor halaman | Format yang teramati |
|---|---|---|---|
| 1 | Sampul | – | Judul, kata "SKRIPSI", "Disusun oleh" (NIM, nama), program studi, fakultas, institusi, kota, tahun |
| 2 | Lembar Pengesahan Skripsi | – | Identitas mahasiswa dan judul dalam tabel, lalu tanda tangan pejabat |
| 3 | Lembar Persetujuan Pembimbing | – | Tabel NIM, nama, program studi, fakultas, jenjang, judul; tanda tangan pembimbing |
| 4 | Lembar Persetujuan Penguji | – | Format sama; tanda tangan penguji |
| 5 | Lembar Keaslian Skripsi | – | Pernyataan keaslian, bermaterai, bertanda tangan |
| 6 | Abstrak | i | Satu halaman bahasa Indonesia, diikuti kata kunci |
| 7 | *Abstract* | ii | Terjemahan bahasa Inggris dengan *keywords* |
| 8 | Kata Pengantar | iii | Ucapan terima kasih berurutan kepada pimpinan institusi, pembimbing, keluarga |
| 9 | Daftar Isi | v | Judul subbab sampai tiga tingkat, dengan nomor halaman |
| 10 | Daftar Gambar | ix | Nomor dan judul gambar per bab |
| 11 | Daftar Tabel | xi | Nomor dan judul tabel per bab |
| 12 | Daftar Simbol | xiii | Tabel per jenis diagram (No, Gambar, Nama, Keterangan), diberi sumber "diolah oleh penulis berdasarkan …" |
| 13 | Daftar Lampiran | xv | Nomor dan nama lampiran |

### 2.2 Isi (BAB I–V)

| Bab | Subbab | Isi yang diharapkan (deskripsi struktur, bukan kutipan) |
|---|---|---|
| **BAB I PENDAHULUAN** | 1.1 Latar Belakang | Konteks objek, kondisi saat ini, masalah, dan alasan pengembangan sistem |
| | 1.2 Identifikasi Masalah | Daftar masalah bernomor |
| | 1.3 Rumusan Masalah | Tiga pertanyaan; butir terakhir tentang hasil pengujian *black box* |
| | 1.4 Ruang Lingkup Penelitian | Batas area, objek, fungsi sistem, pengguna, teknologi/platform |
| | 1.5 Tujuan dan Manfaat | 1.5.1 Tujuan (sejajar dengan rumusan), 1.5.2 Manfaat |
| | 1.6 Metode Penelitian | 1.6.1 Jenis penelitian, 1.6.2 Metode pengumpulan data (observasi, wawancara, studi dokumentasi, studi pustaka), 1.6.3 Metode pengembangan (1.6.3.1 SDLC, 1.6.3.2 *Waterfall* + gambar tahapan) |
| | 1.7 Sistematika Penulisan | Tabel dua kolom: BAB dan uraian isinya |
| **BAB II LANDASAN TEORI** | 2.1 Teori-Teori Dasar atau Umum | Konsep sistem, informasi, sistem informasi, perancangan sistem, SDLC |
| | 2.2 Teori Khusus | Konsep yang khas untuk domain penelitian; 2.2.x Penelitian Terdahulu; 2.2.x Landasan Variabel Penelitian |
| | 2.3 *Literature Review* | Tabel penelitian terdahulu (No, Penulis, Judul, Temuan/Relevansi) dan uraian perbedaan bernomor |
| **BAB III ANALISA SISTEM YANG BERJALAN** | 3.1 Gambaran Umum objek | Sejarah singkat, struktur organisasi (gambar), tabel wewenang dan tanggung jawab |
| | 3.2 Tata Laksana Sistem yang Berjalan | 3.2.1 *Activity diagram* sistem berjalan, 3.2.2 prosedur bernomor |
| | 3.3 Masalah yang Dihadapi | Daftar bernomor + "kesimpulan masalah" |
| | 3.4 Alternatif Pemecahan Masalah | Daftar bernomor + kesimpulan |
| | 3.5 *User Requirement* | 3.5.1 Elisitasi Tahap I (kebutuhan fungsional dan nonfungsional, kolom pernyataan kebutuhan, blok tanda tangan); 3.5.2 Tahap II (klasifikasi MDI: *Mandatory, Desirable, Inessential*); 3.5.3 Tahap III (TOE: *Technical, Operational, Economic* dengan nilai *High/Middle/Low*); 3.5.4 *Final Draft* Elisitasi (ditandatangani penyusun, *stakeholder*, pembimbing) |
| **BAB IV RANCANGAN SISTEM YANG DIUSULKAN** | 4.1 Usulan Prosedur yang Baru | Satu subbab per prosedur, langkah bernomor |
| | 4.2 Diagram Rancangan | 4.2.1 *Use case* + tabel deskripsi aktor + tabel deskripsi *use case* + tabel skenario per *use case* (Nama, Aktor, Deskripsi, Prakondisi, Pascakondisi, Skenario); 4.2.2 *Activity diagram* per proses; 4.2.3 *Sequence diagram* per proses; 4.2.4 *Class diagram* |
| | 4.3 Rancangan Basis Data | Tabel per entitas (Field, Type, Keterangan) |
| | 4.4 Rancangan *Prototype*/Tampilan | Rancangan tampilan per halaman |
| | 4.5 Tampilan yang Diusulkan | Tangkapan layar aplikasi jadi |
| | 4.6 Implementasi | 4.6.1 *Hardware*, 4.6.2 *Software*, 4.6.3 *Brainware*; masing-masing tabel (No, Keterangan, Spesifikasi, Fungsi) |
| | 4.7 Tabel Jadwal Implementasi | *Gantt chart* per bulan/minggu |
| | 4.8 Hasil Pengujian *Black Box* | Tabel (No, Fitur, Aktivitas Pengujian, Hasil yang Diharapkan, Hasil Pengujian, Status) |
| **BAB V PENUTUP** | 5.1 Simpulan | 5.1.1 Simpulan terhadap rumusan masalah (satu butir per rumusan), 5.1.2 Simpulan terhadap tujuan dan manfaat |
| | 5.1.3 Saran | Daftar bernomor |

### 2.3 Bagian akhir

| Bagian | Format yang teramati |
|---|---|
| Daftar Pustaka | Gaya APA (dihasilkan pengelola referensi), urut abjad nama penulis |
| Lampiran | Surat keterangan penelitian, surat keterangan implementasi, portofolio/poster, kartu bimbingan, hasil cek plagiarisme, lembar wawancara (tabel No/Pertanyaan/Jawaban + tanda tangan), sertifikat pendukung, daftar riwayat hidup |
| Luaran pendamping | Naskah jurnal, salindia presentasi, poster |

---

## 3. Pola penulisan yang akan diikuti

1. **Pola paragraf teori.** Setiap konsep dibahas dengan dua sampai tiga pendapat ahli dalam bentuk "Menurut Penulis (tahun), …" atau parafrase dengan sitasi "(Penulis, tahun)". Subbab ditutup dengan paragraf sintesis "Berdasarkan uraian tersebut, dapat disimpulkan bahwa …".
2. **Sitasi.** Format penulis–tahun. Untuk tiga penulis atau lebih dipakai "dkk.". Nomor halaman ditulis bila mengutip langsung (contoh pola: "Penulis dkk. (2023:121–124)").
3. **Gambar dan tabel.** Diberi nomor per bab (Gambar 4.1, Tabel 4.1). Judul tabel ditulis di atas tabel dan judul gambar di bawah gambar. Gambar olahan sendiri diberi keterangan sumber.
4. **Istilah asing** dicetak miring (*use case*, *black box*, *framework*).
5. **Nomor halaman.** Angka Romawi kecil untuk bagian awal dan angka Arab mulai BAB I.
6. **Tabel kebutuhan dan pengujian** memakai format kolom seperti pada bagian 2.2.

---

## 4. Hal yang tidak diambil dari referensi

| Aspek | Alasan |
|---|---|
| Judul, tema, objek penelitian, organisasi, dan sejarahnya | Penelitian Santani membahas aplikasi psikotes, sedangkan referensi membahas topik dan objek lain |
| Latar belakang, rumusan masalah, tujuan, manfaat | Harus disusun dari kondisi aplikasi psikotes |
| Isi landasan teori (definisi, kutipan, daftar pustaka) | Teori disusun ulang dari sumber yang diverifikasi sendiri (lihat `DAFTAR_PUSTAKA.md`) |
| Data wawancara, elisitasi, jadwal, hasil uji | Data Santani harus berasal dari kegiatan Santani sendiri |
| Kalimat dan paragraf | Tidak ada kalimat yang disalin |

---

## 5. Catatan kualitas pada referensi yang tidak ditiru

1. **Daftar pustaka.** Ada entri ganda dan entri yang formatnya rusak (keluaran pengelola referensi yang tidak dibersihkan). Pada skripsi Santani, setiap entri diperiksa satu per satu, dan sumber yang belum terverifikasi ditandai "kebutuhan referensi".
2. **Salah ketik pada judul subbab**, misalnya "Sitem" dan "Disusulkan". Judul subbab Santani ditulis dengan ejaan baku.
3. **Seluruh baris tabel *black box* berstatus "Valid"** dan kasus negatifnya terbatas (misalnya login gagal). Pada skripsi Santani, kasus negatif diperluas (akses tanpa login, data tidak valid, akses data milik pengguna lain). Hasil yang tidak sesuai harapan dilaporkan apa adanya.
4. **Diagram dan tangkapan layar tanpa rujukan ke kode.** Pada skripsi Santani, setiap diagram dicantumkan sumbernya di kode (lihat `diagram/README.md`).

---

## 6. Pemetaan struktur untuk skripsi Santani

Kerangka yang diusulkan pengguna menempatkan metode penelitian, analisis sistem, dan perancangan pada bab yang berbeda dari referensi. Sesuai arahan "prioritaskan struktur referensi", skripsi Santani mengikuti struktur referensi, dengan pemetaan berikut:

| Muatan yang diminta | Ditempatkan pada (struktur referensi) |
|---|---|
| Metode penelitian dan metode pengembangan | BAB I 1.6 |
| Landasan teori sistem, SDLC, UML, pengujian | BAB II 2.1 |
| Teori psikotes (CFIT, NEO PI-R, *Dark Factor*, MMPI-2), CBT, teknologi (Laravel, Flutter, REST API, MySQL) | BAB II 2.2 Teori Khusus |
| Penelitian terdahulu | BAB II 2.2.x dan 2.3 *Literature Review* |
| Analisis sistem berjalan dan masalah | BAB III 3.1–3.4 |
| Kebutuhan fungsional dan nonfungsional | BAB III 3.5 (elisitasi) |
| Use case, activity, sequence, class diagram | BAB IV 4.2 |
| ERD dan rancangan basis data | BAB IV 4.3 |
| Algoritma dan rumus penilaian | BAB IV 4.3 (subbab tambahan "Rancangan Algoritma Penilaian") |
| Tampilan web dan Android | BAB IV 4.4–4.5 |
| Implementasi Android, Web, API | BAB IV 4.6 |
| Pengujian *black box* dan verifikasi perhitungan | BAB IV 4.8 |
| Kesimpulan dan saran | BAB V |

Penamaan berkas mengikuti judul bab referensi: `BAB_III_ANALISA_SISTEM_YANG_BERJALAN.md` dan `BAB_IV_RANCANGAN_SISTEM_YANG_DIUSULKAN.md`.
