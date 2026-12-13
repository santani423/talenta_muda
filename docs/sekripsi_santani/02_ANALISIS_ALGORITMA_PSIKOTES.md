# 02 — Analisis Algoritma Psikotes

Dokumen ini menjelaskan cara aplikasi melaksanakan dan menilai psikotes, **sebagaimana tertulis di kode**. Rumus di sini tidak ditambah atau diperbaiki. Hal yang tampak keliru atau belum memiliki dasar teori yang jelas ditandai sebagai temuan, atau sebagai hal yang **perlu diverifikasi melalui referensi ilmiah**.

Rujukan kode utama:

- `app/Http/Controllers/LaporanApiController.php`: `semuaNilai` (baris 60), `scorePg` (141), `scoreVisual` (174), `scoreEssay` (208), `scoreKuisoner` (248), `calcFacet` (301), `calcSekala` (379), `calcTScore` (443).
- `app/Http/Controllers/Service/UjianServiceController.php`: `startUjian` (403), `createOrRetrievePgSiswa` (486), `createOrRetrieveVisualSiswa` (522), `createOrRetrieveKuesionerSiswa` (563).
- `app/Http/Controllers/UjianSiswaController.php`: `simpan_pg` (941), `IQCFIT` (1138).
- `resources/views/guru/laporan/laporan_ujian_siswa.blade.php`: penyajian laporan, grafik, dan PDF.
- *Seeder* soal `database/seeders/Part*Seeder.php`, norma `SkorKalender.php`, klasifikasi `KlasifikasiIqSeeder.php`.

Butir soal tidak dikutip di dokumen ini maupun di naskah skripsi, untuk menjaga kerahasiaan alat tes.

---

## 1. Instrumen yang dimuat aplikasi dan dugaan asalnya

Kode dan *seeder* tidak menyebut nama instrumen resmi. Dugaan asal di bawah ini disimpulkan dari **struktur** (jumlah butir, bentuk jawaban, nama skala, label kolom laporan). Dugaan tersebut harus dikonfirmasi dengan dokumen sumber soal dari pemilik instrumen atau psikolog penanggung jawab.

