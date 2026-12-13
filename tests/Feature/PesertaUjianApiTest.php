<?php

namespace Tests\Feature;

use App\Models\Guru;
use App\Models\PgSiswa;
use App\Models\Siswa;
use App\Models\VisualSiswa;
use App\Models\WaktuUjian;
use App\Services\UjianPesertaService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

/**
 * Skenario ujian aplikasi peserta (API /api/peserta) terhadap data Seeder
 * website (merge_ujian_1: Part 1.1 s.d. Part 5.3).
 *
 * PENTING: .env proyek menunjuk ke database produksi. Test ini hanya jalan
 * bila DB_CONNECTION=sqlite diset dari luar, mis.:
 *
 *   DB_CONNECTION=sqlite DB_DATABASE=:memory: php artisan test --filter=PesertaUjianApiTest
 */
class PesertaUjianApiTest extends TestCase
{
    use RefreshDatabase;

    protected bool $seed = true;

    private const URUTAN = [
        'part1_1', 'part1_2', 'part1_3', 'part1_4', 'part2',
        'part3', 'part4', 'part5_1', 'part5_2', 'part5_3',
    ];

    private Siswa $siswa;
    private string $token;

    protected function setUp(): void
    {
        if (getenv('DB_CONNECTION') !== 'sqlite') {
            $this->markTestSkipped('Hanya dijalankan dengan DB_CONNECTION=sqlite (lihat docblock).');
        }

        parent::setUp();

        $this->siswa = Siswa::create([
            'nama_siswa' => 'Peserta Uji',
            'gender' => 'Laki - Laki',
            'kelas_id' => 1,
            'email' => 'peserta.uji@example.com',
            'password' => Hash::make('rahasia123'),
            'is_active' => 1,
            'tempat_lahir' => 'Bandung',
            'tanggal_lahir' => '2001-03-14',
        ]);

        $this->token = $this->postJson('/api/peserta/login', [
            'email' => 'peserta.uji@example.com',
            'password' => 'rahasia123',
        ])->assertOk()->json('token');
    }

    private function api(): self
    {
        return $this->withHeader('Authorization', 'Bearer ' . $this->token);
    }

    private function sesi(): array
    {
        return $this->api()->getJson('/api/peserta/ujian/merge_ujian_1')->assertOk()->json('data');
    }

    private function mulai(string $part): array
    {
        return $this->api()->postJson('/api/peserta/ujian/merge_ujian_1/mulai', ['part' => $part])
            ->assertOk()->json('data');
    }

    private function selesai(string $part, array $jawaban = []): array
    {
        return $this->api()->postJson('/api/peserta/ujian/merge_ujian_1/selesai', [
            'part' => $part,
            'jawaban' => $jawaban,
        ])->assertOk()->json('data');
    }

    // ------------------------------------------------------------------
    // Login
    // ------------------------------------------------------------------

    public function test_login_ditolak_untuk_password_salah_akun_tidak_aktif_dan_token_palsu(): void
    {
        $this->postJson('/api/peserta/login', ['email' => 'peserta.uji@example.com', 'password' => 'salah'])
            ->assertStatus(401)->assertJsonMissingPath('token');

        $this->siswa->update(['is_active' => 0]);
        $this->postJson('/api/peserta/login', ['email' => 'peserta.uji@example.com', 'password' => 'rahasia123'])
            ->assertStatus(403);
        $this->api()->getJson('/api/peserta/ujian')->assertStatus(403);

        $this->withHeader('Authorization', 'Bearer palsu')->getJson('/api/peserta/ujian')->assertStatus(401);
    }

    public function test_logout_mencabut_token(): void
    {
        $this->api()->postJson('/api/peserta/logout')->assertOk();
        $this->app['auth']->forgetGuards();
        $this->api()->getJson('/api/peserta/ujian')->assertStatus(401);
    }

    // ------------------------------------------------------------------
    // Skenario 1: peserta baru langsung diarahkan ke Part 1.1
    // ------------------------------------------------------------------

