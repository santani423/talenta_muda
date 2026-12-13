<?php

namespace Database\Seeders;

use Carbon\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * 100 peserta dengan nama tetap (hardcode) di kelas paket ujian
 * KODE_MERGE_UJIAN (Batch 1).
 *
 * - Peserta 001-030 sudah mengikuti ujian: seluruh part selesai dengan hasil
 *   yang beragam (profil dari HasilUjianSampelSeeder). Jawaban disimpan dengan
 *   format yang sama seperti peserta mengerjakan ujian; nilai dihitung oleh
 *   logika penilaian aplikasi.
 * - Peserta 031-100 belum mengikuti ujian (siap dipakai mencoba ujian).
 *
 * Login : peserta001@example.com ... peserta100@example.com, password PASSWORD.
 * Jalankan: php artisan db:seed --class=PesertaSeeder
 *
 * Aman dijalankan ulang: peserta dicari berdasarkan NIS (PST-001 ... PST-100),
 * jadi nama, email, dan id tetap sama. Jawaban peserta 001-030 dibuat ulang
 * dengan hasil yang sama (acak deterministik); progres peserta 031-100 tidak
 * disentuh. Data peserta lain tidak diubah.
 */
class PesertaSeeder extends HasilUjianSampelSeeder
{
    private const PREFIX_NIS_PESERTA = 'PST-';

    private const PASSWORD = 'peserta123';

    private const SEED_PESERTA = 100;

