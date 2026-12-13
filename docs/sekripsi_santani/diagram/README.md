> **Pembaruan 13 Desember 2026.** Sumber diagram berubah. *Activity diagram* (Gambar 3.1, 3.2, 4.2–4.6) dan *flowchart* (Gambar 4.15, 4.16) kini digambar dengan `word/skrip/activity_svg.py`, dan *use case diagram* (Gambar 4.1) dengan `word/skrip/use_case_svg.py`. Keduanya menghasilkan berkas `.svg` di `src/`. ERD dibagi tiga (`g4_12_erd_pengguna_paket.mmd`, `g4_13_erd_soal_jawaban.mmd`, `g4_14_erd_skala_norma.mmd`), *class diagram* menampilkan operasi kelas inti, dan arsitektur kini `g4_17_arsitektur.mmd`. PNG dibuat dengan `word/skrip/render_diagram.mjs`. Penomoran dan cara membangun ulang ada di `word/README.md` dan `04_CATATAN_FINALISASI.md`. Uraian di bawah ini adalah catatan penyusunan awal (7 Desember 2026).

# Diagram Skripsi

Sumber setiap diagram ada di folder `src/` dalam format Mermaid (`.mmd`). Isi yang sama dimuat di bawah ini dalam blok `mermaid` sehingga dapat dilihat langsung pada pratinjau Markdown yang mendukung Mermaid (misalnya GitHub atau VS Code dengan ekstensi pratinjau Mermaid).

**Status ekspor gambar.** Baru Gambar 1.1 yang tersedia sebagai PNG (`png/g1_1_waterfall.png`). Gambar ini digambar ulang dengan Python/PIL (skrip `../word/skrip/waterfall.py`) dalam bentuk anak tangga yang lazim untuk model *Waterfall*, dengan tahapan, urutan, dan umpan balik yang sama seperti sumber Mermaid-nya. Gambar lain belum dibuat. Upaya merender di Chrome headless lokal dengan pustaka Mermaid dari CDN tidak diizinkan oleh pengaturan izin sesi ini. Untuk naskah cetak, ekspor setiap diagram secara lokal, misalnya dengan Mermaid CLI:

```bash
npx -p @mermaid-js/mermaid-cli mmdc -i src/g4_1_use_case.mmd -o png/g4_1_use_case.png -s 2 -b white
```

Simpan hasilnya di folder `png/` dengan nama yang sama agar tautan pada naskah BAB tetap berlaku. Jangan menempelkan sumber diagram ke layanan daring pihak ketiga bila isi rancangan sistem perlu dijaga.

**Catatan notasi.** Mermaid tidak memiliki notasi *use case* UML yang baku, sehingga Gambar 4.1 dibuat dengan *flowchart*: aktor diberi ikon 👤 dan *use case* digambar sebagai elips/stadion. Pada ERD, garis putus-putus (`..`) menandai relasi logis karena basis data tidak memiliki *foreign key* fisik.

| Gambar | Judul | Dipakai pada | Sumber di kode |
|---|---|---|---|
| Gambar 1.1 | Tahapan model Waterfall | BAB I, 1.6.3.2 | Sommerville (2016); Royce (1970) |
| Gambar 3.2 | Activity diagram sistem yang berjalan (aplikasi web) | BAB III, 3.2.1 | Analisis kode dan uji jalan lokal |
| Gambar 4.1 | Use case diagram sistem psikotes | BAB IV, 4.2.1 | routes/web.php, routes/api.php, menu navbar, aplikasi Flutter |
| Gambar 4.2 | Activity diagram login | BAB IV, 4.2.2 | AuthController@login |
| Gambar 4.3 | Activity diagram registrasi peserta (web dan Android) | BAB IV, 4.2.2 | AuthController@register_, RegistrasiApiController, RegistrasiSiswaService |
| Gambar 4.4 | Activity diagram pengelolaan tes dan merge tes | BAB IV, 4.2.2 | UjianGuruController, MergeUjianController |
| Gambar 4.5 | Activity diagram pelaksanaan tes oleh peserta | BAB IV, 4.2.2 | SiswaController@index, UjianSiswaController, UjianServiceController |
| Gambar 4.6 | Activity diagram laporan hasil tes | BAB IV, 4.2.2 | LaporanController, laporan_ujian_siswa.blade.php, LaporanApiController |
| Gambar 4.7 | Sequence diagram login | BAB IV, 4.2.3 | AuthController@login |
| Gambar 4.8 | Sequence diagram registrasi lewat aplikasi Android | BAB IV, 4.2.3 | register_screen.dart, registration_repository.dart, RegistrasiApiController |
| Gambar 4.9 | Sequence diagram pelaksanaan tes pilihan ganda | BAB IV, 4.2.3 | SiswaController, UjianSiswaController, UjianServiceController |
| Gambar 4.10 | Sequence diagram penilaian dan laporan | BAB IV, 4.2.3 | LaporanApiController@semuaNilai |
| Gambar 4.11 | Class diagram (model utama) | BAB IV, 4.2.4 | app/Models |
| Gambar 4.12 | Entity relationship diagram (tabel utama) | BAB IV, 4.3 | database/migrations, skema basis data uji |
| Gambar 4.13 | Flowchart alur pelaksanaan tes per part | BAB IV, 4.3.3 | UjianSiswaController, UjianServiceController |
| Gambar 4.14 | Flowchart algoritma penilaian | BAB IV, 4.3.4 | LaporanApiController |
| Gambar 4.15 | Arsitektur sistem | BAB IV, 4.4.1 | Struktur proyek Laravel dan Flutter |

