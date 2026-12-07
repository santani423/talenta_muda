# Metode Penilaian Psikotes Talenta Muda

Dokumen ini menjelaskan cara aplikasi menilai setiap bagian psikotes: dari jawaban
per soal sampai skor yang tampil di laporan. Isinya diambil langsung dari kode
dan dicocokkan dengan isi database lokal pada **6 Desember 2026**. Kalau kode
berubah, kode tetap menjadi acuan utama.

Bagian terakhir, [Temuan yang perlu dicek](#7-temuan-yang-perlu-dicek), berisi
perilaku kode yang kemungkinan tidak sesuai maksud dan perlu dikonfirmasi oleh
tim psikolog atau developer.

## Daftar isi

1. [Ringkasan rangkaian tes](#1-ringkasan-rangkaian-tes)
2. [Kapan skor dihitung](#2-kapan-skor-dihitung)
3. [Penilaian per jenis soal](#3-penilaian-per-jenis-soal)
4. [Skor IQ (CFIT)](#4-skor-iq-cfit)
5. [Penilaian kuesioner kepribadian](#5-penilaian-kuesioner-kepribadian)
6. [Ringkasan di laporan guru](#6-ringkasan-di-laporan-guru)
7. [Temuan yang perlu dicek](#7-temuan-yang-perlu-dicek)
8. [Lokasi kode](#8-lokasi-kode)

---

## 1. Ringkasan rangkaian tes

Setiap bagian adalah satu baris di tabel `ujian`. Jenis soalnya ditentukan oleh
kolom `ujian.jenis`:

| `jenis` | Jenis soal | Tabel jawaban peserta |
|---|---|---|
| 0 | Pilihan ganda | `pg_siswa` |
| 1 | Essay (isian) | `essay_siswa` |
| 2 | Kuesioner | `kuesioner_siswa` |
| 3 | Visual (pilih dua jawaban) | `visual_siswa` |

Rangkaian tes yang dipakai laporan:

| Bagian | Kode | Jenis | Soal | Isi | Cara skor | Dipakai untuk |
|---|---|---|---|---|---|---|
| Part 1.1 | `part1_1` | Pilihan ganda | 13 | Soal gambar | Benar = 1 | Skor mentah CFIT |
| Part 1.2 | `part1_2` | Visual | 14 | Pilih dua jawaban yang sepadan | Benar = 1 bila kedua pilihan tepat | Skor mentah CFIT |
| Part 1.3 | `part1_3` | Pilihan ganda | 13 | Soal gambar | Benar = 1 | Skor mentah CFIT, kolom ARTH |
| Part 1.4 | `part1_4` | Pilihan ganda | 10 | Soal gambar | Benar = 1 | Skor mentah CFIT |
| Part 2 | `part2` | Pilihan ganda | 26 | Soal gambar | Benar = 1 | Lembar jawaban PDF |
| Part 3 | `part3` | Essay (angka) | 17 | Soal cerita hitungan | Sesuai kunci (1 per soal) + nilai tambahan 5 | Lembar jawaban PDF |
| Part 4 | `part4` | Essay (teks) | 18 | Persamaan dua kata | 0, 1, atau 2 per soal | Kolom SIM |
| Part 5.1 | `part5_1` | Kuesioner (Likert) | 240 | Big Five: 5 domain × 6 facet | 0–4 per item | Skor domain dan facet |
| Part 5.2 | `part5_2` | Kuesioner (Likert) | 70 | Dark Factor (DF Personality), 12 skala | 1–5 per item, dirata-rata | Skor per skala |
| Part 5.3 | `part5_3` | Kuesioner (Benar/Salah) | 81 | Skala L, Mt, TRT, TRT1, TRT2 | 1 bila sesuai kunci | Raw score dan "T-Score" |

Struktur Part 5.1 (nama domain dan 30 facet) mengikuti model NEO PI-R. Nama
skala Part 5.3 sama dengan skala MMPI-2: L, Mt, dan TRT beserta subskalanya.

---

## 2. Kapan skor dihitung

Skor **tidak** dihitung saat peserta menekan tombol selesai. Skor dihitung
ketika hasil dibuka, misalnya saat guru membuka laporan atau saat API laporan
dipanggil.

- **Pilihan ganda, visual, dan essay:** nilai per soal disimpan ke kolom
  `nilai` di tabel jawaban peserta. Nilai hanya dihitung ulang kalau kolom itu
  masih kosong atau bernilai `0`. Nilai lain yang sudah tersimpan tidak
  disentuh lagi.
- **Kuesioner:** skornya tidak disimpan dan selalu dihitung ulang dari jawaban
  setiap kali dibuka.

Saat peserta menjawab pilihan ganda, `simpan_pg` juga mengisi kolom
`pg_siswa.benar` (1 atau 0). Kolom ini tidak dipakai laporan, tetapi dipakai
halaman cetak, ekspor Excel, dan detail jawaban di menu guru (lihat
[temuan 11](#7-temuan-yang-perlu-dicek)).

Endpoint yang menghitung skor:

| Endpoint | Fungsi |
|---|---|
| `GET /api/laporan/siswa/{id}/semua-nilai` | Semua bagian sekaligus, ditambah IQ. **Dipakai laporan guru.** |
| `GET /siswa/pg/{siswa_id}/{kode}` | Pilihan ganda satu bagian |
| `GET /siswa/visual/{siswa_id}/{kode}` | Visual satu bagian |
| `GET /siswa/essay/{siswa_id}/{kode}` | Essay satu bagian |
| `GET /siswa/kuisoner/{siswa_id}/{kode}` | Kuesioner: kunci benar/salah, facet, dan skala |
| `GET /siswa/kuisoner/sekala/{siswa_id}/{kode}` | Skala saja (versi lama, lihat [temuan 2](#7-temuan-yang-perlu-dicek)) |
| `GET /api/siswa/ujian/IQCFIT?studentId=` | Skor mentah CFIT (Part 1.1–1.4) |
| `GET /tscore?nilai=&tanggal_lahir=` | Konversi skor mentah CFIT ke IQ |
| `GET /guru/hasil_ujian_siswa/{kode}/{id}` | Halaman hasil guru (rumus berbeda, lihat [temuan 6](#7-temuan-yang-perlu-dicek)) |

---

## 3. Penilaian per jenis soal

### 3.1 Pilihan ganda (`jenis` 0)

- **Per soal:** jawaban peserta dibandingkan dengan kunci `detail_ujian.jawaban`
  tanpa membedakan huruf besar dan kecil. Sama dengan kunci bernilai 1, berbeda
  atau kosong bernilai 0.
- **Skor bagian:** jumlah jawaban benar.
- **Persentase** (hanya di halaman hasil guru):
  `nilai = jumlah benar ÷ jumlah soal × 100`.

### 3.2 Visual, pilih dua jawaban (`jenis` 3)

Setiap soal punya dua kunci, `detail_visual.jawaban_1` dan `jawaban_2`.
Peserta memilih dua huruf (A–F), yang disimpan di `visual_siswa.jawaban_1` dan
`jawaban_2`.

- **Benar (1):** kedua pilihan peserta termasuk dalam pasangan kunci, dengan
  urutan bebas. Contoh: kunci A dan C, jawaban C dan A, maka benar.
- **Salah (0):** salah satu pilihan tidak termasuk kunci, atau soal tidak
  dijawab lengkap. Tidak ada nilai setengah.
- **Skor bagian:** jumlah soal yang benar.

### 3.3 Essay (`jenis` 1)

Setiap soal punya satu atau beberapa kunci di tabel `jawaban_essay`, dan
setiap kunci punya nilainya sendiri. Cara mencocokkan jawaban bergantung pada
`detail_essay.type_kunci_jawaban`:

| Tipe | Dipakai di | Cara mencocokkan |
|---|---|---|
| `number` | Part 3 | Jawaban harus **sama** dengan teks salah satu kunci. Nilai = nilai kunci itu. |
| `text` | Part 4 | Dicari kunci yang **teksnya mengandung** jawaban peserta (tanpa membedakan huruf besar dan kecil). Kalau lebih dari satu kunci cocok, dipakai nilai tertinggi. |

Jawaban kosong atau yang tidak cocok dengan kunci mana pun bernilai 0.

Contoh Part 4, soal "Apa persamaan antara PIRING dan SENDOK?":

| Kunci | Nilai |
|---|---|
| Alat untuk makan / peralatan makan / perkakas makan | 2 |
| Makan / sesuatu di meja / sesuatu yang dapat dipegang | 1 |
| Terbuat dari plastik / logam / perak | 0 |

Jawaban "peralatan makan" mendapat 2. Jawaban "makan" juga mendapat 2, karena
kata "makan" terkandung di kunci "Alat untuk makan" dan nilai tertinggi yang
dipakai. Jawaban yang lebih panjang dari kunci, misalnya "alat untuk makan
sehari-hari", mendapat 0 karena tidak ada kunci yang mengandung kalimat itu
(lihat [temuan 5](#7-temuan-yang-perlu-dicek)).

**Skor bagian** adalah jumlah nilai semua soal.

**Nilai tambahan:** kolom `ujian.nilai_tambahan` ditambahkan ke total bagian di
lembar jawaban PDF. Saat ini Part 3 mendapat +5 dan Part 4 +0. Nilai tambahan
tidak ikut dalam kolom ringkasan laporan (ARTH dan SIM).

**Penilaian manual:** guru dapat mengubah nilai satu jawaban essay lewat
`POST /guru/nilai_essay`. Nilai itu tetap dipakai, kecuali kalau guru
mengisinya `0` (lihat [temuan 9](#7-temuan-yang-perlu-dicek)).

---

## 4. Skor IQ (CFIT)

### 4.1 Skor mentah

```
skor mentah CFIT = benar Part 1.1 + benar Part 1.2 + benar Part 1.3 + benar Part 1.4
```

Skor maksimum adalah 13 + 14 + 13 + 10 = **50**.

### 4.2 Usia peserta

Usia dihitung dari `siswa.tanggal_lahir` sampai **tanggal saat laporan
dibuka**, bukan tanggal ujian:

```
usia = tahun penuh + (sisa bulan penuh ÷ 12)
```

Contoh: 20 tahun 6 bulan menjadi 20,5.

### 4.3 Konversi ke IQ

IQ diambil dari tabel norma `skor_kalenders` (seeder
`database/seeders/SkorKalender.php`). Baris yang dipakai adalah yang
`total_raw_score`-nya sama dengan skor mentah dan rentang usianya mencakup usia
peserta. Tabel ini punya enam kelompok usia:

| Kelompok | Rentang usia |
|---|---|
| 1 | 0 th 0 bl – 13 th 4 bl |
| 2 | 13 th 5 bl – 13 th 11 bl |
| 3 | 14 th 0 bl – 14 th 11 bl |
| 4 | 15 th 0 bl – 15 th 11 bl |
| 5 | 16 th 0 bl – 16 th 11 bl |
| 6 | 17 th 0 bl – 100 th 0 bl |

Contoh nilai di tabel:

| Skor mentah | Usia 13 th 4 bl ke bawah | Usia 17 th ke atas |
|---|---|---|
| 49 | – | 183 |
| 35 | 150 | 140 |
| 28 | 129 | 119 |
| 13 | 81 | 72 |
| 0 | 48 | 38 |

Jadi peserta berusia 20 tahun dengan skor mentah 28 mendapat **IQ 119**.

Tabel ini juga punya baris dengan skor mentah `-` (nilai antara dua skor
bulat). Baris itu tidak pernah terpakai, karena skor mentah selalu bilangan
bulat.

### 4.4 Klasifikasi IQ

Dari tabel `klasifikasi_iqs` (seeder `KlasifikasiIqSeeder`):

| IQ | Klasifikasi |
|---|---|
| 170 ke atas | GENIUS |
| 140–169 | VERY SUPERIOR |
| 120–139 | SUPERIOR |
| 110–119 | HIGH AVERAGE |
| 90–109 | AVERAGE |
| 80–89 | LOW AVERAGE |
| 70–79 | BORDERLINE |
| 30–69 | MENTALLY DEFECTIVE |

Kalau baris norma tidak ditemukan, Score IQ dan klasifikasi tampil `-` di
laporan. Endpoint `/tscore` mengembalikan IQ 0 untuk kasus ini (lihat
[temuan 8 dan 10](#7-temuan-yang-perlu-dicek)).

---

## 5. Penilaian kuesioner kepribadian

### 5.1 Pilihan jawaban dan arah item

Ada dua jenis pilihan jawaban (`jenis_jawaban_kuesioner`):

| Kode | Nama | Pilihan |
|---|---|---|
| JK001 | Tingkat persetujuan | STS (Sangat Tidak Setuju), TS (Tidak Setuju), N (Netral), S (Setuju), SS (Sangat Setuju) |
| JK002 | Benar/Salah | B (Benar), S (Salah) |

Setiap item punya arah di kolom `detail_kuisoner.item`. Kode hanya mengenali
nilai **`pos`**: item yang arahnya ditulis selain `pos` diperlakukan sebagai
item negatif (lihat [temuan 1](#7-temuan-yang-perlu-dicek)).

Kuesioner dinilai dengan tiga cara. Cara mana yang muncul di laporan
bergantung pada relasi item di database:

| Cara | Berlaku untuk item yang… | Dipakai di |
|---|---|---|
| Kunci benar/salah | punya kunci di `detail_kuisoner.jawaban` | Part 5.3 |
| Facet dan domain | terhubung ke facet (`detail_kuisoner_facets`) | Part 5.1 |
| Skala | terhubung ke skala (`detail_kuisoner_sekalas`) | Part 5.2 dan 5.3 |

### 5.2 Part 5.1: Big Five (facet dan domain)

**Skor per item (0–4):**

| Jawaban | Item `pos` | Item lain (negatif) |
|---|---|---|
| STS | 0 | 4 |
| TS | 1 | 3 |
| N | 2 | 2 |
| S | 3 | 1 |
| SS | 4 | 0 |

Item yang tidak dijawab tidak ikut dihitung, sehingga efeknya sama dengan
bernilai 0 pada total.

**Skor facet** adalah jumlah skor 8 item dalam facet itu, sehingga rentangnya
0–32.

**Skor domain** adalah jumlah skor semua item di 6 facet-nya (48 item),
sehingga rentangnya 0–192. API juga mengirim `totalCountScore`, yaitu rata-rata
skor per item dalam domain.

| Domain | Facet |
|---|---|
| D1 Neuroticism | n1 anxiety, n2 angry hostility, n3 depression, n4 self consciousness, n5 impulsiveness, n6 vulnerability |
| D2 Extraversion | e1 warmth, e2 gregariousness, e3 assertiveness, e4 activity, e5 excitement seeking, e6 positive emotions |
| D3 Openness to Experience | o1 fantasy, o2 aesthetic, o3 feelings, o4 actions, o5 ideas, o6 values |
| D4 Agreeableness | a1 trust, a2 straightforwardness, a3 altruism, a4 compliance, a5 modesty, a6 tender-mindedness |
| D5 Conscientiousness | c1 competence, c2 order, c3 dutifulness, c4 achievement striving, c5 self-discipline, c6 deliberation |

Di respons API, facet dikelompokkan memakai kata pertama namanya. Contohnya
"achievement striving" menjadi `achievement` dan "self consciousness" menjadi
`self`. Nama "self" juga dipakai c5 (self-discipline), tapi tidak bentrok
karena pengelompokan dilakukan per domain.

### 5.3 Aturan umum skor skala (Part 5.2 dan 5.3)

**Skor per item:**

- Kalau item punya kunci (`detail_kuisoner.jawaban` terisi), nilainya 1 bila
  jawaban sama dengan kunci (spasi diabaikan), dan 0 bila berbeda.
- Kalau tidak ada kunci, dipakai Likert 1–5:

  | Jawaban | Item `pos` | Item lain (negatif) |
  |---|---|---|
  | STS | 5 | 1 |
  | TS | 4 | 2 |
  | N | 3 | 3 |
  | S | 2 | 4 |
  | SS | 1 | 5 |

  Arah ini **berlawanan** dengan skor facet di bagian 5.2: untuk item `pos`,
  jawaban SS di facet bernilai 4, tapi di skala bernilai 1 (lihat
  [temuan 2](#7-temuan-yang-perlu-dicek)).

**Skor per skala:**

```
total_score   = jumlah skor item dalam skala
average_score = total_score ÷ jumlah item   (dibulatkan 2 desimal)
```

Item yang tidak dijawab tidak ikut dihitung, sehingga "jumlah item" adalah
jumlah item yang **dijawab** dalam skala itu.

**Skor keseluruhan:**

```
totalNilai          = jumlah total_score semua skala
total_average_score = totalNilai ÷ jumlah skala
```

`total_average_score` adalah rata-rata dari **total** per skala, bukan
rata-rata dari `average_score`.

### 5.4 Part 5.2: Dark Factor (DF Personality)

Part 5.2 berisi 70 item Likert tanpa kunci, jadi memakai Likert 1–5 di atas.
Hasil yang dilaporkan adalah `average_score` per skala, sehingga rentangnya
1–5:

| Kode | Skala | Item |
|---|---|---|
| CRUD | Crudelia | 7 |
| EGO | Egoism | 5 |
| FRUST | Frustalia | 6 |
| GRD | Greed | 4 |
| MACH | Machiavellianism | 7 |
| MD | Moral Disengagement | 5 |
| NARC | Narcissism | 6 |
| PE | Psychological Entitlement | 5 |
| PSY | Psychopathy | 7 |
| SAD | Sadism | 8 |
| SC | Self Centeredness | 4 |
| SPITE | Spitefulness | 6 |

Di lembar PDF, rata-rata dibulatkan **ke atas** ke 1 desimal
(`Math.ceil(x × 10) ÷ 10`), lalu ditampilkan bersama grafik radar
"DF Personality". Contohnya 2,43 tampil sebagai 2,5.

### 5.5 Part 5.3: skala Benar/Salah

Part 5.3 berisi 81 item Benar/Salah, dan semuanya punya kunci. Satu item hanya
masuk satu skala:

| Skala | Item |
|---|---|
| L | 15 |
| Mt | 40 |
| TRT | 10 |
| TRT1 | 11 |
| TRT2 | 5 |

- **Raw Score** adalah `total_score`, yaitu jumlah jawaban yang sesuai kunci.
- **"T-Score"** di lembar PDF dihitung `round(average_score × 100)`, yaitu
  persentase item yang sesuai kunci. Ini **bukan** T-score dari tabel norma
  (lihat [temuan 4](#7-temuan-yang-perlu-dicek)).
- Grafik profil memakai sumbu 30–105 dengan garis batas di 50 dan 65.

Saat ini TRT terhitung dua kali, dan TRT1 serta TRT2 tidak ikut terhitung
(lihat [temuan 3](#7-temuan-yang-perlu-dicek)).

### 5.6 Tabel yang ada tapi belum dipakai

Tabel `mmpis` (kode dan deskripsi), `interpretasis` (skor sangat rendah dan
sangat tinggi per domain), dan `t_scores` sudah punya model dan controller,
tapi tidak dipakai oleh kode penilaian mana pun. Di database lokal, ketiganya
juga masih kosong. Laporan saat ini belum memberi interpretasi teks untuk skor
kepribadian.

---

## 6. Ringkasan di laporan guru

Halaman laporan guru
(`resources/views/guru/laporan/laporan_ujian_siswa.blade.php`) mengambil data
dari `/api/laporan/siswa/{id}/semua-nilai` dan mengisi tabel berikut:

| Kolom laporan | Isi | Sumber |
|---|---|---|
| IQ CFIT | Skor mentah CFIT | Part 1.1 + 1.2 + 1.3 + 1.4 |
| Score IQ | IQ dari tabel norma | Bagian 4.3 |
| Norma | Klasifikasi IQ | Bagian 4.4 |
| MR | Skor mentah CFIT (sama dengan kolom IQ CFIT) | Lihat [temuan 7](#7-temuan-yang-perlu-dicek) |
| ARTH | Skor Part 1.3 | Lihat [temuan 7](#7-temuan-yang-perlu-dicek) |
| SIM | Skor Part 4 tanpa nilai tambahan | Bagian 3.3 |
| Kolom "Norma" setelah MR, ARTH, dan SIM | Kosong | Belum diisi kode |
| NEUROTICISM … CONSCIENTIOUSNESS | Skor domain | Bagian 5.2 |
| anxiety … deliberation | Skor facet | Bagian 5.2 |
| CRUD … SPITE | `average_score` skala Part 5.2 | Bagian 5.4 |
| L, Mt, TRT, … | `total_score` skala Part 5.3 | Bagian 5.5 |

Lembar PDF per peserta berisi:

1. Identitas peserta, skor IQ, dan klasifikasinya.
2. Lembar jawaban Part 1.1 sampai Part 4, dengan tanda ✔/✘ per soal dan total
   per bagian (termasuk nilai tambahan).
3. Jawaban kuesioner.
4. Skor domain dan facet Part 5.1, beserta grafiknya.
5. Skor skala Part 5.2 dan grafik radar.
6. Raw Score dan "T-Score" Part 5.3, beserta grafik profilnya.

---

## 7. Temuan yang perlu dicek

Temuan berikut ditemukan saat menyusun dokumen ini. Belum ada yang diperbaiki.

1. **Arah item Part 5.2 tidak terbaca.** Item Part 5.2 ditandai `positif` (54
   item) dan `negatif` (16 item), padahal kode hanya mengenali `pos`.
   Akibatnya, semua 70 item dinilai dengan aturan item negatif (SS = 5), dan 16
   item `negatif` tidak pernah dibalik skornya. Perbaikannya bisa dengan
   menyeragamkan data menjadi `pos`/`neg`, atau membuat kode juga mengenali
   `positif`/`negatif`. Tapi aturan arahnya perlu dikonfirmasi dulu (lihat
   temuan 2).

2. **Arah Likert skala berlawanan dengan facet.** Untuk item `pos`, skala
   memberi SS = 1, sedangkan facet memberi SS = 4. Perlu dikonfirmasi oleh
   psikolog arah mana yang benar untuk Part 5.2. Fungsi skala versi lama di
   `/siswa/kuisoner/sekala/...` memakai arah yang sama dengan skala, tetapi
   selalu memakai Likert walaupun item punya kunci.

3. **Skala TRT di Part 5.3 salah hitung.**
   - Tabel `sekalas` punya **dua baris** dengan kode `TRT`. Akibatnya 10 item
     TRT terhitung dua kali (20 baris). Raw Score TRT jadi dua kali lipat,
     sedangkan rata-rata dan "T-Score"-nya tidak berubah.
   - Item TRT1 dan TRT2 di `detail_kuisoner_sekalas` memakai kode `TRT/TRT1`
     dan `TRT/TRT2`, sedangkan kode di tabel `sekalas` adalah `TRT1` dan
     `TRT2`. Karena tidak cocok, 16 item ini **tidak ikut dihitung**, dan kolom
     TRT1/TRT2 di laporan kosong.
   - Seeder `setPerbaikanCodeSekalaSeeder` sudah ada untuk mengganti kode itu,
     tapi tidak dipanggil oleh `DatabaseSeeder`.

4. **"T-Score" Part 5.3 bukan T-score ternormakan.** Nilainya adalah
   persentase jawaban yang sesuai kunci (0–100). T-score yang sebenarnya
   dihitung dari tabel norma, dengan rata-rata 50 dan SD 10. Garis 50 dan 65 di
   grafik profil mengikuti konvensi T-score, jadi bisa disalahartikan.

5. **Pencocokan essay teks terlalu longgar.** Kode mencari kunci yang
   *mengandung* jawaban peserta, bukan sebaliknya. Akibatnya:
   - Jawaban sangat pendek ikut cocok. Misalnya, jawaban "a" ikut cocok dengan
     "Alat untuk makan" dan mendapat 2.
   - Jawaban yang benar tapi lebih panjang dari kunci mendapat 0.

6. **Halaman hasil guru memakai rumus berbeda**
   (`UjianServiceController`, dipakai `/guru/hasil_ujian_siswa`).
   - **Visual:** jawaban dibaca dengan `SUBSTR(jawaban, 14, 1)`, padahal yang
     tersimpan hanya satu huruf (A–F). Akibatnya skor visual di halaman ini
     selalu 0.
   - **Essay:** total dihitung dari nilai kunci yang terkandung dalam jawaban
     **ditambah** nilai yang sudah tersimpan. Hasilnya bisa dobel kalau nilai
     per soal sudah pernah dihitung.

7. **Kolom ringkasan laporan.**
   - Kolom **MR** menampilkan skor mentah CFIT, sama dengan kolom IQ CFIT.
   - Kolom **ARTH** menampilkan skor Part 1.3, padahal soal hitungan
     (aritmetika) ada di Part 3.
   - Skor Part 2 dan Part 3 tidak muncul di tabel ringkasan, hanya di lembar
     PDF.

   Perlu dicek kolom mana yang seharusnya diisi oleh Part 2 dan Part 3.

8. **Skor CFIT maksimum tidak punya IQ.** Tabel norma hanya mencakup skor
   mentah 0–49, padahal skor maksimum 50. Peserta dengan semua jawaban benar
   tidak mendapat IQ (tampil `-`). Untuk skor 47–49, beberapa kelompok usia
   juga tidak punya nilai IQ (bertanda `-` di seeder).

9. **Nilai 0 selalu dihitung ulang.** Sistem menganggap nilai 0 sebagai belum
   dinilai. Akibatnya, kalau guru memberi nilai 0 secara manual pada soal
   essay, nilai itu akan ditimpa oleh hasil pencocokan otomatis saat laporan
   dibuka lagi.

10. **Data norma IQ belum terisi di database lokal.** Tabel `skor_kalenders`
    dan `klasifikasi_iqs` masih kosong, karena seeder `SkorKalender` dan
    `KlasifikasiIqSeeder` tidak dipanggil oleh `DatabaseSeeder`. Selama kosong,
    semua peserta mendapat IQ 0 dan klasifikasi `-`. Perlu dicek juga di
    server produksi. Catatan lain: setiap kode bagian (`part1_1` dan
    seterusnya) muncul dua kali di tabel `ujian` lokal, kemungkinan karena
    seeder dijalankan dua kali.

11. **Kolom `benar` pilihan ganda membedakan huruf besar dan kecil.** Form
    ujian mengirim jawaban dalam huruf kecil (`a`–`f`), dan `simpan_pg`
    membandingkannya dengan kunci secara persis. Kunci Part 1.1 ditulis huruf
    besar (`B`, `D`, …). Akibatnya, semua jawaban Part 1.1 tercatat **SALAH**
    di halaman cetak, ekspor Excel, dan detail jawaban guru, padahal laporan
    menghitungnya dengan benar karena tidak membedakan huruf besar dan kecil.
    Kunci Part 1.3, 1.4, dan 2 sudah huruf kecil, jadi tidak terdampak.

---

## 8. Lokasi kode

| Fungsi | File |
|---|---|
| Semua skor untuk laporan (utama) | [app/Http/Controllers/LaporanApiController.php](../app/Http/Controllers/LaporanApiController.php): `semuaNilai`, `scorePg`, `scoreVisual`, `scoreEssay`, `scoreKuisoner`, `calcFacet`, `calcSekala`, `calcTScore` |
| Skor per bagian (endpoint `/siswa/...`) | [app/Http/Controllers/PenilaianSiswaController.php](../app/Http/Controllers/PenilaianSiswaController.php) |
| Skor mentah CFIT | [app/Http/Controllers/UjianSiswaController.php](../app/Http/Controllers/UjianSiswaController.php): `IQCFIT` |
| Konversi IQ | [app/Http/Controllers/TScoreController.php](../app/Http/Controllers/TScoreController.php), [app/Http/Controllers/Service/PenilaianController.php](../app/Http/Controllers/Service/PenilaianController.php) |
| Halaman hasil guru | [app/Http/Controllers/Service/UjianServiceController.php](../app/Http/Controllers/Service/UjianServiceController.php): `pilihan_ganda_siswa`, `pilihan_visual_siswa`, `pilihan_esay_siswa`, `pilihan_kusoner_siswa` |
| Penilaian essay manual | [app/Http/Controllers/UjianGuruController.php](../app/Http/Controllers/UjianGuruController.php): `nilai_essay` |
| Tampilan laporan dan PDF | [resources/views/guru/laporan/laporan_ujian_siswa.blade.php](../resources/views/guru/laporan/laporan_ujian_siswa.blade.php) |
| Tabel norma IQ | [database/seeders/SkorKalender.php](../database/seeders/SkorKalender.php) |
| Klasifikasi IQ | [database/seeders/KlasifikasiIqSeeder.php](../database/seeders/KlasifikasiIqSeeder.php) |
| Domain, facet, dan skala | [database/seeders/DomainSeeder.php](../database/seeders/DomainSeeder.php), [FacetSeeder.php](../database/seeders/FacetSeeder.php), [SekalaSeeder.php](../database/seeders/SekalaSeeder.php) |
