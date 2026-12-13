<?php

namespace Database\Seeders;

use Carbon\Carbon;
use Illuminate\Database\Seeder;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Membuat peserta sampel beserta jawaban ujian dengan hasil yang beragam
 * (sangat tinggi sampai sangat rendah, kehabisan waktu, berhenti di tengah,
 * belum mulai, dan pola jawaban seragam).
 *
 * Jawaban disimpan dengan format yang sama seperti saat peserta mengerjakan
 * ujian di aplikasi. Kolom `nilai` sengaja dibiarkan kosong agar skor dihitung
 * oleh logika penilaian aplikasi sendiri.
 *
 * Prasyarat : paket ujian KODE_MERGE_UJIAN beserta soalnya sudah ada
 *             (DatabaseSeeder: MargeUjianSeeder, Part1_1Seeder ... Part5_3Seeder).
 * Menjalankan: php artisan db:seed --class=HasilUjianSampelSeeder
 *
 * Aman dijalankan ulang: peserta sampel lama (NIS berawalan PREFIX_NIS) beserta
 * seluruh jawabannya dihapus dulu sebelum dibuat ulang. Data peserta lain tidak
 * disentuh. Login peserta sampel: email di tabel ringkasan, password = NIS.
 */
class HasilUjianSampelSeeder extends Seeder
{
    protected const KODE_MERGE_UJIAN = 'merge_ujian_1';

    private const PREFIX_NIS = 'SAMPEL-';

    private const SEED = 2026;

    /** Tabel jawaban/waktu yang diisi untuk setiap peserta sampel. */
    protected const TABEL_JAWABAN = ['pg_siswa', 'visual_siswa', 'essay_siswa', 'kuesioner_siswa', 'waktu_ujian'];

    /**
     * Profil hasil ujian.
     * - benar    : peluang menjawab benar (soal awal sedikit lebih mudah).
     * - kosong   : peluang melewati soal.
     * - kecepatan: porsi durasi yang dipakai per part.
     * - sikap    : kecenderungan jawaban kuesioner skala persetujuan.
     * - status   : selesai | kehabisan_waktu | berhenti | belum_mulai | seragam.
     */
    protected const PROFIL = [
        'sangat_tinggi' => ['label' => 'Sangat tinggi', 'benar' => 0.95, 'kosong' => 0.00, 'kecepatan' => 0.55, 'sikap' => 'positif', 'status' => 'selesai'],
        'tinggi' => ['label' => 'Tinggi', 'benar' => 0.80, 'kosong' => 0.02, 'kecepatan' => 0.70, 'sikap' => 'cenderung_positif', 'status' => 'selesai'],
        'sedang' => ['label' => 'Sedang', 'benar' => 0.60, 'kosong' => 0.05, 'kecepatan' => 0.80, 'sikap' => 'netral', 'status' => 'selesai'],
        'rendah' => ['label' => 'Rendah', 'benar' => 0.38, 'kosong' => 0.10, 'kecepatan' => 0.90, 'sikap' => 'negatif', 'status' => 'selesai'],
        'sangat_rendah' => ['label' => 'Sangat rendah', 'benar' => 0.15, 'kosong' => 0.30, 'kecepatan' => 0.95, 'sikap' => 'acak', 'status' => 'selesai'],
        'ekstrem' => ['label' => 'Jawaban kuesioner ekstrem', 'benar' => 0.55, 'kosong' => 0.05, 'kecepatan' => 0.60, 'sikap' => 'ekstrem', 'status' => 'selesai'],
        'kehabisan_waktu' => ['label' => 'Kehabisan waktu', 'benar' => 0.85, 'kosong' => 0.00, 'kecepatan' => 1.00, 'sikap' => 'cenderung_positif', 'status' => 'kehabisan_waktu'],
        'berhenti_awal' => ['label' => 'Berhenti di part 5', 'benar' => 0.65, 'kosong' => 0.05, 'kecepatan' => 0.75, 'sikap' => 'netral', 'status' => 'berhenti', 'part_selesai' => 4],
        'berhenti_akhir' => ['label' => 'Berhenti di part 8', 'benar' => 0.70, 'kosong' => 0.03, 'kecepatan' => 0.70, 'sikap' => 'cenderung_positif', 'status' => 'berhenti', 'part_selesai' => 7],
        'belum_mulai' => ['label' => 'Belum mulai', 'benar' => 0, 'kosong' => 0, 'kecepatan' => 0, 'sikap' => 'netral', 'status' => 'belum_mulai'],
        'seragam' => ['label' => 'Pola jawaban seragam', 'benar' => 0, 'kosong' => 0, 'kecepatan' => 0.25, 'sikap' => 'netral', 'status' => 'seragam'],
    ];

