# LAMPIRAN

## Lampiran 1. Surat Keterangan Penelitian

[MEMERLUKAN DOKUMEN: surat keterangan penelitian atau surat izin penelitian dari Talenta Muda.]

## Lampiran 2. Pedoman dan Hasil Wawancara

Wawancara dilakukan untuk menggali proses psikotes, kebutuhan pengguna, dan masalah yang dihadapi (BAB I subbab 1.6.2).

| Keterangan | Isi |
|---|---|
| Narasumber | Egi Suni |
| Jabatan | Koordinator Program, Talenta Muda |
| Tempat dan tanggal | [MEMERLUKAN DATA: tempat dan tanggal wawancara] |
| Pewawancara | [MEMERLUKAN DATA: nama lengkap penyusun] |

Kolom jawaban berisi ringkasan keterangan narasumber. Jawaban nomor 2, 7, dan 8 adalah keterangan yang juga dipakai pada BAB I subbab 1.1.

| No | Pertanyaan | Ringkasan jawaban |
|---|---|---|
| 1 | Bagaimana alur pelaksanaan psikotes di Talenta Muda, mulai dari pendaftaran peserta sampai penyampaian hasil? | [MEMERLUKAN DATA: jawaban dari catatan wawancara] |
| 2 | Berapa jumlah peserta dalam satu periode seleksi? | Sekitar 40 sampai 60 calon peserta per periode seleksi |
| 3 | Siapa saja yang terlibat dalam pelaksanaan, penilaian, dan penafsiran hasil? | [MEMERLUKAN DATA: jawaban dari catatan wawancara] |
| 4 | Instrumen tes apa saja yang dipakai, dan apakah Talenta Muda memiliki izin atau lisensi penggunaannya? | [MEMERLUKAN DATA: jawaban dari catatan wawancara] |
| 5 | Dari mana tabel norma dan kategori kualifikasi IQ yang dipakai berasal? | [MEMERLUKAN DATA: jawaban dari catatan wawancara] |
| 6 | Berapa batas waktu standar untuk setiap subtes? | [MEMERLUKAN DATA: jawaban dari catatan wawancara] |
| 7 | Bagaimana penilaian dan rekap dilakukan sebelum ada aplikasi, dan berapa lama prosesnya? | Lembar jawaban dikoreksi manual dengan kunci, skor dijumlahkan, usia dihitung, lalu skor IQ dicari pada tabel norma. Koreksi memerlukan sekitar 15–20 menit per peserta, dan rekap satu periode selesai dalam 2–3 hari kerja |
| 8 | Kendala apa yang dialami pada pelaksanaan psikotes? | Pengumuman hasil tertunda karena koreksi lama; sering terjadi salah hitung sehingga hasil diperiksa ulang; buku soal dan lembar jawaban harus dicetak dan disimpan; calon peserta harus datang ke lokasi |
| 9 | Informasi apa saja yang dibutuhkan penguji atau psikolog pada laporan hasil? | [MEMERLUKAN DATA: jawaban dari catatan wawancara] |
| 10 | Siapa yang boleh melihat hasil tes, dan apakah peserta boleh melihat skornya sendiri? | [MEMERLUKAN DATA: jawaban dari catatan wawancara] |
| 11 | Apakah peserta perlu mengerjakan tes melalui ponsel? | [MEMERLUKAN DATA: jawaban dari catatan wawancara] |
| 12 | Bagaimana pengawasan dilakukan saat peserta mengerjakan tes? | [MEMERLUKAN DATA: jawaban dari catatan wawancara] |

| Narasumber | Pewawancara |
|---|---|
| (tanda tangan) | (tanda tangan) |
| Egi Suni | [MEMERLUKAN DATA: nama lengkap penyusun] |

## Lampiran 3. Lembar Persetujuan Elisitasi Kebutuhan

Lembar elisitasi Tahap I, Tahap II, Tahap III, dan *final draft* terdapat pada BAB III subbab 3.5 (Tabel 3.3 sampai Tabel 3.8). Lembar persetujuan berikut ditandatangani setelah isi *final draft* dibahas dan disepakati bersama *stakeholder* Talenta Muda.

