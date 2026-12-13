// Slide presentasi sidang skripsi: satu spesifikasi, dua keluaran.
//   - PRESENTASI_SIDANG_SKRIPSI.pptx (pptxgenjs, dapat disunting di PowerPoint)
//   - PRESENTASI_SIDANG_SKRIPSI.html, dicetak ke PDF dengan Chrome (lihat word/README.md)
// Pemakaian: NODE_PATH=<node_modules> node presentasi.js <folder_naskah> <folder_keluaran> <apply_theme.js> <folder_kerja>
const fs = require("fs");
const path = require("path");
const pptxgen = require("pptxgenjs");

const [ROOT, OUT, APPLY_THEME, WORKDIR] = process.argv.slice(2);
const W = 13.333, H = 7.5;
const THEME = {
  name: "Psikotes Talenta Muda", headFontFace: "Georgia", bodyFontFace: "Arial",
  colors: {
    dk1: "1F1B2E", lt1: "FFFFFF", dk2: "35265F", lt2: "F2EFF9",
    accent1: "5B3FA6", accent2: "E39B2D", accent3: "1F8F80", accent4: "C8414F", accent5: "8C7BB8", accent6: "6B6880",
    hlink: "5B3FA6", folHlink: "8C7BB8",
  },
};
const HEX = { dk1: "1F1B2E", lt1: "FFFFFF", dk2: "35265F", lt2: "F2EFF9", a1: "5B3FA6", a2: "E39B2D", a3: "1F8F80",
  a4: "C8414F", a5: "8C7BB8", a6: "6B6880" };
const img = (p) => path.join(ROOT, p);
function pngSize(p) {
  const b = fs.readFileSync(p);
  return [b.readUInt32BE(16), b.readUInt32BE(20)];
}

// ---------------------------------------------------------------- elemen
const T = (x, y, w, h, text, o = {}) => ({ k: "text", x, y, w, h, text, ...o });
const R = (x, y, w, h, fill, o = {}) => ({ k: "shape", x, y, w, h, fill, ...o });
const I = (p, x, y, w, h, o = {}) => ({ k: "img", p: img(p), x, y, w, h, ...o });
const TAB = (x, y, w, colW, rows, o = {}) => ({ k: "table", x, y, w, colW, rows, ...o });
const BUL = (x, y, w, h, items, o = {}) => ({ k: "text", x, y, w, h, bullets: items, ...o });

function card(x, y, w, h, title, body, o = {}) {
  const els = [R(x, y, w, h, o.fill || "lt2", { radius: 0.12, name: o.name })];
  if (o.num !== undefined) {
    els.push(R(x + 0.25, y + 0.25, 0.5, 0.5, o.numFill || "a2", { shape: "ellipse" }));
    els.push(T(x + 0.25, y + 0.25, 0.5, 0.5, String(o.num), { size: 16, bold: true, color: "lt1", align: "center", valign: "middle" }));
  }
  const tx = o.num !== undefined ? x + 0.95 : x + 0.3;
  els.push(T(tx, y + 0.22, w - (tx - x) - 0.25, 0.55, title, { size: o.titleSize || 17, bold: true, color: o.titleColor || "dk2", valign: "middle" }));
  if (body) {
    const by = y + (o.bodyTop || 0.85);
    els.push(Array.isArray(body)
      ? BUL(x + 0.3, by, w - 0.55, h - (by - y) - 0.15, body, { size: o.size || 14 })
      : T(x + 0.3, by, w - 0.55, h - (by - y) - 0.15, body, { size: o.size || 14, color: "dk1" }));
  }
  return els;
}
function stat(x, y, w, big, label, color = "a1") {
  return [T(x, y, w, 0.95, big, { size: 44, bold: true, color }),
    T(x, y + 0.95, w, 0.65, label, { size: 14, color: "a6" })];
}
function shot(p, x, y, w, h, caption) {
  const els = [R(x - 0.04, y - 0.04, w + 0.08, h + 0.08, "lt1", { line: "D9D4E8" }), I(p, x, y, w, h)];
  if (caption) els.push(T(x, y + h + 0.08, w, 0.35, caption, { size: 11, color: "a6", align: "center" }));
  return els;
}

// ---------------------------------------------------------------- slide
const S = [];
const slide = (layout, title, els, notes) => S.push({ layout, title, els: els.flat(Infinity).filter((e) => e && e.k), notes });

slide("sampul", "Rancang Bangun Sistem Psikotes Berbasis Web dan Android dengan Penilaian Otomatis Menggunakan Framework Laravel dan Flutter pada Talenta Muda", [
  T(0.7, 0.75, 6.5, 0.4, "SIDANG SKRIPSI", { size: 14, bold: true, color: "a2", spacing: 3 }),
  T(0.7, 4.55, 6.6, 1.2, "[Nama Penyusun] · [NIM]\n[Program Studi] · [Nama Institusi]\nDosen Pembimbing: [Nama Dosen Pembimbing]", { size: 15, color: "lt2" }),
  T(0.7, 6.3, 6.6, 0.4, "[Kota], [Tanggal Sidang]", { size: 13, color: "a5" }),
  shot("screenshots/web/web_14_user_laporan.png", 7.75, 1.55, 4.95, 2.78),
  shot("screenshots/android/android_06_registrasi_berhasil.png", 10.95, 3.75, 1.75, 3.11),
], "Perkenalkan diri, lalu sebutkan judul. Inti penelitian: membangun dan menguji sistem psikotes web dan Android untuk Talenta Muda, dengan penilaian otomatis yang diverifikasi. Gambar di kanan adalah tangkapan layar asli: laporan hasil tes (web) dan registrasi di aplikasi Android. Lengkapi nama, NIM, program studi, institusi, pembimbing, dan tanggal.");