    public function test_1_peserta_baru_mulai_dari_part_1_1_tanpa_info_durasi(): void
    {
        $daftar = $this->api()->getJson('/api/peserta/ujian')->assertOk()->json('data');
        $this->assertCount(1, $daftar);
        $this->assertSame('belum_mulai', $daftar[0]['status']);
        $this->assertSame('part1_1', $daftar[0]['part_aktif']);
        $this->assertSame(self::URUTAN, array_column($daftar[0]['parts'], 'kode'));
        $this->assertSame(['tersedia', 'terkunci'], array_values(array_unique(array_column($daftar[0]['parts'], 'status'))));

        $sesi = $this->sesi();
        $this->assertSame('part1_1', $sesi['part']['kode']);
        $this->assertCount(3, $sesi['part']['instruksi']);
        $this->assertCount(3, $sesi['part']['contoh_soal']);

        // Durasi tidak dikirim sebelum part dimulai (website juga tidak menampilkannya).
        $json = json_encode($sesi);
        foreach (['"jam"', '"menit"', '"durasi', 'sisa_detik', 'waktu_berakhir'] as $kunci) {
            $this->assertStringNotContainsString($kunci, $json);
        }
    }

    // ------------------------------------------------------------------
    // Skenario 2: selesai Part 1.1 lalu lanjut ke Part 1.2
    // ------------------------------------------------------------------

    public function test_2_selesai_part_1_1_lanjut_part_1_2_dan_jawaban_tersimpan_seperti_web(): void
    {
        $mulai = $this->mulai('part1_1');
        $this->assertSame('pg', $mulai['part']['jenis']);
        $this->assertCount(13, $mulai['soal']);
        $this->assertGreaterThan(0, $mulai['waktu']['sisa_detik']);
        $this->assertSame(10, $mulai['waktu']['tampilkan_sisa_waktu_detik']);

        // Tidak ada kunci jawaban/nilai di soal.
        $this->assertSame(['id', 'soal', 'pilihan', 'maks_pilihan', 'input', 'jawaban'], array_keys($mulai['soal'][0]));
        $this->assertSame('gambar', $mulai['soal'][0]['soal']['tipe']);
        $this->assertSame(['a', 'b', 'c', 'd', 'e', 'f'], array_column($mulai['soal'][0]['pilihan'], 'kode'));

        $soalId = $mulai['soal'][0]['id'];
        $this->api()->postJson('/api/peserta/ujian/merge_ujian_1/jawaban', [
            'part' => 'part1_1',
            'jawaban' => [['soal_id' => $soalId, 'jawaban' => 'B']],
        ])->assertOk()->assertJsonPath('data.tersimpan', 1)->assertJsonMissingPath('data.benar');

        $this->assertSame('b', PgSiswa::where('siswa_id', $this->siswa->id)->where('detail_ujian_id', $soalId)->value('jawaban'));

        $hasil = $this->selesai('part1_1', [['soal_id' => $mulai['soal'][1]['id'], 'jawaban' => 'c']]);
        $this->assertSame('part1_2', $hasil['part']['kode']);
        $this->assertSame('visual', $hasil['part']['jenis']);
        $this->assertSame(1, $hasil['ujian']['part_selesai']);
        $this->assertSame(1, (int) WaktuUjian::where('siswa_id', $this->siswa->id)->where('kode', 'part1_1')->value('selesai'));

        // Part visual: pilih tepat dua gambar, disimpan A-E seperti form web.
        $visual = $this->mulai('part1_2');
        $id = $visual['soal'][0]['id'];
        $this->assertNull($visual['soal'][0]['soal']);
        $this->assertSame(2, $visual['soal'][0]['maks_pilihan']);
        $this->api()->postJson('/api/peserta/ujian/merge_ujian_1/jawaban', [
            'part' => 'part1_2',
            'jawaban' => [['soal_id' => $id, 'jawaban' => ['b', 'E']]],
        ])->assertOk();
        $baris = VisualSiswa::where('siswa_id', $this->siswa->id)->where('detail_visual_id', $id)->first();
        $this->assertSame(['B', 'E'], [$baris->jawaban_1, $baris->jawaban_2]);

        $this->api()->postJson('/api/peserta/ujian/merge_ujian_1/jawaban', [
            'part' => 'part1_2',
            'jawaban' => [['soal_id' => $id, 'jawaban' => ['A', 'B', 'C']]],
        ])->assertStatus(422);
    }

