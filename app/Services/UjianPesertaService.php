<?php

namespace App\Services;

use App\Http\Controllers\Service\UjianServiceController;
use App\Models\DetailEssay;
use App\Models\DetailJawabanKuesioner;
use App\Models\DetailKuisoner;
use App\Models\DetailUjian;
use App\Models\DetailVisual;
use App\Models\EssaySiswa;
use App\Models\IntruksiUjian;
use App\Models\KuesionerSiswa;
use App\Models\MergeUjian;
use App\Models\PgSiswa;
use App\Models\RelasiMergeUjian;
use App\Models\SimulasiUjianEssay;
use App\Models\SimulatorUjianPg;
use App\Models\SimulatorUjianVisual;
use App\Models\Siswa;
use App\Models\Ujian;
use App\Models\VisualSiswa;
use App\Models\WaktuUjian;
use Carbon\Carbon;
use Illuminate\Support\Collection;

/**
 * Alur ujian peserta untuk API aplikasi (psikotest_app).
 *
 * Mengikuti mekanisme website (UjianSiswaController + view siswa/ujian):
 * - Part diambil dari relasi_ujian_merge dan dikerjakan berurutan menurut
 *   kolom `urutan`; part aktif = part pertama yang waktu_ujian.selesai != 1.
 * - Durasi = ujian.jam + ujian.menit, dimulai sekali lewat
 *   UjianServiceController::startUjian (kolom waktu_mulai/waktu_berakhir).
 * - Jawaban disimpan ke tabel yang sama (pg_siswa, visual_siswa,
 *   essay_siswa, kuesioner_siswa) dengan format yang sama dengan form web,
 *   lalu waktu_ujian.selesai = 1 saat part diselesaikan.
 *
 * Perbedaan yang disengaja: waktu acuan adalah jam server (bukan jam
 * perangkat), dan server sendiri menolak part yang dilompati serta menutup
 * part yang waktunya habis. Kunci jawaban, nilai dan hasil tidak pernah
 * dikirim ke peserta.
 */
class UjianPesertaService
{
    /** ujian.jenis -> jenis soal. */
    public const JENIS = [0 => 'pg', 1 => 'essay', 2 => 'kuesioner', 3 => 'visual'];

    /**
     * Toleransi (detik) setelah waktu habis untuk jawaban yang terlambat
     * sampai karena jaringan. Lewat dari ini part ditutup otomatis.
     */
    public const TOLERANSI_DETIK = 60;

    /** Sama dengan website: hitung mundur hanya muncul 10 detik terakhir. */
    public const TAMPILKAN_SISA_WAKTU_DETIK = 10;

    /** Sama dengan website: pernyataan kuesioner tampil 10 per halaman. */
    public const KUESIONER_PER_HALAMAN = 10;

    /** Pilihan soal pilihan ganda gambar (merge-ujian-show). */
    private const OPSI_PG = ['a', 'b', 'c', 'd', 'e'];

    /** Pilihan soal visual: 5 gambar, pilih 2 (merge-ujian-visual). */
    private const OPSI_VISUAL = ['A', 'B', 'C', 'D', 'E'];

    // ---------------------------------------------------------------------
    // Daftar & status ujian
    // ---------------------------------------------------------------------

    /** Merge ujian untuk kelas peserta (sama dengan dashboard siswa web). */
    public function daftarUjian(Siswa $siswa): array
    {
        $this->siapkanWaktuUjian($siswa);

        return $this->mergeUntukSiswa($siswa)
            ->map(fn (MergeUjian $merge) => $this->ringkasan($siswa, $merge))
            ->values()
            ->all();
    }

    /** Merge ujian milik kelas peserta, atau null. */
    public function cariMerge(Siswa $siswa, string $kodeMerge): ?MergeUjian
    {
        return $this->mergeUntukSiswa($siswa)->firstWhere('kode', $kodeMerge);
    }

