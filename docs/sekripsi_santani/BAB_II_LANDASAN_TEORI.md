# BAB II
# LANDASAN TEORI

## 2.1 Teori-Teori Dasar atau Umum

### 2.1.1 Konsep Sistem

Jogiyanto (2005) menjelaskan sistem dengan dua pendekatan. Pendekatan prosedur memandang sistem sebagai jaringan prosedur yang saling berhubungan untuk menjalankan suatu kegiatan atau menyelesaikan sasaran tertentu. Pendekatan komponen memandang sistem sebagai kumpulan elemen yang saling berinteraksi untuk mencapai tujuan tertentu. Kendall dan Kendall (2019) menekankan bahwa sistem dalam organisasi terdiri atas subsistem yang saling memengaruhi, sehingga perubahan pada satu bagian berdampak pada bagian lain.

Berdasarkan uraian tersebut, sistem dapat disimpulkan sebagai kumpulan komponen dan prosedur yang saling berhubungan dan bekerja bersama untuk mencapai tujuan tertentu.

### 2.1.2 Konsep Informasi

Laudon dan Laudon (2020) membedakan data dan informasi. Data adalah kumpulan fakta mentah, sedangkan informasi adalah data yang sudah dibentuk menjadi sesuatu yang bermakna dan berguna bagi manusia. Jogiyanto (2005) juga menyatakan bahwa informasi adalah data yang diolah sehingga berguna bagi penerimanya dalam mengambil keputusan.

Dalam penelitian ini, jawaban peserta adalah data. Skor, kualifikasi, dan grafik pada laporan adalah informasi bagi penguji.

### 2.1.3 Sistem Informasi

Menurut Laudon dan Laudon (2020), sistem informasi adalah sekumpulan komponen yang saling berhubungan untuk mengumpulkan, memproses, menyimpan, dan mendistribusikan informasi guna mendukung pengambilan keputusan dan pengendalian dalam organisasi. Kendall dan Kendall (2019) menambahkan bahwa sistem informasi melibatkan manusia, data, prosedur, perangkat keras, dan perangkat lunak.

Berdasarkan uraian tersebut, sistem informasi psikotes dalam penelitian ini adalah sistem yang mengumpulkan jawaban peserta, mengolahnya menjadi skor, menyimpannya, dan menyajikannya sebagai laporan kepada penguji.

### 2.1.4 Analisis dan Perancangan Sistem

Kendall dan Kendall (2019) menjelaskan analisis dan perancangan sistem sebagai pendekatan sistematis untuk mengidentifikasi masalah, peluang, dan tujuan, menganalisis aliran informasi dalam organisasi, lalu merancang sistem informasi terkomputerisasi untuk memecahkan masalah tersebut. Analisis menghasilkan pemahaman tentang sistem yang berjalan dan kebutuhannya, sedangkan perancangan menghasilkan spesifikasi sistem yang diusulkan, seperti model proses, model data, dan rancangan antarmuka (Pressman & Maxim, 2020).

### 2.1.5 *System Development Life Cycle* dan Model *Waterfall*

SDLC dan model *Waterfall* telah diuraikan pada BAB I subbab 1.6.3. Model *Waterfall* menyusun tahapan analisis kebutuhan, desain, implementasi, pengujian, serta operasi dan pemeliharaan secara berurutan (Royce, 1970; Sommerville, 2016). Pressman dan Maxim (2020) menyebut model ini cocok bila kebutuhan sudah dipahami dengan baik, tetapi juga mengingatkan bahwa proyek nyata jarang berjalan benar-benar berurutan.

### 2.1.6 Kebutuhan Perangkat Lunak dan Elisitasi

Sommerville (2016) membagi kebutuhan perangkat lunak menjadi dua jenis. Kebutuhan fungsional menyatakan layanan yang harus disediakan sistem dan reaksi sistem terhadap masukan tertentu. Kebutuhan nonfungsional menyatakan batasan pada layanan atau fungsi sistem, misalnya keandalan, keamanan, waktu respons, dan standar yang harus dipenuhi. Karakteristik kebutuhan nonfungsional dapat merujuk pada model kualitas ISO/IEC 25010, yang memuat kesesuaian fungsional, efisiensi kinerja, kompatibilitas, kebergunaan, keandalan, keamanan, kemudahan pemeliharaan, dan portabilitas (International Organization for Standardization & International Electrotechnical Commission, 2011).