slide("isi", "Latar Belakang", [
  T(0.6, 1.35, 12.1, 0.8, "Psikotes seleksi calon peserta pelatihan Talenta Muda semula dilaksanakan secara tertulis: koreksi, penghitungan usia, dan pembacaan tabel norma dikerjakan manual.", { size: 17, color: "dk1" }),
  R(0.6, 2.45, 3.8, 1.95, "lt2", { radius: 0.12 }), ...stat(0.85, 2.6, 3.4, "40–60", "calon peserta per periode seleksi"),
  R(4.75, 2.45, 3.8, 1.95, "lt2", { radius: 0.12 }), ...stat(5.0, 2.6, 3.4, "15–20", "menit koreksi per peserta"),
  R(8.9, 2.45, 3.8, 1.95, "lt2", { radius: 0.12 }), ...stat(9.15, 2.6, 3.4, "2–3", "hari kerja sampai rekap selesai"),
  T(0.6, 4.75, 12.1, 0.4, "Sejak 1 Juli 2026, psikotes memakai aplikasi web pada talenta-muda.id, tetapi:", { size: 16, bold: true, color: "dk2" }),
  BUL(0.6, 5.2, 12.1, 1.5, [
    "keamanan data dan ketepatan penilaian belum pernah diuji secara sistematis,",
    "aplikasi Android baru terhubung ke server pada fitur registrasi,",
    "rancangan sistem (UML, basis data, algoritma penilaian) belum terdokumentasi.",
  ], { size: 15 }),
], "Angka 40–60 peserta, 15–20 menit, dan 2–3 hari kerja berasal dari wawancara dengan Koordinator Program Talenta Muda (Egi Suni). Tekankan bahwa aplikasi web sudah dipakai pada 1 Juli 2026, sehingga penelitian ini juga berfungsi sebagai evaluasi sebelum pelaksanaan berikutnya.");

slide("isi", "Identifikasi dan Rumusan Masalah", [
  card(0.6, 1.35, 5.9, 5.4, "Masalah yang diidentifikasi", [
    "Koreksi dan rekap manual lama (15–20 menit/peserta)",
    "Penghitungan skor, usia, dan norma rawan salah",
    "Endpoint dapat diakses tanpa login atau tanpa cek pemilik data",
    "Reset tes dan daftar peserta gagal (HTTP 500) pada kondisi tertentu",
    "Skor mentah 0 menghasilkan IQ yang salah",
    "Android belum terhubung ke server selain registrasi",
    "Rancangan sistem belum terdokumentasi",
  ], { size: 14 }),
  T(6.95, 1.35, 5.8, 0.5, "Rumusan masalah", { size: 18, bold: true, color: "dk2" }),
  ...[["Bagaimana proses psikotes yang berjalan pada Talenta Muda dan masalah apa yang dihadapi?", 1.95],
    ["Bagaimana merancang dan membangun sistem psikotes web dan Android dengan penilaian otomatis dan laporan hasil?", 3.5],
    ["Bagaimana hasil pengujian black box dan verifikasi perhitungan skor terhadap sistem yang dibangun?", 5.05]]
    .map(([t, y], i) => [R(6.95, y, 0.55, 0.55, "a1", { shape: "ellipse" }),
      T(6.95, y, 0.55, 0.55, String(i + 1), { size: 18, bold: true, color: "lt1", align: "center", valign: "middle" }),
      T(7.7, y - 0.05, 5.0, 1.3, t, { size: 15, color: "dk1" })]),
], "Tujuh masalah di kiri dikelompokkan menjadi tiga rumusan masalah di kanan. Rumusan 1 dijawab di BAB III, rumusan 2 di BAB IV subbab 4.1–4.7, dan rumusan 3 di BAB IV subbab 4.8.");

slide("isi", "Tujuan, Manfaat, dan Batasan", [
  card(0.6, 1.35, 3.85, 5.4, "Tujuan", [
    "Menganalisis proses psikotes yang berjalan beserta masalahnya",
    "Merancang dan membangun sistem web (Laravel) dan Android (Flutter) melalui REST API",
    "Mengetahui hasil pengujian black box dan kesesuaian perhitungan skor",
  ], { size: 14 }),
  card(4.74, 1.35, 3.85, 5.4, "Manfaat", [
    "Talenta Muda: sistem, daftar temuan, dan dokumentasi rancangan",
    "Penyusun: penerapan rekayasa perangkat lunak pada sistem nyata",
    "Akademik: contoh algoritma penilaian yang dapat ditelusuri ke kode dan uji kasus negatif",
  ], { size: 14 }),
  card(8.88, 1.35, 3.85, 5.4, "Batasan", [
    "Tiga peran: Admin, User (penguji), Peserta",
    "Sepuluh part tes yang dimuat aplikasi",
    "Tidak menguji validitas psikometrik dan tidak menafsirkan hasil tes",
    "Pengujian di lingkungan lokal dengan data sintetis",
  ], { size: 14 }),
], "Tegaskan batasan: penelitian menilai sistem informasinya, bukan validitas alat tes. Penafsiran hasil tetap wewenang psikolog (Kode Etik HIMPSI, 2010).");

slide("isi", "Landasan Teori Utama", [
  ...[["Tes psikologi terstandar", "Penyajian, waktu, dan penskoran yang seragam", "Anastasi & Urbina (1997); AERA dkk. (2014)"],
    ["Tes berbasis komputer", "Aspek teknologi, kualitas, kendali, dan keamanan", "International Test Commission (2006)"],
    ["Norma dan skor standar", "Skor mentah diubah menjadi IQ menurut kelompok usia", "Anastasi & Urbina (1997); Cattell & Cattell (1973)"],
    ["SDLC model Waterfall", "Analisis, desain, implementasi, pengujian, pemeliharaan", "Royce (1970); Sommerville (2016)"],
    ["UML dan ERD", "Use case, activity, sequence, class; entitas dan relasi", "Object Management Group (2017); Chen (1976)"],
    ["Black box dan OWASP", "Kasus uji positif dan negatif; Broken Access Control", "Myers dkk. (2011); OWASP Foundation (2021)"]]
    .map(([t, b, c], i) => {
      const x = 0.6 + (i % 3) * 4.14, y = 1.35 + Math.floor(i / 3) * 2.75;
      return [R(x, y, 3.85, 2.45, "lt2", { radius: 0.12 }),
        R(x + 0.3, y + 0.3, 0.42, 0.42, "a2", { shape: "ellipse" }),
        T(x + 0.85, y + 0.25, 2.8, 0.55, t, { size: 16, bold: true, color: "dk2", valign: "middle" }),
        T(x + 0.3, y + 0.95, 3.3, 0.8, b, { size: 14, color: "dk1" }),
        T(x + 0.3, y + 1.8, 3.3, 0.5, c, { size: 11, color: "a6", italic: true })];
    }),
], "Enam konsep ini dipakai langsung: ITC (2006) sebagai acuan kebutuhan nonfungsional, norma usia sebagai dasar perhitungan IQ, UML dan ERD untuk dokumentasi rancangan, dan OWASP untuk mengelompokkan temuan keamanan.");