## Gambar 1.1 Tahapan model Waterfall

Berkas sumber: `src/g1_1_waterfall.mmd`

```mermaid
flowchart TD
    A["Analisis dan Definisi Kebutuhan<br/>(Requirements Analysis and Definition)"] --> B["Desain Sistem dan Perangkat Lunak<br/>(System and Software Design)"]
    B --> C["Implementasi dan Pengujian Unit<br/>(Implementation and Unit Testing)"]
    C --> D["Integrasi dan Pengujian Sistem<br/>(Integration and System Testing)"]
    D --> E["Operasi dan Pemeliharaan<br/>(Operation and Maintenance)"]
    E -. umpan balik .-> A
```

## Gambar 3.2 Activity diagram sistem yang berjalan (aplikasi web)

Berkas sumber: `src/g3_1_activity_sistem_berjalan.mmd`

```mermaid
flowchart TB
    subgraph PS["Peserta"]
        P1(["Mulai"]) --> P2["Mendaftar akun lewat halaman /register<br/>atau menerima akun dari Admin"]
        P2 --> P3["Login ke aplikasi web"]
        P3 --> P4["Membuka dashboard dan memilih paket tes (merge tes)"]
        P4 --> P5["Membaca instruksi dan contoh soal per part"]
        P5 --> P6["Mengerjakan part di peramban<br/>(timer berjalan di sisi klien)"]
        P6 --> P7{"Masih ada part<br/>yang belum selesai?"}
        P7 -- Ya --> P5
        P7 -- Tidak --> P8["Halaman 'Selamat! Terimakasih!'"]
        P8 --> P9(["Selesai"])
    end
    subgraph AD["Admin"]
        A1["Mengelola batch (aktif/nonaktif),<br/>data peserta, user, dan psikotes"]
    end
    subgraph US["User (penguji)"]
        U1["Menyusun soal tiap part dan paket merge tes<br/>untuk batch tertentu"]
        U2["Membuka laporan hasil tes per batch"]
        U3["Menafsirkan hasil dan menyusun catatan/rekomendasi<br/>di luar sistem"]
        U2 --> U3
    end
    A1 -.-> P2
    U1 -.-> P4
    P8 -.-> U2
```

## Gambar 4.1 Use case diagram sistem psikotes

Berkas sumber: `src/g4_1_use_case.mmd`

```mermaid
flowchart LR
    ADM["👤 Admin"]
    USR["👤 User (penguji)"]
    PSW["👤 Peserta (web)"]
    PSA["👤 Peserta (aplikasi Android)"]
    subgraph SYS["Sistem Psikotes Talenta Muda (Web) dan PsikoTest (Android)"]
        UC1(["Login"])
        UC2(["Logout"])
        UC3(["Kelola Peserta<br/>tambah, ubah, hapus, impor, ekspor"])
        UC4(["Kelola User"])
        UC5(["Kelola Batch<br/>aktif / nonaktif"])
        UC6(["Kelola Psikotes"])
        UC7(["Kelola Relasi User–Batch–Psikotes"])
        UC8(["Kelola Tes per Part<br/>PG, visual, isian, kuesioner"])
        UC9(["Kelola Instruksi dan Simulasi"])
        UC10(["Kelola Merge Tes<br/>paket dan urutan part"])
        UC11(["Reset Tes Peserta"])
        UC12(["Lihat Laporan Hasil Tes<br/>grafik, Excel, PDF"])
        UC13(["Registrasi Akun"])
        UC14(["Mengerjakan Tes Berwaktu"])
        UC15(["Kelola Profil"])
        UC16(["Registrasi lewat REST API"])
        UC17(["Simulasi Ujian dan Riwayat<br/>data dummy – dalam pengembangan"])
    end
    ADM --- UC1 & UC3 & UC4 & UC5 & UC6 & UC7 & UC15 & UC2
    USR --- UC1 & UC8 & UC9 & UC10 & UC11 & UC12 & UC15 & UC2
    PSW --- UC13 & UC1 & UC14 & UC15 & UC2
    PSA --- UC16 & UC17
```

## Gambar 4.2 Activity diagram login

Berkas sumber: `src/g4_2_activity_login.mmd`