    /**
     * Status ujian + detail part aktif (instruksi & contoh soal), dipakai
     * untuk melanjutkan ujian dari kondisi terakhir di server.
     */
    public function sesi(Siswa $siswa, MergeUjian $merge): array
    {
        $this->siapkanWaktuUjian($siswa);
        $ringkasan = $this->ringkasan($siswa, $merge);
        $part = $this->partAktif($siswa, $merge);

        return [
            'ujian' => $ringkasan,
            'part' => $part ? $this->detailPartAktif($siswa, $part) : null,
        ];
    }

    /**
     * Memulai (atau melanjutkan) part aktif dan mengembalikan soalnya.
     *
     * @throws UjianPesertaException bila part bukan part aktif.
     */
    public function mulai(Siswa $siswa, MergeUjian $merge, string $kodePart): array
    {
        $this->siapkanWaktuUjian($siswa);
        $part = $this->pastikanPartAktif($siswa, $merge, $kodePart);

        // Waktu mulai = jam server. startUjian hanya mengisi sekali.
        UjianServiceController::startUjian($part['kode'], Carbon::now(), $siswa->id);
        $waktu = $this->waktuUjian($siswa, $part['kode']);
        if (!$this->waktuBerakhir($waktu)) {
            throw new UjianPesertaException('Waktu ujian gagal dimulai. Coba lagi.', 500, 'gagal_mulai');
        }

        $this->siapkanBarisJawaban($siswa, $part);

        return [
            'ujian' => $this->ringkasan($siswa, $merge),
            'part' => $this->infoPart($part),
            'soal' => $this->soalPart($siswa, $part),
            'per_halaman' => $part['jenis'] === 'kuesioner' ? self::KUESIONER_PER_HALAMAN : 1,
            'waktu' => $this->infoWaktu($waktu),
        ];
    }

    /**
     * Menyimpan jawaban part aktif (autosave). Hanya diterima selama waktu
     * part masih berjalan (ditambah toleransi jaringan).
     */
    public function simpanJawaban(Siswa $siswa, MergeUjian $merge, string $kodePart, array $jawaban): array
    {
        $this->siapkanWaktuUjian($siswa);
        $part = $this->pastikanPartAktif($siswa, $merge, $kodePart);
        $waktu = $this->waktuUjian($siswa, $part['kode']);
        if (!$this->waktuBerakhir($waktu)) {
            throw new UjianPesertaException('Part ini belum dimulai.', 409, 'part_belum_dimulai');
        }

        $tersimpan = $this->simpan($siswa, $part, $jawaban);

        return [
            'tersimpan' => $tersimpan,
            'waktu' => $this->infoWaktu($waktu),
        ];
    }

    /**
     * Menyelesaikan part aktif (sama dengan submit form di web): simpan
     * jawaban terakhir lalu waktu_ujian.selesai = 1. Bila part sudah ditutup
     * (mis. waktu habis), tidak dianggap galat; status terbaru dikembalikan.
     */
    public function selesai(Siswa $siswa, MergeUjian $merge, string $kodePart, array $jawaban): array
    {
        $this->siapkanWaktuUjian($siswa);
        $parts = $this->partsDenganStatus($siswa, $merge);
        $part = $parts->firstWhere('kode', $kodePart);
        if (!$part) {
            throw new UjianPesertaException('Part tidak ditemukan pada ujian ini.', 404, 'part_tidak_ditemukan');
        }

        $sudahSelesai = $part['status'] === 'selesai';
        if (!$sudahSelesai) {
            $part = $this->pastikanPartAktif($siswa, $merge, $kodePart);
            if ($part['status'] !== 'berlangsung') {
                throw new UjianPesertaException('Part ini belum dimulai.', 409, 'part_belum_dimulai');
            }
            if (!empty($jawaban)) {
                $this->simpan($siswa, $part, $jawaban);
            }
            $this->tandaiSelesai($siswa, $part['kode']);
        }

        return ['sudah_selesai_sebelumnya' => $sudahSelesai] + $this->sesi($siswa, $merge);
    }