Elisitasi adalah kegiatan menggali kebutuhan dari *stakeholder*. Sommerville (2016) menguraikan proses elisitasi dan analisis kebutuhan dalam empat kegiatan, yaitu penemuan kebutuhan, klasifikasi dan pengorganisasian kebutuhan, penentuan prioritas dan negosiasi kebutuhan, serta pendokumentasian kebutuhan. Dalam penelitian ini, keempat kegiatan tersebut dijalankan dalam tiga tahap elisitasi dan satu *final draft* sebagai berikut:

1. **Tahap I** mendaftar semua kebutuhan yang ditemukan dari observasi, wawancara, dan studi dokumentasi. Tahap ini merupakan kegiatan penemuan kebutuhan.
2. **Tahap II** mengklasifikasikan setiap kebutuhan ke dalam tiga kategori, yaitu *Mandatory* (M), *Desirable* (D), dan *Inessential* (I). Kriteria setiap kategori diuraikan pada BAB III subbab 3.5.2.
3. **Tahap III** menilai kebutuhan berkategori M dan D dari sisi teknis (*Technical*), operasional (*Operational*), dan ekonomis (*Economic*) dengan skala *High*, *Middle*, dan *Low*. Ketiga sisi penilaian ini merujuk pada tiga aspek kelayakan sistem menurut Kendall dan Kendall (2019), yaitu kelayakan teknis, kelayakan ekonomis, dan kelayakan operasional. Hasil penilaian dipakai untuk menentukan prioritas kebutuhan.
4. ***Final draft*** memuat kebutuhan yang disepakati untuk dipenuhi sistem. Tahap ini merupakan kegiatan pendokumentasian kebutuhan.

### 2.1.7 *Unified Modeling Language* (UML)

UML adalah bahasa pemodelan visual yang dipakai untuk menspesifikasikan, memvisualisasikan, membangun, dan mendokumentasikan artefak sistem perangkat lunak (Object Management Group, 2017). Rosa dan Shalahuddin (2018) mengelompokkan diagram UML menjadi diagram struktur dan diagram perilaku. Penelitian ini memakai empat diagram berikut.

1. ***Use case diagram*** menggambarkan fungsi yang disediakan sistem bagi aktor. Aktor adalah pengguna atau sistem lain yang berinteraksi dengan sistem (Object Management Group, 2017).
2. ***Activity diagram*** menggambarkan aliran aktivitas dalam suatu proses, termasuk percabangan keputusan dan pembagian tanggung jawab antaraktor (Object Management Group, 2017; Rosa & Shalahuddin, 2018).
3. ***Sequence diagram*** menggambarkan interaksi antarobjek dalam urutan waktu, berupa pesan yang dikirim antara objek yang terlibat (Object Management Group, 2017).
4. ***Class diagram*** menggambarkan struktur sistem dalam bentuk kelas, atribut, operasi, dan hubungan antarkelas (Object Management Group, 2017).

Simbol yang dipakai pada setiap diagram dicantumkan pada Daftar Simbol.

### 2.1.8 *Flowchart*

*Flowchart* menggambarkan urutan langkah dan percabangan keputusan suatu proses atau program dengan simbol standar, seperti terminal, proses, keputusan, dan garis alir (International Organization for Standardization, 1985). Dalam penelitian ini, *flowchart* dipakai untuk menggambarkan algoritma pelaksanaan tes dan algoritma penilaian.

### 2.1.9 Basis Data dan *Entity Relationship Diagram*

Basis data adalah kumpulan data yang saling berhubungan dan disimpan secara terorganisasi agar dapat diakses dan dikelola dengan efisien (Laudon & Laudon, 2020). Chen (1976) memperkenalkan model entitas-relasi, yang memodelkan data sebagai entitas, atribut, dan relasi antarentitas. Model ini digambarkan dengan *Entity Relationship Diagram* (ERD).

Pada basis data relasional, hubungan antartabel dapat dijaga oleh *foreign key constraint*. Dengan batasan ini, sistem basis data menolak data anak yang merujuk ke data induk yang tidak ada (Oracle Corporation, n.d.-a). Bila batasan ini tidak dibuat, hubungan hanya bersifat logis dan konsistensi data harus dijaga oleh aplikasi. Hal ini relevan dengan temuan T-07 pada penelitian ini (BAB III subbab 3.3).