    /**
     * [nama, gender, tempat lahir, tanggal lahir, profil hasil ujian].
     * Profil null = belum mengikuti ujian.
     */
    private const DAFTAR_PESERTA = [
        ['Ahmad Rizki Maulana', 'Laki - Laki', 'Jakarta', '2004-03-12', 'tinggi'],
        ['Siti Nurjanah', 'Perempuan', 'Bandung', '2004-07-21', 'sedang'],
        ['Muhammad Fadli Akbar', 'Laki - Laki', 'Surabaya', '2003-11-05', 'sangat_tinggi'],
        ['Dewi Kartika Sari', 'Perempuan', 'Yogyakarta', '2004-01-30', 'sedang'],
        ['Bayu Setiawan', 'Laki - Laki', 'Semarang', '2003-06-18', 'rendah'],
        ['Putri Ayu Lestari', 'Perempuan', 'Malang', '2005-02-09', 'tinggi'],
        ['Rafi Ardiansyah', 'Laki - Laki', 'Medan', '2004-09-14', 'sedang'],
        ['Annisa Fitriani', 'Perempuan', 'Padang', '2003-12-02', 'sedang'],
        ['Galih Prasetyo', 'Laki - Laki', 'Surakarta', '2004-05-27', 'kehabisan_waktu'],
        ['Nur Aisyah Ramadhani', 'Perempuan', 'Makassar', '2005-04-11', 'tinggi'],
        ['Hendra Wijaya', 'Laki - Laki', 'Palembang', '2003-08-08', 'sedang'],
        ['Rina Marlina', 'Perempuan', 'Bogor', '2004-10-19', 'rendah'],
        ['Arif Setiadi', 'Laki - Laki', 'Depok', '2003-03-03', 'sangat_tinggi'],
        ['Fitri Handayani', 'Perempuan', 'Bekasi', '2004-06-25', 'sedang'],
        ['Doni Saputra', 'Laki - Laki', 'Tangerang', '2005-01-16', 'tinggi'],
        ['Indah Permata Sari', 'Perempuan', 'Cirebon', '2003-09-29', 'sangat_rendah'],
        ['Yusuf Hidayat', 'Laki - Laki', 'Tasikmalaya', '2004-12-07', 'sedang'],
        ['Maya Anggraini', 'Perempuan', 'Pekanbaru', '2004-02-22', 'rendah'],
        ['Reza Firmansyah', 'Laki - Laki', 'Batam', '2003-07-13', 'tinggi'],
        ['Lestari Wulandari', 'Perempuan', 'Denpasar', '2005-03-08', 'ekstrem'],
        ['Ilham Nugroho', 'Laki - Laki', 'Purwokerto', '2004-04-04', 'sedang'],
        ['Dina Puspitasari', 'Perempuan', 'Kediri', '2003-10-10', 'rendah'],
        ['Fikri Hakim', 'Laki - Laki', 'Banda Aceh', '2004-08-17', 'sangat_tinggi'],
        ['Rahma Aulia', 'Perempuan', 'Pontianak', '2005-05-20', 'tinggi'],
        ['Agung Wibowo', 'Laki - Laki', 'Magelang', '2003-01-26', 'sedang'],
        ['Sri Rahayuningsih', 'Perempuan', 'Klaten', '2004-11-15', 'kehabisan_waktu'],
        ['Taufik Hidayatullah', 'Laki - Laki', 'Banjarmasin', '2004-07-01', 'rendah'],
        ['Novi Rahmawati', 'Perempuan', 'Samarinda', '2003-04-23', 'sedang'],
        ['Wahyu Hidayat', 'Laki - Laki', 'Jambi', '2005-06-06', 'sangat_rendah'],
        ['Yuliana Safitri', 'Perempuan', 'Bengkulu', '2004-09-09', 'tinggi'],
        ['Irfan Maulana', 'Laki - Laki', 'Bandar Lampung', '2003-02-17', null],
        ['Ayu Kusuma Wardani', 'Perempuan', 'Madiun', '2004-03-28', null],
        ['Rendi Pratama', 'Laki - Laki', 'Jember', '2004-12-24', null],
        ['Siska Amelia', 'Perempuan', 'Manado', '2003-05-05', null],
        ['Ferry Kurniawan', 'Laki - Laki', 'Kupang', '2005-08-12', null],
        ['Widya Astuti', 'Perempuan', 'Mataram', '2004-01-14', null],
        ['Dedi Kurniadi', 'Laki - Laki', 'Ambon', '2003-06-30', null],
        ['Ratna Juwita Sari', 'Perempuan', 'Jayapura', '2004-10-02', null],
        ['Hafiz Ramadhan', 'Laki - Laki', 'Palu', '2005-04-19', null],
        ['Mega Puspita', 'Perempuan', 'Kendari', '2003-11-27', null],
        ['Rizal Fahmi', 'Laki - Laki', 'Gorontalo', '2004-02-08', null],
        ['Nadia Safira', 'Perempuan', 'Ternate', '2004-05-16', null],
        ['Eko Prasetyo', 'Laki - Laki', 'Sukabumi', '2003-09-21', null],
        ['Dian Novitasari', 'Perempuan', 'Garut', '2005-07-04', null],
        ['Satria Nugraha', 'Laki - Laki', 'Karawang', '2004-08-29', null],
        ['Vina Oktaviani', 'Perempuan', 'Serang', '2003-10-31', null],
        ['Adi Saputro', 'Laki - Laki', 'Cilacap', '2004-06-11', null],
        ['Laras Ayuningtyas', 'Perempuan', 'Pekalongan', '2005-01-03', null],
        ['Fauzan Azima', 'Laki - Laki', 'Tegal', '2003-12-18', null],
        ['Kirana Maheswari', 'Perempuan', 'Salatiga', '2004-04-26', null],
        ['Gilang Saputra', 'Laki - Laki', 'Probolinggo', '2004-03-15', null],
        ['Tiara Anjani', 'Perempuan', 'Pasuruan', '2005-09-07', null],
        ['Bima Aryasatya', 'Laki - Laki', 'Blitar', '2003-07-22', null],
        ['Shinta Maharani', 'Perempuan', 'Mojokerto', '2004-11-11', null],
        ['Rio Aditama', 'Laki - Laki', 'Sidoarjo', '2004-02-01', null],
        ['Anggun Pratiwi', 'Perempuan', 'Gresik', '2003-08-14', null],
        ['Dimas Aditya', 'Laki - Laki', 'Lamongan', '2005-05-09', null],
        ['Elisa Natalia', 'Perempuan', 'Tuban', '2004-12-12', null],
        ['Haris Munandar', 'Laki - Laki', 'Bojonegoro', '2003-03-25', null],
        ['Febriana Kusumawati', 'Perempuan', 'Ponorogo', '2004-02-28', null],
        ['Andika Putra', 'Laki - Laki', 'Banyuwangi', '2004-10-07', null],
        ['Yunita Rahayu', 'Perempuan', 'Situbondo', '2005-03-17', null],
        ['Teguh Santoso', 'Laki - Laki', 'Lumajang', '2003-05-31', null],
        ['Clara Amanda', 'Perempuan', 'Batu', '2004-07-08', null],
        ['Ricky Hermawan', 'Laki - Laki', 'Kudus', '2004-01-21', null],
        ['Diah Ayu Lestiani', 'Perempuan', 'Jepara', '2003-06-14', null],
        ['Ardi Wijaya', 'Laki - Laki', 'Pati', '2005-08-03', null],
        ['Nindya Paramitha', 'Perempuan', 'Rembang', '2004-09-25', null],
        ['Bagus Wicaksono', 'Laki - Laki', 'Blora', '2003-11-19', null],
        ['Ulfa Khairunnisa', 'Perempuan', 'Brebes', '2004-04-13', null],
        ['Yoga Pratama', 'Laki - Laki', 'Purbalingga', '2004-06-02', null],
        ['Sekar Arum Sari', 'Perempuan', 'Banjarnegara', '2005-02-24', null],
        ['Iqbal Maulana', 'Laki - Laki', 'Wonosobo', '2003-10-16', null],
        ['Zahra Aulia Putri', 'Perempuan', 'Temanggung', '2004-12-30', null],
        ['Krisna Mahendra', 'Laki - Laki', 'Boyolali', '2004-05-01', null],
        ['Puspa Dewi Anjani', 'Perempuan', 'Sragen', '2003-01-09', null],
        ['Joko Susilo', 'Laki - Laki', 'Wonogiri', '2005-07-27', null],
        ['Melinda Agustina', 'Perempuan', 'Karanganyar', '2004-08-06', null],
        ['Lutfi Hakim', 'Laki - Laki', 'Sukoharjo', '2003-04-18', null],
        ['Rosa Damayanti', 'Perempuan', 'Kebumen', '2004-03-06', null],
        ['Ridho Saputra', 'Laki - Laki', 'Purworejo', '2004-11-23', null],
        ['Hana Safitri', 'Perempuan', 'Bantul', '2005-06-15', null],
        ['Aldi Firmansyah', 'Laki - Laki', 'Sleman', '2003-09-04', null],
        ['Wulan Septiani', 'Perempuan', 'Wonosari', '2004-09-19', null],
        ['Danu Prasetya', 'Laki - Laki', 'Wates', '2004-01-07', null],
        ['Erlina Susanti', 'Perempuan', 'Subang', '2003-12-26', null],
        ['Farhan Alfarizi', 'Laki - Laki', 'Purwakarta', '2005-04-29', null],
        ['Gita Permatasari', 'Perempuan', 'Indramayu', '2004-07-12', null],
        ['Hadi Kusnadi', 'Laki - Laki', 'Majalengka', '2003-08-20', null],
        ['Intan Nuraini', 'Perempuan', 'Kuningan', '2004-10-28', null],
        ['Jefri Simanjuntak', 'Laki - Laki', 'Pematangsiantar', '2004-02-14', null],
        ['Kartika Br Ginting', 'Perempuan', 'Binjai', '2005-01-23', null],
        ['Leo Situmorang', 'Laki - Laki', 'Tarutung', '2003-06-09', null],
        ['Monika Siregar', 'Perempuan', 'Sibolga', '2004-05-03', null],
        ['Naufal Fadhilah', 'Laki - Laki', 'Bukittinggi', '2004-08-31', null],
        ['Olivia Rahmadani', 'Perempuan', 'Payakumbuh', '2003-03-19', null],
        ['Prayoga Utama', 'Laki - Laki', 'Lubuklinggau', '2005-09-13', null],
        ['Qonita Zahra', 'Perempuan', 'Prabumulih', '2004-11-04', null],
        ['Surya Darmawan', 'Laki - Laki', 'Tanjungpinang', '2003-07-07', null],
        ['Vania Kristanti', 'Perempuan', 'Singkawang', '2004-12-21', null],
    ];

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
        mt_srand(self::SEED_PESERTA);
        $hashPassword = bcrypt(self::PASSWORD);

