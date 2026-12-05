<?php

use App\Models\Gurukelas;
use App\Models\Gurumapel;

function check_kelas($id_guru, $id_kelas)
{

    $where = [
        'guru_id' => $id_guru,
        'kelas_id' => $id_kelas,
    ];

    $result = Gurukelas::where($where)->get();

    if (count($result) > 0) {
        return "checked='checked'";
    }
}

function check_mapel($id_guru, $id_mapel)
{

    $where = [
        'guru_id' => $id_guru,
        'mapel_id' => $id_mapel,
    ];

    $result = Gurumapel::where($where)->get();

    if (count($result) > 0) {
        return "checked='checked'";
    }
}

/**
 * Gambar pilihan ganda tersimpan dalam dua format:
 * "A. ujian_pg/xxx.png" (hasil unggah form) atau "ujian_seeder/.../a.png" (hasil seeder).
 * Fungsi ini mengembalikan path gambarnya saja untuk kedua format.
 */
function soal_image_path($value)
{
    return preg_replace('/^[A-Z]\.\s+/', '', (string) $value);
}

/**
 * URL avatar pengguna. Jika file avatar tidak ada di public/assets/user-profile
 * (mis. default.png belum tersedia), kembalikan gambar placeholder netral.
 */
function avatar_url($avatar)
{
    if ($avatar && is_file(public_path('assets/user-profile/' . $avatar))) {
        return asset('assets/user-profile/' . $avatar);
    }

    $svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
        . '<rect width="100" height="100" fill="#e0e6ed"/>'
        . '<circle cx="50" cy="38" r="18" fill="#888ea8"/>'
        . '<path d="M18 88c4-18 18-28 32-28s28 10 32 28z" fill="#888ea8"/>'
        . '</svg>';

    return 'data:image/svg+xml;base64,' . base64_encode($svg);
}