### 2.1.10 Pengujian Perangkat Lunak dan *Black Box Testing*

Myers dkk. (2011) mendefinisikan pengujian sebagai proses menjalankan program dengan tujuan menemukan kesalahan. Pengujian *black box* memperlakukan program sebagai kotak hitam: penguji tidak melihat struktur internal program, tetapi menyusun kasus uji dari spesifikasi lalu membandingkan keluaran dengan hasil yang diharapkan (Myers dkk., 2011). Teknik yang lazim dipakai dalam pengujian ini adalah partisi ekuivalensi dan analisis nilai batas.

Sommerville (2016) membedakan pengujian validasi, yang menunjukkan bahwa perangkat lunak memenuhi kebutuhan, dan pengujian cacat (*defect testing*), yang sengaja mencari masukan yang membuat perangkat lunak berperilaku salah. Karena itu, pengujian dalam penelitian ini tidak hanya memakai kasus positif. Pengujian juga mencakup kasus negatif, misalnya akses tanpa login, data tidak valid, dan akses ke data milik pengguna lain.

## 2.2 Teori Khusus

### 2.2.1 Tes Psikologi (Psikotes)

Menurut Anastasi dan Urbina (1997), tes psikologi adalah pengukuran yang objektif dan terstandar terhadap sampel perilaku. Terstandar berarti cara penyajian, batas waktu, dan cara penskoran dibuat seragam bagi semua peserta. *Standards for Educational and Psychological Testing* menekankan bahwa ketepatan penskoran, pelaporan yang benar, dan keamanan materi tes merupakan bagian dari mutu suatu tes (American Educational Research Association dkk., 2014).

Kode Etik Psikologi Indonesia mengatur bahwa asesmen psikologi dilakukan oleh pihak yang berwenang, materi tes dijaga kerahasiaannya, dan data peserta dilindungi (Himpunan Psikologi Indonesia, 2010). Implikasinya bagi penelitian ini ada tiga. Pertama, butir soal tidak ditampilkan di naskah. Kedua, penafsiran hasil diserahkan kepada psikolog. Ketiga, temuan kebocoran data pada sistem diperlakukan sebagai masalah utama.

### 2.2.2 Tes Berbasis Komputer (*Computer-Based Testing*)

Tes berbasis komputer menyajikan butir tes, mencatat jawaban, dan dapat menilai jawaban secara otomatis melalui komputer atau jaringan internet. Pedoman International Test Commission (2006) mengelompokkan hal yang harus diperhatikan dalam tes berbasis komputer dan internet menjadi empat aspek:

1. **Teknologi**, yaitu kebutuhan perangkat keras dan perangkat lunak serta kestabilan penyajian.
2. **Kualitas**, yaitu kesetaraan dengan versi kertas serta ketepatan penskoran dan pelaporan.
3. **Kendali**, yaitu tingkat pengawasan pelaksanaan dan identitas peserta.
4. **Keamanan**, yaitu perlindungan materi tes, data peserta, dan hasil tes.

Keempat aspek ini dipakai sebagai acuan saat menyusun kebutuhan nonfungsional pada BAB III dan saat membahas hasil pengujian pada BAB IV.

### 2.2.3 Skor Mentah, Norma, dan Skor Standar

Skor mentah adalah jumlah jawaban benar atau jumlah poin yang diperoleh peserta. Anastasi dan Urbina (1997) menjelaskan bahwa skor mentah belum bermakna sebelum dibandingkan dengan norma, yaitu distribusi skor kelompok pembanding (sampel standardisasi). Norma dapat disusun per kelompok usia. Skor kemudian diubah menjadi skor standar, misalnya IQ deviasi atau skor T. Skor T memiliki rata-rata 50 dan simpangan baku 10 pada kelompok norma (Anastasi & Urbina, 1997).

Aplikasi dalam penelitian ini mengubah skor mentah CFIT menjadi skor IQ dengan tabel norma per kelompok usia. Sebaliknya, kolom yang diberi label "T-Score" pada laporan kuesioner tidak dihitung dari norma (temuan P-04, BAB IV subbab 4.3.4).

### 2.2.4 *Culture Fair Intelligence Test* (CFIT)

