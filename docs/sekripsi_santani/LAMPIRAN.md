# LAMPIRAN

> Catatan penyusunan (hapus sebelum dicetak): Lampiran 1, 6, 7, dan 8 berupa dokumen resmi yang harus dilampirkan sendiri oleh penyusun. Kolom jawaban pada Lampiran 2 diisi dari wawancara yang benar-benar dilakukan. Jangan mengisinya dengan perkiraan.

---

## Lampiran 1. Surat Keterangan Penelitian

**[PERLU DOKUMEN: surat keterangan penelitian atau izin dari Talenta Muda.]**

---

## Lampiran 2. Pedoman dan Hasil Wawancara

| | |
|---|---|
| Narasumber | [NAMA] |
| Jabatan | [JABATAN] |
| Tempat dan tanggal | [TEMPAT], [TANGGAL] |
| Pewawancara | [NAMA PENYUSUN] |

| No | Pertanyaan | Jawaban |
|---|---|---|
| 1 | Bagaimana alur pelaksanaan psikotes di instansi, mulai dari pendaftaran peserta sampai penyampaian hasil? | [DIISI DARI WAWANCARA] |
| 2 | Berapa jumlah peserta dalam satu periode atau satu batch? | [DIISI DARI WAWANCARA] |
| 3 | Siapa saja yang terlibat dalam pelaksanaan, penilaian, dan penafsiran hasil? | [DIISI DARI WAWANCARA] |
| 4 | Instrumen tes apa saja yang dipakai, dan apakah instansi memiliki izin atau lisensi penggunaannya? | [DIISI DARI WAWANCARA] |
| 5 | Dari mana tabel norma dan kategori kualifikasi IQ yang dipakai berasal? | [DIISI DARI WAWANCARA] |
| 6 | Berapa batas waktu standar untuk setiap subtes? | [DIISI DARI WAWANCARA] |
| 7 | Bagaimana penilaian dan rekap dilakukan sebelum ada aplikasi, dan berapa lama prosesnya? | [DIISI DARI WAWANCARA] |
| 8 | Kendala apa yang dialami pada pelaksanaan psikotes saat ini? | [DIISI DARI WAWANCARA] |
| 9 | Informasi apa saja yang dibutuhkan penguji atau psikolog pada laporan hasil? | [DIISI DARI WAWANCARA] |
| 10 | Siapa yang boleh melihat hasil tes, dan apakah peserta boleh melihat skornya sendiri? | [DIISI DARI WAWANCARA] |
| 11 | Apakah peserta perlu mengerjakan tes melalui ponsel? | [DIISI DARI WAWANCARA] |
| 12 | Bagaimana pengawasan dilakukan saat peserta mengerjakan tes? | [DIISI DARI WAWANCARA] |

| Narasumber | Pewawancara |
|---|---|
| (tanda tangan) | (tanda tangan) |
| [NAMA] | [NAMA PENYUSUN] |

---

## Lampiran 3. Lembar Elisitasi Kebutuhan

Lembar elisitasi Tahap I, Tahap II, Tahap III, dan *final draft* terdapat pada BAB III subbab 3.5 (Tabel 3.2 sampai Tabel 3.6). Isinya saat ini masih berupa **draf usulan penyusun**. Cetak tabel tersebut, bahas bersama *stakeholder*, lalu lampirkan versi yang sudah disepakati dan ditandatangani di sini.

---

## Lampiran 4. Bukti Pengujian

Semua bukti pengujian tersimpan di folder `bukti_pengujian/`. Pengujian dijalankan pada 7 Desember 2026 dengan server lokal `127.0.0.1:8765` dan basis data uji `talenta_muda_skripsi_uji`. Server dan basis data situs talenta-muda.id tidak dipakai, sehingga data peserta pelaksanaan 1 Juli 2026 tidak tersentuh.

| No | Berkas | Isi |
|---|---|---|
| 1 | `hasil_blackbox.json` | Hasil 43 kasus *black box* (BB-01 s.d. BB-43) beserta waktu pelaksanaan |
| 2 | `log_blackbox.txt` | Log ringkas *black box* |
| 3 | `hasil_verifikasi_rumus.json` | Hasil verifikasi perhitungan 14 peserta sintetis (VR-01 s.d. VR-14) |
| 4 | `log_verifikasi.txt` | Log verifikasi perhitungan |
| 5 | `log_flutter_test.txt`, `hasil_flutter_test.jsonl` | Keluaran `flutter test` (29 tes) |
| 6 | `log_tangkapan_layar/_log_*.json` | Log langkah pengambilan tangkapan layar web dan Android (dasar kasus FL-01 s.d. FL-10) |
| 7 | `skrip/blackbox.py` | Skrip pengujian *black box* |
| 8 | `skrip/verify_scoring.py` | Skrip perhitungan independen |
| 9 | `skrip/shot.mjs`, `skrip/flutter_shot.mjs`, `skrip/plan_*.json` | Skrip dan rencana langkah tangkapan layar |
| 10 | `skrip/env.sh` | Variabel lingkungan uji (basis data lokal, *session*, surel dinonaktifkan). Periksa isinya sebelum folder dibagikan |

Penjelasan cara menjalankan ulang pengujian terdapat pada `bukti_pengujian/README.md`.

---

## Lampiran 5. Potongan Kode Program Utama

Potongan berikut disalin dari kode sumber tanpa perubahan.

### 5.1 Penilaian pilihan ganda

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

### 5.2 Penilaian isian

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

### 5.3 Pencarian skor IQ pada tabel norma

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

### 5.4 Penetapan waktu berakhir tes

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

### 5.5 Registrasi melalui REST API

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

### 5.6 Pemanggilan API registrasi dari aplikasi Android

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

---

## Lampiran 6. Kartu Bimbingan

**[PERLU DOKUMEN]**

---

## Lampiran 7. Hasil Pemeriksaan Kemiripan (Plagiarisme)

**[PERLU DOKUMEN]**

---

## Lampiran 8. Daftar Riwayat Hidup

**[PERLU DOKUMEN]**