| Keterangan | Penyusun | *Stakeholder* | Pembimbing |
|---|---|---|---|
| Nama | [MEMERLUKAN DATA] | [MEMERLUKAN DATA] | [MEMERLUKAN DATA] |
| Tanda tangan | | | |
| Tanggal | | | |

## Lampiran 4. Daftar Temuan Teknis

Temuan teknis diperoleh dari audit kode sumber dan pengujian (BAB IV subbab 4.8). Kolom "Bukti" merujuk ke kasus uji atau lokasi kode.

| Kode | Temuan | Dampak | Bukti |
|---|---|---|---|
| T-01 | API laporan (`/api/laporan/*`) dapat diakses tanpa login dan mengembalikan nama, tanggal lahir, jawaban, kunci, dan skor IQ peserta. `GET /api/laporan/siswa` juga mengirim email dan *hash* password (PT-01) | Kebocoran data pribadi dan kunci jawaban tes | BB-40, PT-01 |
| T-02 | `simpan_pg` memperbarui jawaban berdasarkan `id_pg` tanpa memeriksa pemiliknya. Pada 13 Desember 2026, `simpan_essay` dan `ragu_essay` sudah dibatasi ke peserta yang login; `simpan_pg` belum | Peserta dapat mengubah jawaban peserta lain | BB-39 |
| T-03 | Rute `PUT /admin/kelas/toggleStatus/{kelas}` tidak memakai *middleware* `is_admin` | Siapa pun dapat menonaktifkan batch | BB-24 |
| T-04 | Reset tes mengisi `waktu_ujian.selesai = null`, padahal kolom itu `NOT NULL default 0` dan Laravel memakai mode *strict*. Pola yang sama ada pada reset semua peserta (`ujian_reset_all`) | Reset tes per peserta gagal (HTTP 500). Reset semua peserta belum diuji | BB-30, `UjianGuruController` baris 1910 dan 1962 |
| T-05 | Validasi registrasi tidak memeriksa keberadaan dan status batch (`kelas_id` hanya `required`) | Akun dapat tersimpan dengan batch fiktif | BB-42 |
| T-06 | Halaman daftar dan ekspor peserta membaca `$siswa->kelas->nama_kelas` tanpa pemeriksaan `null` | Satu data tidak valid membuat seluruh halaman admin gagal (HTTP 500) | BB-43 |
| T-07 | Tidak ada *foreign key* fisik | Data yatim (*orphan*) mungkin tersimpan, seperti pada T-05 | Migrasi |
| T-08 | Waktu mulai tes diambil dari jam perangkat peserta | Peserta dapat memperpanjang waktu dengan mengubah jam perangkat sebelum part dimulai | `UjianServiceController::startUjian`, `merge-ujian-show.blade.php` |
| T-09 | Hapus peserta memakai metode GET (`/admin/hapus_siswa/{nis}`) | Rentan dipicu tautan (CSRF lewat GET) | `routes/web.php` |
| T-10 | Login tidak meregenerasi ID *session* | Risiko *session fixation* | `AuthController@login` |
| T-11 | Registrasi web memakai pesan validasi bawaan berbahasa Inggris, sedangkan API berbahasa Indonesia | Pesan tidak konsisten | BB-13, BB-17 |
| T-12 | Endpoint GET nilai menulis ke basis data (efek samping) | Membuka laporan mengubah data | `LaporanApiController::scorePg` dst. |
| T-13 | Login aplikasi Android belum terhubung ke server | Akun hasil registrasi Android tidak dapat dipakai login di aplikasi | FL-04 |
| T-14 | Rute lain juga tidak memakai *middleware*: `POST /upload-soal` dan `/upload-soal-visual` (menyimpan gambar ke `storage`), `GET /siswa/pg/…`, `/siswa/visual/…`, `/siswa/essay/…`, dan `/siswa/kuisoner/…` dengan parameter `{siswa_id}/{kode}` (menilai dan mengembalikan nilai peserta), `GET /siswa/cek-waktu-ujian`, `POST /siswa/ujian/simulasi-finish`, dan `GET /tscore` | Rute dapat dipanggil tanpa login. Rute nilai per part mengembalikan JSON nilai dan menulis nilai ke basis data; rute unggah menyimpan berkas ke server. Dampak setiap rute dibaca dari kode dan **belum diuji** | `routes/web.php` baris 245–277 |
| T-15 | Bila verifikasi email diaktifkan, email aktivasi memuat password asli peserta | Password terkirim dalam bentuk teks biasa. Dibaca dari kode; **belum diuji** karena verifikasi email nonaktif pada konfigurasi saat ini | `RegistrasiSiswaService::daftar`, `resources/views/emails/verifikasi-akun.blade.php` baris 29 |
| PT-01 | `GET /api/laporan/siswa` mengirim seluruh kolom tabel `siswa`, termasuk email, tanggal lahir, dan *hash* password, karena model `Siswa` tidak mendefinisikan `$hidden` | Data pribadi dan *hash* password dapat diunduh tanpa login | `bukti_pengujian/regresi_20261213/cek_api_laporan_siswa.txt` |