    // ---------------------------------------------------------------------
    // Part & waktu
    // ---------------------------------------------------------------------

    /**
     * Membuat baris waktu_ujian (selesai = 0) untuk setiap part di merge
     * ujian kelas peserta, sama dengan SiswaController::index di web.
     */
    public function siapkanWaktuUjian(Siswa $siswa): void
    {
        $kodeUjian = MergeUjian::join('relasi_ujian_merge as rum', 'rum.kode_merge_ujian', 'merge_ujian.kode')
            ->where('merge_ujian.kelas_id', $siswa->kelas_id)
            ->pluck('rum.kode_ujian')
            ->unique();

        $sudahAda = WaktuUjian::withOnly([])
            ->where('siswa_id', $siswa->id)
            ->whereIn('kode', $kodeUjian)
            ->pluck('kode')
            ->all();

        foreach ($kodeUjian->diff($sudahAda) as $kode) {
            WaktuUjian::create([
                'kode' => $kode,
                'siswa_id' => $siswa->id,
                'selesai' => 0,
            ]);
        }
    }

    private function mergeUntukSiswa(Siswa $siswa): Collection
    {
        return MergeUjian::where('kelas_id', $siswa->kelas_id)
            ->whereIn('kode', RelasiMergeUjian::select('kode_merge_ujian'))
            ->orderBy('id')
            ->get();
    }

    /** Ringkasan ujian: status keseluruhan dan status setiap part. */
    private function ringkasan(Siswa $siswa, MergeUjian $merge): array
    {
        $parts = $this->partsDenganStatus($siswa, $merge);
        $selesai = $parts->where('status', 'selesai')->count();
        $aktif = $parts->first(fn ($p) => in_array($p['status'], ['tersedia', 'berlangsung'], true));

        if ($parts->isNotEmpty() && $selesai === $parts->count()) {
            $status = 'selesai';
        } elseif ($selesai > 0 || ($aktif && $aktif['status'] === 'berlangsung')) {
            $status = 'berlangsung';
        } else {
            $status = 'belum_mulai';
        }

        return [
            'kode' => $merge->kode,
            'nama' => trim((string) $merge->nama),
            'status' => $status,
            'jumlah_part' => $parts->count(),
            'part_selesai' => $selesai,
            'part_aktif' => $aktif['kode'] ?? null,
            'parts' => $parts->map(fn ($p) => $this->infoPart($p) + ['status' => $p['status']])->values()->all(),
        ];
    }

    /**
     * Part pada merge ujian sesuai urutan, dengan status untuk peserta.
     * Part yang waktunya sudah habis (lewat toleransi) ditutup otomatis,
     * sama seperti website yang mengirim form saat waktu habis.
     *
     * Status: selesai | berlangsung | tersedia | terkunci.
     */
    private function partsDenganStatus(Siswa $siswa, MergeUjian $merge): Collection
    {
        $relasi = RelasiMergeUjian::where('kode_merge_ujian', $merge->kode)
            ->orderBy('urutan')
            ->orderBy('id')
            ->get();

        $ujian = Ujian::withOnly([])
            ->whereIn('kode', $relasi->pluck('kode_ujian'))
            ->orderBy('id')
            ->get()
            ->unique('kode')
            ->keyBy('kode');

        $waktu = WaktuUjian::withOnly([])
            ->where('siswa_id', $siswa->id)
            ->whereIn('kode', $relasi->pluck('kode_ujian'))
            ->orderBy('id')
            ->get()
            ->unique('kode')
            ->keyBy('kode');

        $parts = collect();
        $aktifDitemukan = false;
        foreach ($relasi->unique('kode_ujian') as $rel) {
            $u = $ujian->get($rel->kode_ujian);
            if (!$u) {
                continue;
            }
            $w = $waktu->get($rel->kode_ujian);
            $selesai = $w && (int) $w->selesai === 1;

            if (!$selesai && !$aktifDitemukan && $w) {
                $berakhir = $this->waktuBerakhir($w);
                if ($berakhir && Carbon::now()->gt($berakhir->copy()->addSeconds(self::TOLERANSI_DETIK))) {
                    $this->tandaiSelesai($siswa, $rel->kode_ujian);
                    $selesai = true;
                }
            }

            if ($selesai) {
                $status = 'selesai';
            } elseif (!$aktifDitemukan) {
                $aktifDitemukan = true;
                $status = $this->waktuBerakhir($w) ? 'berlangsung' : 'tersedia';
            } else {
                $status = 'terkunci';
            }

            $parts->push([
                'kode' => $u->kode,
                'nama' => trim((string) $u->nama),
                'urutan' => (int) $rel->urutan,
                'jenis' => self::JENIS[(int) $u->jenis] ?? 'pg',
                'status' => $status,
                'ujian' => $u,
            ]);
        }

        return $parts;
    }