    /** Bobot pilihan STS, TS, N, S, SS untuk item positif (item negatif dibalik). */
    private const BOBOT_SIKAP = [
        'positif' => [2, 5, 13, 45, 35],
        'cenderung_positif' => [5, 10, 25, 40, 20],
        'netral' => [8, 17, 50, 17, 8],
        'negatif' => [35, 40, 15, 7, 3],
        'acak' => [20, 20, 20, 20, 20],
        'ekstrem' => [30, 2, 1, 2, 65],
    ];

    private const SKALA_LIKERT = ['STS', 'TS', 'N', 'S', 'SS'];

    /** [nama, gender, tempat lahir, tanggal lahir, profil] */
    private const PESERTA = [
        ['Aditya Pratama', 'Laki - Laki', 'Bandung', '2003-02-14', 'sangat_tinggi'],
        ['Nabila Putri Lestari', 'Perempuan', 'Yogyakarta', '2004-07-09', 'sangat_tinggi'],
        ['Rizky Ramadhan', 'Laki - Laki', 'Medan', '2002-11-21', 'tinggi'],
        ['Salsabila Azzahra', 'Perempuan', 'Makassar', '2003-05-30', 'tinggi'],
        ['Fajar Maulana', 'Laki - Laki', 'Semarang', '2004-01-17', 'sedang'],
        ['Aulia Rahmawati', 'Perempuan', 'Palembang', '2003-09-03', 'sedang'],
        ['Dimas Saputra', 'Laki - Laki', 'Malang', '2002-04-25', 'rendah'],
        ['Bagas Kurniawan', 'Laki - Laki', 'Bogor', '2004-12-08', 'sangat_rendah'],
        ['Intan Permatasari', 'Perempuan', 'Denpasar', '2003-08-12', 'ekstrem'],
        ['Citra Ayu Lestari', 'Perempuan', 'Surabaya', '2002-06-19', 'kehabisan_waktu'],
        ['Yoga Firmansyah', 'Laki - Laki', 'Pontianak', '2004-03-28', 'berhenti_awal'],
        ['Melati Anggraini', 'Perempuan', 'Padang', '2003-10-05', 'berhenti_akhir'],
        ['Rangga Wijaya', 'Laki - Laki', 'Balikpapan', '2002-02-02', 'belum_mulai'],
        ['Kevin Hartanto', 'Laki - Laki', 'Jakarta', '2004-09-14', 'seragam'],
    ];

    protected bool $adaKolomWaktuMulai = false;

    public function run(): void
    {
        if (! $this->koneksiDisetujui()) {
            return;
        }

        $merge = DB::table('merge_ujian')->where('kode', self::KODE_MERGE_UJIAN)->first();
        if (! $merge) {
            $this->command?->error('Merge ujian "'.self::KODE_MERGE_UJIAN.'" tidak ditemukan. Jalankan DatabaseSeeder lebih dulu.');

            return;
        }

        $parts = $this->muatPart($merge->kode);
        if ($parts->isEmpty()) {
            $this->command?->error('Merge ujian "'.$merge->kode.'" belum memiliki part ujian.');

            return;
        }

        $this->adaKolomWaktuMulai = Schema::hasColumn('waktu_ujian', 'waktu_mulai');
        mt_srand(self::SEED);

        $ringkasan = DB::transaction(function () use ($merge, $parts) {
            $this->hapusDataSampelLama();

            $ringkasan = [];
            foreach (self::PESERTA as $index => $peserta) {
                $ringkasan[] = $this->buatPeserta($index + 1, $peserta, $merge, $parts);
            }

            return $ringkasan;
        });

        $this->command?->info(count($ringkasan).' peserta sampel dibuat untuk "'.$merge->nama.'" (kelas_id '.$merge->kelas_id.'). Password = NIS.');
        $this->command?->table(
            ['NIS', 'Nama', 'Email', 'Profil', 'Part selesai', 'PG benar', 'Visual benar', 'Hitungan benar', 'Persamaan (skor)', 'Kuesioner dijawab'],
            $ringkasan
        );
    }