        $ringkasan = DB::transaction(function () use ($merge, $parts, $hashPassword) {
            $ringkasan = [];
            foreach (self::DAFTAR_PESERTA as $index => $peserta) {
                $ringkasan[] = $this->simpanPeserta($index + 1, $peserta, $merge, $parts, $hashPassword);
            }

            return $ringkasan;
        });

        $sudahUjian = count(array_filter(self::DAFTAR_PESERTA, fn ($p) => $p[4] !== null));
        $this->command?->info(count($ringkasan)." peserta untuk \"{$merge->nama}\" (kelas_id {$merge->kelas_id}): "
            ."{$sudahUjian} sudah ujian, ".(count($ringkasan) - $sudahUjian).' belum. Password: '.self::PASSWORD);
        $this->command?->table(['NIS', 'Nama', 'Email', 'Status', 'Part selesai'], $ringkasan);
    }

    private function simpanPeserta(int $nomor, array $peserta, object $merge, $parts, string $hashPassword): array
    {
        [$nama, $gender, $tempatLahir, $tanggalLahir, $kodeProfil] = $peserta;
        $urut = str_pad((string) $nomor, 3, '0', STR_PAD_LEFT);
        $nis = self::PREFIX_NIS_PESERTA.$urut;
        $email = "peserta{$urut}@example.com";

        $data = [
            'nama_siswa' => $nama,
            'gender' => $gender,
            'kelas_id' => $merge->kelas_id,
            'email' => $email,
            'password' => $hashPassword,
            'role' => 3,
            'is_active' => 1,
            'tempat_lahir' => $tempatLahir,
            'tanggal_lahir' => $tanggalLahir,
            'updated_at' => now(),
        ];

        $siswaId = DB::table('siswa')->where('nis', $nis)->value('id');
        if ($siswaId) {
            DB::table('siswa')->where('id', $siswaId)->update($data);
        } else {
            $terdaftar = Carbon::today()->subDays(35 + $nomor % 20)->setTime(9, 0);
            $siswaId = DB::table('siswa')->insertGetId($data + [
                'nis' => $nis,
                'avatar' => 'default.png',
                'created_at' => $terdaftar,
            ]);
        }

        if ($kodeProfil === null) {
            $partSelesai = DB::table('waktu_ujian')->where('siswa_id', $siswaId)->where('selesai', 1)->count();

            return [$nis, $nama, $email, 'Belum ujian', $partSelesai.'/'.$parts->count()];
        }

        // Riwayat ujian dibuat ulang agar hasilnya selalu sama setiap seeder
        // dijalankan.
        foreach (self::TABEL_JAWABAN as $tabel) {
            DB::table($tabel)->where('siswa_id', $siswaId)->delete();
        }
        $statistik = $this->kerjakanUjian($siswaId, $nomor, self::PROFIL[$kodeProfil], $parts);

        return [$nis, $nama, $email, 'Sudah ujian ('.self::PROFIL[$kodeProfil]['label'].')', $statistik['part_selesai'].'/'.$parts->count()];
    }
}
