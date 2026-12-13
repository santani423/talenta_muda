<?php

namespace App\Http\Controllers;

use App\Models\Admin;
use App\Models\Guru;
use App\Models\Siswa;
use App\Services\UjianPesertaException;
use App\Services\UjianPesertaService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

/**
 * API untuk aplikasi peserta (psikotest_app). Alur ujian mengikuti website;
 * lihat UjianPesertaService.
 *
 * Tidak ada endpoint yang mengirim nilai, skor, benar/salah atau kunci
 * jawaban soal ujian ke peserta.
 */
class PesertaApiController extends Controller
{
    public function __construct(private UjianPesertaService $ujian)
    {
    }

    /** POST /api/peserta/login {email, password} */
    public function login(Request $request): JsonResponse
    {
        $data = $request->validate([
            'email' => 'required|string',
            'password' => 'required|string',
        ], [
            'email.required' => 'Email wajib diisi.',
            'password.required' => 'Password wajib diisi.',
        ]);

        $email = trim($data['email']);
        $siswa = Siswa::firstWhere('email', $email);

        if (!$siswa) {
            $staf = Admin::where('email', $email)->exists() || Guru::where('email', $email)->exists();

            return response()->json([
                'message' => $staf
                    ? 'Akun ini bukan akun peserta. Silakan masuk melalui website.'
                    : 'Akun tidak ditemukan.',
            ], $staf ? 403 : 401);
        }

        if ((int) $siswa->is_active === 0) {
            return response()->json([
                'message' => 'Akun belum aktif. Silakan verifikasi email Anda terlebih dahulu.',
            ], 403);
        }

        if (!Hash::check($data['password'], $siswa->password)) {
            return response()->json(['message' => 'Password salah.'], 401);
        }

        $token = $siswa->createToken('psikotest_app', ['peserta'], now()->addDays(30));

        return response()->json([
            'token' => $token->plainTextToken,
            'peserta' => $this->profilPeserta($siswa),
        ]);
    }

    /** POST /api/peserta/logout */
    public function logout(Request $request): JsonResponse
    {
        $request->attributes->get('siswa_token')?->delete();

        return response()->json(['message' => 'Berhasil keluar.']);
    }

    /** GET /api/peserta/profil */
    public function profil(Request $request): JsonResponse
    {
        return response()->json(['data' => $this->profilPeserta($this->siswa($request))]);
    }

    /** GET /api/peserta/ujian: daftar ujian beserta status setiap part. */
    public function daftarUjian(Request $request): JsonResponse
    {
        return response()->json(['data' => $this->ujian->daftarUjian($this->siswa($request))]);
    }

    /** GET /api/peserta/ujian/{kode}: status terakhir + instruksi part aktif. */
    public function sesi(Request $request, string $kode): JsonResponse
    {
        return $this->jalankan($request, $kode, fn ($siswa, $merge) => $this->ujian->sesi($siswa, $merge));
    }

    /** POST /api/peserta/ujian/{kode}/mulai {part} */
    public function mulai(Request $request, string $kode): JsonResponse
    {
        $data = $request->validate(['part' => 'required|string']);

        return $this->jalankan($request, $kode, fn ($siswa, $merge) => $this->ujian->mulai($siswa, $merge, $data['part']));
    }

    /** POST /api/peserta/ujian/{kode}/jawaban {part, jawaban: [{soal_id, jawaban}]} */
    public function simpanJawaban(Request $request, string $kode): JsonResponse
    {
        $data = $this->validasiJawaban($request, true);

        return $this->jalankan($request, $kode, fn ($siswa, $merge) => $this->ujian->simpanJawaban($siswa, $merge, $data['part'], $data['jawaban']));
    }

    /** POST /api/peserta/ujian/{kode}/selesai {part, jawaban?} */
    public function selesai(Request $request, string $kode): JsonResponse
    {
        $data = $this->validasiJawaban($request, false);

        return $this->jalankan($request, $kode, fn ($siswa, $merge) => $this->ujian->selesai($siswa, $merge, $data['part'], $data['jawaban'] ?? []));
    }

    // ---------------------------------------------------------------------

    private function validasiJawaban(Request $request, bool $wajib): array
    {
        return $request->validate([
            'part' => 'required|string',
            'jawaban' => ($wajib ? 'required' : 'present') . '|array|max:500',
            'jawaban.*.soal_id' => 'required|integer',
            'jawaban.*.jawaban' => 'present',
        ]);
    }

    private function jalankan(Request $request, string $kodeMerge, callable $aksi): JsonResponse
    {
        $siswa = $this->siswa($request);
        $merge = $this->ujian->cariMerge($siswa, $kodeMerge);
        if (!$merge) {
            return response()->json(['message' => 'Ujian tidak ditemukan.', 'kode' => 'ujian_tidak_ditemukan'], 404);
        }

        try {
            return response()->json(['data' => $aksi($siswa, $merge)]);
        } catch (UjianPesertaException $e) {
            return response()->json([
                'message' => $e->getMessage(),
                'kode' => $e->kode,
                // Status terbaru agar aplikasi dapat menyesuaikan diri.
                'data' => $e->status === 409 ? $this->ujian->sesi($siswa, $merge) : null,
            ], $e->status);
        }
    }

    private function siswa(Request $request): Siswa
    {
        return $request->attributes->get('siswa');
    }

    private function profilPeserta(Siswa $siswa): array
    {
        return [
            'id' => $siswa->id,
            'nama' => $siswa->nama_siswa,
            'email' => $siswa->email,
            'nis' => $siswa->nis,
            'kelas' => $siswa->kelas?->nama_kelas,
            'gender' => $siswa->gender,
            'tempat_lahir' => $siswa->tempat_lahir,
            'tanggal_lahir' => $siswa->tanggal_lahir,
        ];
    }
}