```mermaid
flowchart TB
    subgraph PG["Pengguna"]
        A(["Mulai"]) --> B["Membuka halaman /login"]
        B --> C["Mengisi email dan password,<br/>menekan tombol Login"]
        M["Melihat pesan kesalahan"] --> B
        K["Masuk ke dashboard sesuai peran"] --> Z(["Selesai"])
    end
    subgraph SY["Sistem"]
        C --> D{"Email ada di tabel admins?"}
        D -- Ya --> E{"Password cocok?"}
        E -- Ya --> E1["Simpan session id, email, role = 1"] --> K
        E -- Tidak --> M1["Pesan 'Password salah'"] --> M
        D -- Tidak --> F{"Email ada di tabel guru?"}
        F -- Ya --> F0{"Akun aktif?"}
        F0 -- Tidak --> M2["Pesan 'akun tidak aktif'"] --> M
        F0 -- Ya --> F1{"Password cocok?"}
        F1 -- Ya --> F2["Simpan session, role = 2"] --> K
        F1 -- Tidak --> M1
        F -- Tidak --> G{"Email ada di tabel siswa?"}
        G -- Ya --> G0{"Akun aktif?"}
        G0 -- Tidak --> M2
        G0 -- Ya --> G1{"Password cocok?"}
        G1 -- Ya --> G2["Simpan session, role = 3"] --> K
        G1 -- Tidak --> M1
        G -- Tidak --> M3["Pesan 'Akun tidak ditemukan'"] --> M
    end
```

## Gambar 4.3 Activity diagram registrasi peserta (web dan Android)

Berkas sumber: `src/g4_3_activity_registrasi.mmd`

```mermaid
flowchart TB
    subgraph CP["Calon Peserta"]
        A(["Mulai"]) --> B["Membuka form registrasi<br/>(halaman /register atau layar Daftar Akun di Android)"]
        D["Mengisi nama, email, tempat dan tanggal lahir,<br/>jenis kelamin, batch, password"] --> E["Menekan tombol Daftar"]
        H["Memperbaiki isian sesuai pesan"] --> E
        Z1["Membaca pesan berhasil"] --> Z(["Selesai"])
    end
    subgraph SY["Sistem"]
        B --> C["Mengambil daftar batch berstatus aktif<br/>(GET /api/kelas untuk Android)"] --> D
        E --> F{"Lolos validasi?<br/>(field wajib, email:dns, email unik, tanggal valid)"}
        F -- Tidak --> G["Menampilkan pesan validasi<br/>(web: bawah field; API: HTTP 422)"] --> H
        F -- Ya --> I["Hash password (bcrypt), simpan ke tabel siswa"]
        I --> J{"REGISTRATION_EMAIL_VERIFICATION aktif?"}
        J -- Tidak --> K["is_active = 1"] --> Z1
        J -- Ya --> L["is_active = 0, buat token aktivasi (60 menit),<br/>kirim email verifikasi"] --> Z1
    end
```

## Gambar 4.4 Activity diagram pengelolaan tes dan merge tes

Berkas sumber: `src/g4_4_activity_kelola_merge_tes.mmd`

```mermaid
flowchart TB
    subgraph US["User (penguji)"]
        A(["Mulai"]) --> B["Membuka menu Tes"]
        B --> C["Membuat part tes: PG gambar, visual,<br/>isian (essay), atau kuesioner"]
        C --> D["Mengisi soal, opsi, kunci, durasi (jam, menit),<br/>opsi acak; atau impor PG dari Excel"]
        D --> E["Menambah instruksi dan soal simulasi (opsional)"]
        E --> F["Membuka menu Merge Tes, menekan Tambah,<br/>memilih batch"]
        F --> G["Menyusun urutan part dalam paket"]
        G --> Z(["Selesai"])
    end
    subgraph SY["Sistem"]
        D --> S1["Simpan ke tabel ujian dan detail_*<br/>(kode acak 30 karakter)"]
        E --> S2["Simpan ke intruksi_ujians dan tabel simulasi"]
        F --> S3["Simpan merge_ujian (kode, kelas_id)"]
        G --> S4["POST /api/guru/merge_ujian/relasi_merge_ujian<br/>simpan relasi_ujian_merge (urutan)"]
    end
```

## Gambar 4.5 Activity diagram pelaksanaan tes oleh peserta

Berkas sumber: `src/g4_5_activity_pelaksanaan_tes.mmd`

```mermaid
flowchart TB
    subgraph PS["Peserta"]
        A(["Mulai"]) --> B["Login, membuka dashboard"]
        B0["Melihat paket tes batch-nya"] --> C["Menekan 'Kerjakan' pada paket tes<br/>dan menyetujui konfirmasi"]
        E["Membaca instruksi dan mencoba simulasi"] --> F["Membuka lembar soal part"]
        H["Menjawab soal, menandai ragu-ragu,<br/>berpindah nomor soal"] --> I["Menekan Next pada soal terakhir"]
        Q["Melihat halaman selesai"] --> Z(["Selesai"])
    end
    subgraph SY["Sistem"]
        B --> B1["Membuat baris waktu_ujian untuk setiap part<br/>paket batch peserta (bila belum ada)"] --> B0
        C --> D["Membuka /siswa/instruksi/{kode}<br/>(setEndTimeForExam memastikan baris part ada)"] --> D1{"Part pertama yang belum selesai<br/>punya instruksi/simulasi?"}
        D1 -- Ya --> E
        D1 -- Tidak --> F
        F --> G["Membuat lembar jawaban peserta<br/>(diacak bila acak = 1)"]
        G --> G1["Halaman mengirim waktu mulai klien;<br/>waktu_berakhir = mulai + durasi part (hanya sekali)"]
        G1 --> H
        H --> H1["Simpan jawaban per soal (AJAX)"]
        G1 --> T{"Waktu habis?"}
        T -- Ya --> T1["Alert 'Waktu Ujian Habis',<br/>form dikirim otomatis"] --> J
        I --> J["Simpan jawaban, waktu_ujian.selesai = 1"]
        J --> K{"Masih ada part<br/>yang belum selesai?"}
        K -- Ya --> D1
        K -- Tidak --> Q
    end
```