## Lampiran 5. Daftar Temuan Metode Penilaian

Temuan P-01 sampai P-11 sebelumnya sudah dicatat dalam dokumen metode penilaian proyek dan diperiksa ulang terhadap kode. P-12 dan P-13 ditemukan dalam penelitian ini.

| Kode | Temuan | Bukti | Perlu verifikasi literatur atau psikolog? |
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

## Lampiran 6. Rincian Verifikasi Perhitungan Skor

Rincian ini melengkapi Tabel 4.68. Format sel adalah hitungan independen / keluaran aplikasi. Tanggal acuan usia adalah 7 Desember 2026. Semua peserta adalah peserta sintetis, sehingga angka IQ tidak bermakna psikologis.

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

Contoh rincian VR-01: skor domain NEUROTICISM 141, EXTRAVERSION 137, OPENNESS 136, AGREEABLENESS 156, dan CONSCIENTIOUSNESS 158. Skala 5.3 (total/butir): L 12/15, Mt 32/40, dan TRT 12/20. Angka 20 pada TRT menunjukkan penghitungan ganda (P-03).

## Lampiran 7. Bukti Pengujian

Semua bukti pengujian tersimpan di folder `bukti_pengujian/`. Pengujian dijalankan dengan server lokal `127.0.0.1:8765` dan basis data uji terpisah, sehingga data peserta pada situs talenta-muda.id tidak tersentuh.

| No | Berkas | Isi |
|---|---|---|
| 1 | `hasil_blackbox.json`, `log_blackbox.txt` | Hasil 43 kasus *black box* (BB-01 s.d. BB-43), 7 Desember 2026 |
| 2 | `hasil_verifikasi_rumus.json`, `log_verifikasi.txt` | Verifikasi perhitungan 14 peserta sintetis (VR-01 s.d. VR-14), 7 Desember 2026 |
| 3 | `log_flutter_test.txt`, `hasil_flutter_test.jsonl` | Keluaran `flutter test` (29 tes) |
| 4 | `log_tangkapan_layar/_log_*.json` | Log langkah pengambilan tangkapan layar web dan Android (dasar kasus FL-01 s.d. FL-10) |
| 5 | `regresi_20261213/hasil_blackbox_regresi.json`, `log_blackbox_regresi.txt` | Pengujian ulang 43 kasus *black box* pada *commit* a211c62, 13 Desember 2026 |
| 6 | `regresi_20261213/hasil_verifikasi_regresi.json`, `log_verifikasi_regresi.txt` | Verifikasi ulang perhitungan, termasuk kasus batas skor mentah 0 |
| 7 | `regresi_20261213/cek_api_laporan_siswa.txt` | Pemeriksaan tambahan PT-01 (hanya nama kolom; nilai tidak dicatat) |
| 8 | `skrip/blackbox.py`, `skrip/verify_scoring.py` | Skrip pengujian *black box* dan perhitungan independen |
| 9 | `skrip/shot.mjs`, `skrip/flutter_shot.mjs`, `skrip/plan_*.json` | Skrip dan rencana langkah tangkapan layar |

Cara menjalankan ulang pengujian diuraikan pada `bukti_pengujian/README.md`.

## Lampiran 8. Potongan Kode Program Utama

Potongan berikut disalin dari kode sumber tanpa perubahan.

### 8.1 Penilaian pilihan ganda

Berkas `app/Http/Controllers/LaporanApiController.php`, baris 141–172.