slide("isi", "Metodologi Penelitian", [
  T(0.6, 1.35, 6.0, 0.8, "Penelitian terapan dengan pendekatan rekayasa perangkat lunak; analisis deskriptif kualitatif dan hasil uji kuantitatif sederhana.", { size: 15, color: "dk1" }),
  ...[["Observasi", "Pelaksanaan psikotes 1 Juli 2026 melalui talenta-muda.id"],
    ["Wawancara", "Koordinator Program Talenta Muda"],
    ["Studi dokumentasi", "Kode sumber web dan Android, migrasi, seeder, riwayat Git"],
    ["Studi pustaka", "Buku, jurnal, dokumentasi resmi teknologi"]]
    .map(([t, b], i) => [R(0.6, 2.35 + i * 1.08, 0.5, 0.5, "a1", { shape: "ellipse" }),
      T(0.6, 2.35 + i * 1.08, 0.5, 0.5, String(i + 1), { size: 15, bold: true, color: "lt1", align: "center", valign: "middle" }),
      T(1.3, 2.3 + i * 1.08, 5.2, 0.4, t, { size: 15, bold: true, color: "dk2" }),
      T(1.3, 2.68 + i * 1.08, 5.2, 0.4, b, { size: 13, color: "a6" })]),
  I("diagram/png/g1_1_waterfall.png", 7.0, 1.45, 5.75, 4.35),
  T(7.0, 5.95, 5.75, 0.7, "Model Waterfall: analisis (BAB III) → desain (BAB IV 4.1–4.4) → implementasi → pengujian (BAB IV 4.8) → pemeliharaan (saran BAB V)", { size: 12, color: "a6" }),
], "Jelaskan empat teknik pengumpulan data dan pemetaan tahap Waterfall ke bab skripsi. Riwayat Git menunjukkan pengembangan bertahap per kelompok fitur.");

slide("isi", "Sistem yang Berjalan: Tertulis vs Aplikasi Web", [
  TAB(0.6, 1.4, 12.1, [2.2, 4.95, 4.95], [
    ["Aspek", "Psikotes tertulis", "Aplikasi web (sejak 1 Juli 2026)"],
    ["Pendaftaran", "Datang ke lokasi", "Registrasi mandiri web/Android atau oleh Admin"],
    ["Waktu", "Diatur pengawas", "Waktu berakhir per part ditetapkan sistem"],
    ["Penilaian", "Manual dengan kunci, 15–20 menit/peserta", "Otomatis saat laporan dibuka"],
    ["Skor IQ", "Usia dihitung dan norma dibaca manual", "Usia dan tabel norma dicari sistem"],
    ["Laporan", "Lembar rekap, 2–3 hari kerja", "Tabel, grafik, PDF, dan Excel"],
  ], { size: 16 }),
  R(0.6, 4.45, 12.1, 1.15, "lt2", { radius: 0.12 }),
  T(0.9, 4.55, 11.5, 0.95, "Masalah yang tersisa pada sistem yang berjalan: **pengendalian akses dan validasi data**, **ketepatan sebagian aturan penilaian**, dan **keterhubungan aplikasi Android** dengan server.", { size: 15, color: "dk1", valign: "middle" }),
], "Tabel ini merangkum Tabel 3.2. Aplikasi web sudah mengatasi masalah koreksi manual, tetapi audit kode dan pengujian menemukan tiga kelompok masalah baru (BAB III subbab 3.3.2).");

slide("isi", "Analisis Kebutuhan", [
  ...[["Tahap I", "21 kebutuhan fungsional\n12 kebutuhan nonfungsional"], ["Tahap II", "Klasifikasi MDI:\nMandatory, Desirable, Inessential"],
    ["Tahap III", "Penilaian TOE:\nTechnical, Operational, Economic"], ["Final draft", "9 kebutuhan fungsional\n7 kebutuhan nonfungsional"]]
    .map(([t, b], i) => { const x = 0.6 + i * 3.1; return [R(x, 1.45, 2.8, 2.0, i === 3 ? "a1" : "lt2", { radius: 0.12 }),
      T(x + 0.25, 1.6, 2.3, 0.5, t, { size: 18, bold: true, color: i === 3 ? "lt1" : "dk2" }),
      T(x + 0.25, 2.15, 2.4, 1.1, b, { size: 14, color: i === 3 ? "lt1" : "dk1" })]; }),
  T(0.6, 3.8, 6.0, 0.45, "Kebutuhan fungsional utama", { size: 16, bold: true, color: "dk2" }),
  BUL(0.6, 4.25, 6.0, 2.5, ["Login dan registrasi (web dan Android)", "Kelola peserta, User, batch, dan psikotes", "Penyusunan part dan paket tes", "Tes berwaktu dan penilaian otomatis", "Laporan, grafik, PDF, dan Excel"], { size: 14 }),
  T(6.95, 3.8, 5.8, 0.45, "Kebutuhan nonfungsional (ISO/IEC 25010)", { size: 16, bold: true, color: "dk2" }),
  BUL(6.95, 4.25, 5.8, 2.5, ["Data nilai hanya untuk pihak berwenang", "Hash password, CSRF, regenerasi session", "Integritas referensial dan waktu dari server", "Skor sesuai pedoman instrumen", "Dokumentasi rancangan tersedia"], { size: 14 }),
], "Elisitasi masih berupa draf usulan penyusun dan perlu disepakati serta ditandatangani bersama stakeholder (Lampiran 3).");

{
  const [iw, ih] = pngSize(img("diagram/png/g4_17_arsitektur.png"));
  const h = 5.3, w = h * iw / ih;
  slide("isi", "Arsitektur Sistem", [
    I("diagram/png/g4_17_arsitektur.png", 0.6, 1.35, w, h),
    ...card(0.6 + w + 0.4, 1.35, 12.1 - w - 0.4, 5.3, "Komponen", [
      "Server Laravel 10 (PHP 8.1+), MySQL 55 tabel",
      "Web: Blade, jQuery, Chart.js, html2pdf.js",
      "REST API JSON: /api/kelas, /api/register, /api/laporan/*",
      "Android: Flutter dan paket http",
      "Hak akses: session dan middleware is_admin, is_guru, is_siswa",
    ], { size: 14 }),
  ], "Pola client–server: seluruh logika (hak akses, penyimpanan jawaban, penilaian) berada di server. Garis putus-putus ke data contoh menandai fitur Android yang belum terhubung ke server.");
}