## Gambar 4.6 Activity diagram laporan hasil tes

Berkas sumber: `src/g4_6_activity_laporan.mmd`

```mermaid
flowchart TB
    subgraph US["User (penguji)"]
        A(["Mulai"]) --> B["Membuka menu Laporan"]
        B --> C["Memilih batch, mencari nama, menekan Search"]
        E["Melihat tabel: IQ CFIT, skor IQ, kualifikasi,<br/>domain, facet, dan skala"] --> F{"Perlu detail peserta?"}
        F -- Ya --> G["Menekan tombol 'Hasil Tes'"]
        I["Melihat jawaban, grafik, dan tabel skor"] --> J{"Cetak?"}
        J -- Ya --> K["Menekan Print PDF"]
        F -- Tidak --> L{"Unduh Excel?"}
        L -- Ya --> M["Menekan Download Excel"]
        J -- Tidak --> Z(["Selesai"])
        L -- Tidak --> Z
        K --> Z
        M --> Z
    end
    subgraph SY["Sistem"]
        C --> D["GET /api/laporan/siswa (paginasi)<br/>lalu GET /api/laporan/siswa/{id}/semua-nilai per baris"] --> E
        G --> H["Menyusun modal Hasil Tes,<br/>grafik Chart.js (line, radar, bar)"] --> I
        K --> K1["html2pdf.js membuat PDF di peramban"]
        M --> M1["Membuat berkas Excel di peramban"]
    end
```

## Gambar 4.7 Sequence diagram login

Berkas sumber: `src/g4_7_sequence_login.mmd`

```mermaid
sequenceDiagram
    actor P as Pengguna
    participant V as View login.blade.php
    participant C as AuthController
    participant M as Model Admin / Guru / Siswa
    participant DB as Basis Data MySQL
    P->>V: buka /login
    V-->>P: form email dan password
    P->>V: isi form, tekan Login
    V->>C: POST /login (email, password, _token)
    C->>M: firstWhere('email', email) berurutan admins → guru → siswa
    M->>DB: SELECT ... WHERE email = ?
    DB-->>M: baris akun atau kosong
    M-->>C: objek akun
    alt akun ditemukan, aktif, dan Hash::check benar
        C->>C: session()->put(id, email, role)
        C-->>P: redirect /admin, /guru, atau /siswa
    else password salah / akun nonaktif / tidak ditemukan
        C-->>P: redirect /login + pesan SweetAlert
    end
```

## Gambar 4.8 Sequence diagram registrasi lewat aplikasi Android

Berkas sumber: `src/g4_8_sequence_registrasi_api.mmd`

```mermaid
sequenceDiagram
    actor P as Calon Peserta
    participant A as Aplikasi Android (RegisterScreen)
    participant R as ApiRegistrationRepository
    participant C as RegistrasiApiController
    participant S as RegistrasiSiswaService
    participant DB as Basis Data MySQL
    P->>A: buka layar Daftar Akun
    A->>R: getClasses()
    R->>C: GET /api/kelas
    C->>DB: SELECT id, nama_kelas FROM kelas WHERE status = 'aktif'
    DB-->>C: daftar batch
    C-->>R: 200 {data:[{id, nama_kelas}]}
    R-->>A: daftar batch untuk dropdown
    P->>A: isi form, tekan Daftar
    A->>R: register(data)
    R->>C: POST /api/register (JSON)
    C->>C: Validator::make(RULES, MESSAGES)
    alt validasi gagal
        C-->>R: 422 {message, errors}
        R-->>A: AuthException (pesan pertama)
        A-->>P: banner pesan kesalahan
    else validasi lolos
        C->>S: daftar(data)
        S->>DB: INSERT siswa (password bcrypt, is_active)
        S-->>C: null (verifikasi email nonaktif) atau token
        C-->>R: 201 {message, verification_required}
        R-->>A: hasil registrasi
        A-->>P: dialog "Registrasi Berhasil"
    end
```

## Gambar 4.9 Sequence diagram pelaksanaan tes pilihan ganda

Berkas sumber: `src/g4_9_sequence_pelaksanaan_tes.mmd`

