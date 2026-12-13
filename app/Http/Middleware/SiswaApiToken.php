<?php

namespace App\Http\Middleware;

use App\Models\Siswa;
use Closure;
use Illuminate\Http\Request;
use Laravel\Sanctum\PersonalAccessToken;

/**
 * Autentikasi API aplikasi peserta (psikotest_app) dengan Bearer token yang
 * dibuat saat login (tabel personal_access_tokens).
 *
 * Hanya token milik siswa aktif yang diterima. Siswa disimpan di atribut
 * request "siswa" agar controller tidak bergantung pada sesi web.
 */
class SiswaApiToken
{
    public function handle(Request $request, Closure $next)
    {
        $plain = $request->bearerToken();
        $token = $plain ? PersonalAccessToken::findToken($plain) : null;

        $siswa = $token?->tokenable;
        $kedaluwarsa = $token?->expires_at && $token->expires_at->isPast();

        if (!$siswa instanceof Siswa || $kedaluwarsa) {
            return response()->json([
                'message' => 'Sesi Anda telah berakhir. Silakan masuk kembali.',
            ], 401);
        }

        if ((int) $siswa->is_active === 0) {
            return response()->json(['message' => 'Akun tidak aktif.'], 403);
        }

        $token->forceFill(['last_used_at' => now()])->save();

        $request->attributes->set('siswa', $siswa);
        $request->attributes->set('siswa_token', $token);

        return $next($request);
    }
}