    private function partAktif(Siswa $siswa, MergeUjian $merge): ?array
    {
        return $this->partsDenganStatus($siswa, $merge)
            ->first(fn ($p) => in_array($p['status'], ['tersedia', 'berlangsung'], true));
    }

    /**
     * Part yang diminta harus part aktif; part lain (sudah selesai atau
     * belum gilirannya) ditolak agar urutan tidak bisa dilompati/diulang.
     */
    private function pastikanPartAktif(Siswa $siswa, MergeUjian $merge, string $kodePart): array
    {
        $parts = $this->partsDenganStatus($siswa, $merge);
        $part = $parts->firstWhere('kode', $kodePart);
        if (!$part) {
            throw new UjianPesertaException('Part tidak ditemukan pada ujian ini.', 404, 'part_tidak_ditemukan');
        }

        return match ($part['status']) {
            'selesai' => throw new UjianPesertaException(
                'Part ini sudah selesai dan tidak dapat dikerjakan ulang.', 409, 'part_selesai'),
            'terkunci' => throw new UjianPesertaException(
                'Selesaikan part sebelumnya terlebih dahulu.', 409, 'part_terkunci'),
            default => $part,
        };
    }

    private function tandaiSelesai(Siswa $siswa, string $kodeUjian): void
    {
        WaktuUjian::where('kode', $kodeUjian)
            ->where('siswa_id', $siswa->id)
            ->update(['selesai' => 1]);
    }

    private function waktuUjian(Siswa $siswa, string $kodeUjian): ?WaktuUjian
    {
        return WaktuUjian::withOnly([])
            ->where('kode', $kodeUjian)
            ->where('siswa_id', $siswa->id)
            ->orderBy('id')
            ->first();
    }

    private function waktuBerakhir(?WaktuUjian $waktu): ?Carbon
    {
        return $waktu ? UjianServiceController::parseWaktu($waktu->waktu_berakhir) : null;
    }

    /**
     * Sisa waktu dihitung server. Aplikasi menghitung mundur dari angka ini
     * dengan jam monotonik, sehingga mengubah jam perangkat tidak berpengaruh.
     */
    private function infoWaktu(?WaktuUjian $waktu): array
    {
        $berakhir = $this->waktuBerakhir($waktu);
        $sisa = $berakhir ? max(0, Carbon::now()->diffInSeconds($berakhir, false)) : 0;

        return [
            'sisa_detik' => (int) $sisa,
            'tampilkan_sisa_waktu_detik' => self::TAMPILKAN_SISA_WAKTU_DETIK,
            'waktu_server' => Carbon::now()->toIso8601String(),
        ];
    }

    private function infoPart(array $part): array
    {
        return [
            'kode' => $part['kode'],
            'nama' => $part['nama'],
            'urutan' => $part['urutan'],
            'jenis' => $part['jenis'],
        ];
    }

    // ---------------------------------------------------------------------
    // Instruksi & contoh soal (merge-ujian-instruksi)
    // ---------------------------------------------------------------------