```php
private function scorePg($id, $kode)
{
    $rows = PgSiswa::where('siswa_id', $id)->where('kode', $kode)->get();
    $ujianNama = null;
    $niaiTambah = 0;
    $total = 0;
    $siswa = [];

    foreach ($rows as $r) {
        if (!$r->nilai || $r->nilai == 0) {
            $r->nilai = strtolower($r->jawaban) == strtolower($r->detailujian->jawaban ?? '') ? 1 : 0;
            $r->save();
        }
        $total += (int)$r->nilai;
        $ujianNama  = $r->ujian->nama_ujian ?? $kode;
        $niaiTambah = $r->ujian->nilai_tambahan ?? 0;
        $siswa[] = [
            'jawaban'        => $r->jawaban,
            'kunci_jawaban'  => $r->detailujian->jawaban ?? null,
            'nilai'          => $r->nilai,
        ];
    }

    return [
        'codeUjian'  => $kode,
        'type'       => $ujianNama ?? $kode,
        'typeUjian'  => 0,
        'nilai'      => $total,
        'niaiTambah' => $niaiTambah,
        'siswa'      => $siswa,
    ];
}
```

### 8.2 Penilaian isian

Berkas `app/Http/Controllers/LaporanApiController.php`, baris 208–228 (bagian penilaian).

```php
private function scoreEssay($id, $kode)
{
    $rows  = EssaySiswa::where('siswa_id', $id)->where('kode', $kode)->get();
    $ujian = Ujian::where('kode', $kode)->first();
    $total = 0;
    $siswa = [];

    foreach ($rows as $r) {
        if (!$r->nilai || $r->nilai == 0) {
            $de = $r->detailessay;
            if ($de->type_kunci_jawaban == 'text') {
                $kunci = empty($r->jawaban) ? null
                    : JawabanEssay::where('detail_essay_id', $de->id)
                        ->whereRaw('LOWER(jawaban) LIKE ?', ['%' . strtolower($r->jawaban) . '%'])
                        ->orderBy('nilai', 'desc')->first();
            } else {
                $kunci = JawabanEssay::where('detail_essay_id', $de->id)->where('jawaban', $r->jawaban)->first();
            }
            $r->nilai = $kunci ? $kunci->nilai : 0;
            $r->save();
        }
        // ... (penjumlahan dan penyusunan respons)
```

### 8.3 Pencarian skor IQ pada tabel norma

Berkas `app/Http/Controllers/LaporanApiController.php`, baris 443–469.

```php
private function calcTScore($nilai, $tanggalLahir)
{
    try {
        $birth       = Carbon::parse($tanggalLahir);
        $now         = Carbon::now();
        $tahun       = $now->diffInYears($birth);
        $bulan       = $now->diffInMonths($birth) % 12;
        $umur        = $tahun + ($bulan / 12);

        $kalenderScore = SkorKalender::where('total_raw_score', $nilai)
            ->whereRaw('(CONVERT(usia_dari_tahun, UNSIGNED) + CONVERT(usia_dari_bulan, UNSIGNED)/12) <= ?', [$umur])
            ->whereRaw('(CONVERT(usia_sampai_tahun, UNSIGNED) + CONVERT(usia_sampai_bulan, UNSIGNED)/12) >= ?', [$umur])
            ->first();

        $nilaiIQ = $kalenderScore->nilai ?? 0;
        $klasifikasi = KlasifikasiIq::where('iq_min', '<=', $nilaiIQ)
            ->where(fn($q) => $q->where('iq_max', '>=', $nilaiIQ)->orWhereNull('iq_max'))
            ->first();

        return [
            'kalenderScore' => $kalenderScore,
            'klasifikasi'   => $klasifikasi,
        ];
    } catch (\Exception $e) {
        return ['kalenderScore' => null, 'klasifikasi' => null];
    }
}
```

Kolom `total_raw_score` bertipe `varchar`, sedangkan `$nilai` berupa angka. MySQL mengubah keduanya menjadi angka saat dibandingkan, sehingga baris berisi `'-'` dianggap bernilai 0. Inilah penyebab temuan P-12.

### 8.4 Penetapan waktu berakhir tes

Berkas `app/Http/Controllers/Service/UjianServiceController.php`, potongan dari fungsi `startUjian` (baris 403–485).

