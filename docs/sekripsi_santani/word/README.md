# Naskah dalam Format Word dan PDF

## Berkas keluaran

| Berkas | Isi |
|---|---|
| `../final/SKRIPSI_LENGKAP.pdf` | Naskah lengkap: halaman awal, BAB I–V, daftar pustaka, lampiran |
| `../final/SKRIPSI_LENGKAP.docx` | Naskah lengkap dalam Word. Daftar isi, daftar gambar, daftar tabel, dan daftar lampiran berupa *field* Word |
| `../final/SKRIPSI_LENGKAP_BAB_III_V.docx` | BAB III–V; nomor halaman melanjutkan BAB II |
| `../final/DAFTAR_GAMBAR_DAN_TABEL.docx` | Daftar gambar dan daftar tabel (Nomor, Judul, Halaman), nomor halaman sesuai PDF |
| `../final/DAFTAR_PUSTAKA.docx` | Daftar pustaka (APA edisi ke-7) |
| `../final/LAMPIRAN_SKRIPSI.docx` | Lampiran 1–11 |
| `../final/PRESENTASI_SIDANG_SKRIPSI.pptx` / `.pdf` | Slide sidang (22 slide, 16:9) dengan catatan pembicara |
| `BAB_*.docx`, `HALAMAN_AWAL.docx`, `DAFTAR_PUSTAKA.docx`, `LAMPIRAN.docx` | Berkas per bagian |
| `../pdf/*.pdf` | PDF per bagian |

## Format

- Kertas A4, margin atas 4 cm, kiri 4 cm, bawah 3 cm, kanan 3 cm. Times New Roman 12 pt, spasi 1,5, rata kiri-kanan, indentasi baris pertama 1,25 cm.
- Judul bab 14 pt tebal di tengah. Subjudul memakai gaya *Heading 2–4*. Keterangan gambar dan tabel memakai gaya *Caption Gambar* dan *Caption Tabel*, judul lampiran memakai gaya *Judul Lampiran*.
- Halaman awal: sampul dan lembar pengesahan tanpa nomor. Abstrak sampai daftar lampiran bernomor romawi kecil di bawah tengah.
- Bab, daftar pustaka, dan lampiran: nomor halaman di bawah tengah pada halaman pertama, di kanan atas pada halaman berikutnya, dan berlanjut mulai 1 pada BAB I.
- Teks `[MEMERLUKAN DATA: …]` diberi sorotan kuning. Ganti dengan data sebenarnya, lalu hapus sorotannya.

## Nomor halaman di Word

PDF dicetak dengan Google Chrome, sehingga pemenggalan halaman di Word dapat sedikit berbeda. Pada `SKRIPSI_LENGKAP.docx`, daftar isi, daftar gambar, daftar tabel, dan daftar lampiran berupa *field*. Saat dibuka, Word menawarkan pembaruan *field*. Bila tidak, tekan Ctrl+A lalu F9, atau pilih klik kanan > *Update Field* > *Update entire table*. `DAFTAR_GAMBAR_DAN_TABEL.docx` memakai nomor halaman `SKRIPSI_LENGKAP.pdf`. Bila naskah disunting di Word, buat PDF dari Word (File > Save As > PDF) dan perbarui *field*-nya.

## Membangun ulang

Skrip ada di `skrip/`. Pustaka Node yang diperlukan dipasang di folder kerja terpisah:

```bash
npm install docx@9 pptxgenjs@4 mermaid@11 puppeteer-core@24   # di <folder_kerja>
```

```bash
# 1. diagram
python3 skrip/activity_svg.py ../diagram/src        # Gambar 3.1, 3.2, 4.2–4.6, 4.15, 4.16
python3 skrip/use_case_svg.py ../diagram/src/g4_1_use_case.svg
python3 skrip/simbol_svg.py ../diagram/src/simbol
cp skrip/render_diagram.mjs <folder_kerja>/
node <folder_kerja>/render_diagram.mjs ../diagram/src ../diagram/png
node <folder_kerja>/render_diagram.mjs ../diagram/src/simbol ../diagram/png/simbol

# 2. PDF naskah dan ast.json (dari folder docs/sekripsi_santani)
python3 word/skrip/skripsi_build.py . <folder_kerja>/build pdf final

# 3. semua berkas Word
cp word/skrip/build_docx.js <folder_kerja>/build_docx.cjs
node <folder_kerja>/build_docx.cjs <folder_kerja>/build/ast.json final word

# 4. presentasi (apply_theme.js dari skill pptx)
cp word/skrip/presentasi.js <folder_kerja>/presentasi.cjs
NODE_PATH=<folder_kerja>/node_modules node <folder_kerja>/presentasi.cjs . final <apply_theme.js> <folder_kerja>
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless --no-pdf-header-footer \
  --print-to-pdf=final/PRESENTASI_SIDANG_SKRIPSI.pdf file://<folder_kerja>/PRESENTASI_SIDANG_SKRIPSI.html
```

`package.json` di akar repositori memakai `"type": "module"`, sehingga skrip CommonJS disalin dengan ekstensi `.cjs` sebelum dijalankan. Menjalankan ulang skrip menimpa semua berkas `.docx`, `.pdf`, dan `.pptx`, sehingga perubahan yang dibuat langsung di Word akan hilang. Skrip lama `build_bab1.js`, `build_bab2.js`, `bab1_html.py`, dan `bab2_html.py` tidak dipakai lagi.