    private function detailPartAktif(Siswa $siswa, array $part): array
    {
        $sudahDimulai = $part['status'] === 'berlangsung';

        $instruksi = IntruksiUjian::where('kode', $part['kode'])
            ->orderBy('id')
            ->get()
            ->map(fn ($i) => ['judul' => trim((string) $i->label), 'isi' => (string) $i->intruksi])
            ->values()
            ->all();

        return $this->infoPart($part) + [
            'status' => $part['status'],
            'sudah_dimulai' => $sudahDimulai,
            'instruksi' => $instruksi,
            'contoh_soal' => $sudahDimulai ? [] : $this->contohSoal($part),
        ];
    }

    /**
     * Contoh soal latihan sebelum part dimulai. Di website contoh dicek di
     * browser dan jawaban contoh ditampilkan bila salah, jadi kunci contoh
     * ikut dikirim. Ini bukan soal ujian dan tidak dinilai.
     */
    private function contohSoal(array $part): array
    {
        return match ($part['jenis']) {
            'pg' => SimulatorUjianPg::where('kode', $part['kode'])->orderBy('id')->get()
                ->map(fn ($s) => [
                    'id' => $s->id,
                    'soal' => $this->konten($s->soal),
                    'pilihan' => $this->opsiPg($s, false),
                    'maks_pilihan' => 1,
                    'input' => 'pilihan',
                    'kunci_contoh' => [strtolower((string) $s->jawaban)],
                ])->values()->all(),
            'visual' => SimulatorUjianVisual::where('kode', $part['kode'])->orderBy('id')->get()
                ->map(fn ($s) => [
                    'id' => $s->id,
                    'soal' => null,
                    'pilihan' => $this->opsiVisual($s),
                    'maks_pilihan' => 2,
                    'input' => 'pilihan',
                    'kunci_contoh' => [(string) $s->jawaban_1, (string) $s->jawaban_2],
                ])->values()->all(),
            'essay' => SimulasiUjianEssay::where('kode', $part['kode'])->orderBy('id')->get()
                ->map(fn ($s) => [
                    'id' => $s->id,
                    'soal' => ['tipe' => 'teks', 'isi' => (string) $s->soal],
                    'pilihan' => [],
                    'maks_pilihan' => 0,
                    'input' => 'teks',
                    'kunci_contoh' => [(string) $s->jawaban],
                ])->values()->all(),
            default => [],
        };
    }

    // ---------------------------------------------------------------------
    // Soal & jawaban (tanpa kunci jawaban)
    // ---------------------------------------------------------------------

    /** Membuat baris jawaban peserta seperti halaman ujian web. */
    private function siapkanBarisJawaban(Siswa $siswa, array $part): void
    {
        $kode = $part['kode'];
        switch ($part['jenis']) {
            case 'pg':
                UjianServiceController::createOrRetrievePgSiswa($kode, $siswa->id);
                break;
            case 'visual':
                UjianServiceController::createOrRetrieveVisualSiswa($kode, $siswa->id);
                break;
            case 'kuesioner':
                UjianServiceController::createOrRetrieveKuesionerSiswa($kode, $siswa->id);
                break;
            case 'essay':
                // Sama dengan UjianSiswaController::essay.
                $ada = EssaySiswa::withOnly([])->where('kode', $kode)->where('siswa_id', $siswa->id)->exists();
                if (!$ada) {
                    $baris = DetailEssay::withOnly([])->where('kode', $kode)->orderBy('id')->get()
                        ->map(fn ($soal) => [
                            'detail_ujian_id' => $soal->id,
                            'kode' => $soal->kode,
                            'siswa_id' => $siswa->id,
                        ])->all();
                    if ($baris) {
                        EssaySiswa::insert($baris);
                    }
                }
                break;
        }
    }