    // -------------------------------------------------------------------------
    // Persiapan
    // -------------------------------------------------------------------------

    /**
     * Seeder ini membuat data palsu, jadi minta konfirmasi bila database yang
     * dituju bukan database lokal (misalnya database hosting di .env).
     */
    protected function koneksiDisetujui(): bool
    {
        $koneksi = config('database.default');
        if (config("database.connections.{$koneksi}.driver") === 'sqlite') {
            return true; // berkas lokal
        }
        $host = (string) config("database.connections.{$koneksi}.host");
        $database = (string) config("database.connections.{$koneksi}.database");

        if (in_array($host, ['', '127.0.0.1', 'localhost', '::1'], true)) {
            return true;
        }

        $pesan = "Database tujuan bukan lokal ({$host} / {$database}). Tetap buat data sampel di sini?";
        if ($this->command && $this->command->confirm($pesan, false)) {
            return true;
        }

        $this->command?->warn('Dibatalkan: data sampel tidak dibuat.');

        return false;
    }

    /** Part ujian dalam paket beserta soal dan kunci jawabannya, urut sesuai urutan. */
    protected function muatPart(string $kodeMerge): Collection
    {
        return DB::table('relasi_ujian_merge as rum')
            ->join('ujian', 'ujian.kode', '=', 'rum.kode_ujian')
            ->where('rum.kode_merge_ujian', $kodeMerge)
            ->orderBy('rum.urutan')
            ->select('ujian.kode', 'ujian.nama', 'ujian.jenis', 'ujian.jam', 'ujian.menit')
            ->get()
            // Tabel ujian bisa berisi beberapa baris dengan kode yang sama (per guru).
            ->unique('kode')
            ->values()
            ->map(function ($part) {
                $part->jenis = (int) $part->jenis;
                $part->durasi_menit = max(1, (int) $part->jam * 60 + (int) $part->menit);
                $part->soal = match ($part->jenis) {
                    0 => DB::table('detail_ujian')->where('kode', $part->kode)->orderBy('id')->get(['id', 'jawaban', 'pg_6']),
                    1 => $this->muatSoalEssay($part->kode),
                    2 => DB::table('detail_kuisoner')->where('kode', $part->kode)->orderBy('id')->get(['id', 'item', 'jawaban', 'jenis_jawaban_kuesioner_id']),
                    3 => DB::table('detail_visual')->where('kode', $part->kode)->orderBy('id')->get(['id', 'jawaban_1', 'jawaban_2']),
                    default => collect(),
                };

                if ($part->jenis === 2) {
                    $part->opsi = DB::table('detail_jawaban_kuesioner')
                        ->whereIn('jenis_jawaban_kuesioner_id', $part->soal->pluck('jenis_jawaban_kuesioner_id')->unique())
                        ->get(['id', 'kode', 'jenis_jawaban_kuesioner_id'])
                        ->groupBy('jenis_jawaban_kuesioner_id')
                        ->map(fn ($opsi) => $opsi->mapWithKeys(fn ($o) => [trim($o->kode) => $o->id]));
                }

                return $part;
            })
            ->filter(fn ($part) => $part->soal->isNotEmpty())
            ->values();
    }