    // ------------------------------------------------------------------
    // Skenario 3: tidak bisa membuka Part 2 sebelum Part 1.1-1.4 selesai
    // ------------------------------------------------------------------

    public function test_3_part_tidak_bisa_dilompati_atau_diulang(): void
    {
        foreach (['mulai' => [], 'jawaban' => ['jawaban' => [['soal_id' => 1, 'jawaban' => 'a']]], 'selesai' => ['jawaban' => []]] as $aksi => $body) {
            $this->api()->postJson("/api/peserta/ujian/merge_ujian_1/{$aksi}", ['part' => 'part2'] + $body)
                ->assertStatus(409)
                ->assertJsonPath('kode', 'part_terkunci')
                ->assertJsonPath('data.part.kode', 'part1_1');
        }
        $this->assertSame(0, (int) WaktuUjian::where('siswa_id', $this->siswa->id)->where('kode', 'part2')->value('selesai'));

        $this->mulai('part1_1');
        $this->selesai('part1_1');

        // Part yang sudah selesai tidak dapat dikerjakan ulang.
        $this->api()->postJson('/api/peserta/ujian/merge_ujian_1/mulai', ['part' => 'part1_1'])
            ->assertStatus(409)->assertJsonPath('kode', 'part_selesai');
        $this->api()->postJson('/api/peserta/ujian/merge_ujian_1/jawaban', [
            'part' => 'part1_1', 'jawaban' => [['soal_id' => 1, 'jawaban' => 'a']],
        ])->assertStatus(409)->assertJsonPath('kode', 'part_selesai');

        // Ujian kelas lain tidak dapat diakses.
        $this->api()->getJson('/api/peserta/ujian/tes_merge_ujian_2')->assertStatus(404);
    }

    // ------------------------------------------------------------------
    // Skenario 4, 5, 7: aplikasi ditutup/dibuka lagi, jam perangkat diubah
    // ------------------------------------------------------------------

    public function test_4_5_7_lanjut_setelah_aplikasi_ditutup_waktu_dari_server(): void
    {
        $awal = $this->mulai('part1_1');
        $id = $awal['soal'][2]['id'];
        $this->api()->postJson('/api/peserta/ujian/merge_ujian_1/jawaban', [
            'part' => 'part1_1', 'jawaban' => [['soal_id' => $id, 'jawaban' => 'd']],
        ])->assertOk();
        $berakhir = WaktuUjian::where('siswa_id', $this->siswa->id)->where('kode', 'part1_1')->value('waktu_berakhir');

        // Aplikasi ditutup 5 menit, lalu dibuka lagi (login ulang = token baru).
        $this->travel(5)->minutes();
        $this->token = $this->postJson('/api/peserta/login', [
            'email' => 'peserta.uji@example.com', 'password' => 'rahasia123',
        ])->json('token');

        $sesi = $this->sesi();
        $this->assertSame('berlangsung', $sesi['part']['status']);
        $this->assertTrue($sesi['part']['sudah_dimulai']);
        $this->assertSame([], $sesi['part']['contoh_soal']);

        $lanjut = $this->mulai('part1_1');
        // Waktu tidak diulang: sisa = sisa awal - 5 menit, dihitung server.
        $this->assertEqualsWithDelta($awal['waktu']['sisa_detik'] - 300, $lanjut['waktu']['sisa_detik'], 2);
        $this->assertSame($berakhir, WaktuUjian::where('siswa_id', $this->siswa->id)->where('kode', 'part1_1')->value('waktu_berakhir'));
        $this->assertSame('d', collect($lanjut['soal'])->firstWhere('id', $id)['jawaban']);

        // Jam/tanggal dari perangkat tidak dipakai (header/parameter diabaikan).
        $lagi = $this->withHeader('Date', 'Tue, 01 Jan 2030 00:00:00 GMT')
            ->api()->postJson('/api/peserta/ujian/merge_ujian_1/mulai', ['part' => 'part1_1', 'time' => '2030-01-01T00:00:00'])
            ->json('data');
        $this->assertEqualsWithDelta($lanjut['waktu']['sisa_detik'], $lagi['waktu']['sisa_detik'], 2);
    }