```mermaid
sequenceDiagram
    actor P as Peserta
    participant D as SiswaController
    participant V as Halaman soal (Blade + JavaScript)
    participant C as UjianSiswaController
    participant S as UjianServiceController
    participant DB as Basis Data MySQL
    P->>D: GET /siswa (dashboard)
    D->>DB: buat waktu_ujian untuk tiap part paket batch peserta (bila belum ada)
    D-->>P: daftar paket tes + tombol Kerjakan
    P->>C: GET /siswa/instruksi/{kode_merge}
    C->>S: setEndTimeForExam(kode_merge)
    S->>DB: pastikan baris waktu_ujian part berikutnya ada
    C-->>P: halaman instruksi/simulasi atau redirect ke lembar soal
    P->>C: GET /siswa/ujian/{kode_merge}
    C->>S: createOrRetrievePgSiswa(kode_part)
    S->>DB: INSERT pg_siswa per soal (shuffle bila acak = 1)
    C-->>V: lembar soal
    V->>C: POST /siswa/ujian/simulasi-finish {kode_ujian, time}
    C->>S: startUjian(kode_ujian, time)
    S->>DB: UPDATE waktu_mulai, waktu_berakhir (hanya bila kosong)
    C-->>V: {waktu_berakhir}
    V->>V: hitung mundur setiap 1 detik
    loop setiap jawaban
        P->>V: pilih opsi
        V->>C: POST /siswa/simpan_pg {idDetail, id_pg, jawaban}
        C->>DB: UPDATE pg_siswa SET jawaban, benar
    end
    alt peserta menekan Next di soal terakhir atau waktu habis
        V->>C: POST /siswa/ujian {kode, kode_merge_ujian, pilihan-*}
        C->>DB: UPDATE jawaban, lalu UPDATE waktu_ujian SET selesai = 1
        C-->>P: redirect /siswa/instruksi/{kode_merge} (part berikutnya)
    end
```

## Gambar 4.10 Sequence diagram penilaian dan laporan

Berkas sumber: `src/g4_10_sequence_laporan.mmd`

```mermaid
sequenceDiagram
    actor U as User (penguji)
    participant V as laporan_ujian_siswa.blade.php
    participant L as LaporanApiController
    participant DB as Basis Data MySQL
    U->>V: buka /guru/laporan_ujian_siswa, pilih batch
    V->>L: GET /api/laporan/siswa?kelas_id&search&per_page
    L->>DB: SELECT siswa (paginasi)
    L-->>V: daftar peserta
    loop setiap baris peserta
        V->>L: GET /api/laporan/siswa/{id}/semua-nilai
        L->>DB: ambil jawaban part1_1 … part5_3 dan kunci
        L->>L: scorePg, scoreVisual, scoreEssay, scoreKuisoner
        L->>DB: simpan nilai per butir (bila kosong atau 0)
        L->>L: skor mentah CFIT = part1_1 + part1_2 + part1_3 + part1_4
        L->>DB: cari skor_kalenders (skor mentah, rentang usia) dan klasifikasi_iqs
        L-->>V: {siswa, nilai:{tscore, artd, sim, skor_iq, kualifikasi}, parts}
    end
    V-->>U: tabel laporan
    U->>V: tekan "Hasil Tes"
    V-->>U: modal dengan grafik Chart.js dan tombol Print PDF
```

## Gambar 4.11 Class diagram (model utama)

Berkas sumber: `src/g4_11_class_diagram.mmd`

