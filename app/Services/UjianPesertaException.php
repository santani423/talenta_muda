<?php

namespace App\Services;

use RuntimeException;

/**
 * Penolakan aturan ujian (mis. part dilompati atau sudah selesai) dengan
 * pesan untuk peserta, status HTTP dan kode singkat untuk aplikasi.
 */
class UjianPesertaException extends RuntimeException
{
    public function __construct(string $message, public readonly int $status, public readonly string $kode)
    {
        parent::__construct($message);
    }
}