    // ------------------------------------------------------------------
    // Skenario 6 & 9: koneksi putus saat waktu habis, waktu habis
    // ------------------------------------------------------------------

    public function test_6_9_waktu_habis_toleransi_jaringan_lalu_part_ditutup_otomatis(): void
    {
        $mulai = $this->mulai('part1_1');
        $id = $mulai['soal'][0]['id'];

        // Jawaban yang terlambat karena jaringan masih diterima dalam toleransi.
        $this->travel($mulai['waktu']['sisa_detik'] + 20)->seconds();
        $this->api()->postJson('/api/peserta/ujian/merge_ujian_1/jawaban', [
            'part' => 'part1_1', 'jawaban' => [['soal_id' => $id, 'jawaban' => 'a']],
        ])->assertOk()->assertJsonPath('data.waktu.sisa_detik', 0);

        // Lewat toleransi: part ditutup otomatis, jawaban ditolak, lanjut Part 1.2.
        $this->travel(UjianPesertaService::TOLERANSI_DETIK)->seconds();
        $this->api()->postJson('/api/peserta/ujian/merge_ujian_1/jawaban', [
            'part' => 'part1_1', 'jawaban' => [['soal_id' => $id, 'jawaban' => 'b']],
        ])->assertStatus(409)->assertJsonPath('kode', 'part_selesai')->assertJsonPath('data.part.kode', 'part1_2');
        $this->assertSame('a', PgSiswa::where('siswa_id', $this->siswa->id)->where('detail_ujian_id', $id)->value('jawaban'));

        // Kirim "selesai" yang tertunda tetap aman (idempoten).
        $hasil = $this->selesai('part1_1', [['soal_id' => $id, 'jawaban' => 'c']]);
        $this->assertTrue($hasil['sudah_selesai_sebelumnya']);
        $this->assertSame('part1_2', $hasil['part']['kode']);
        $this->assertSame('a', PgSiswa::where('siswa_id', $this->siswa->id)->where('detail_ujian_id', $id)->value('jawaban'));
    }

    // ------------------------------------------------------------------
    // Skenario 8: hasil ujian tidak bisa diakses peserta
    // ------------------------------------------------------------------

    public function test_8_hasil_ujian_hanya_untuk_admin_dan_guru(): void
    {
        $this->mulai('part1_1');
        $this->selesai('part1_1');
        $id = $this->siswa->id;
        $endpoint = [
            "/api/laporan/siswa/{$id}/semua-nilai",
            '/api/laporan/siswa',
            '/api/laporan/batch',
            "/api/siswa/ujian/IQCFIT?studentId={$id}",
            "/siswa/pg/{$id}/part1_1",
            "/siswa/visual/{$id}/part1_2",
            "/siswa/essay/{$id}/part3",
            "/siswa/kuisoner/{$id}/part5_1",
            "/siswa/kuisoner/sekala/{$id}/part5_3",
        ];

        foreach ($endpoint as $url) {
            // Tanpa login, dengan token aplikasi peserta, dan dengan sesi web peserta.
            $this->getJson($url)->assertStatus(403);
            $this->api()->getJson($url)->assertStatus(403);
            $this->withSession(['id' => $id, 'role' => 3])->getJson($url)->assertStatus(403);
            $this->flushSession();
        }

        // Guru tetap bisa membuka hasil.
        $guru = Guru::first();
        $this->withSession(['id' => $guru->id, 'role' => 2])
            ->getJson("/siswa/pg/{$id}/part1_1")->assertOk()->assertJsonPath('status', 'success');
        $this->withSession(['id' => $guru->id, 'role' => 2])
            ->getJson('/api/laporan/batch')->assertOk();

        // API peserta tidak punya endpoint hasil.
        $this->api()->getJson('/api/peserta/hasil')->assertStatus(404);
        $this->assertStringNotContainsString('nilai', json_encode($this->sesi()));
    }