    private function soalPart(Siswa $siswa, array $part): array
    {
        $kode = $part['kode'];

        switch ($part['jenis']) {
            case 'pg':
                $baris = PgSiswa::withOnly([])->where('kode', $kode)->where('siswa_id', $siswa->id)
                    ->orderBy('id')->get()->unique('detail_ujian_id');
                $detail = DetailUjian::whereIn('id', $baris->pluck('detail_ujian_id'))->get()->keyBy('id');

                return $baris->filter(fn ($b) => $detail->has($b->detail_ujian_id))
                    ->values()
                    ->map(fn ($b) => [
                        'id' => (int) $b->detail_ujian_id,
                        'soal' => $this->konten($detail[$b->detail_ujian_id]->soal),
                        'pilihan' => $this->opsiPg($detail[$b->detail_ujian_id], true),
                        'maks_pilihan' => 1,
                        'input' => 'pilihan',
                        'jawaban' => $b->jawaban !== null && $b->jawaban !== '' ? strtolower($b->jawaban) : null,
                    ])->all();

            case 'visual':
                $baris = VisualSiswa::withOnly([])->where('kode', $kode)->where('siswa_id', $siswa->id)
                    ->orderBy('id')->get()->unique('detail_visual_id');
                $detail = DetailVisual::whereIn('id', $baris->pluck('detail_visual_id'))->get()->keyBy('id');

                return $baris->filter(fn ($b) => $detail->has($b->detail_visual_id))
                    ->values()
                    ->map(fn ($b) => [
                        'id' => (int) $b->detail_visual_id,
                        // Website tidak menampilkan kolom soal untuk part visual.
                        'soal' => null,
                        'pilihan' => $this->opsiVisual($detail[$b->detail_visual_id]),
                        'maks_pilihan' => 2,
                        'input' => 'pilihan',
                        'jawaban' => array_values(array_filter(
                            [$b->jawaban_1, $b->jawaban_2],
                            fn ($j) => $j !== null && $j !== ''
                        )),
                    ])->all();

            case 'essay':
                $jawaban = EssaySiswa::withOnly([])->where('kode', $kode)->where('siswa_id', $siswa->id)
                    ->orderBy('id')->get()->keyBy('detail_ujian_id');

                return DetailEssay::withOnly([])->where('kode', $kode)->orderBy('id')->get()
                    ->map(fn ($s) => [
                        'id' => (int) $s->id,
                        'soal' => ['tipe' => 'teks', 'isi' => (string) $s->soal],
                        'pilihan' => [],
                        'maks_pilihan' => 0,
                        'input' => $s->type_kunci_jawaban === 'number' ? 'angka' : 'teks',
                        'jawaban' => $jawaban->get($s->id)?->jawaban,
                    ])->values()->all();

            case 'kuesioner':
                $jawaban = KuesionerSiswa::withOnly([])->where('kode', $kode)->where('siswa_id', $siswa->id)
                    ->orderBy('id')->get()->keyBy('detail_kuisoner');
                $soal = DetailKuisoner::withOnly([])->where('kode', $kode)->orderBy('id')->get();
                $opsi = $this->opsiKuesioner($soal);

                return $soal->map(fn ($s) => [
                    'id' => (int) $s->id,
                    'soal' => ['tipe' => 'teks', 'isi' => (string) $s->soal],
                    'pilihan' => $opsi->get($s->jenis_jawaban_kuesioner_id, collect())
                        ->map(fn ($o) => [
                            'kode' => (string) $o->id,
                            'label' => (string) $o->kode,
                            'keterangan' => (string) $o->pilihan_kuesioner,
                        ])->values()->all(),
                    'maks_pilihan' => 1,
                    'input' => 'pilihan',
                    'jawaban' => ($id = $jawaban->get((string) $s->id)?->detail_jawaban_kuesioner_id) ? (string) $id : null,
                ])->values()->all();
        }

        return [];
    }

