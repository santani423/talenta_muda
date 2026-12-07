# Naskah dalam Format Word

| Berkas | Sumber |
|---|---|
| `BAB_I_PENDAHULUAN.docx` | `../BAB_I_PENDAHULUAN.md` dan `../diagram/png/g1_1_waterfall.png` |

## Format yang dipakai

- Kertas A4, margin atas 4 cm, kiri 4 cm, bawah 3 cm, kanan 3 cm.
- Times New Roman 12 pt, spasi 1,5, rata kiri-kanan, indentasi baris pertama 1,25 cm.
- Judul bab 14 pt tebal di tengah. Subjudul 12 pt tebal memakai gaya *Heading 2–4*, sehingga Daftar Isi otomatis Word dapat dibuat.
- Judul tabel di atas tabel dan judul gambar di bawah gambar memakai gaya *Caption*, sehingga Daftar Tabel dan Daftar Gambar otomatis dapat dibuat.
- Nomor halaman mulai dari 1: di bawah tengah pada halaman pertama bab, dan di kanan atas pada halaman berikutnya.
- Teks dalam kurung siku, misalnya [PERLU DATA: tanggal], diberi sorotan kuning. Ganti dengan data sebenarnya, lalu hapus sorotannya.
- Catatan penyusunan dimuat sebagai komentar Word dan tidak ikut tercetak. Hapus komentar sebelum naskah diserahkan.

Format ini mengikuti kebiasaan umum skripsi. Sesuaikan dengan pedoman penulisan kampus bila berbeda.

## Membuat ulang

Skrip ada di `skrip/`. Pustaka `docx` untuk Node.js diperlukan (`npm install docx@9` di folder kerja terpisah).

```bash
python3 skrip/waterfall.py ../diagram/png/g1_1_waterfall.png
node skrip/build_bab1.js ../BAB_I_PENDAHULUAN.md ../diagram/png/g1_1_waterfall.png BAB_I_PENDAHULUAN.docx
```

Menjalankan ulang skrip akan menimpa berkas `.docx`. Perubahan yang dibuat langsung di Word akan hilang.