Cattell (1940) mengembangkan tes kecerdasan yang berupaya mengurangi pengaruh bahasa dan latar belakang budaya dengan memakai butir bergambar nonverbal. Tes ini kemudian dikenal sebagai *Culture Fair Intelligence Test* dan tersedia dalam beberapa skala menurut tingkat usia dan kemampuan (Cattell & Cattell, 1973). Skala 3 terdiri atas empat subtes: *Series* (melanjutkan deret gambar), *Classifications* (menemukan gambar yang berbeda), *Matrices* (melengkapi matriks), dan *Conditions* (menemukan gambar yang memenuhi syarat yang sama dengan contoh).

Part 1.1 sampai Part 1.4 dalam aplikasi berisi 13, 14, 13, dan 10 butir bergambar. Part 1.2 meminta dua jawaban. Struktur ini sesuai dengan susunan subtes CFIT Skala 3, walaupun kode sumber tidak menyebut nama instrumennya. Aplikasi menjumlahkan skor keempat part menjadi skor mentah, lalu mengubahnya menjadi skor IQ dengan tabel norma per kelompok usia yang tersimpan di basis data.

Kode sumber dan dokumen aplikasi tidak mencantumkan asal tabel norma maupun batas kualifikasi IQ yang dipakai. Karena itu, penelitian ini tidak menilai ketepatan norma tersebut terhadap pedoman instrumen. Pengujian hanya memeriksa apakah aplikasi menerapkan tabel yang tersimpan secara benar (BAB IV subbab 4.8.4). Penetapan norma yang sah tetap menjadi wewenang pemilik instrumen dan psikolog (Himpunan Psikologi Indonesia, 2010).

### 2.2.5 Subtes Skala Kecerdasan Wechsler

*Wechsler Adult Intelligence Scale–Fourth Edition* (WAIS-IV) memuat, antara lain, subtes *Similarities* (mencari kesamaan konsep), *Arithmetic* (soal hitungan lisan), dan *Matrix Reasoning* (melengkapi pola matriks) (Wechsler, 2008). Pada subtes *Similarities*, jawaban dinilai 2, 1, atau 0 menurut ketepatan konsepnya.

Kolom laporan aplikasi memakai label SIM, ARTH, dan MR, dan Part 4 memakai kunci bernilai 2, 1, atau 0. Kemiripan ini menunjukkan bahwa Part 2 sampai Part 4 kemungkinan disusun dengan meniru subtes tersebut. Kode sumber tidak menyebut nama instrumennya, sehingga asal butir tidak dapat dipastikan dalam penelitian ini. Karena WAIS-IV adalah instrumen berlisensi, asal butir dan izin penggunaannya perlu dipastikan kepada pemilik soal (lihat saran pada BAB V).

### 2.2.6 Model Lima Faktor dan NEO PI-R

*Revised NEO Personality Inventory* (NEO PI-R) mengukur lima domain kepribadian. Setiap domain terdiri atas enam *facet*, dan setiap *facet* diukur dengan delapan butir, sehingga totalnya 240 butir dengan lima pilihan jawaban dari "sangat tidak setuju" sampai "sangat setuju" (Costa & McCrae, 1992). Sebagian butir dinilai terbalik. Domain dan *facet* yang tersimpan pada basis data aplikasi ditunjukkan pada Tabel 2.1.

**Tabel 2.1 Domain dan *Facet* pada Basis Data Aplikasi**

| Kode domain di aplikasi | Domain (Costa & McCrae, 1992) | *Facet* (kode di aplikasi) |
|---|---|---|
| D1 | *Neuroticism* | n1 *anxiety*, n2 *angry hostility*, n3 *depression*, n4 *self-consciousness*, n5 *impulsiveness*, n6 *vulnerability* |
| D2 | *Extraversion* | e1 *warmth*, e2 *gregariousness*, e3 *assertiveness*, e4 *activity*, e5 *excitement seeking*, e6 *positive emotions* |
| D3 | *Openness to Experience* | o1 *fantasy*, o2 *aesthetics*, o3 *feelings*, o4 *actions*, o5 *ideas*, o6 *values* |
| D4 | *Agreeableness* | a1 *trust*, a2 *straightforwardness*, a3 *altruism*, a4 *compliance*, a5 *modesty*, a6 *tender-mindedness* |
| D5 | *Conscientiousness* | c1 *competence*, c2 *order*, c3 *dutifulness*, c4 *achievement striving*, c5 *self-discipline*, c6 *deliberation* |

