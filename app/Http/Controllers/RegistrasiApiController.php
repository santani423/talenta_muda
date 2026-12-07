<?php

namespace App\Http\Controllers;

use App\Models\Kelas;
use App\Services\RegistrasiSiswaService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Registrasi peserta untuk aplikasi Android. Validasi dan penyimpanan sama
 * dengan form daftar di web (RegistrasiSiswaService).
 */
class RegistrasiApiController extends Controller
{
    /** GET /api/kelas: kelas aktif untuk pilihan di form daftar. */
    public function kelas(): JsonResponse
    {
        $kelas = Kelas::where('status', 'aktif')->get(['id', 'nama_kelas']);

        return response()->json(['data' => $kelas]);
    }

    /**
     * POST /api/register
     *
     * 201: {message, verification_required}
     * 422: {message, errors: {field: [pesan]}}
     */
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
}