{
  const [iw, ih] = pngSize(img("diagram/png/g4_1_use_case.png"));
  const h = 5.4, w = h * iw / ih;
  slide("isi", "Use Case Diagram", [
    I("diagram/png/g4_1_use_case.png", 0.6, 1.35, w, h),
    ...[["Admin", "8 use case: kelola peserta, User, batch, psikotes, relasi"], ["User (penguji)", "8 use case: susun tes dan paket, reset, laporan"],
      ["Peserta (web)", "5 use case: registrasi dan tes berwaktu"], ["Peserta (Android)", "2 use case: registrasi API; ujian contoh (dalam pengembangan)"]]
      .map(([t, b], i) => { const x = 0.6 + w + 0.45, y = 1.35 + i * 1.37; return [R(x, y, 12.7 - x, 1.2, "lt2", { radius: 0.12 }),
        T(x + 0.25, y + 0.12, 12.7 - x - 0.5, 0.4, t, { size: 15, bold: true, color: "dk2" }),
        T(x + 0.25, y + 0.5, 12.7 - x - 0.5, 0.65, b, { size: 13, color: "dk1" })]; }),
  ], "Total 17 use case untuk empat aktor. Login, Logout, dan Kelola Profil dipakai bersama. Pembagian use case mengikuti middleware pada routes/web.php.");
}

{
  const [iw, ih] = pngSize(img("diagram/png/g4_5_activity_pelaksanaan_tes.png"));
  const h = 5.45, w = h * iw / ih;
  slide("isi", "Alur Pengerjaan Psikotes", [
    I("diagram/png/g4_5_activity_pelaksanaan_tes.png", 0.6, 1.3, w, h),
    ...[["Part berurutan", "Part dengan urutan terkecil yang belum selesai dikerjakan lebih dulu"],
      ["Lembar jawaban sekali dibuat", "Urutan soal diacak bila acak = 1 dan tetap saat halaman dimuat ulang"],
      ["Waktu berakhir ditetapkan sekali", "waktu_berakhir = waktu mulai + durasi part (BB-35, BB-36)"],
      ["Jawaban tersimpan per soal", "AJAX untuk pilihan ganda dan isian"],
      ["Kirim otomatis", "Formulir dikirim saat waktu habis, lalu lanjut ke part berikutnya"]]
      .map(([t, b], i) => { const x = 0.6 + w + 0.5, y = 1.35 + i * 1.07; return [
        R(x, y + 0.05, 0.45, 0.45, "a2", { shape: "ellipse" }),
        T(x, y + 0.05, 0.45, 0.45, String(i + 1), { size: 14, bold: true, color: "lt1", align: "center", valign: "middle" }),
        T(x + 0.65, y, 12.7 - x - 0.65, 0.4, t, { size: 15, bold: true, color: "dk2" }),
        T(x + 0.65, y + 0.38, 12.7 - x - 0.65, 0.6, b, { size: 13, color: "dk1" })]; }),
  ], "Diagram dari Gambar 4.5. Ada dua perulangan: menjawab soal dalam satu part, dan berpindah antar-part. Catatan: waktu mulai masih diambil dari jam perangkat peserta (temuan T-08).");
}

{
  const [iw, ih] = pngSize(img("diagram/png/g4_12_erd_pengguna_paket.png"));
  const h = 5.4, w = h * iw / ih;
  slide("isi", "Perancangan Basis Data", [
    I("diagram/png/g4_12_erd_pengguna_paket.png", 0.6, 1.35, w, h),
    ...stat(0.6 + w + 0.6, 1.35, 3.0, "55", "tabel dalam basis data MySQL"),
    ...stat(0.6 + w + 3.6, 1.35, 3.0, "32", "tabel utama didokumentasikan"),
    BUL(0.6 + w + 0.6, 3.35, 12.7 - (0.6 + w + 0.6), 3.3, [
      "ERD dibagi tiga: pengguna dan paket tes; butir soal dan lembar jawaban; skala kepribadian dan norma IQ",
      "Relasi berjalan melalui kolom id atau kode",
      "Tidak ada foreign key fisik, sehingga data yatim dapat tersimpan (T-07)",
    ], { size: 14 }),
  ], "Yang ditampilkan adalah ERD bagian 1 (Gambar 4.12). Struktur 32 tabel utama ada pada Tabel 4.20–4.51. Tunjukkan bahwa paket tes (merge_ujian) berelasi dengan part (ujian) melalui kolom kode.");
}

slide("isi", "Proses Penilaian Otomatis", [
  ...["Jawaban peserta", "Nilai butir", "Skor mentah CFIT", "Usia peserta", "Tabel norma", "IQ dan kualifikasi"]
    .map((t, i) => { const x = 0.6 + i * 2.05; return [R(x, 1.5, 1.8, 1.1, i === 5 ? "a1" : "lt2", { radius: 0.12 }),
      T(x + 0.1, 1.5, 1.6, 1.1, t, { size: 15, bold: true, color: i === 5 ? "lt1" : "dk2", align: "center", valign: "middle" }),
      i < 5 ? T(x + 1.8, 1.75, 0.25, 0.6, "›", { size: 28, bold: true, color: "a2", align: "center", valign: "middle" }) : []]; }),
  card(0.6, 3.0, 5.9, 3.7, "Rumus utama (sesuai kode)", [
    "PG: nilai 1 bila jawaban = kunci",
    "Visual: kedua jawaban termasuk {kunci 1, kunci 2}",
    "Isian: nilai kunci yang cocok (2/1/0)",
    "Skor mentah CFIT = Part 1.1 + 1.2 + 1.3 + 1.4",
    "IQ dicari pada 510 baris norma, 6 kelompok usia",
  ], { size: 14 }),
  card(6.8, 3.0, 5.9, 3.7, "Kuesioner kepribadian", [
    "Part 5.1: skor 30 facet dan 5 domain (Likert 0–4)",
    "Part 5.2: rata-rata 12 skala (70 butir, D70)",
    "Part 5.3: skor skala L, Mt, TRT (Benar/Salah)",
    "Dihitung saat laporan dibuka (LaporanApiController)",
  ], { size: 14 }),
], "Rumus ditulis persis sesuai kode, tanpa ditambah atau diperbaiki. Ketepatan rumus terhadap pedoman instrumen perlu ditinjau psikolog (P-01 s.d. P-13). Usia dihitung sampai tanggal laporan dibuka, bukan tanggal tes.");

