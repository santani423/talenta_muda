# Naskah dalam Format Word

| Berkas | Sumber |
|---|---|
| `BAB_I_PENDAHULUAN.docx` | `../BAB_I_PENDAHULUAN.md` dan `../diagram/png/g1_1_waterfall.png` |
| `BAB_II_LANDASAN_TEORI.docx` | `../BAB_II_LANDASAN_TEORI.md` |

## Format yang dipakai

- Kertas A4, margin atas 4 cm, kiri 4 cm, bawah 3 cm, kanan 3 cm.
- Times New Roman 12 pt, spasi 1,5, rata kiri-kanan, indentasi baris pertama 1,25 cm.
- Judul bab 14 pt tebal di tengah. Subjudul 12 pt tebal memakai gaya *Heading 2–4*, sehingga Daftar Isi otomatis Word dapat dibuat.
- Judul tabel di atas tabel dan judul gambar di bawah gambar memakai gaya *Caption*, sehingga Daftar Tabel dan Daftar Gambar otomatis dapat dibuat.
- Nomor halaman di bawah tengah pada halaman pertama bab, dan di kanan atas pada halaman berikutnya. BAB I mulai dari halaman 1. BAB II melanjutkan BAB I (8 halaman), sehingga mulai dari halaman 9. Bila panjang BAB I berubah, jalankan ulang skrip BAB II dengan `--mulai N`.
- Tabel pendek (Tabel 2.1–2.4) dijaga tetap di satu halaman. Tabel panjang (Tabel 2.5) boleh berlanjut ke halaman berikutnya dengan baris judul kolom yang diulang. Baris `Sumber:` di bawah tabel dicetak 10 pt dan tidak dipisahkan dari tabelnya.
- Teks dalam kurung siku, misalnya [PERLU DATA: tanggal], diberi sorotan kuning. Ganti dengan data sebenarnya, lalu hapus sorotannya.
- Catatan penyusunan (baris `> ` di Markdown) dimuat sebagai komentar Word, kecuali bila skrip dijalankan dengan `--final`.

Format ini mengikuti kebiasaan umum skripsi. Sesuaikan dengan pedoman penulisan kampus bila berbeda.

## Status

`BAB_I_PENDAHULUAN.docx` dan `BAB_II_LANDASAN_TEORI.docx` adalah versi final (dibuat dengan `--final`): tanpa komentar, tanpa sorotan, dan tanpa teks dalam kurung siku.

## Membuat ulang

Skrip ada di `skrip/`. Pustaka `docx` untuk Node.js diperlukan (`npm install docx@9` di folder kerja terpisah). Karena `package.json` di akar repositori memakai `"type": "module"`, salin skrip ke folder kerja tersebut dengan ekstensi `.cjs`, lalu jalankan dari sana.

```bash
python3 skrip/waterfall.py ../diagram/png/g1_1_waterfall.png
cp skrip/build_bab1.js <folder_kerja>/build_bab1.cjs
node <folder_kerja>/build_bab1.cjs ../BAB_I_PENDAHULUAN.md ../diagram/png/g1_1_waterfall.png BAB_I_PENDAHULUAN.docx --final
```

Tanpa `--final`, catatan penyusunan ikut dimuat sebagai komentar Word untuk keperluan revisi.

BAB II tidak memuat gambar:

```bash
cp skrip/build_bab2.js <folder_kerja>/build_bab2.cjs
node <folder_kerja>/build_bab2.cjs ../BAB_II_LANDASAN_TEORI.md BAB_II_LANDASAN_TEORI.docx --final --mulai 9
```

## PDF

`../pdf/BAB_I_PENDAHULUAN.pdf` dan `../pdf/BAB_II_LANDASAN_TEORI.pdf` dibuat dari Markdown yang sama dengan format yang sama (A4, margin 4-4-3-3 cm, Times New Roman 12 pt, spasi 1,5, nomor halaman yang sama). PDF ini dicetak dengan Google Chrome, bukan diekspor dari berkas `.docx`, sehingga pemenggalan baris dan halaman bisa sedikit berbeda dari tampilan di Word. Jika `.docx` diubah langsung di Word, buat PDF dari Word (File > Save As > PDF).

```bash
python3 skrip/bab1_html.py ../BAB_I_PENDAHULUAN.md ../diagram/png/g1_1_waterfall.png <folder_kerja>/bab1.html
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless --no-pdf-header-footer \
  --print-to-pdf=../pdf/BAB_I_PENDAHULUAN.pdf file://<folder_kerja>/bab1.html

python3 skrip/bab2_html.py ../BAB_II_LANDASAN_TEORI.md <folder_kerja>/bab2.html --mulai 9
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless --no-pdf-header-footer \
  --print-to-pdf=../pdf/BAB_II_LANDASAN_TEORI.pdf file://<folder_kerja>/bab2.html
```

Menjalankan ulang skrip akan menimpa berkas `.docx`. Perubahan yang dibuat langsung di Word akan hilang.