    /**
     * Menyimpan jawaban dengan format yang sama dengan form web:
     * pg = huruf kecil a-f, visual = dua huruf A-E (jawaban_1/jawaban_2),
     * essay = teks, kuesioner = id detail_jawaban_kuesioner.
     *
     * @param array<int, array{soal_id:int, jawaban:mixed}> $jawaban
     */
    private function simpan(Siswa $siswa, array $part, array $jawaban): int
    {
        $kode = $part['kode'];
        $tersimpan = 0;

        switch ($part['jenis']) {
            case 'pg':
                $detail = DetailUjian::where('kode', $kode)->get()->keyBy('id');
                foreach ($jawaban as $item) {
                    $soal = $detail->get((int) $item['soal_id']);
                    if (!$soal) {
                        throw $this->jawabanTidakValid($item);
                    }
                    $nilai = $item['jawaban'];
                    $kodeOpsi = collect($this->opsiPg($soal, true))->pluck('kode')->all();
                    if ($nilai !== null && (!is_string($nilai) || !in_array(strtolower($nilai), $kodeOpsi, true))) {
                        throw $this->jawabanTidakValid($item);
                    }
                    $this->perbaruiAtauBuat(PgSiswa::class, $siswa, $kode, 'detail_ujian_id', $soal->id, [
                        'jawaban' => $nilai === null ? null : strtolower($nilai),
                    ]);
                    $tersimpan++;
                }
                break;

            case 'visual':
                $ids = DetailVisual::where('kode', $kode)->pluck('id')->all();
                foreach ($jawaban as $item) {
                    $id = (int) $item['soal_id'];
                    $nilai = $item['jawaban'] ?? [];
                    if (!in_array($id, $ids, true) || !is_array($nilai) || count($nilai) > 2) {
                        throw $this->jawabanTidakValid($item);
                    }
                    $nilai = array_values(array_unique(array_map(fn ($v) => strtoupper((string) $v), $nilai)));
                    foreach ($nilai as $v) {
                        if (!in_array($v, self::OPSI_VISUAL, true)) {
                            throw $this->jawabanTidakValid($item);
                        }
                    }
                    // Web hanya menyimpan bila tepat dua pilihan dicentang.
                    $lengkap = count($nilai) === 2;
                    $this->perbaruiAtauBuat(VisualSiswa::class, $siswa, $kode, 'detail_visual_id', $id, [
                        'jawaban_1' => $lengkap ? $nilai[0] : null,
                        'jawaban_2' => $lengkap ? $nilai[1] : null,
                    ]);
                    $tersimpan++;
                }
                break;

            case 'essay':
                $detail = DetailEssay::withOnly([])->where('kode', $kode)->get()->keyBy('id');
                foreach ($jawaban as $item) {
                    $soal = $detail->get((int) $item['soal_id']);
                    $nilai = $item['jawaban'];
                    if (!$soal || ($nilai !== null && !is_scalar($nilai))) {
                        throw $this->jawabanTidakValid($item);
                    }
                    $nilai = $nilai === null ? null : trim((string) $nilai);
                    if ($nilai !== null && mb_strlen($nilai) > 5000) {
                        throw $this->jawabanTidakValid($item);
                    }
                    if ($soal->type_kunci_jawaban === 'number' && $nilai !== null && $nilai !== '') {
                        $nilai = str_replace(',', '.', $nilai);
                        if (!is_numeric($nilai)) {
                            throw new UjianPesertaException('Jawaban harus berupa angka.', 422, 'jawaban_tidak_valid');
                        }
                    }
                    $this->perbaruiAtauBuat(EssaySiswa::class, $siswa, $kode, 'detail_ujian_id', $soal->id, [
                        'jawaban' => $nilai === '' ? null : $nilai,
                    ]);
                    $tersimpan++;
                }
                break;

            case 'kuesioner':
                $soal = DetailKuisoner::withOnly([])->where('kode', $kode)->get()->keyBy('id');
                $opsi = $this->opsiKuesioner($soal->values());
                foreach ($jawaban as $item) {
                    $s = $soal->get((int) $item['soal_id']);
                    $nilai = $item['jawaban'];
                    if (!$s) {
                        throw $this->jawabanTidakValid($item);
                    }
                    if ($nilai !== null) {
                        $valid = $opsi->get($s->jenis_jawaban_kuesioner_id, collect())->pluck('id')
                            ->contains(fn ($idOpsi) => (string) $idOpsi === (string) $nilai);
                        if (!$valid) {
                            throw $this->jawabanTidakValid($item);
                        }
                    }
                    $this->perbaruiAtauBuat(KuesionerSiswa::class, $siswa, $kode, 'detail_kuisoner', (string) $s->id, [
                        'detail_jawaban_kuesioner_id' => $nilai === null ? null : (int) $nilai,
                    ], ['jenis_jawaban_kuesioner_id' => $s->jenis_jawaban_kuesioner_id]);
                    $tersimpan++;
                }
                break;
        }

        return $tersimpan;
    }