```mermaid
classDiagram
    direction LR
    class Admin {
        +id
        +nama_admin
        +email
        +password
        +role
        +is_active
    }
    class Guru {
        +id
        +nama_guru
        +gender
        +email
        +password
        +role
        +is_active
    }
    class Siswa {
        +id
        +nis
        +nama_siswa
        +gender
        +kelas_id
        +email
        +password
        +role
        +is_active
        +tempat_lahir
        +tanggal_lahir
    }
    class Kelas {
        +id
        +nama_kelas
        +status
    }
    class Mapel {
        +id
        +nama_mapel
    }
    class Ujian {
        +id
        +kode
        +nama
        +jenis
        +guru_id
        +kelas_id
        +mapel_id
        +nilai_tambahan
        +jam
        +menit
        +acak
    }
    class MergeUjian {
        +id
        +kode
        +nama
        +jenis
        +kelas_id
    }
    class RelasiMergeUjian {
        +id
        +kode_ujian
        +kode_merge_ujian
        +urutan
    }
    class WaktuUjian {
        +id
        +kode
        +siswa_id
        +waktu_mulai
        +waktu_berakhir
        +selesai
    }
    class DetailUjian {
        +id
        +kode
        +soal
        +pg_1_sd_pg_6
        +file_pg_1_sd_6
        +jawaban
    }
    class DetailVisual {
        +id
        +kode
        +soal
        +pg_1_sd_pg_6
        +jawaban_1
        +jawaban_2
    }
    class DetailEssay {
        +id
        +kode
        +soal
        +type_kunci_jawaban
    }
    class JawabanEssay {
        +id
        +detail_essay_id
        +jawaban
        +nilai
    }
    class DetailKuisoner {
        +id
        +kode
        +item
        +jawaban
        +jenis_jawaban_kuesioner_id
        +soal
    }
    class PgSiswa {
        +id
        +detail_ujian_id
        +kode
        +siswa_id
        +jawaban
        +benar
        +ragu
        +nilai
    }
    class VisualSiswa {
        +id
        +siswa_id
        +detail_visual_id
        +kode
        +jawaban_1
        +jawaban_2
        +nilai
    }
    class EssaySiswa {
        +id
        +detail_ujian_id
        +kode
        +siswa_id
        +jawaban
        +ragu
        +nilai
    }
    class KuesionerSiswa {
        +id
        +siswa_id
        +kode
        +detail_kuisoner
        +detail_jawaban_kuesioner_id
        +nilai
    }
    class SkorKalender {
        +total_raw_score
        +usia_dari_tahun
        +usia_dari_bulan
        +usia_sampai_tahun
        +usia_sampai_bulan
        +nilai
    }
    class KlasifikasiIq {
        +iq_min
        +iq_max
        +klasifikasi
    }
    class Domain {
        +id
        +kode
        +deskripsi
    }
    class Facet {
        +code
        +deskripsi
    }
    class Sekala {
        +kode
        +sekala
    }
    Kelas "1" --> "*" Siswa : kelas_id
    Kelas "1" --> "*" MergeUjian : kelas_id
    Guru "1" --> "*" Ujian : guru_id
    Mapel "1" --> "*" Ujian : mapel_id
    MergeUjian "1" --> "*" RelasiMergeUjian : kode_merge_ujian
    Ujian "1" --> "*" RelasiMergeUjian : kode_ujian
    Ujian "1" --> "*" DetailUjian : kode
    Ujian "1" --> "*" DetailVisual : kode
    Ujian "1" --> "*" DetailEssay : kode
    Ujian "1" --> "*" DetailKuisoner : kode
    DetailEssay "1" --> "*" JawabanEssay
    Siswa "1" --> "*" WaktuUjian
    Ujian "1" --> "*" WaktuUjian : kode
    DetailUjian "1" --> "*" PgSiswa
    DetailVisual "1" --> "*" VisualSiswa
    DetailEssay "1" --> "*" EssaySiswa : detail_ujian_id
    DetailKuisoner "1" --> "*" KuesionerSiswa
    Siswa "1" --> "*" PgSiswa
    Siswa "1" --> "*" VisualSiswa
    Siswa "1" --> "*" EssaySiswa
    Siswa "1" --> "*" KuesionerSiswa
    Domain "1" --> "*" Facet : domain_facets
    DetailKuisoner "*" --> "*" Facet : detail_kuisoner_facets
    DetailKuisoner "*" --> "*" Sekala : detail_kuisoner_sekalas
```

## Gambar 4.12 Entity relationship diagram (tabel utama)

Berkas sumber: `src/g4_12_erd.mmd`

