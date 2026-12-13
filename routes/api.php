<?php

use App\Http\Controllers\MergeUjianController;
use App\Http\Controllers\PesertaApiController;
use App\Http\Controllers\RegistrasiApiController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Here is where you can register API routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "api" middleware group. Make something great!
|
*/

Route::post('/guru/merge_ujian/relasi_merge_ujian', [MergeUjianController::class, 'relasi_merge_ujian']);

// Catatan: /api/siswa/ujian/IQCFIT dan /api/laporan/* (nilai & hasil ujian)
// dipindah ke routes/web.php dengan middleware is_staf agar hanya admin/guru
// yang login yang dapat membukanya. URL-nya tidak berubah.

// Registrasi peserta dari aplikasi Android (psikotest_app)
Route::get('/kelas', [RegistrasiApiController::class, 'kelas']);
Route::post('/register', [RegistrasiApiController::class, 'register'])
    ->middleware('throttle:10,1');

// Aplikasi peserta (psikotest_app). Alur ujian mengikuti website, lihat
// App\Services\UjianPesertaService. Batas permintaan dihitung per akun/token
// (bukan per IP) agar peserta di satu jaringan lokasi tes tidak saling
// membatasi.
Route::prefix('peserta')->withoutMiddleware('throttle:api')->group(function () {
    Route::post('/login', [PesertaApiController::class, 'login'])
        ->middleware('throttle:peserta-login');

    Route::middleware(['throttle:peserta', 'siswa_api'])->group(function () {
        Route::post('/logout', [PesertaApiController::class, 'logout']);
        Route::get('/profil', [PesertaApiController::class, 'profil']);
        Route::get('/ujian', [PesertaApiController::class, 'daftarUjian']);
        Route::get('/ujian/{kode}', [PesertaApiController::class, 'sesi']);
        Route::post('/ujian/{kode}/mulai', [PesertaApiController::class, 'mulai']);
        Route::post('/ujian/{kode}/jawaban', [PesertaApiController::class, 'simpanJawaban']);
        Route::post('/ujian/{kode}/selesai', [PesertaApiController::class, 'selesai']);
    });
});