    /** Update baris jawaban peserta; buat bila belum ada (soal baru). */
    private function perbaruiAtauBuat(string $model, Siswa $siswa, string $kode, string $kolomSoal, $idSoal, array $data, array $tambahan = []): void
    {
        $terubah = $model::where('kode', $kode)
            ->where('siswa_id', $siswa->id)
            ->where($kolomSoal, $idSoal)
            ->update($data);

        if ($terubah === 0) {
            $model::insert([
                'kode' => $kode,
                'siswa_id' => $siswa->id,
                $kolomSoal => $idSoal,
            ] + $tambahan + $data);
        }
    }

    private function jawabanTidakValid(array $item): UjianPesertaException
    {
        return new UjianPesertaException(
            'Jawaban untuk soal ' . ($item['soal_id'] ?? '?') . ' tidak valid.',
            422,
            'jawaban_tidak_valid'
        );
    }

    // ---------------------------------------------------------------------
    // Konten soal
    // ---------------------------------------------------------------------

    /** Path gambar menjadi URL absolut (sama dengan url() di view web). */
    private function konten($nilai): array
    {
        $nilai = trim((string) $nilai);
        if (preg_match('/\.(png|jpe?g|gif|svg|webp|bmp)$/i', $nilai)) {
            return ['tipe' => 'gambar', 'isi' => url($nilai)];
        }

        return ['tipe' => 'teks', 'isi' => $nilai];
    }

    /**
     * Pilihan A-E, ditambah F bila pg_6 terisi (aturan merge-ujian-show /
     * contoh soal di merge-ujian-instruksi).
     */
    private function opsiPg($soal, bool $aturanUjian): array
    {
        $opsi = [];
        foreach (self::OPSI_PG as $i => $huruf) {
            $opsi[] = ['kode' => $huruf, 'label' => strtoupper($huruf), 'isi' => $this->konten($soal->{'pg_' . ($i + 1)})];
        }
        $pg6 = $soal->pg_6;
        $tampilF = $aturanUjian ? (!empty($pg6) && $pg6 !== 'f') : !empty($pg6);
        if ($tampilF) {
            $opsi[] = ['kode' => 'f', 'label' => 'F', 'isi' => $this->konten($pg6)];
        }

        return $opsi;
    }

    private function opsiVisual($soal): array
    {
        $opsi = [];
        foreach (self::OPSI_VISUAL as $i => $huruf) {
            $opsi[] = ['kode' => $huruf, 'label' => $huruf, 'isi' => $this->konten($soal->{'pg_' . ($i + 1)})];
        }

        return $opsi;
    }

    /** Pilihan jawaban kuesioner per jenis_jawaban_kuesioner_id. */
    private function opsiKuesioner(Collection $soal): Collection
    {
        return DetailJawabanKuesioner::whereIn('jenis_jawaban_kuesioner_id', $soal->pluck('jenis_jawaban_kuesioner_id')->unique())
            ->orderBy('id')
            ->get()
            ->groupBy('jenis_jawaban_kuesioner_id');
    }
}