```mermaid
erDiagram
    KELAS ||..o{ SISWA : "kelas_id"
    KELAS ||..o{ MERGE_UJIAN : "kelas_id"
    KELAS ||..o{ GURUKELAS : "kelas_id"
    GURU ||..o{ GURUKELAS : "guru_id"
    GURU ||..o{ GURUMAPEL : "guru_id"
    MAPEL ||..o{ GURUMAPEL : "mapel_id"
    GURU ||..o{ UJIAN : "guru_id"
    MAPEL ||..o{ UJIAN : "mapel_id"
    MERGE_UJIAN ||..o{ RELASI_UJIAN_MERGE : "kode_merge_ujian"
    UJIAN ||..o{ RELASI_UJIAN_MERGE : "kode_ujian"
    UJIAN ||..o{ INTRUKSI_UJIANS : "kode"
    UJIAN ||..o{ DETAIL_UJIAN : "kode"
    UJIAN ||..o{ DETAIL_VISUAL : "kode"
    UJIAN ||..o{ DETAIL_ESSAY : "kode"
    UJIAN ||..o{ DETAIL_KUISONER : "kode"
    DETAIL_ESSAY ||..o{ JAWABAN_ESSAYS : "detail_essay_id"
    JENIS_JAWABAN_KUESIONER ||..o{ DETAIL_JAWABAN_KUESIONER : "jenis_jawaban_kuesioner_id"
    JENIS_JAWABAN_KUESIONER ||..o{ DETAIL_KUISONER : "jenis_jawaban_kuesioner_id"
    SISWA ||..o{ WAKTU_UJIAN : "siswa_id"
    UJIAN ||..o{ WAKTU_UJIAN : "kode"
    SISWA ||..o{ PG_SISWA : "siswa_id"
    DETAIL_UJIAN ||..o{ PG_SISWA : "detail_ujian_id"
    SISWA ||..o{ VISUAL_SISWA : "siswa_id"
    DETAIL_VISUAL ||..o{ VISUAL_SISWA : "detail_visual_id"
    SISWA ||..o{ ESSAY_SISWA : "siswa_id"
    DETAIL_ESSAY ||..o{ ESSAY_SISWA : "detail_ujian_id"
    SISWA ||..o{ KUESIONER_SISWA : "siswa_id"
    DETAIL_KUISONER ||..o{ KUESIONER_SISWA : "detail_kuisoner"
    DETAIL_JAWABAN_KUESIONER ||..o{ KUESIONER_SISWA : "detail_jawaban_kuesioner_id"
    DETAIL_KUISONER ||..o{ DETAIL_KUISONER_FACETS : "detail_kuisoner_id"
    FACETS ||..o{ DETAIL_KUISONER_FACETS : "kode_facet"
    DOMAINS ||..o{ DOMAIN_FACETS : "domain_id"
    FACETS ||..o{ DOMAIN_FACETS : "kode_facet"
    DETAIL_KUISONER ||..o{ DETAIL_KUISONER_SEKALAS : "detail_kuisoner_id"
    SEKALAS ||..o{ DETAIL_KUISONER_SEKALAS : "kode_sekala"
    SISWA {
        bigint id PK
        varchar nis UK
        varchar nama_siswa
        varchar gender
        bigint kelas_id "relasi logis ke KELAS"
        varchar email UK
        varchar password "hash bcrypt"
        int role "3"
        tinyint is_active
        varchar tempat_lahir
        varchar tanggal_lahir
    }
    KELAS {
        bigint id PK
        varchar nama_kelas "Batch"
        enum status "aktif atau nonaktif"
    }
    UJIAN {
        bigint id PK
        varchar kode "kode part"
        varchar nama
        int jenis "0 PG, 1 isian, 2 kuesioner, 3 visual"
        bigint guru_id
        bigint kelas_id
        bigint mapel_id
        int nilai_tambahan
        int jam
        int menit
        int acak
    }
    MERGE_UJIAN {
        bigint id PK
        varchar kode
        varchar nama
        int kelas_id
    }
    RELASI_UJIAN_MERGE {
        bigint id PK
        varchar kode_ujian
        varchar kode_merge_ujian
        int urutan
    }
    WAKTU_UJIAN {
        bigint id PK
        varchar kode
        bigint siswa_id
        varchar waktu_mulai
        varchar waktu_berakhir
        tinyint selesai "NOT NULL default 0"
    }
    DETAIL_UJIAN {
        bigint id PK
        varchar kode
        longtext soal
        varchar pg_1_sd_pg_6
        varchar jawaban "kunci"
    }
    DETAIL_VISUAL {
        bigint id PK
        varchar kode
        longtext soal
        varchar jawaban_1 "kunci 1"
        varchar jawaban_2 "kunci 2"
    }
    DETAIL_ESSAY {
        bigint id PK
        varchar kode
        longtext soal
        varchar type_kunci_jawaban "text atau number"
    }
    JAWABAN_ESSAYS {
        bigint id PK
        bigint detail_essay_id
        varchar jawaban
        varchar nilai
    }
    DETAIL_KUISONER {
        bigint id PK
        varchar kode
        varchar item "pos, neg, positif, negatif"
        varchar jawaban "kunci B atau S bila ada"
        bigint jenis_jawaban_kuesioner_id
        longtext soal
    }
    PG_SISWA {
        bigint id PK
        bigint detail_ujian_id
        varchar kode
        bigint siswa_id
        varchar jawaban
        tinyint benar
        tinyint ragu
        varchar nilai
    }
    VISUAL_SISWA {
        bigint id PK
        bigint siswa_id
        bigint detail_visual_id
        varchar jawaban_1
        varchar jawaban_2
        varchar nilai
    }
    ESSAY_SISWA {
        bigint id PK
        bigint detail_ujian_id "merujuk DETAIL_ESSAY"
        bigint siswa_id
        longtext jawaban
        int nilai
    }
    KUESIONER_SISWA {
        bigint id PK
        bigint siswa_id
        varchar kode
        varchar detail_kuisoner
        bigint detail_jawaban_kuesioner_id
        varchar nilai
    }
    SKOR_KALENDERS {
        bigint id PK
        varchar total_raw_score
        varchar usia_dari_tahun
        varchar usia_dari_bulan
        varchar usia_sampai_tahun
        varchar usia_sampai_bulan
        varchar nilai "IQ"
    }
    KLASIFIKASI_IQS {
        bigint id PK
        tinyint iq_min
        tinyint iq_max
        varchar klasifikasi
    }
```

## Gambar 4.13 Flowchart alur pelaksanaan tes per part

Berkas sumber: `src/g4_13_flowchart_ujian.mmd`

```mermaid
flowchart TD
    A(["Mulai"]) --> B["Peserta membuka /siswa/instruksi/{kode_merge}"]
    B --> C{"Ada part dengan<br/>waktu_ujian.selesai ≠ 1?"}
    C -- Tidak --> Z1["Tampilkan halaman selesai<br/>'Selamat! Terimakasih!'"] --> Z(["Selesai"])
    C -- Ya --> D["Ambil part dengan urutan terkecil"]
    D --> E{"Ada instruksi atau simulasi<br/>untuk part ini?"}
    E -- Ya --> F["Tampilkan instruksi dan contoh soal"] --> G
    E -- Tidak --> G{"Jenis part"}
    G -- "0 = PG" --> H0["/siswa/ujian/{kode}"]
    G -- "1 = isian" --> H1["/siswa/ujian_essay/{kode}"]
    G -- "2 = kuesioner" --> H2["/siswa/ujian_kuesioner/{kode}"]
    G -- "3 = visual" --> H3["/siswa/ujian_visual/{kode}"]
    H0 & H1 & H2 & H3 --> I{"Lembar jawaban sudah ada?"}
    I -- Tidak --> J{"ujian.acak = 1?"}
    J -- Ya --> J1["Buat lembar jawaban dengan urutan soal diacak"] --> K
    J -- Tidak --> J2["Buat lembar jawaban sesuai urutan id soal"] --> K
    I -- Ya --> K["Kirim waktu mulai dari jam perangkat peserta"]
    K --> L{"waktu_berakhir masih kosong?"}
    L -- Ya --> L1["waktu_mulai = waktu kiriman;<br/>waktu_berakhir = waktu_mulai + jam + menit part"] --> M
    L -- Tidak --> M["Hitung mundur sampai waktu_berakhir"]
    M --> N{"Peserta menekan Next di soal terakhir<br/>atau waktu habis?"}
    N -- "Belum" --> O["Peserta menjawab / menandai ragu-ragu"] --> M
    N -- "Ya" --> P["Simpan jawaban; waktu_ujian.selesai = 1"] --> B
```