Sumber: tabel `domains`, `domain_facets`, dan `facets` pada basis data uji; nama domain menurut Costa dan McCrae (1992).

NEO PI-R adalah instrumen berlisensi. Izin penggunaan butirnya dalam aplikasi perlu dipastikan.

### 2.2.7 *Dark Factor of Personality*

Moshagen dkk. (2018) mengajukan konsep *Dark Factor of Personality* (D), yaitu kecenderungan umum untuk mengutamakan keuntungan diri sendiri dengan mengabaikan, menerima, atau bahkan menimbulkan kerugian bagi orang lain, disertai keyakinan yang membenarkan perilaku tersebut. Dalam empat studi dengan lebih dari 2.500 partisipan, mereka menunjukkan bahwa sifat-sifat gelap seperti egoisme, *Machiavellianism*, *moral disengagement*, narsisme, *psychological entitlement*, psikopati, sadisme, *self-interest*, dan *spitefulness* berbagi inti yang sama.

Moshagen dkk. (2020) kemudian menyusun perangkat butir untuk mengukur D secara langsung dengan panjang 70, 35, dan 16 butir (D70, D35, dan D16). Butirnya dipilih dari 184 butir yang berasal dari alat ukur 12 sifat gelap. Delapan sifat diambil dari Moshagen dkk. (2018), yaitu semua sifat di atas kecuali *self-interest*. Empat sifat lainnya adalah *Amoralism-Crudelia*, *Amoralism-Frustralia*, *Greed*, dan *Self-Centeredness*. *Crudelia* dan *Frustralia* adalah dua komponen konsep amoralitas dari Knežević (2003, dalam Moshagen dkk., 2020): *Crudelia* adalah amoralitas yang melibatkan kekejaman, sedangkan *Frustralia* adalah amoralitas yang disebabkan oleh frustrasi. Butir dipilih berdasarkan kemampuannya mengukur D, dan ketiga perangkat butir terbukti memiliki konsistensi internal yang tinggi serta mengukur satu faktor (Moshagen dkk., 2020).

Part 5.2 aplikasi berisi 70 butir dengan lima pilihan jawaban yang dibagi ke 12 skala. Nama skala dan jumlah butir setiap skala sama dengan rincian D70 pada Moshagen dkk. (2020), seperti ditunjukkan pada Tabel 2.2.

**Tabel 2.2 Sebaran Butir Part 5.2 Dibandingkan dengan D70**

| Skala di aplikasi | Sifat gelap pada D70 | Jumlah butir di aplikasi | Jumlah butir pada D70 |
|---|---|---|---|
| Crudelia | *Amoralism-Crudelia* | 7 | 7 |
| Frustalia | *Amoralism-Frustralia* | 6 | 6 |
| Egoism | *Egoism* | 5 | 5 |
| Greed | *Greed* | 4 | 4 |
| Machiavellianism | *Machiavellianism* | 7 | 7 |
| Moral Disengagement | *Moral Disengagement* | 5 | 5 |
| Narcissism | *Narcissism* | 6 | 6 |
| Psychological Entitlement | *Psychological Entitlement* | 5 | 5 |
| Psychopathy | *Psychopathy* | 7 | 7 |
| Sadism | *Sadism* | 8 | 8 |
| Self Centeredness | *Self-Centeredness* | 4 | 4 |
| Spitefulness | *Spitefulness* | 6 | 6 |
| **Jumlah** | | **70** | **70** |

Sumber: `database/seeders/Part5_2Seeder.php`; Moshagen dkk. (2020, Tabel 1). Nama skala di aplikasi ditulis sesuai basis data.

Kesamaan tersebut menunjukkan bahwa Part 5.2 disusun mengikuti D70. Perbedaannya ada pada cara pelaporan. Moshagen dkk. (2020) merancang D70 untuk menghasilkan **satu** skor D, sedangkan aplikasi melaporkan skor rata-rata per skala yang masing-masing hanya terdiri atas 4 sampai 8 butir. Selain itu, arah butir (positif atau negatif) yang tersimpan di basis data belum dipakai dalam perhitungan skor (temuan P-01, BAB IV subbab 4.3.4).

### 2.2.8 Skala pada MMPI-2

*Minnesota Multiphasic Personality Inventory-2* (MMPI-2) adalah inventori kepribadian berbentuk pernyataan Benar/Salah yang memuat skala validitas, skala klinis, skala isi, dan skala tambahan (Butcher dkk., 1989). Part 5.3 aplikasi memakai label skala berikut:

1. **L** (*Lie*), skala validitas untuk mendeteksi kecenderungan menampilkan diri secara berlebihan baik (Butcher dkk., 1989).
2. **Mt** (*College Maladjustment*), skala tambahan berisi 41 butir pada MMPI-2 untuk mengidentifikasi mahasiswa dengan masalah penyesuaian (Lauterbach dkk., 2002). Aplikasi memuat 40 butir untuk skala ini.
3. **TRT** (*Negative Treatment Indicators*), skala isi tentang sikap negatif terhadap penanganan (Butcher dkk., 1990). Skala ini memiliki dua skala komponen isi, yaitu TRT1 (*Low Motivation*) dan TRT2 (*Inability to Disclose*) (Pearson, 2019).

Skor skala MMPI-2 ditafsirkan dalam bentuk skor T terhadap norma (Butcher dkk., 1989). MMPI-2 juga merupakan instrumen berlisensi.

### 2.2.9 Skala Likert

Likert (1932) memperkenalkan teknik pengukuran sikap dengan meminta responden menyatakan tingkat persetujuan terhadap pernyataan pada beberapa tingkat, lalu memberi skor pada setiap tingkat. Pernyataan yang arahnya berlawanan diberi skor terbalik. Part 5.1 dan 5.2 aplikasi memakai lima pilihan: STS, TS, N, S, dan SS. Aturan pembalikan skornya dibahas pada BAB IV subbab 4.3.4.

### 2.2.10 Aplikasi Web, Laravel, dan Pola MVC

Aplikasi web dijalankan di server dan diakses melalui peramban dengan protokol HTTP. Laravel adalah *framework* aplikasi web berbahasa PHP yang menyediakan perutean (*routing*), *middleware*, ORM Eloquent, mesin templat Blade, validasi, dan perlindungan CSRF bawaan (Laravel, n.d.). Laravel mengikuti pola *Model–View–Controller* (MVC). Pola ini berasal dari Smalltalk-80 dan memisahkan data (*model*), tampilan (*view*), dan pengendali masukan (*controller*) (Krasner & Pope, 1988).

Dalam aplikasi penelitian ini, model berada di `app/Models`, *controller* di `app/Http/Controllers`, dan *view* Blade di `resources/views`.

### 2.2.11 REST API dan JSON

*Representational State Transfer* (REST) adalah gaya arsitektur untuk sistem hipermedia terdistribusi yang dirumuskan Fielding (2000). Gaya ini memiliki batasan *client–server*, komunikasi *stateless*, *cache*, antarmuka seragam, dan sistem berlapis. Dalam praktik, REST API menyediakan sumber daya melalui URL dan metode HTTP (GET, POST, dan seterusnya), dan biasanya bertukar data dalam format JSON. Status HTTP menandai hasilnya, misalnya 200 (berhasil), 201 (data dibuat), 422 (validasi gagal), atau 401/403 (tidak berwenang).

Pada penelitian ini, REST API menghubungkan aplikasi Android dengan server Laravel, dan halaman laporan web dengan data nilai.

### 2.2.12 Android, Flutter, dan Dart

Flutter adalah *toolkit* antarmuka sumber terbuka dari Google untuk membangun aplikasi Android, iOS, web, dan desktop dari satu basis kode, dengan bahasa pemrograman Dart (Flutter, n.d.). Antarmuka Flutter tersusun dari *widget*. Aplikasi Android dalam penelitian ini dibangun dengan Flutter dan paket `http` untuk berkomunikasi dengan REST API.

### 2.2.13 MySQL dan Konversi Tipe Data

MySQL adalah sistem manajemen basis data relasional. Bila sebuah nilai string dibandingkan dengan angka, MySQL mengubah keduanya menjadi angka. String yang tidak diawali digit, misalnya `'-'`, diubah menjadi 0 (Oracle Corporation, n.d.-b). Perilaku ini menjadi penyebab temuan P-12 pada penelitian ini, yaitu skor mentah 0 yang menghasilkan IQ 168.

### 2.2.14 Keamanan Aplikasi Web

OWASP Top 10:2021 adalah daftar sepuluh kategori risiko keamanan aplikasi web yang paling kritis (OWASP Foundation, 2021). Kategori yang terkait dengan temuan penelitian ini ditunjukkan pada Tabel 2.3.