    private function muatSoalEssay(string $kode): Collection
    {
        $kunci = DB::table('jawaban_essays as je')
            ->join('detail_essay as de', 'de.id', '=', 'je.detail_essay_id')
            ->where('de.kode', $kode)
            ->get(['je.detail_essay_id', 'je.jawaban', 'je.nilai'])
            ->groupBy('detail_essay_id');

        return DB::table('detail_essay')
            ->where('kode', $kode)
            ->orderBy('id')
            ->get(['id', 'type_kunci_jawaban'])
            ->map(function ($soal) use ($kunci) {
                $soal->kunci = ($kunci[$soal->id] ?? collect())
                    ->groupBy(fn ($k) => (int) $k->nilai)
                    ->map(fn ($k) => $k->pluck('jawaban')->map(fn ($j) => (string) $j)->values()->all());

                return $soal;
            });
    }

    private function hapusDataSampelLama(): void
    {
        $idLama = DB::table('siswa')->where('nis', 'like', self::PREFIX_NIS.'%')->pluck('id');
        if ($idLama->isEmpty()) {
            return;
        }

        foreach (self::TABEL_JAWABAN as $tabel) {
            DB::table($tabel)->whereIn('siswa_id', $idLama)->delete();
        }
        DB::table('siswa')->whereIn('id', $idLama)->delete();
    }

    // -------------------------------------------------------------------------
    // Pembuatan peserta & jawaban
    // -------------------------------------------------------------------------

    private function buatPeserta(int $nomor, array $peserta, object $merge, Collection $parts): array
    {
        [$nama, $gender, $tempatLahir, $tanggalLahir, $kodeProfil] = $peserta;
        $profil = self::PROFIL[$kodeProfil];

        $nis = self::PREFIX_NIS.str_pad((string) $nomor, 3, '0', STR_PAD_LEFT);
        $email = 'sampel.'.str_replace(' ', '.', strtolower($nama)).'@example.com';
        $terdaftar = Carbon::today()->subDays(30 + $nomor)->setTime(9, 0);

        $siswaId = DB::table('siswa')->insertGetId([
            'nis' => $nis,
            'nama_siswa' => $nama,
            'gender' => $gender,
            'kelas_id' => $merge->kelas_id,
            'email' => $email,
            'password' => bcrypt($nis), // sama seperti akun yang dibuat admin
            'avatar' => 'default.png',
            'role' => 3,
            'is_active' => 1,
            'tempat_lahir' => $tempatLahir,
            'tanggal_lahir' => $tanggalLahir,
            'created_at' => $terdaftar,
            'updated_at' => $terdaftar,
        ]);

        $statistik = $this->kerjakanUjian($siswaId, $nomor, $profil, $parts);

        $persen = fn (array $s) => $s[1] > 0 ? sprintf('%d/%d (%d%%)', $s[0], $s[1], round($s[0] / $s[1] * 100)) : '-';

        return [
            $nis,
            $nama,
            $email,
            $profil['label'],
            $statistik['part_selesai'].'/'.$parts->count(),
            $persen($statistik['pg']),
            $persen($statistik['visual']),
            $persen($statistik['hitungan']),
            $persen($statistik['persamaan']),
            $persen($statistik['kuesioner']),
        ];
    }

    /**
     * Mengisi waktu & jawaban seluruh part sesuai profil. Mengembalikan
     * statistik jawaban (benar/total per jenis soal dan jumlah part selesai).
     */
    protected function kerjakanUjian(int $siswaId, int $nomor, array $profil, Collection $parts): array
    {
        $statistik = [
            'part_selesai' => 0,
            'pg' => [0, 0],
            'visual' => [0, 0],
            'hitungan' => [0, 0],
            'persamaan' => [0, 0],
            'kuesioner' => [0, 0],
        ];

        if ($profil['status'] === 'belum_mulai') {
            return $statistik;
        }

        // Ujian dikerjakan pada hari yang berbeda-beda dalam 4 minggu terakhir.
        $mulai = Carbon::today()->subDays(2 + ($nomor * 2) % 26)->setTime(8, 0)->addMinutes(mt_rand(0, 90));

        foreach ($parts as $urutan => $part) {
            $keadaan = $this->keadaanPart($profil, $urutan);
            if ($keadaan === null) {
                break;
            }

            $mulai = $this->kerjakanPart($siswaId, $part, $profil, $keadaan, $mulai, $statistik);
            if ($keadaan !== 'dikerjakan') {
                $statistik['part_selesai']++;
            }
        }

        return $statistik;
    }