## Gambar 4.14 Flowchart algoritma penilaian

Berkas sumber: `src/g4_14_flowchart_penilaian.mmd`

```mermaid
flowchart TD
    A(["Mulai: GET /api/laporan/siswa/{id}/semua-nilai"]) --> B["Untuk setiap part 1.1 … 5.3"]
    B --> C{"Jenis penilaian"}
    C -- "PG (1.1, 1.3, 1.4, 2)" --> P1["nilai butir = 1 bila LOWER(jawaban) = LOWER(kunci), selain itu 0"]
    C -- "Visual (1.2)" --> V1["nilai butir = 1 bila jawaban_1 dan jawaban_2<br/>keduanya termasuk {kunci_1, kunci_2}"]
    C -- "Isian (3, 4)" --> E0{"type_kunci_jawaban"}
    E0 -- "number" --> E1["nilai = nilai kunci yang sama persis dengan jawaban, selain itu 0"]
    E0 -- "text" --> E2["nilai = nilai tertinggi dari kunci yang memuat teks jawaban (LIKE %jawaban%)"]
    C -- "Kuesioner (5.1, 5.2, 5.3)" --> K1["Facet: STS..SS → 0..4 (item 'pos'), dibalik untuk item lain;<br/>Skala: kunci B/S → 1/0, tanpa kunci STS..SS → 5..1 (item 'pos'), dibalik untuk item lain"]
    P1 & V1 & E1 & E2 --> S["Simpan nilai butir bila kosong atau 0; jumlahkan per part"]
    K1 --> K2["Jumlah per facet dan per domain; jumlah, rata-rata, dan banyak item per skala"]
    S --> R["Skor mentah CFIT = part1_1 + part1_2 + part1_3 + part1_4"]
    R --> U["Usia = tahun penuh + (bulan penuh mod 12)/12, dihitung sampai tanggal hari ini"]
    U --> N["Cari baris skor_kalenders: total_raw_score = skor mentah<br/>dan usia di dalam rentang usia"]
    N --> Q["Skor IQ = kolom nilai (0 bila tidak ditemukan)"]
    Q --> KL["Klasifikasi = baris klasifikasi_iqs dengan iq_min ≤ IQ ≤ iq_max (atau iq_max kosong)"]
    KL & K2 --> O(["Kirim JSON: tscore, artd, sim, skor_iq, kualifikasi, parts"])
```

## Gambar 4.15 Arsitektur sistem

Berkas sumber: `src/g4_15_arsitektur.mmd`

```mermaid
flowchart LR
    subgraph KLIEN["Sisi Klien"]
        B1["Peramban web<br/>(Admin, User, Peserta)<br/>Blade + jQuery + Chart.js + html2pdf.js"]
        B2["Aplikasi Android PsikoTest<br/>(Flutter, Material 3, paket http)"]
    end
    subgraph SERVER["Server Aplikasi (Laravel 10, PHP 8.1+)"]
        R1["routes/web.php<br/>middleware is_admin / is_guru / is_siswa"]
        R2["routes/api.php<br/>/api/kelas, /api/register,<br/>/api/laporan/*, /api/siswa/ujian/IQCFIT"]
        C1["Controller<br/>AuthController, AdminController,<br/>UjianGuruController, MergeUjianController,<br/>UjianSiswaController, LaporanApiController,<br/>RegistrasiApiController"]
        SV["Service<br/>RegistrasiSiswaService,<br/>UjianServiceController"]
        M1["Model Eloquent (51 model)"]
        ST["Penyimpanan berkas<br/>public/ujian_seeder, storage/app/public"]
    end
    DB[("MySQL<br/>55 tabel, relasi logis via kolom id/kode")]
    B1 -- "HTTP: halaman, form + CSRF, AJAX" --> R1
    B1 -- "fetch JSON (laporan)" --> R2
    B2 -- "HTTP JSON (registrasi)" --> R2
    DM["Data dummy di perangkat<br/>(login, bank soal, ujian, riwayat)<br/>– dalam pengembangan"]
    B2 -.-> DM
    R1 --> C1
    R2 --> C1
    C1 --> SV --> M1
    C1 --> M1 --> DB
    C1 --> ST
```
