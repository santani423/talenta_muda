<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

/**
 * Membatasi endpoint nilai/hasil ujian untuk admin (role 1) dan guru
 * (role 2) yang login di website. Peserta (role 3) dan pengunjung tanpa
 * sesi mendapat 403, sehingga hasil ujian tidak bisa dibuka lewat URL/API.
 */
class IsStaf
{
    public function handle(Request $request, Closure $next)
    {
        if (!in_array(session()->get('role'), [1, 2], true)) {
            return response()->json([
                'status' => 'error',
                'message' => 'Akses ditolak. Hasil ujian hanya dapat dilihat oleh admin atau guru.',
                'code' => 403,
            ], 403);
        }

        return $next($request);
    }
}