**Tabel 2.3 Kategori OWASP Top 10:2021 yang Terkait dengan Penelitian**

| Kategori | Pengertian singkat | Temuan terkait |
|---|---|---|
| A01:2021 *Broken Access Control* | Pengguna dapat bertindak di luar haknya, misalnya mengakses data pengguna lain atau fungsi tanpa login. Kategori ini juga mencakup CSRF | T-01, T-02, T-03, T-09, T-14 |
| A04:2021 *Insecure Design* | Kelemahan yang berasal dari rancangan, bukan dari kesalahan implementasi | T-05, T-08, T-15 |
| A07:2021 *Identification and Authentication Failures* | Kelemahan autentikasi dan pengelolaan *session*, termasuk *session fixation* | T-10 |

Sumber: OWASP Foundation (2021); pemetaan temuan oleh penyusun. Uraian temuan terdapat pada BAB III subbab 3.3, BAB IV subbab 4.8, dan Lampiran 4. Temuan T-04, T-06, T-07, T-11, T-12, dan T-13 merupakan cacat fungsional atau fitur yang belum selesai sehingga tidak dipetakan ke kategori keamanan.

### 2.2.15 Penelitian Terdahulu

Penelitian terdahulu berikut ditelusuri melalui laman jurnal masing-masing, dan uraiannya disusun berdasarkan abstrak artikel.

1. **Andriansyah dan Apriyanto (2022)** membangun aplikasi psikotes daring berbasis web untuk pembuatan SIM di PT Patih Samudra Perkasa dengan PHP dan MySQL serta model *Waterfall*. Sebelumnya, tes dilakukan dengan formulir daring umum. Abstraknya menyatakan harapan bahwa aplikasi mempermudah pelaksanaan tes, mempercepat penyampaian hasil, dan mencegah kecurangan, tetapi tidak melaporkan hasil pengujian.
2. **Zefanya dkk. (2025)** merancang sistem psikotes dan tes IQ berbasis web dengan Laravel dan arsitektur MVC untuk SMP PGRI 35 Serpong dengan model *Waterfall*. Abstraknya menyatakan bahwa sistem membuat asesmen psikologi lebih efektif dan efisien, tanpa data pengujian.
3. **Mulyono dan Purnomo (2024)** mengembangkan aplikasi manajemen psikotes berbasis Android. Datanya dikumpulkan dari buku dan tulisan tentang tes psikologi, termasuk cara menghitung hasil. Abstraknya tidak menyebutkan metode pengujian.
4. **Sugyanto dkk. (2022)** mengimplementasikan aplikasi psikotes berbasis Android dengan MySQL di Lembaga Psikologi Terapan Widya Prasethya sebagai sarana latihan psikotes bagi pelamar kerja. Abstraknya tidak melaporkan hasil pengujian.
5. **Hanif dan Sumbawati (2019)** membangun sistem ujian daring berbasis web dengan Laravel untuk siswa kelas XI SMK Negeri 2 Kota Mojokerto memakai model penelitian 4D. Validasi ahli menghasilkan 89% (media), 94% (soal), dan 91% (angket respons), dan respons 31 siswa mencapai 80,76%.
6. **Nugroho dan Pratomo (2026)** merancang ulang sistem *computer-based test* penerimaan mahasiswa baru dengan Laravel (MVC) dan MySQL memakai metode *Research and Development* dengan model *Waterfall*. Pengujian *black box* menghasilkan tingkat validitas fungsional 100%.

### 2.2.16 Landasan Variabel Penelitian

Penelitian ini tidak menguji hipotesis statistik. Aspek yang diamati dan indikatornya ditunjukkan pada Tabel 2.4.

**Tabel 2.4 Aspek yang Diamati dan Indikatornya**

| No | Aspek | Indikator | Teknik |
|---|---|---|---|
| 1 | Proses psikotes yang berjalan | Alur kegiatan, pihak yang terlibat, dan masalah | Observasi, wawancara, studi dokumentasi |
| 2 | Kebutuhan pengguna | Daftar kebutuhan fungsional dan nonfungsional beserta prioritasnya | Elisitasi Tahap I–III (Sommerville, 2016; Kendall & Kendall, 2019) |
| 3 | Kesesuaian fungsional | Jumlah kasus uji yang hasilnya sesuai dan tidak sesuai harapan, termasuk kasus negatif | *Black box testing* (Myers dkk., 2011) |
| 4 | Ketepatan perhitungan | Kesamaan skor aplikasi dengan skor hasil perhitungan independen dari data mentah | Verifikasi perhitungan dengan data sintetis |
| 5 | Kesesuaian dengan teori instrumen | Kesesuaian struktur dan rumus dengan sumber instrumen | Studi pustaka; hal yang belum sesuai dicatat sebagai temuan |

