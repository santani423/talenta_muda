# 04 — Catatan Finalisasi Naskah (13 Desember 2026)

Dokumen ini mencatat penyusunan akhir BAB III sampai BAB V, kelengkapan akademik, dan presentasi sidang: keputusan yang diambil, perubahan pada bab yang sudah final, hasil verifikasi, dan data yang masih dibutuhkan dari penyusun.

## 1. Keputusan struktur

1. **Tidak ada BAB VI.** Struktur skripsi acuan program studi (`00_ANALISIS_REFERENSI.md`) dan Tabel 1.3 pada BAB I hanya sampai BAB V. Muatan "metodologi penelitian" sudah ada di BAB I subbab 1.6, sedangkan muatan "hasil dan pembahasan" ada di BAB IV (implementasi pada subbab 4.6, pengujian dan pembahasan pada subbab 4.8). Kelengkapan tambahan ditempatkan pada Daftar Pustaka dan Lampiran.
2. **Nama berkas.** Berkas yang diminta dengan nama `SKRIPSI_LENGKAP_BAB_III_VI.docx` dibuat dengan nama `final/SKRIPSI_LENGKAP_BAB_III_V.docx` agar sesuai dengan isinya.
3. **Gaya sitasi** tetap APA edisi ke-7, mengikuti BAB I dan BAB II.

## 2. Perubahan pada bab yang sudah final

| Bagian | Perubahan | Alasan |
|---|---|---|
| BAB I, Tabel 1.3 | Baris BAB IV ditambah "dan pembahasan"; baris BAB V ditambah "kelebihan dan keterbatasan sistem" | Menyesuaikan dengan subbab 4.8.7 dan 5.1.3 yang baru |
| BAB II, sumber Tabel 2.3 | Ditambah rujukan "Lampiran 4" | Daftar lengkap temuan T-01 s.d. T-15 kini ada di Lampiran 4 |
| `word/BAB_I_PENDAHULUAN.docx`, `word/BAB_II_LANDASAN_TEORI.docx`, `pdf/BAB_I_*.pdf`, `pdf/BAB_II_*.pdf` | Dibuat ulang dengan pembangun baru (`skripsi_build.py`, `build_docx.js`) | Satu format dan satu penomoran halaman untuk seluruh naskah. Isi dan nomor halaman BAB I (1–8) dan BAB II (9–23) tidak berubah |

## 3. Perubahan isi BAB III–V dan lampiran

- **BAB III** ditulis ulang: profil singkat dari data yang sudah dikonfirmasi, tabel pihak yang terlibat (menggantikan tabel jabatan berisi placeholder), *activity diagram* psikotes tertulis (Gambar 3.1, baru) dan sistem yang berjalan (Gambar 3.2), tabel perbandingan, serta masalah yang dibagi menjadi masalah cara tertulis (wawancara) dan masalah aplikasi web (audit dan pengujian). Nomor tabel elisitasi bergeser menjadi Tabel 3.3–3.8.
- **BAB IV** ditambah: penjelasan setiap diagram dan setiap tangkapan layar, ERD tiga bagian (Gambar 4.12–4.14), *class diagram* dengan operasi, subbab 4.6.4 Implementasi Program, jadwal sampai Desember 2026, subbab 4.8.5 Pengujian Ulang, 4.8.6 Rekapitulasi, dan 4.8.7 Pembahasan (kesesuaian dengan kebutuhan, kelebihan, keterbatasan, kendala, hubungan dengan tujuan). Nomor gambar mulai 4.13 bergeser +2.
- **BAB V** ditulis ulang: simpulan per rumusan masalah, pencapaian tujuan, 5.1.3 Kelebihan dan Keterbatasan, 5.1.4 Saran.
- **Lampiran** disusun ulang menjadi 11 lampiran. Daftar temuan T/P dan rincian verifikasi kini berada di lampiran, bukan lagi di berkas kerja `01_`/`02_`.

## 4. Diagram

Semua diagram digambar ulang agar terbaca pada halaman A4 dan memakai notasi standar:

| Gambar | Sumber | Keterangan |
|---|---|---|
| 3.1, 3.2, 4.2–4.6 | `word/skrip/activity_svg.py` | *Activity diagram* UML dengan *swimlane* vertikal, status awal/akhir, dan *merge node* |
| 4.1 | `word/skrip/use_case_svg.py` | Notasi UML (aktor, elips, batas sistem); menggantikan *flowchart* beremoji |
| 4.7–4.10 | `diagram/src/*.mmd` | Pesan diringkas agar lebar diagram ≤ 930 px |
| 4.11 | `diagram/src/g4_11_class_diagram.mmd` | Kelas inti beserta operasi; atribut lengkap ada di ERD dan tabel struktur |
| 4.12–4.14 | `diagram/src/g4_1[234]_erd_*.mmd` | ERD dibagi tiga bagian; atribut kunci saja |
| 4.15, 4.16 | `word/skrip/activity_svg.py` | *Flowchart* simbol ISO 5807 |
| 4.17 | `diagram/src/g4_17_arsitektur.mmd` | Tata letak vertikal |

## 5. Pengujian ulang dan koreksi bukti