| Part | Struktur di aplikasi | Dugaan instrumen | Kecocokan struktur | Status |
|---|---|---|---|---|
| 1.1–1.4 | 13 + 14 + 13 + 10 = 50 butir gambar. Part 1.2 meminta dua jawaban | *Culture Fair Intelligence Test* (CFIT) Skala 3 (Cattell, 1940; Cattell & Cattell, 1973): subtes *Series*, *Classifications*, *Matrices*, *Conditions* | Jumlah butir per subtes dan bentuk "pilih dua" pada subtes kedua cocok. Label laporan "IQ CFIT" | Perlu verifikasi manual IPAT, termasuk batas waktu standar per subtes. Di *seeder*, setiap part diberi 90 menit |
| 2 | 26 butir PG gambar | Diduga subtes penalaran matriks dari skala Wechsler (label kolom "MR" = *Matrix Reasoning*) | Jumlah butir belum dibandingkan dengan sumber resmi | **Perlu diverifikasi** |
| 3 | 17 soal cerita hitungan, jawaban angka, `nilai_tambahan` 5 | Diduga subtes Aritmetika (label "ARTH") | Belum dibandingkan | **Perlu diverifikasi** |
| 4 | 18 butir persamaan konsep, kunci berskor 2/1/0 | Diduga subtes *Similarities* skala Wechsler (label "SIM") (Wechsler, 2008) | Pola skor 2/1/0 cocok dengan cara penilaian subtes persamaan | **Perlu diverifikasi** |
| 5.1 | 240 butir Likert 5 pilihan, 5 domain × 6 *facet* × 8 butir. Nama *facet* sama dengan NEO PI-R | *Revised NEO Personality Inventory* (Costa & McCrae, 1992) | Jumlah butir, struktur domain/*facet*, dan skor 0–4 cocok | Dasar teori jelas. Izin penggunaan butir perlu dipastikan karena instrumen ini berlisensi |
| 5.2 | 70 butir Likert 5 pilihan, 12 skala (CRUD, EGO, FRUST, GRD, MACH, MD, NARC, PE, PSY, SAD, SC, SPITE) | *Dark Factor of Personality* D70 (Moshagen dkk., 2018; Moshagen dkk., 2020) | Nama 12 skala dan jumlah butir setiap skala sama dengan D70 (Moshagen dkk., 2020, Tabel 1). CRUD dan FRUST adalah *Amoralism-Crudelia* dan *Amoralism-Frustralia* (di aplikasi ditulis "Frustalia") | Sudah terverifikasi. Moshagen dkk. (2020) merancang D70 sebagai pengukur **satu faktor D**, sedangkan aplikasi melaporkan rata-rata per skala |
| 5.3 | 81 butir Benar/Salah: L 15, Mt 40, TRT 10, TRT1 11, TRT2 5 | Skala pada MMPI-2 (Butcher dkk., 1989): skala validitas L, skala tambahan Mt (*College Maladjustment*; Lauterbach dkk., 2002), skala isi TRT (*Negative Treatment Indicators*) dengan komponen TRT1 (*Low Motivation*) dan TRT2 (*Inability to Disclose*) | Label skala cocok. Mt pada MMPI-2 berisi 41 butir (Lauterbach dkk., 2002), sedangkan di aplikasi 40 | TRT1 dan TRT2 tercantum sebagai *content component scales* MMPI-2 (Pearson, 2019). Jumlah butirnya belum dibandingkan dengan manual resmi. Instrumen ini berlisensi |

Implikasi etis. Alat tes psikologi yang terstandar hanya boleh dipakai dan ditafsirkan oleh tenaga yang berwenang, dan kerahasiaan materinya wajib dijaga (Himpunan Psikologi Indonesia, 2010; American Educational Research Association dkk., 2014). Penyajian tes lewat komputer dan internet juga perlu memperhatikan kesetaraan dengan versi kertas serta keamanan materi (International Test Commission, 2006). Skripsi ini membahas **sistem informasinya**, bukan validitas psikometrik instrumen.

---

## 2. Pelaksanaan tes

### 2.1 Paket dan urutan

- Satu paket (`merge_ujian`) berisi beberapa part (`ujian`) yang diurutkan oleh `relasi_ujian_merge.urutan`. Paket berlaku untuk satu batch (`merge_ujian.kelas_id`).
- Saat dashboard dibuka, sistem membuat satu baris `waktu_ujian` (`selesai = 0`) untuk setiap part di paket batch peserta (`SiswaController@index`).
- Part yang dikerjakan selalu part dengan `urutan` terkecil yang `waktu_ujian.selesai`-nya belum 1. Peserta tidak dapat memilih part.

### 2.2 Instruksi dan simulasi

Bila part memiliki baris di `intruksi_ujians` atau tabel simulasi, halaman instruksi ditampilkan lebih dulu. Bila tidak, peserta langsung diarahkan ke lembar soal sesuai jenis part: 0 → `/siswa/ujian`, 1 → `/siswa/ujian_essay`, 2 → `/siswa/ujian_kuesioner`, 3 → `/siswa/ujian_visual`.

### 2.3 Pengacakan soal

```
jika lembar jawaban peserta untuk part ini belum ada:
    daftar ← semua butir part, urut id
    jika ujian.acak = 1:
        daftar ← acak(daftar)          // collect()->shuffle()
    simpan daftar ke pg_siswa / visual_siswa / kuesioner_siswa
```

Pengacakan dilakukan satu kali, sehingga urutan tidak berubah ketika halaman dimuat ulang. Opsi jawaban tidak diacak. Semua part pada *seeder* memakai `acak = 0`.

### 2.4 Batas waktu

```
waktu_mulai     ← waktu yang dikirim peramban (jam perangkat peserta)
jika waktu_ujian.waktu_berakhir masih kosong:
    waktu_berakhir ← waktu_mulai + ujian.jam jam + ujian.menit menit
    simpan waktu_mulai, waktu_berakhir, selesai = 0
kembalikan waktu_berakhir
```

- Peramban menghitung mundur setiap 1 detik. Ketika sisa waktu ≤ 0, peramban menampilkan *alert* "Waktu Ujian Habis" dan mengirim *form* jawaban secara otomatis.
- Karena `waktu_berakhir` hanya diisi sekali, memuat ulang halaman tidak mengatur ulang waktu (BB-36).
- Server tidak memeriksa waktu saat jawaban dikirim, dan waktu mulai berasal dari perangkat peserta (temuan T-08).

### 2.5 Penyimpanan jawaban

| Jenis | Tabel | Kapan disimpan |
|---|---|---|
| PG | `pg_siswa.jawaban`, `pg_siswa.benar` (perbandingan persis, peka huruf besar/kecil) | Saat opsi dipilih (AJAX `simpan_pg`) dan saat *form* dikirim |
| Ragu-ragu | `pg_siswa.ragu`, `essay_siswa.ragu` | Saat ditandai |
| Visual | `visual_siswa.jawaban_1`, `jawaban_2` | Saat *form* dikirim |
| Isian | `essay_siswa.jawaban` | Per soal (AJAX) dan saat dikirim |
| Kuesioner | `kuesioner_siswa.detail_jawaban_kuesioner_id` | Saat *form* dikirim |

Setelah dikirim, `waktu_ujian.selesai = 1` dan peserta diarahkan kembali ke halaman instruksi part berikutnya.

---

## 3. Rumus penilaian

Penilaian dijalankan saat `GET /api/laporan/siswa/{id}/semua-nilai` dipanggil (oleh halaman laporan). Nilai per butir yang masih kosong **atau 0** dihitung ulang lalu **disimpan**.

### 3.1 Pilihan ganda (Part 1.1, 1.3, 1.4, 2)

```
nilai_butir = 1 jika lower(jawaban) = lower(kunci), selain itu 0
skor_part   = Σ nilai_butir
```

### 3.2 Visual, dua jawaban (Part 1.2)

```
K = {lower(kunci_1), lower(kunci_2)}
nilai_butir = 1 jika lower(jawaban_1) ∈ K dan lower(jawaban_2) ∈ K, selain itu 0
skor_part   = Σ nilai_butir
```

Urutan dua jawaban tidak berpengaruh. Kode tidak memeriksa apakah kedua jawaban berbeda.

### 3.3 Isian (Part 3 dan 4)

```
jika jawaban kosong: nilai_butir = 0
jika type_kunci_jawaban = 'number':
    nilai_butir = nilai kunci yang teksnya sama dengan jawaban, selain itu 0
jika type_kunci_jawaban = 'text':
    kandidat    = kunci dengan LOWER(kunci) LIKE '%' + lower(jawaban) + '%'
    nilai_butir = nilai tertinggi di kandidat, selain itu 0
skor_part = Σ nilai_butir
```

Pada mode `text`, yang dicari adalah kunci yang **memuat** jawaban, bukan jawaban yang memuat kunci (temuan P-05).

### 3.4 Skor mentah CFIT, skor IQ, dan kualifikasi

```
skor_mentah = skor_part(1.1) + skor_part(1.2) + skor_part(1.3) + skor_part(1.4)     // 0–50

usia = tahun_penuh + (bulan_penuh mod 12) / 12      // dari tanggal lahir sampai HARI INI

baris = skor_kalenders pertama dengan
        total_raw_score = skor_mentah
        dan usia_dari_tahun + usia_dari_bulan/12 ≤ usia ≤ usia_sampai_tahun + usia_sampai_bulan/12
IQ = baris.nilai, atau 0 bila tidak ada baris

kualifikasi = klasifikasi_iqs dengan iq_min ≤ IQ dan (iq_max ≥ IQ atau iq_max kosong)
```

Tabel norma (`SkorKalender`) berisi 6 kelompok usia × 85 baris:

| Kelompok | Rentang usia |
|---|---|
| 1 | 0 th 0 bl – 13 th 4 bl |
| 2 | 13 th 5 bl – 13 th 11 bl |
| 3 | 14 th 0 bl – 14 th 11 bl |
| 4 | 15 th 0 bl – 15 th 11 bl |
| 5 | 16 th 0 bl – 16 th 11 bl |
| 6 | 17 th 0 bl – 100 th 0 bl |

Klasifikasi IQ (`KlasifikasiIqSeeder`):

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

Asal angka norma dan batas kualifikasi tidak dicantumkan di kode. Keduanya **perlu diverifikasi** terhadap tabel norma resmi CFIT yang dipakai pemilik instrumen. Istilah "MENTALLY DEFECTIVE" merupakan istilah lama yang sudah tidak lazim dipakai dalam praktik psikologi saat ini. Ketepatannya perlu dikonfirmasi dengan psikolog.

Usia dihitung sampai tanggal laporan dibuka, bukan sampai tanggal tes. Akibatnya, IQ seorang peserta dapat berubah ketika laporan dibuka setelah ia berpindah kelompok usia.

### 3.5 Kuesioner Part 5.1 (*facet* dan domain)

Setiap butir terhubung ke satu *facet* (`detail_kuisoner_facets`), dan setiap *facet* ke satu domain (`domain_facets`).

| Jawaban | Butir `pos` | Butir lain |
|---|---|---|
| STS | 0 | 4 |
| TS | 1 | 3 |
| N | 2 | 2 |
| S | 3 | 1 |
| SS | 4 | 0 |

```
skor_facet   = Σ skor butir dalam facet                    // 8 butir → 0–32
skor_domain  = Σ skor butir dalam 6 facet domain           // 48 butir → 0–192
rata_domain  = skor_domain / jumlah butir terjawab
```

### 3.6 Kuesioner Part 5.2 dan 5.3 (skala)

```
jika butir punya kunci (Part 5.3, B/S):
    skor_butir = 1 jika jawaban = kunci (spasi diabaikan), selain itu 0
jika tidak punya kunci (Part 5.2, Likert):
    butir 'pos'  : STS=5, TS=4, N=3, S=2, SS=1
    butir lainnya: STS=1, TS=2, N=3, S=4, SS=5

per skala: total_score = Σ skor_butir, count = jumlah baris, average_score = total_score / count (2 desimal)
total_average_score = Σ total_score / jumlah skala
```

Penyajian di laporan:

- Part 5.2: `average_score` per skala, grafik radar.
- Part 5.3: *Raw Score* = `total_score` dan "T-Score" = `round(average_score × 100)`.

---

## 4. Penyajian laporan

| Kolom laporan | Isi menurut kode |
|---|---|
| IQ CFIT | Skor mentah CFIT |
| Score IQ, Norma | IQ dan kualifikasi |
| MR | Skor mentah CFIT (sama dengan IQ CFIT) |
| ARTH | Skor Part 1.3 |
| SIM | Skor Part 4 |
| Norma (setelah MR, ARTH, SIM), CATATAN, REKOMENDASI | Kosong |
| 5 domain dan 30 *facet* | Skor domain dan *facet* Part 5.1 |
| CRUD … SPITE | `average_score` Part 5.2 |
| Mt, L, TRT, TRT1, TRT2 | Skor Part 5.3 |

Modal "Hasil Tes" menampilkan identitas, skor IQ, tabel jawaban dengan tanda ✔/✘, grafik garis per domain, grafik radar Part 5.2, dan profil Part 5.3. Tombol "Print PDF" membuat PDF dengan html2pdf.js di peramban.

---

## 5. Verifikasi perhitungan (uji jalan)

Rumus di bagian 3 diimplementasikan ulang secara independen di `bukti_pengujian/skrip/verify_scoring.py`, langsung dari data mentah di basis data uji. Hasilnya dibandingkan dengan keluaran API aplikasi untuk 14 peserta **sintetis** dari `HasilUjianSampelSeeder`. Tanggal acuan usia: 7 Desember 2026.

Format sel: hitungan independen / keluaran aplikasi.

| Kode | Peserta | Usia | Skor mentah CFIT | IQ | Kualifikasi | Part 3 | Part 4 (SIM) | Domain 5.1 | Skala 5.2 | Skala 5.3 | Status |
|---|---|---|---|---|---|---|---|---|---|---|---|
| VR-01 | SAMPEL-001 | 23,75 | 47 / 47 | 176 / 176 | GENIUS / GENIUS | 15 / 15 | 33 / 33 | sama | sama | sama | Sesuai |
| VR-02 | SAMPEL-002 | 22,33 | 49 / 49 | 183 / 183 | GENIUS / GENIUS | 15 / 15 | 36 / 36 | sama | sama | sama | Sesuai |
| VR-03 | SAMPEL-003 | 24,00 | 36 / 36 | 142 / 142 | VERY SUPERIOR / VERY SUPERIOR | 11 / 11 | 25 / 25 | sama | sama | sama | Sesuai |
| VR-04 | SAMPEL-004 | 23,50 | 39 / 39 | 152 / 152 | VERY SUPERIOR / VERY SUPERIOR | 12 / 12 | 32 / 32 | sama | sama | sama | Sesuai |
| VR-05 | SAMPEL-005 | 22,83 | 33 / 33 | 133 / 133 | SUPERIOR / SUPERIOR | 9 / 9 | 26 / 26 | sama | sama | sama | Sesuai |
| VR-06 | SAMPEL-006 | 23,25 | 26 / 26 | 113 / 113 | HIGH AVERAGE / HIGH AVERAGE | 9 / 9 | 27 / 27 | sama | sama | sama | Sesuai |
| VR-07 | SAMPEL-007 | 24,58 | 10 / 10 | 63 / 63 | MENTALLY DEFECTIVE / sama | 7 / 7 | 21 / 21 | sama | sama | sama | Sesuai |
| VR-08 | SAMPEL-008 | 21,92 | 1 / 1 | 40 / 40 | MENTALLY DEFECTIVE / sama | 3 / 3 | 12 / 12 | sama | sama | sama | Sesuai |
| VR-09 | SAMPEL-009 | 23,25 | 25 / 25 | 109 / 109 | AVERAGE / AVERAGE | 11 / 11 | 17 / 17 | sama | sama | sama | Sesuai |
| VR-10 | SAMPEL-010 | 24,42 | 31 / 31 | 128 / 128 | SUPERIOR / SUPERIOR | 9 / 9 | 21 / 21 | sama | sama | sama | Sesuai |
| VR-11 | SAMPEL-011 | 22,67 | 32 / 32 | 131 / 131 | SUPERIOR / SUPERIOR | 0 / 0 | 0 / 0 | sama | sama | sama | Sesuai |
| VR-12 | SAMPEL-012 | 23,17 | 30 / 30 | 124 / 124 | SUPERIOR / SUPERIOR | 13 / 13 | 21 / 21 | sama | sama | sama | Sesuai |
| VR-13 | SAMPEL-013 | 24,83 | 0 / 0 | **38 / 168** | **MENTALLY DEFECTIVE / VERY SUPERIOR** | 0 / 0 | 0 / 0 | sama | sama | sama | **Tidak Sesuai** |
| VR-14 | SAMPEL-014 | 22,17 | 5 / 5 | 48 / 48 | MENTALLY DEFECTIVE / sama | 0 / 0 | 0 / 0 | sama | sama | sama | Sesuai |

Kesimpulan verifikasi:

1. Untuk 13 dari 14 peserta, implementasi menghasilkan angka yang sama dengan rumus yang didokumentasikan pada semua besaran yang diperiksa (skor mentah CFIT, IQ, kualifikasi, Part 1.3, Part 3, Part 4, skor domain, serta jumlah dan banyak butir setiap skala 5.2/5.3).
2. Selisih pada VR-13 disebabkan temuan P-12.
3. "Sama" berarti implementasi konsisten dengan rumusnya sendiri. Hal ini **tidak** membuktikan bahwa rumusnya benar secara psikometrik. Temuan P-01 s.d. P-04 dan P-13 tetap berlaku walaupun angkanya cocok.
4. Angka IQ pada data sintetis tidak bermakna psikologis dan tidak boleh disajikan sebagai hasil penelitian.

Contoh rincian VR-01: skor domain (NEUROTICISM 141, EXTRAVERSION 137, OPENNESS 136, AGREEABLENESS 156, CONSCIENTIOUSNESS 158). Skala 5.3 (total/butir): L 12/15, Mt 32/40, TRT 12/20. Angka 20 pada TRT menunjukkan penghitungan ganda (P-03).

---

## 6. Temuan pada metode penilaian

P-01 s.d. P-11 sebelumnya sudah didokumentasikan di `docs/metode-penilaian-psikotes.md` dan diperiksa ulang terhadap kode. P-12 dan P-13 ditemukan dalam penyusunan skripsi ini.

| Kode | Temuan | Bukti | Perlu verifikasi literatur/psikolog? |
|---|---|---|---|
| P-01 | Arah butir Part 5.2 ditulis `positif`/`negatif`, sedangkan kode hanya mengenali `pos`. Semua 70 butir dinilai sebagai butir non-`pos` | Data `detail_kuisoner.item` (54 `positif`, 16 `negatif`, dari `Part5_2Seeder`). Berkas `UpdatePart5_2Seeder` memuat 35 `negatif`, sama dengan jumlah butir berarah negatif D70 (Moshagen dkk., 2020, Tabel 1), tetapi tidak dipanggil oleh `DatabaseSeeder` | Ya: arah penilaian D70 |
| P-02 | Arah Likert skala (SS = 1 untuk `pos`) berlawanan dengan arah *facet* (SS = 4 untuk `pos`) | `calcSekala` vs `calcFacet` | Ya |
| P-03 | Skala TRT terhitung dua kali (dua baris `sekalas` berkode TRT). Butir TRT1/TRT2 tidak terhitung karena kodenya `TRT/TRT1` dan `TRT/TRT2` | VR-01: TRT 20 butir, TRT1/TRT2 tidak ada | Tidak (kesalahan data) |
| P-04 | "T-Score" Part 5.3 hanyalah persentase jawaban sesuai kunci, bukan T-score ternormakan (rata-rata 50, SD 10) | `laporan_ujian_siswa.blade.php` baris 663 | Ya: norma MMPI-2 |
| P-05 | Pencocokan isian teks terlalu longgar: kunci yang **memuat** jawaban dianggap cocok | 3 jawaban Part 4 sintetis (SAMPEL-002, -005, -007) mendapat 2, padahal pencocokan persis memberi 1 | Ya: pedoman skoring subtes persamaan |
| P-06 | Halaman hasil guru (`/guru/hasil_ujian_siswa`) memakai rumus lain: visual membaca `SUBSTR(jawaban,14,1)` sehingga selalu 0, dan isian dapat terhitung ganda | `UjianServiceController::pilihan_*_siswa` | Tidak |
| P-07 | Kolom MR berisi skor mentah CFIT (duplikat), ARTH berisi Part 1.3, dan Part 2 serta Part 3 tidak tampil di tabel ringkasan | `web_14_user_laporan.png` | Ya: pemetaan subtes |
| P-08 | Tabel norma hanya mencakup skor mentah 0–49, padahal skor maksimum 50 | `SkorKalender.php` | Ya: norma CFIT |
| P-09 | Nilai 0 dianggap "belum dinilai" dan selalu dihitung ulang, sehingga nilai 0 dari penilaian manual tertimpa | `scorePg`, `scoreEssay` | Tidak |
| P-10 | *Seeder* norma dan klasifikasi tidak dipanggil `DatabaseSeeder`. Tanpa keduanya, IQ selalu "-" | `DatabaseSeeder.php` | Tidak |
| P-11 | Kolom `pg_siswa.benar` diisi dengan perbandingan peka huruf besar/kecil, sehingga jawaban huruf kecil terhadap kunci huruf besar (Part 1.1) tercatat salah di halaman cetak/ekspor | `simpan_pg` | Tidak |
| P-12 | Skor mentah 0 menghasilkan IQ 168 (VERY SUPERIOR), bukan 38. Penyebabnya, tabel norma berisi 210 baris dengan `total_raw_score = '-'`. Kolom bertipe `varchar` dibandingkan dengan angka 0, MySQL mengonversi `'-'` menjadi 0, dan baris `'-'` pertama (IQ 168) terambil. Dokumen `metode-penilaian-psikotes.md` bagian 4.3 menyebut baris `'-'` "tidak pernah terpakai". Hasil uji menunjukkan pernyataan itu tidak berlaku untuk skor 0 | VR-13 | Tidak (kesalahan teknis) |
| P-13 | Satu kunci Part 3 (butir `detail_essay` id 14) bernilai 48.5, sedangkan perhitungan dari data soal menghasilkan 49,5 | `Part3Seeder.php` baris 34 | Ya: cocokkan dengan sumber soal |

---

## 7. Daftar hal yang perlu diverifikasi melalui referensi ilmiah atau psikolog

1. Identitas instrumen Part 1–4 dan lisensi penggunaannya (CFIT, subtes Wechsler).
2. Tabel norma CFIT (asal, tahun, populasi) dan batas kualifikasi IQ yang dipakai.
3. Batas waktu standar setiap subtes CFIT dibandingkan dengan 90 menit per part di *seeder*.
4. Pedoman skoring Part 3 dan Part 4 (kunci, nilai 2/1/0, `nilai_tambahan` 5).
5. Struktur D70 (satu skor D) dibandingkan dengan pelaporan per 12 skala. Nama dan jumlah butir 12 skala sudah sesuai dengan Moshagen dkk. (2020).
6. Arah penilaian butir Part 5.1 dan 5.2.
7. Komposisi butir L, Mt, TRT, TRT1, TRT2 dan norma T-score MMPI-2.
8. Kewenangan penafsiran hasil: kolom CATATAN dan REKOMENDASI diisi oleh psikolog, bukan oleh sistem.