## 2.3 *Literature Review*

Ringkasan penelitian terdahulu dan relevansinya dengan penelitian ini disajikan pada Tabel 2.5.

**Tabel 2.5 *Literature Review***

| No | Penulis (tahun) | Judul | Metode dan teknologi | Temuan (menurut abstrak) | Relevansi dengan penelitian ini |
|---|---|---|---|---|---|
| 1 | Andriansyah dan Apriyanto (2022) | Implementasi Sistem Aplikasi Psikotes Online untuk Pembuatan SIM Berbasis Web (Studi Kasus: PT Patih Samudra Perkasa) | *Waterfall*; PHP, MySQL | Aplikasi diharapkan mempermudah pelaksanaan tes dan mempercepat penyampaian hasil | Sama-sama aplikasi psikotes web dengan model *Waterfall*. Penelitian ini menambahkan penilaian berbasis norma dan klien Android |
| 2 | Zefanya dkk. (2025) | Sistem Perancangan Informasi Psikotes dan IQ Berbasis Web Menggunakan Laravel dengan Metode MVC untuk SMP PGRI 35 Serpong | *Waterfall*; Laravel, MVC | Sistem dinyatakan membuat asesmen lebih efektif dan efisien | Teknologi sama (Laravel, MVC). Penelitian ini menambahkan verifikasi perhitungan skor dan uji negatif |
| 3 | Mulyono dan Purnomo (2024) | Manajemen Psikotes Berbasis Android | Android | Tes lebih praktis karena dapat dikerjakan lewat ponsel | Sama-sama memakai Android. Penelitian ini menghubungkan Android dengan server melalui REST API |
| 4 | Sugyanto dkk. (2022) | Implementasi Aplikasi Psikotes Berbasis Android pada Lembaga Psikologi Terapan Widya Prasethya | Android (Eclipse), MySQL | Sarana latihan psikotes bagi pelamar kerja | Objek serupa (lembaga psikologi). Penelitian ini mencakup pelaksanaan tes berwaktu dan laporan bagi penguji |
| 5 | Hanif dan Sumbawati (2019) | Rancang Bangun Sistem Ujian Online Berbasis Website dengan Framework Laravel untuk Siswa Kelas XI SMK Negeri 2 Kota Mojokerto | Model 4D; Laravel; validasi ahli dan angket respons | Validitas 89–94%; respons siswa 80,76% | Sama-sama CBT dengan Laravel. Penelitian ini memakai *black box* dan verifikasi perhitungan |
| 6 | Nugroho dan Pratomo (2026) | Rancang Bangun Sistem Computer Based Test (CBT) Penerimaan Mahasiswa Baru Berbasis Web Menggunakan Metode Research and Development dengan Model Waterfall | R&D dan *Waterfall*; Laravel, MySQL; *black box* | Validitas fungsional 100% | Metode dan teknologi serupa. Penelitian ini melaporkan juga kasus uji yang gagal |

Perbedaan penelitian ini dengan penelitian terdahulu adalah sebagai berikut:

1. Penelitian ini membangun dua klien, yaitu web dan Android, yang berbagi satu basis data melalui REST API. Penelitian 1–6 hanya membangun salah satunya.
2. Penilaian dalam penelitian ini memakai norma usia untuk skor IQ serta penskoran *facet*, domain, dan skala kepribadian. Algoritmanya didokumentasikan sampai ke baris kode.
3. Ketepatan perhitungan skor diverifikasi dengan perhitungan independen. Hal ini tidak dilaporkan pada abstrak penelitian 1–6.
4. Pengujian *black box* mencakup kasus negatif terkait hak akses dan validasi data, dan hasil yang tidak sesuai harapan dilaporkan apa adanya.
5. Penelitian ini membedakan secara tegas fitur yang sudah terhubung ke server dan fitur yang masih berupa purwarupa.