1. **Pengujian ulang 13 Desember 2026** pada *commit* a211c62 dengan basis data lokal baru `talenta_muda_skripsi_regresi`. Sebelum pengujian, penanda pada tabel `kelas` dipakai untuk memastikan server membaca basis data lokal, bukan basis data hosting di `.env`. Hasilnya, 37/43 kasus *black box* sesuai, dengan status setiap kasus sama seperti 7 Desember. Verifikasi menghasilkan 14/14 sesuai pada data *seeder* apa adanya dan 13/14 sesuai pada uji nilai batas skor mentah 0, sehingga P-12 masih ada. Bukti: `bukti_pengujian/regresi_20261213/`.
2. **Temuan tambahan PT-01.** `GET /api/laporan/siswa` tanpa login mengirim `email`, `tanggal_lahir`, dan `password` (*hash* bcrypt), karena model `Siswa` tidak memakai `$hidden`. Bukti hanya mencatat nama kolom, bukan nilainya.
3. **Koreksi FL-10.** `screenshots/android/android_18_pengaturan.png` identik dengan `android_16_riwayat.png` (byte demi byte). Layar pengaturan tidak terbukti tampil, sehingga dikeluarkan dari FL-10 dan gambarnya tidak dimuat. Jumlah kasus FL tetap 10, dengan 9 sesuai.
4. **Privasi.** Kolom email pada `screenshots/web/web_05_admin_user.png` disamarkan, karena berisi alamat email akun User dari *seeder* proyek.

## 6. Verifikasi daftar pustaka

| Entri | Hasil | Sumber pemeriksaan |
|---|---|---|
| International Test Commission (2006) | DOI 10.1207/s15327574ijt0602_4, 6(2), 143–171 | Crossref |
| Moshagen dkk. (2020) | 32(2), 182–196 terkonfirmasi | Crossref |
| Lauterbach dkk. (2002) | DOI 10.1177/1073191102238197 ditambahkan | Crossref |
| Butcher dkk. (1990) | Judul dan penerbit terkonfirmasi | Katalog penerbit dan toko buku |
| Hanif dan Sumbawati (2019) | DOI di laman jurnal **tidak terdaftar** di doi.org (404), diganti URL artikel. PDF artikel mencetak Vol. 3 No. 2, 2019, hlm. 98–106, sedangkan arsip OJS mencantumkan Vol. 3 No. 3 (2018). Dipakai data yang tercetak di artikel | doi.org, laman jurnal, PDF artikel |
| Sugyanto dkk. (2022) | DOI **tidak terdaftar** di doi.org, diganti URL artikel; KOLONI 1(4), 859–868 | doi.org, laman jurnal |
| Jogiyanto (2005) | Judul memakai "&" sesuai katalog Perpusnas. Nomor edisi tidak dicantumkan karena katalog berbeda-beda | Katalog Perpusnas dan perpustakaan |

Semua 40 entri dikutip di naskah, dan semua kutipan di naskah memiliki entri (diperiksa dengan skrip).

## 7. Data yang masih dibutuhkan dari penyusun

| No | Data | Lokasi |
|---|---|---|
| 1 | NIM, nama lengkap, program studi, fakultas, institusi, kota, tahun, gelar | Sampul, lembar pengesahan dan persetujuan, keaslian, abstrak, kata pengantar, slide 1 dan 22 |
| 2 | Nama dan NIDN pembimbing, penguji, dan pejabat pengesah; tanggal dan hasil sidang | Halaman awal |
| 3 | Sejarah singkat, visi dan misi, serta struktur organisasi Talenta Muda | BAB III 3.1.1–3.1.3 (bila bagan ditambahkan, nomor Gambar 3.x bergeser) |
| 4 | Jabatan yang menjalankan peran Admin dan User, serta pihak yang menafsirkan hasil | BAB III 3.1.4 |
| 5 | Catatan observasi 1 Juli 2026 (jumlah peserta, tempat, perangkat, pengawasan, kendala) | BAB III 3.2 dan 3.3.2 |
| 6 | Tempat, tanggal, dan jawaban wawancara nomor 1, 3–6, dan 9–12 | Lampiran 2 |
| 7 | Spesifikasi server situs talenta-muda.id | BAB IV Tabel 4.60 |
| 8 | Rencana waktu perbaikan temuan dan pemasangan versi perbaikan | BAB IV 4.7 |
| 9 | Surat keterangan penelitian, kartu bimbingan, hasil cek kemiripan, daftar riwayat hidup | Lampiran 1, 9, 10, 11 |
| 10 | Kesepakatan dan tanda tangan elisitasi kebutuhan dengan *stakeholder* | BAB III 3.5 dan Lampiran 3 |

Konfirmasi yang diperlukan:

- Jawaban wawancara nomor 2, 7, dan 8 pada Lampiran 2 diringkas dari keterangan narasumber yang sudah dipakai di BAB I. Cocokkan dengan catatan wawancara.
- Pastikan versi kode di situs talenta-muda.id sama dengan versi yang diuji (*commit* a211c62).
- Data terbitan Hanif dan Sumbawati (2019) berbeda antara PDF dan arsip OJS. Ikuti kebijakan pembimbing bila berbeda.
- Ukuran huruf *class diagram* (Gambar 4.11) dan ERD bagian 2 (Gambar 4.13) kecil saat dicetak (sekitar 5 pt). Bila pembimbing meminta, kedua gambar dapat dipindah ke halaman *landscape*.