```php
$hours = $ujian->jam;
$minutes = $ujian->menit;

// Hitung waktu berakhir berdasarkan parameter input
$waktuBerakhirCarbon = $waktuMulaiCarbon
    ->copy()
    ->addHours($hours)
    ->addMinutes($minutes);

// ...

// --- Langkah 3: Update Waktu Ujian Jika Belum Di-set ---
if (!$waktuUjian->waktu_berakhir) {
    $waktuUjian->update([
        'waktu_mulai'    => $waktuMulai,
        'waktu_berakhir' => $waktuBerakhir,
        'selesai'        => 0
    ]);
    $waktuUjian->refresh();
}
```

### 8.5 Registrasi melalui REST API

Berkas `app/Http/Controllers/RegistrasiApiController.php`, baris 30–45.

```php
public function register(Request $request, RegistrasiSiswaService $registrasi): JsonResponse
{
    $data = $request->validate(
        RegistrasiSiswaService::RULES,
        RegistrasiSiswaService::MESSAGES
    );

    $butuhVerifikasi = $registrasi->daftar($data) !== null;

    return response()->json([
        'message' => $butuhVerifikasi
            ? 'Registrasi berhasil. Silakan cek email untuk verifikasi akun.'
            : 'Registrasi berhasil. Akun Anda sudah aktif, silakan login.',
        'verification_required' => $butuhVerifikasi,
    ], 201);
}
```

### 8.6 Pemanggilan API registrasi dari aplikasi Android

Berkas `psikotest_app/lib/data/repositories/registration_repository.dart`, baris 70–92.

```dart
Future<RegistrationResult> register(RegistrationRequest request) async {
  final body = await _send(
    () => _client.post(
      Uri.parse('$_baseUrl/api/register'),
      headers: _headers,
      body: jsonEncode({
        'nama': request.name,
        'email': request.email,
        'tempat_lahir': request.birthPlace,
        'tanggal_lahir': _isoDate(request.birthDate),
        'gender': request.gender.apiValue,
        'kelas_id': request.classId,
        'password': request.password,
      }),
    ),
  );
  return RegistrationResult(
    verificationRequired: body['verification_required'] == true,
    message: body['message'] is String
        ? body['message'] as String
        : 'Registrasi berhasil.',
  );
}
```

### 8.7 Penyimpanan jawaban pilihan ganda dan isian (temuan T-02)

Berkas `app/Http/Controllers/UjianSiswaController.php`, baris 941–966 dan 974–986. Fungsi `simpan_pg` memperbarui baris berdasarkan `id_pg` dari peramban tanpa memeriksa pemiliknya, sedangkan `simpan_essay` sejak 13 Desember 2026 membatasi pembaruan ke peserta yang login.

```php
public function simpan_pg(Request $request)
{
    $id_detail_ujian = $request->idDetail;
    $id_pg = $request->id_pg;
    $jawaban = $request->jawaban;

    $detail_ujian = DetailUjian::firstWhere('id', $id_detail_ujian);

    if ($jawaban == $detail_ujian->jawaban) {
        $benar = 1;
    } else {
        $benar = 0;
    }

    $data = [
        'jawaban' => $jawaban,
        'benar' => $benar
    ];

    try {
        PgSiswa::where('id', $id_pg)
            ->update($data);
        echo 'jawaban dikirim';
    } catch (\Exception $exeption) {
        echo $exeption->getMessage();
    }
}

// ...

public function simpan_essay(Request $request)
{
    try {
        EssaySiswa::where('siswa_id', session()->get('id'))
            ->where('detail_ujian_id', $request->id_essay)
            ->update(['jawaban' => $request->jawaban]);
        echo 'jawaban dikirim';
    } catch (\Exception $exeption) {
        echo $exeption->getMessage();
    }
}
```

## Lampiran 9. Kartu Bimbingan

[MEMERLUKAN DOKUMEN: kartu bimbingan skripsi yang ditandatangani dosen pembimbing.]

## Lampiran 10. Hasil Pemeriksaan Kemiripan

[MEMERLUKAN DOKUMEN: hasil pemeriksaan kemiripan (plagiarisme) dari program studi.]

## Lampiran 11. Daftar Riwayat Hidup

[MEMERLUKAN DOKUMEN: daftar riwayat hidup penyusun.]