    /** null = part belum dibuka, 'dikerjakan' = sedang dikerjakan, selain itu selesai. */
    private function keadaanPart(array $profil, int $urutan): ?string
    {
        if ($profil['status'] !== 'berhenti') {
            return 'selesai';
        }

        return match (true) {
            $urutan < $profil['part_selesai'] => 'selesai',
            $urutan === $profil['part_selesai'] => 'dikerjakan',
            default => null,
        };
    }

    /**
     * Menyimpan waktu ujian dan jawaban satu part. Mengembalikan waktu mulai
     * part berikutnya.
     */
    private function kerjakanPart(int $siswaId, object $part, array $profil, string $keadaan, Carbon $mulai, array &$statistik): Carbon
    {
        $batasWaktu = $mulai->copy()->addMinutes($part->durasi_menit);
        $menitDipakai = min($part->durasi_menit, max(1, (int) round($part->durasi_menit * $profil['kecepatan'] * $this->acak(0.85, 1.10))));

        // Porsi soal yang sempat dicapai peserta.
        $porsiDicapai = match (true) {
            $keadaan === 'dikerjakan' => $this->acak(0.30, 0.50),
            $profil['status'] === 'kehabisan_waktu' => $this->acak(0.50, 0.65),
            default => 1.0,
        };
        if ($keadaan === 'dikerjakan') {
            $menitDipakai = (int) max(1, round($menitDipakai * $porsiDicapai));
        } elseif ($profil['status'] === 'kehabisan_waktu') {
            $menitDipakai = $part->durasi_menit;
        }
        $selesaiPada = $mulai->copy()->addMinutes($menitDipakai);

        $waktu = [
            'kode' => $part->kode,
            'siswa_id' => $siswaId,
            'waktu_berakhir' => $batasWaktu->format('Y-m-d H:i:s'),
            'selesai' => $keadaan === 'dikerjakan' ? 0 : 1,
            'created_at' => $mulai,
            'updated_at' => $selesaiPada,
        ];
        if ($this->adaKolomWaktuMulai) {
            $waktu['waktu_mulai'] = $mulai->format('Y-m-d H:i:s');
        }
        DB::table('waktu_ujian')->insert($waktu);

        $jumlahSoal = $part->soal->count();
        $soalDicapai = (int) ceil($jumlahSoal * $porsiDicapai);
        $baris = [];
        foreach ($part->soal->values() as $i => $soal) {
            // Posisi relatif soal 0..1, soal akhir sedikit lebih sulit.
            $posisi = $jumlahSoal > 1 ? $i / ($jumlahSoal - 1) : 0;
            $dijawab = $i < $soalDicapai && ! $this->peluang($profil['kosong']);
            $peluangBenar = max(0, min(1, $profil['benar'] * (1.12 - 0.24 * $posisi)));

            $baris[] = $this->barisJawaban($part, $soal, $siswaId, $profil, $dijawab, $peluangBenar, $statistik)
                + ['created_at' => $mulai, 'updated_at' => $selesaiPada];
        }

        $tabel = [0 => 'pg_siswa', 1 => 'essay_siswa', 2 => 'kuesioner_siswa', 3 => 'visual_siswa'][$part->jenis];
        foreach (array_chunk($baris, 200) as $potongan) {
            DB::table($tabel)->insert($potongan);
        }

        return $selesaiPada->copy()->addMinutes(mt_rand(1, 3));
    }