slide("isi", "Implementasi: Pengelolaan oleh Admin dan Penguji", [
  shot("screenshots/web/web_01_login.png", 0.6, 1.45, 3.85, 2.17, "Login untuk tiga peran"),
  shot("screenshots/web/web_03_admin_dashboard.png", 4.74, 1.45, 3.85, 2.17, "Dashboard Admin"),
  shot("screenshots/web/web_10_user_daftar_tes.png", 8.88, 1.45, 3.85, 2.17, "Daftar part tes (User)"),
  shot("screenshots/web/web_04_admin_peserta.png", 0.6, 4.3, 3.85, 2.17, "Data peserta: tambah, impor, ekspor"),
  shot("screenshots/web/web_11_user_detail_tes_pg.png", 4.74, 4.3, 3.85, 2.17, "Detail part (butir disamarkan)"),
  shot("screenshots/web/web_12_user_merge_tes.png", 8.88, 4.3, 3.85, 2.17, "Paket merge tes"),
], "Semua tangkapan layar diambil dari aplikasi yang berjalan di lingkungan uji dengan data sintetis. Butir soal disamarkan untuk menjaga kerahasiaan alat tes.");

slide("isi", "Implementasi: Pengerjaan Tes oleh Peserta", [
  shot("screenshots/web/web_18_peserta_dashboard.png", 0.6, 1.45, 3.85, 2.17, "Dashboard peserta"),
  shot("screenshots/web/web_25_peserta_instruksi_kuesioner.png", 4.74, 1.45, 3.85, 2.17, "Petunjuk part kuesioner"),
  shot("screenshots/web/web_20_peserta_soal_pg.png", 8.88, 1.45, 3.85, 2.17, "Lembar soal PG (disamarkan)"),
  shot("screenshots/web/web_22_peserta_soal_visual.png", 0.6, 4.3, 3.85, 2.17, "Soal visual dua jawaban"),
  shot("screenshots/web/web_26_peserta_soal_kuesioner.png", 4.74, 4.3, 3.85, 2.17, "Lembar kuesioner"),
  shot("screenshots/web/web_27_peserta_selesai.png", 8.88, 4.3, 3.85, 2.17, "Halaman selesai"),
], "Urutan layar mengikuti alur pada slide sebelumnya: dashboard, petunjuk, lembar soal per jenis part, lalu halaman selesai setelah semua part dikerjakan.");

slide("isi", "Implementasi: Laporan Hasil dan Aplikasi Android", [
  shot("screenshots/web/web_14_user_laporan.png", 0.6, 1.45, 4.3, 2.42, "Laporan: skor mentah, IQ, kualifikasi"),
  shot("screenshots/web/web_16b_user_laporan_grafik_2.png", 0.6, 4.45, 4.3, 2.0, "Grafik radar skala Part 5.2"),
  shot("screenshots/android/android_03_registrasi.png", 5.75, 1.45, 1.6, 2.85, "Formulir daftar"),
  shot("screenshots/android/android_04_registrasi_pilih_batch.png", 7.55, 1.45, 1.6, 2.85, "Batch dari /api/kelas"),
  shot("screenshots/android/android_06_registrasi_berhasil.png", 9.35, 1.45, 1.6, 2.85, "Registrasi berhasil"),
  shot("screenshots/android/android_07_login_akun_baru_ditolak.png", 11.15, 1.45, 1.6, 2.85, "Login ditolak (FL-04)"),
  R(5.75, 4.85, 7.0, 1.85, "lt2", { radius: 0.12 }),
  T(6.0, 4.95, 6.5, 1.65, "Aplikasi Android sudah menyimpan akun ke server melalui REST API. Login, ujian, hasil, dan riwayat masih memakai **data contoh**, sehingga akun hasil registrasi belum dapat dipakai login di aplikasi.", { size: 14, color: "dk1", valign: "middle" }),
], "Laporan menilai jawaban secara otomatis saat dibuka. Di Android, hanya registrasi yang terhubung ke server; layar lain adalah purwarupa dengan data contoh.");

slide("isi", "Metode Pengujian", [
  ...[["43", "kasus black box", "Web dan REST API, termasuk kasus negatif: akses tanpa login, data milik pengguna lain, data tidak valid"],
    ["10", "kasus fungsional Android", "Build web Flutter 411×731, terhubung ke server uji"],
    ["29", "uji otomatis Flutter", "flutter test: data contoh, timer, repositori API, alur layar"],
    ["14", "peserta sintetis", "Verifikasi perhitungan: skor aplikasi dibandingkan dengan perhitungan independen"]]
    .map(([n, t, b], i) => { const x = 0.6 + i * 3.1; return [R(x, 1.4, 2.85, 3.6, "lt2", { radius: 0.12 }),
      T(x + 0.25, 1.55, 2.4, 0.95, n, { size: 44, bold: true, color: "a1" }),
      T(x + 0.25, 2.5, 2.4, 0.7, t, { size: 15, bold: true, color: "dk2" }),
      T(x + 0.25, 3.25, 2.4, 1.65, b, { size: 13, color: "dk1" })]; }),
  R(0.6, 5.3, 12.1, 1.4, "a1", { radius: 0.12 }),
  T(0.9, 5.4, 11.5, 1.2, "Lingkungan uji lokal terpisah dari talenta-muda.id. Pengujian utama 7 Desember 2026; pengujian ulang 13 Desember 2026 pada kode terkini (commit a211c62) dengan skrip yang sama.", { size: 15, color: "lt1", valign: "middle" }),
], "Pengujian sengaja tidak dijalankan pada situs produksi karena beberapa kasus negatif mengubah data. Semua skrip dan log ada di folder bukti_pengujian (Lampiran 7).");

slide("isi", "Hasil Pengujian", [
  { k: "chart", x: 0.6, y: 1.35, w: 7.4, h: 4.6,
    cats: ["Black box web dan API", "Fungsional Android", "Uji otomatis Flutter", "Verifikasi perhitungan"],
    ok: [37, 9, 29, 13], bad: [6, 1, 0, 1] },
  T(0.6, 6.05, 7.4, 0.6, "Jumlah kasus sesuai (hijau) dan tidak sesuai (merah). Pengujian ulang 13 Desember 2026 memberikan status yang sama.", { size: 12, color: "a6" }),
  card(8.35, 1.35, 4.35, 5.3, "Kasus yang tidak sesuai", [
    "BB-24: status batch diubah tanpa login",
    "BB-39: jawaban PG peserta lain dapat diubah",
    "BB-40: data nilai terbuka tanpa login",
    "BB-42, BB-43: batch fiktif tersimpan; halaman Admin HTTP 500",
    "BB-30: reset tes HTTP 500",
    "FL-04: login Android akun baru ditolak",
    "VR-13: skor mentah 0 → IQ 168 (seharusnya 38)",
  ], { size: 13, titleColor: "a4" }),
], "Hasil dilaporkan apa adanya, termasuk yang gagal. Sebanyak 37 dari 43 kasus black box sesuai; 9 dari 10 kasus Android; 29 dari 29 uji otomatis; 13 dari 14 peserta pada verifikasi.");

