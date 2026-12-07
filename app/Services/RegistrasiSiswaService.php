<?php

namespace App\Services;

use App\Mail\VerifikasiAkun;
use App\Models\Siswa;
use App\Models\Token;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;

/**
 * Registrasi peserta (tabel siswa). Dipakai bersama oleh form daftar web
 * (AuthController) dan API aplikasi Android (RegistrasiApiController).
 */
class RegistrasiSiswaService
{
    public const RULES = [
        'nama' => 'required',
        'gender' => 'required',
        'kelas_id' => 'required',
        'email' => 'required|email:dns|unique:siswa',
        'password' => 'required',
        'tempat_lahir' => 'required',
        'tanggal_lahir' => 'required|date',
    ];

    /** Pesan validasi berbahasa Indonesia (dipakai API). */
    public const MESSAGES = [
        'nama.required' => 'Nama wajib diisi.',
        'gender.required' => 'Jenis kelamin wajib dipilih.',
        'kelas_id.required' => 'Kelas wajib dipilih.',
        'email.required' => 'Email wajib diisi.',
        'email.email' => 'Email tidak valid. Periksa kembali alamat email Anda.',
        'email.unique' => 'Email sudah terdaftar. Gunakan email lain atau masuk dengan email tersebut.',
        'password.required' => 'Password wajib diisi.',
        'tempat_lahir.required' => 'Tempat lahir wajib diisi.',
        'tanggal_lahir.required' => 'Tanggal lahir wajib diisi.',
        'tanggal_lahir.date' => 'Format tanggal lahir tidak valid.',
    ];

    /** REGISTRATION_EMAIL_VERIFICATION di .env. */
    public function butuhVerifikasi(): bool
    {
        return (bool) config('auth.registration_email_verification');
    }

    /**
     * Menyimpan peserta baru dari data yang sudah divalidasi dengan RULES.
     *
     * Mengembalikan token aktivasi bila verifikasi email aktif (akun belum
     * aktif sampai link di email diklik), atau null bila akun langsung aktif.
     */
    public function daftar(array $data): ?string
    {
        $passwordAsli = $data['password'];
        $data['nama_siswa'] = $data['nama'];
        $data['password'] = Hash::make($passwordAsli);

        if (! $this->butuhVerifikasi()) {
            $data['is_active'] = 1;
            Siswa::create($data);

            return null;
        }

        $token = Str::random(40);
        Mail::to($data['email'])->send(new VerifikasiAkun([
            'nama' => $data['nama'],
            'email' => $data['email'],
            'password' => $passwordAsli,
            'token' => $token,
        ]));
        $siswa = Siswa::create($data);
        Token::create([
            'token' => $token,
            'email' => $data['email'],
            'key' => 'aktivasi',
            'role' => 3,
        ]);
        $siswa->update(['is_active' => 0]);

        return $token;
    }
}