    private function barisJawaban(object $part, object $soal, int $siswaId, array $profil, bool $dijawab, float $peluangBenar, array &$statistik): array
    {
        $seragam = $profil['status'] === 'seragam';

        switch ($part->jenis) {
            case 0: // Pilihan ganda: huruf kecil seperti nilai radio button.
                $kunci = strtolower(trim($soal->jawaban));
                $jawaban = null;
                if ($dijawab) {
                    $jawaban = $seragam ? 'a' : ($this->peluang($peluangBenar) ? $kunci : $this->pilihSalah($this->opsiPg($soal), [$kunci]));
                }
                $statistik['pg'][0] += (int) ($jawaban === $kunci);
                $statistik['pg'][1]++;

                return [
                    'detail_ujian_id' => $soal->id,
                    'kode' => $part->kode,
                    'siswa_id' => $siswaId,
                    'jawaban' => $jawaban,
                    'benar' => $jawaban === null ? null : (int) ($jawaban === $kunci),
                    'ragu' => null,
                    'nilai' => null,
                ];

            case 3: // Visual: dua huruf kapital seperti nilai checkbox.
                $kunci = [strtoupper(trim($soal->jawaban_1)), strtoupper(trim($soal->jawaban_2))];
                $pilihan = [null, null];
                if ($dijawab) {
                    if ($seragam) {
                        $pilihan = ['A', 'B'];
                    } elseif ($this->peluang($peluangBenar)) {
                        $pilihan = $this->peluang(0.5) ? $kunci : array_reverse($kunci);
                    } else {
                        // Salah satu benar atau keduanya salah.
                        $salah = $this->pilihSalah(['A', 'B', 'C', 'D', 'E'], $kunci);
                        $pilihan = $this->peluang(0.6)
                            ? [$kunci[mt_rand(0, 1)], $salah]
                            : [$salah, $this->pilihSalah(['A', 'B', 'C', 'D', 'E'], [...$kunci, $salah])];
                        sort($pilihan);
                    }
                }
                $benar = $pilihan[0] !== null && ! array_diff($pilihan, $kunci);
                $statistik['visual'][0] += (int) $benar;
                $statistik['visual'][1]++;

                return [
                    'siswa_id' => $siswaId,
                    'detail_visual_id' => $soal->id,
                    'kode' => $part->kode,
                    'nilai' => null,
                    'jawaban_1' => $pilihan[0],
                    'jawaban_2' => $pilihan[1],
                ];

            case 1: // Essay: angka (hitungan) atau teks (persamaan).
                $jawaban = $dijawab ? $this->jawabanEssay($soal, $seragam, $peluangBenar, $statistik) : null;
                if ($soal->type_kunci_jawaban === 'number') {
                    $statistik['hitungan'][1]++;
                } else {
                    $statistik['persamaan'][1] += 2;
                }

                return [
                    'detail_ujian_id' => $soal->id,
                    'kode' => $part->kode,
                    'siswa_id' => $siswaId,
                    'jawaban' => $jawaban,
                    'ragu' => null,
                    'nilai' => null,
                ];

            default: // 2 - Kuesioner
                $opsi = $part->opsi[$soal->jenis_jawaban_kuesioner_id] ?? collect();
                $kodeJawaban = $dijawab ? $this->jawabanKuesioner($soal, $opsi, $profil, $seragam) : null;
                $statistik['kuesioner'][0] += (int) ($kodeJawaban !== null);
                $statistik['kuesioner'][1]++;

                return [
                    'siswa_id' => $siswaId,
                    'kode' => $part->kode,
                    'detail_kuisoner' => (string) $soal->id,
                    'nilai' => null,
                    'jenis_jawaban_kuesioner_id' => $soal->jenis_jawaban_kuesioner_id,
                    'detail_jawaban_kuesioner_id' => $kodeJawaban === null ? null : ($opsi[$kodeJawaban] ?? null),
                ];
        }
    }