slide("isi", "Temuan yang Perlu Segera Diperbaiki", [
  ...[["Akses data tanpa login", "API laporan mengirim jawaban, kunci, skor, email, dan hash password peserta (T-01, PT-01)"],
    ["Jawaban peserta lain", "simpan_pg tidak memeriksa pemilik jawaban (T-02); simpan_essay sudah diperbaiki 13 Des"],
    ["Status batch tanpa login", "Rute pengubah status tidak memakai middleware Admin (T-03)"],
    ["Skor mentah 0 → IQ 168", "Baris norma berisi '-' dibaca MySQL sebagai 0 (P-12)"]]
    .map(([t, b], i) => { const x = 0.6 + (i % 2) * 6.2, y = 1.35 + Math.floor(i / 2) * 2.15; return [
      R(x, y, 5.9, 1.9, "lt2", { radius: 0.12 }),
      R(x + 0.3, y + 0.3, 0.5, 0.5, "a4", { shape: "ellipse" }),
      T(x + 0.3, y + 0.3, 0.5, 0.5, "!", { size: 18, bold: true, color: "lt1", align: "center", valign: "middle" }),
      T(x + 1.0, y + 0.25, 4.7, 0.55, t, { size: 17, bold: true, color: "dk2", valign: "middle" }),
      T(x + 1.0, y + 0.85, 4.7, 0.95, b, { size: 14, color: "dk1" })]; }),
  R(0.6, 5.7, 12.1, 1.0, "lt2", { radius: 0.12 }),
  T(0.9, 5.75, 11.5, 0.9, "Lainnya: validasi batch dan foreign key (T-05 s.d. T-07), waktu dari jam perangkat (T-08), reset tes (T-04), serta aturan penilaian yang perlu ditinjau psikolog (P-01 s.d. P-13).", { size: 14, color: "dk1", valign: "middle" }),
], "Empat temuan ini menyangkut data peserta yang sudah tersimpan di talenta-muda.id sejak 1 Juli 2026, sehingga perlu diperbaiki sebelum pelaksanaan berikutnya. Hash bcrypt tidak dapat dibalik langsung, tetapi memungkinkan penebakan password secara luring.");

slide("isi", "Kesimpulan", [
  ...[["Proses berjalan", "Psikotes tertulis lambat dan rawan salah hitung. Aplikasi web sudah dipakai sejak 1 Juli 2026, tetapi pengendalian akses, validasi data, dan sebagian aturan penilaian masih bermasalah."],
    ["Rancang bangun", "Sistem web Laravel, REST API, dan aplikasi Flutter dirancang dengan UML, ERD, dan flowchart yang ditelusuri ke kode. Web lengkap; Android baru registrasi."],
    ["Hasil pengujian", "Black box 37/43, Android 9/10, Flutter 29/29, verifikasi 13/14. Fungsi utama berjalan; temuan akses data dan P-12 perlu diperbaiki."]]
    .map(([t, b], i) => { const y = 1.35 + i * 1.8; return [
      R(0.6, y, 0.65, 0.65, "a1", { shape: "ellipse" }),
      T(0.6, y, 0.65, 0.65, String(i + 1), { size: 20, bold: true, color: "lt1", align: "center", valign: "middle" }),
      T(1.5, y - 0.02, 11.2, 0.45, t, { size: 18, bold: true, color: "dk2" }),
      T(1.5, y + 0.45, 11.2, 1.1, b, { size: 15, color: "dk1" })]; }),
], "Setiap kesimpulan menjawab satu rumusan masalah. Semua angka berasal dari hasil pengujian yang terdokumentasi di BAB IV subbab 4.8.");

slide("isi", "Saran", [
  card(0.6, 1.35, 5.9, 5.35, "Prioritas sebelum pelaksanaan berikutnya", [
    "Lindungi API laporan; sembunyikan password dan data pribadi pada respons API",
    "Periksa pemilik jawaban pada simpan_pg; middleware Admin pada status batch",
    "Perbaiki pencarian norma untuk skor mentah 0; periksa laporan 1 Juli 2026",
    "Validasi batch, tambah foreign key, perbaiki reset tes",
  ], { size: 16, numFill: "a4", titleColor: "a4" }),
  card(6.8, 1.35, 5.9, 5.35, "Pengembangan dan penelitian lanjutan", [
    "Tinjau aturan penilaian dan lisensi instrumen bersama psikolog",
    "Waktu tes dari jam server; penilaian saat part selesai",
    "Hubungkan login dan ujian Android ke REST API (Sanctum)",
    "Uji perangkat fisik, uji beban, uji keamanan, dan UAT",
  ], { size: 16 }),
], "Saran kiri bersifat korektif dan mendesak. Saran kanan bersifat pengembangan. Setelah perbaikan, kasus BB-24, BB-39, BB-40, PT-01, dan verifikasi skor mentah 0 dijalankan ulang dengan skrip yang sama.");

slide("penutup", "Terima Kasih", [
  T(0.7, 3.95, 11.9, 0.6, "Sesi Tanya Jawab", { size: 24, color: "a2", bold: true }),
  T(0.7, 4.7, 11.9, 0.9, "Rancang Bangun Sistem Psikotes Berbasis Web dan Android dengan Penilaian Otomatis Menggunakan Framework Laravel dan Flutter pada Talenta Muda", { size: 15, color: "lt2" }),
  T(0.7, 6.3, 11.9, 0.4, "[Nama Penyusun] · [NIM]", { size: 14, color: "a5" }),
], "Siapkan cadangan jawaban: alasan tidak menguji di situs produksi, alasan memakai data sintetis, perbedaan konsistensi rumus dengan validitas psikometrik, dan rencana perbaikan temuan keamanan.");