    // ------------------------------------------------------------------
    // Skenario 10: menyelesaikan semua part sampai Part 5.3
    // ------------------------------------------------------------------

    public function test_10_menyelesaikan_semua_part_berurutan_sampai_part_5_3(): void
    {
        $jenis = [];
        foreach (self::URUTAN as $i => $kode) {
            $sesi = $this->sesi();
            $this->assertSame($kode, $sesi['part']['kode'], "Part ke-" . ($i + 1));
            $this->assertSame($i, $sesi['ujian']['part_selesai']);

            $mulai = $this->mulai($kode);
            $jenis[$kode] = $mulai['part']['jenis'];
            $soal = $mulai['soal'][0];
            $jawaban = match ($mulai['part']['jenis']) {
                'pg' => 'a',
                'visual' => ['A', 'B'],
                'essay' => $soal['input'] === 'angka' ? '10' : 'alat makan',
                'kuesioner' => $soal['pilihan'][0]['kode'],
            };
            if ($mulai['part']['jenis'] === 'kuesioner') {
                $this->assertSame(10, $mulai['per_halaman']);
                $this->assertSame(['kode', 'label', 'keterangan'], array_keys($soal['pilihan'][0]));
            }
            $this->selesai($kode, [['soal_id' => $soal['id'], 'jawaban' => $jawaban]]);
        }

        $this->assertSame([
            'part1_1' => 'pg', 'part1_2' => 'visual', 'part1_3' => 'pg', 'part1_4' => 'pg', 'part2' => 'pg',
            'part3' => 'essay', 'part4' => 'essay', 'part5_1' => 'kuesioner', 'part5_2' => 'kuesioner', 'part5_3' => 'kuesioner',
        ], $jenis);

        $akhir = $this->sesi();
        $this->assertNull($akhir['part']);
        $this->assertSame('selesai', $akhir['ujian']['status']);
        $this->assertSame(10, $akhir['ujian']['part_selesai']);
        $this->api()->postJson('/api/peserta/ujian/merge_ujian_1/mulai', ['part' => 'part5_3'])
            ->assertStatus(409)->assertJsonPath('kode', 'part_selesai');
    }

    // ------------------------------------------------------------------
    // Regresi: alur web peserta tetap memakai sesi seperti sebelumnya
    // ------------------------------------------------------------------

    public function test_alur_web_siswa_tetap_berjalan(): void
    {
        $sesiWeb = ['id' => $this->siswa->id, 'role' => 3];

        $this->withSession($sesiWeb)->get('/siswa')->assertOk();
        $this->withSession($sesiWeb)->get('/siswa/instruksi/merge_ujian_1')->assertOk()->assertSee('Selamat datang');
        $this->withSession($sesiWeb)->postJson('/siswa/ujian/simulasi-finish', [
            'kode_ujian' => 'part1_1',
            'time' => now()->format('Y-m-d\TH:i:s.v'),
        ])->assertOk()->assertJsonPath('waktu_berakhir', fn ($v) => is_string($v) && strlen($v) === 19);

        // Mulai di web, lanjut di aplikasi: waktu yang sama dipakai.
        $berakhirWeb = WaktuUjian::where('siswa_id', $this->siswa->id)->where('kode', 'part1_1')->value('waktu_berakhir');
        $this->mulai('part1_1');
        $this->assertSame($berakhirWeb, WaktuUjian::where('siswa_id', $this->siswa->id)->where('kode', 'part1_1')->value('waktu_berakhir'));
    }
}