    private function jawabanEssay(object $soal, bool $seragam, float $peluangBenar, array &$statistik): string
    {
        if ($soal->type_kunci_jawaban === 'number') {
            $kunci = $soal->kunci[1][0] ?? '0';
            if ($seragam) {
                $jawaban = '0';
            } elseif ($this->peluang($peluangBenar)) {
                $jawaban = $kunci;
            } else {
                $jawaban = $this->angkaSalah($kunci);
            }
            $statistik['hitungan'][0] += (int) ($jawaban === $kunci);

            return $jawaban;
        }

        // Essay teks: kunci dikelompokkan per skor 2/1/0.
        if ($seragam) {
            return 'Tidak tahu';
        }
        $skor = $this->peluang($peluangBenar) ? 2 : ($this->peluang(0.5) ? 1 : 0);
        $calon = $soal->kunci[$skor] ?? [];
        if ($calon === []) {
            $skor = 0;
            $calon = ['Tidak tahu'];
        }
        $statistik['persamaan'][0] += $skor;

        return $calon[mt_rand(0, count($calon) - 1)];
    }

    private function jawabanKuesioner(object $soal, Collection $opsi, array $profil, bool $seragam): ?string
    {
        $kunci = strtoupper(trim((string) $soal->jawaban));

        if ($kunci !== '') {
            // Benar/Salah dengan kunci (Part 5.3).
            $kodeOpsi = $opsi->keys()->all();
            if ($seragam) {
                return $kodeOpsi[0] ?? null;
            }
            $peluangSesuai = in_array($profil['sikap'], ['positif', 'cenderung_positif'], true) ? 0.8 : ($profil['sikap'] === 'acak' ? 0.5 : 0.35);

            return $this->peluang($peluangSesuai) ? $kunci : $this->pilihSalah($kodeOpsi, [$kunci]);
        }

        // Skala persetujuan STS..SS.
        if ($seragam) {
            return 'N';
        }
        $bobot = self::BOBOT_SIKAP[$profil['sikap']];
        $itemPositif = in_array(strtolower(trim((string) $soal->item)), ['pos', 'positif'], true);
        if (! $itemPositif) {
            $bobot = array_reverse($bobot);
        }

        return self::SKALA_LIKERT[$this->pilihBerbobot($bobot)];
    }

    // -------------------------------------------------------------------------
    // Utilitas acak (deterministik karena mt_srand(SEED))
    // -------------------------------------------------------------------------

    private function peluang(float $p): bool
    {
        return mt_rand() / mt_getrandmax() < $p;
    }

    private function acak(float $min, float $max): float
    {
        return $min + (mt_rand() / mt_getrandmax()) * ($max - $min);
    }

    private function pilihBerbobot(array $bobot): int
    {
        $titik = mt_rand(1, array_sum($bobot));
        foreach ($bobot as $indeks => $nilai) {
            $titik -= $nilai;
            if ($titik <= 0) {
                return $indeks;
            }
        }

        return array_key_last($bobot);
    }

    private function pilihSalah(array $opsi, array $kecuali): ?string
    {
        $calon = array_values(array_diff($opsi, $kecuali));

        return $calon === [] ? null : $calon[mt_rand(0, count($calon) - 1)];
    }

    /** Opsi a-e, ditambah f bila soal memiliki gambar pilihan ke-6 (sama seperti tampilan ujian). */
    private function opsiPg(object $soal): array
    {
        $opsi = ['a', 'b', 'c', 'd', 'e'];
        if (! empty($soal->pg_6) && $soal->pg_6 !== 'f') {
            $opsi[] = 'f';
        }

        return $opsi;
    }

    /** Angka yang salah dan tidak memuat kunci (penilaian ada yang memakai pencocokan substring). */
    private function angkaSalah(string $kunci): string
    {
        $angka = (float) $kunci;
        $kandidat = [
            $angka + mt_rand(1, 9),
            $angka - mt_rand(1, 9),
            $angka * 2,
            $angka / 2,
            $angka + 10 * mt_rand(1, 5),
        ];
        shuffle($kandidat);

        foreach ($kandidat as $nilai) {
            $teks = rtrim(rtrim(number_format($nilai, 2, '.', ''), '0'), '.');
            if ($teks !== '' && $teks !== $kunci && $nilai >= 0 && ! str_contains($teks, $kunci)) {
                return $teks;
            }
        }

        return '1';
    }
}