// ---------------------------------------------------------------- PPTX
function runsOf(text, o) {
  const out = [];
  const parts = String(text).split(/(\*\*[^*]+\*\*)/);
  for (const p of parts) {
    if (!p) continue;
    const b = p.startsWith("**");
    out.push({ text: b ? p.slice(2, -2) : p, options: { bold: b || !!o.bold } });
  }
  return out;
}

async function buildPptx() {
  const pres = new pptxgen();
  pres.layout = "LAYOUT_WIDE";
  pres.author = "Santani";
  pres.title = "Sidang Skripsi — Sistem Psikotes Talenta Muda";
  pres.theme = { headFontFace: THEME.headFontFace, bodyFontFace: THEME.bodyFontFace };
  const C = pres.SchemeColor;
  const col = { dk1: C.text1, lt1: C.background1, dk2: C.text2, lt2: C.background2, a1: C.accent1, a2: C.accent2,
    a3: C.accent3, a4: C.accent4, a5: C.accent5, a6: C.accent6 };
  const cc = (c) => col[c] || c;
  const footer = { text: { text: "Sistem Psikotes Talenta Muda · Sidang Skripsi", options: { x: 0.6, y: 7.0, w: 8, h: 0.3, fontSize: 10, color: C.accent6, margin: 0 } } };
  pres.defineSlideMaster({ title: "ISI", background: { color: C.background1 },
    objects: [footer, { placeholder: { options: { name: "title", type: "title", align: "left", x: 0.6, y: 0.35, w: 12.1, h: 0.8, fontSize: 30, bold: true, color: C.text2, valign: "middle", margin: 0 }, text: "" } }],
    slideNumber: { x: 12.2, y: 7.0, w: 0.5, h: 0.3, fontSize: 10, color: C.accent6, align: "right" } });
  pres.defineSlideMaster({ title: "SAMPUL", background: { color: C.text2 },
    objects: [{ placeholder: { options: { name: "title", type: "title", align: "left", x: 0.7, y: 1.35, w: 6.6, h: 2.9, fontSize: 28, bold: true, color: C.background1, valign: "top", margin: 0 }, text: "" } }] });
  pres.defineSlideMaster({ title: "PENUTUP", background: { color: C.text2 },
    objects: [{ placeholder: { options: { name: "title", type: "title", align: "left", x: 0.7, y: 2.2, w: 11.9, h: 1.5, fontSize: 54, bold: true, color: C.background1, valign: "bottom", margin: 0 }, text: "" } }] });

  for (const s of S) {
    const sl = pres.addSlide({ masterName: { isi: "ISI", sampul: "SAMPUL", penutup: "PENUTUP" }[s.layout] });
    sl.addText(s.title, { placeholder: "title" });
    s.els.forEach((e, idx) => {
      const name = `${e.k}_${idx}`;
      if (e.k === "shape") {
        const shape = e.shape === "ellipse" ? pres.ShapeType.ellipse : e.radius ? pres.ShapeType.roundRect : pres.ShapeType.rect;
        const o = { x: e.x, y: e.y, w: e.w, h: e.h, fill: { color: cc(e.fill) }, objectName: name,
          line: e.line ? { color: e.line, width: 0.75 } : { type: "none" } };
        if (e.radius) o.rectRadius = e.radius;
        sl.addShape(shape, o);
      } else if (e.k === "text") {
        const base = { x: e.x, y: e.y, w: e.w, h: e.h, fontSize: e.size || 14, color: cc(e.color || "dk1"), bold: !!e.bold,
          italic: !!e.italic, align: e.align || "left", valign: e.valign || "top", margin: 0, isTextBox: true, objectName: name,
          fontFace: e.font === "head" ? THEME.headFontFace : undefined, charSpacing: e.spacing };
        if (e.bullets) {
          sl.addText(e.bullets.map((b, i) => ({ text: b, options: { bullet: { indent: 16 }, breakLine: i < e.bullets.length - 1, paraSpaceAfter: 6 } })),
            { ...base, color: cc("dk1") });
        } else {
          const lines = String(e.text).split("\n");
          const rs = [];
          lines.forEach((ln, li) => {
            const r = runsOf(ln, e);
            if (li < lines.length - 1 && r.length) r[r.length - 1].options.breakLine = true;
            rs.push(...r);
          });
          sl.addText(rs, base);
        }
      } else if (e.k === "img") {
        sl.addImage({ path: e.p, x: e.x, y: e.y, w: e.w, h: e.h, objectName: name, sizing: { type: "contain", w: e.w, h: e.h } });
      } else if (e.k === "table") {
        const rows = e.rows.map((r, ri) => r.map((c) => ({ text: c, options: {
          bold: ri === 0, color: ri === 0 ? C.background1 : C.text1, fill: { color: ri === 0 ? C.accent1 : ri % 2 ? C.background2 : C.background1 } } })));
        sl.addTable(rows, { x: e.x, y: e.y, w: e.w, colW: e.colW, fontSize: e.size || 14, border: { type: "solid", pt: 0.5, color: "D9D4E8" },
          margin: [4, 6, 4, 6], valign: "middle", objectName: name });
      } else if (e.k === "chart") {
        sl.addChart(pres.ChartType.bar, [{ name: "Sesuai", labels: e.cats, values: e.ok }, { name: "Tidak sesuai", labels: e.cats, values: e.bad }], {
          x: e.x, y: e.y, w: e.w, h: e.h, barDir: "bar", barGrouping: "stacked", chartColors: [THEME.colors.accent3, THEME.colors.accent4],
          showValue: true, dataLabelPosition: "ctr", dataLabelColor: "FFFFFF", dataLabelFontSize: 12, dataLabelFontFace: "+mn-lt",
          catAxisLabelFontFace: "+mn-lt", catAxisLabelFontSize: 13, catAxisLabelColor: THEME.colors.dk1, catAxisOrientation: "maxMin",
          valAxisHidden: true, valGridLine: { style: "none" }, catGridLine: { style: "none" },
          showLegend: true, legendPos: "b", legendFontSize: 12, legendFontFace: "+mn-lt", objectName: name,
        });
      }
    });
    sl.addNotes(s.notes);
  }
  const out = path.join(OUT, "PRESENTASI_SIDANG_SKRIPSI.pptx");
  await pres.writeFile({ fileName: out });
  const { applyTheme } = require(APPLY_THEME);
  await applyTheme(out, THEME);
  console.log("OK", out);
}

// ---------------------------------------------------------------- HTML (PDF)
function esc(s) { return String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;"); }
function richHtml(t) { return esc(t).replace(/\*\*([^*]+)\*\*/g, "<b>$1</b>").replace(/\n/g, "<br>"); }
function buildHtml() {
  const hx = (c) => "#" + (HEX[c] || c);
  const pages = S.map((s, si) => {
    const dark = s.layout !== "isi";
    const parts = [];
    if (s.layout === "isi") {
      parts.push(`<div class="t" style="left:0.6in;top:0.35in;width:12.1in;height:0.8in;font:bold 30pt Georgia;color:${hx("dk2")};display:flex;align-items:center">${esc(s.title)}</div>`);
      parts.push(`<div class="t" style="left:0.6in;top:7.0in;width:8in;height:0.3in;font:10pt Arial;color:${hx("a6")}">Sistem Psikotes Talenta Muda · Sidang Skripsi</div>`);
      parts.push(`<div class="t" style="left:12.2in;top:7.0in;width:0.5in;height:0.3in;font:10pt Arial;color:${hx("a6")};text-align:right">${si + 1}</div>`);
    } else if (s.layout === "sampul") {
      parts.push(`<div class="t" style="left:0.7in;top:1.35in;width:6.6in;height:2.9in;font:bold 28pt/1.2 Georgia;color:#fff">${esc(s.title)}</div>`);
    } else {
      parts.push(`<div class="t" style="left:0.7in;top:2.2in;width:11.9in;height:1.5in;font:bold 54pt Georgia;color:#fff;display:flex;align-items:flex-end">${esc(s.title)}</div>`);
    }
    for (const e of s.els) {
      const box = `left:${e.x}in;top:${e.y}in;width:${e.w}in;height:${e.h}in`;
      if (e.k === "shape") {
        const r = e.shape === "ellipse" ? "border-radius:50%" : e.radius ? `border-radius:${e.radius}in` : "";
        parts.push(`<div class="s" style="${box};background:${hx(e.fill)};${r};${e.line ? `border:0.75pt solid #${e.line};box-sizing:border-box` : ""}"></div>`);
      } else if (e.k === "text") {
        const font = `${e.bold ? "bold " : ""}${e.italic ? "italic " : ""}${e.size || 14}pt/1.2 ${e.font === "head" ? "Georgia" : "Arial"}`;
        const al = { top: "flex-start", middle: "center", bottom: "flex-end" }[e.valign || "top"];
        const sp = e.spacing ? `letter-spacing:${e.spacing}pt;` : "";
        const inner = e.bullets
          ? `<ul>${e.bullets.map((b) => `<li>${richHtml(b)}</li>`).join("")}</ul>`
          : `<div>${richHtml(e.text)}</div>`;
        parts.push(`<div class="t" style="${box};font:${font};color:${hx(e.bullets ? "dk1" : e.color || "dk1")};text-align:${e.align || "left"};display:flex;flex-direction:column;justify-content:${al};${sp}">${inner}</div>`);
      } else if (e.k === "img") {
        parts.push(`<img class="i" src="file://${e.p}" style="${box}">`);
      } else if (e.k === "table") {
        const tot = e.colW.reduce((a, b) => a + b, 0);
        const rows = e.rows.map((r, ri) => `<tr>${r.map((c) => ri === 0 ? `<th>${esc(c)}</th>` : `<td>${esc(c)}</td>`).join("")}</tr>`).join("");
        parts.push(`<table class="tb" style="left:${e.x}in;top:${e.y}in;width:${e.w}in;font:${e.size || 14}pt/1.2 Arial">` +
          `<colgroup>${e.colW.map((w) => `<col style="width:${(w / tot) * 100}%">`).join("")}</colgroup>${rows}</table>`);
      } else if (e.k === "chart") {
        const n = e.cats.length;
        const rowH = (e.h - 0.7) / n;
        let html = `<div class="ch" style="${box}">`;
        e.cats.forEach((c, i) => {
          const tot = e.ok[i] + e.bad[i];
          const y = i * rowH + 0.15;
          const bw = e.w - 2.6;
          html += `<div class="cl" style="top:${y}in;height:${rowH * 0.6}in;width:2.4in">${esc(c)}</div>`;
          html += `<div class="cb" style="left:2.55in;top:${y}in;height:${rowH * 0.6}in;width:${bw * e.ok[i] / tot}in;background:${hx("a3")}">${e.ok[i]}</div>`;
          if (e.bad[i]) html += `<div class="cb" style="left:${2.55 + bw * e.ok[i] / tot}in;top:${y}in;height:${rowH * 0.6}in;width:${bw * e.bad[i] / tot}in;background:${hx("a4")}">${e.bad[i]}</div>`;
        });
        html += `<div class="lg" style="top:${e.h - 0.45}in"><span style="background:${hx("a3")}"></span>Sesuai <span style="background:${hx("a4")};margin-left:16pt"></span>Tidak sesuai</div></div>`;
        parts.push(html);
      }
    }
    return `<section class="slide" style="background:${dark ? hx("dk2") : "#fff"}">${parts.join("\n")}</section>`;
  });
  const css = `@page{size:${W}in ${H}in;margin:0} body{margin:0} .slide{position:relative;width:${W}in;height:${H}in;overflow:hidden;break-after:page}
.t,.s,.i,.tb,.ch{position:absolute;box-sizing:border-box} .t ul{margin:0;padding-left:0.28in} .t li{margin:0 0 6pt}
.i{object-fit:contain} .tb{border-collapse:collapse} .tb th{background:${hx("a1")};color:#fff;text-align:left}
.tb th,.tb td{border:0.5pt solid #D9D4E8;padding:4pt 6pt} .tb tr:nth-child(even) td{background:${hx("lt2")}}
.cl{position:absolute;left:0;display:flex;align-items:center;font:13pt Arial;color:${hx("dk1")}}
.cb{position:absolute;display:flex;align-items:center;justify-content:center;font:bold 12pt Arial;color:#fff}
.lg{position:absolute;left:2.55in;font:12pt Arial;color:${hx("dk1")}} .lg span{display:inline-block;width:10pt;height:10pt;margin-right:5pt;vertical-align:-1pt}`;
  const out = path.join(WORKDIR || OUT, "PRESENTASI_SIDANG_SKRIPSI.html");
  fs.writeFileSync(out, `<!DOCTYPE html><html lang="id"><head><meta charset="utf-8"><title>Sidang Skripsi</title><style>${css}</style></head><body>${pages.join("\n")}</body></html>`);
  console.log("OK", out, S.length, "slide");
}

buildHtml();
buildPptx();
