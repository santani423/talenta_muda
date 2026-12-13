"""Activity diagram UML dengan swimlane vertikal (SVG), untuk Gambar 3.1, 3.2, dan 4.2–4.6.

Setiap diagram ditulis sebagai spesifikasi: lajur (swimlane), simpul (status awal, aktivitas,
keputusan, status akhir) pada baris tertentu, dan garis alir. Posisi baris dihitung otomatis
dari tinggi simpul. Isi diagram sama dengan sumber yang disebut pada keterangan gambar.

Pemakaian: python3 activity_svg.py <folder_keluaran>
"""
import html
import os
import sys

import utils.transport
import utils.session
FONT = "Times New Roman, Times, serif"
FS = 16          # ukuran huruf
LH = 19          # tinggi baris teks
CW = 7.4         # perkiraan lebar rata-rata satu karakter
HEAD = 44        # tinggi kepala lajur
VGAP = 30        # jarak antarbaris


def text_size(text):
    lines = text.split("\n")
    return max(len(s) for s in lines) * CW, len(lines) * LH, lines


class Node:
    def __init__(self, nid, kind, lane, row, text="", dx=0, w=None):
        self.id, self.kind, self.lane, self.row, self.text, self.dx = nid, kind, lane, row, text, dx
        tw, th, self.lines = text_size(text) if text else (0, 0, [])
        if kind == "start":
            self.w = self.h = 24
        elif kind == "end":
            self.w = self.h = 28
        elif kind in ("act", "proc"):
            self.w = w or max(110, tw + 26)
            self.h = th + 18
        elif kind == "term":
            self.w = w or max(110, tw + 44)
            self.h = th + 18
        elif kind == "io":
            self.w = w or max(120, tw + 52)
            self.h = th + 18
        elif kind == "dec":
            self.w = w or (tw / 2 * 1.5 + 12) * 2
            self.h = (th / 2 * 1.7 + 12) * 2
        self.x = self.y = 0

    @property
    def l(self): return self.x - self.w / 2
    @property
    def r(self): return self.x + self.w / 2
    @property
    def t(self): return self.y - self.h / 2
    @property
    def b(self): return self.y + self.h / 2

    def port(self, side):
        return {"top": (self.x, self.t), "bottom": (self.x, self.b),
                "left": (self.l, self.y), "right": (self.r, self.y)}[side]


def build(spec):
    lanes = spec["lanes"]
    lane_x, acc = [], 0
    for name, w in lanes:
        lane_x.append(acc + w / 2)
        acc += w
    width = acc
    nodes = {}
    for nid, n in spec["nodes"].items():
        nodes[nid] = Node(nid, n[0], n[1], n[2], n[3] if len(n) > 3 else "", **(n[4] if len(n) > 4 else {}))
    nrows = max(n.row for n in nodes.values()) + 1
    row_h = [0] * nrows
    for n in nodes.values():
        row_h[n.row] = max(row_h[n.row], n.h)
    row_h = [h if h else 20 for h in row_h]
    head = 0 if spec.get("flow") else HEAD
    ys, y = [], head + 22
    for h in row_h:
        ys.append(y + h / 2)
        y += h + VGAP
    height = y - VGAP + 26
    for n in nodes.values():
        n.x = lane_x[n.lane] + n.dx
        n.y = ys[n.row]

    out = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{width + 2}" height="{height + 2}" '
           f'viewBox="-1 -1 {width + 2} {height + 2}" font-family="{FONT}" font-size="{FS}">',
           '<defs><marker id="ah" viewBox="0 0 10 10" refX="10" refY="5" markerWidth="9" markerHeight="9" '
           'orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#000"/></marker></defs>',
           f'<rect x="0" y="0" width="{width}" height="{height}" fill="#fff" '
           f'stroke="{"none" if spec.get("flow") else "#000"}" stroke-width="1.6"/>']
    acc = 0
    for i, (name, w) in enumerate([] if spec.get("flow") else lanes):
        out.append(f'<rect x="{acc}" y="0" width="{w}" height="{HEAD}" fill="#ececec" stroke="#000" stroke-width="1.2"/>')
        out.append(f'<text x="{acc + w / 2}" y="{HEAD / 2 + 6}" text-anchor="middle" font-weight="bold" font-size="17">'
                   f'{html.escape(name)}</text>')
        if i:
            out.append(f'<line x1="{acc}" y1="0" x2="{acc}" y2="{height}" stroke="#000" stroke-width="1.2"/>')
        acc += w

    geo = {k: v for k, v in nodes.items()}

    def ev(expr):
        return eval(expr, {}, geo) if isinstance(expr, str) else expr

    labels = []
    for e in spec["edges"]:
        s, d = nodes[e[0]], nodes[e[1]]
        lab = e[2] if len(e) > 2 else ""
        o = e[3] if len(e) > 3 else {}
        if d.row > s.row:
            fs, ts = o.get("from", "bottom"), o.get("to", "top")
            kind = o.get("kind", "straight" if abs(d.x - s.x) < 1 and fs == "bottom" and ts == "top" else "zv")
        elif d.row == s.row:
            fs, ts = o.get("from", "right" if d.x > s.x else "left"), o.get("to", "left" if d.x > s.x else "right")
            kind = o.get("kind", "straight")
        else:
            fs, ts = o.get("from", "right"), o.get("to", "right")
            kind = o.get("kind", "c")
        p0, p1 = s.port(fs), d.port(ts)
        if kind == "straight":
            pts = [p0, p1]
        elif kind == "hv":
            pts = [p0, (p1[0], p0[1]), p1]
        elif kind == "vh":
            pts = [p0, (p0[0], p1[1]), p1]
        elif kind == "zv":
            ym = ev(o["ym"]) if "ym" in o else (p0[1] + p1[1]) / 2
            pts = [p0, (p0[0], ym), (p1[0], ym), p1]
        elif kind == "c":
            if "cx" in o:
                cx = ev(o["cx"])
            elif fs == "right":
                cx = max(s.r, d.r) + 22
            else:
                cx = min(s.l, d.l) - 22
            pts = [p0, (cx, p0[1]), (cx, p1[1]), p1]
        elif kind == "pts":
            pts = [p0] + [(ev(x), ev(y)) for x, y in o["via"]] + [p1]
        d_attr = " ".join(f"{'M' if i == 0 else 'L'}{x:.1f},{y:.1f}" for i, (x, y) in enumerate(pts))
        out.append(f'<path d="{d_attr}" fill="none" stroke="#000" stroke-width="1.3" marker-end="url(#ah)"/>')
        if lab:
            (x0, y0), (x1, y1) = pts[0], pts[1]
            if abs(x1 - x0) > abs(y1 - y0):   # segmen awal mendatar
                lx, ly, anc = x0 + (8 if x1 > x0 else -8), y0 - 6, "start" if x1 > x0 else "end"
            else:
                lx, ly, anc = x0 + 7, y0 + (16 if y1 > y0 else -6), "start"
            lx += o.get("lx", 0)
            ly += o.get("ly", 0)
            labels.append(f'<text x="{lx:.1f}" y="{ly:.1f}" text-anchor="{anc}" font-size="15" font-style="italic">'
                          f'{html.escape(lab)}</text>')

    for n in nodes.values():
        if n.kind == "start":
            out.append(f'<circle cx="{n.x}" cy="{n.y}" r="12" fill="#000"/>')
        elif n.kind == "end":
            out.append(f'<circle cx="{n.x}" cy="{n.y}" r="14" fill="#fff" stroke="#000" stroke-width="1.8"/>'
                       f'<circle cx="{n.x}" cy="{n.y}" r="8.5" fill="#000"/>')
        elif n.kind == "act":
            out.append(f'<rect x="{n.l:.1f}" y="{n.t:.1f}" width="{n.w:.1f}" height="{n.h:.1f}" rx="12" '
                       f'fill="#fff" stroke="#000" stroke-width="1.4"/>')
        elif n.kind == "proc":
            out.append(f'<rect x="{n.l:.1f}" y="{n.t:.1f}" width="{n.w:.1f}" height="{n.h:.1f}" '
                       f'fill="#fff" stroke="#000" stroke-width="1.4"/>')
        elif n.kind == "term":
            out.append(f'<rect x="{n.l:.1f}" y="{n.t:.1f}" width="{n.w:.1f}" height="{n.h:.1f}" rx="{n.h / 2:.1f}" '
                       f'fill="#fff" stroke="#000" stroke-width="1.4"/>')
        elif n.kind == "io":
            k = 14
            out.append(f'<polygon points="{n.l + k:.1f},{n.t:.1f} {n.r:.1f},{n.t:.1f} {n.r - k:.1f},{n.b:.1f} '
                       f'{n.l:.1f},{n.b:.1f}" fill="#fff" stroke="#000" stroke-width="1.4"/>')
        elif n.kind == "dec":
            out.append(f'<polygon points="{n.x},{n.t} {n.r},{n.y} {n.x},{n.b} {n.l},{n.y}" '
                       f'fill="#fff" stroke="#000" stroke-width="1.4"/>')
        k = len(n.lines)
        for i, s in enumerate(n.lines):
            ty = n.y + (i - (k - 1) / 2) * LH + 5.5
            out.append(f'<text x="{n.x}" y="{ty:.1f}" text-anchor="middle">{html.escape(s)}</text>')
    out += labels
    out.append("</svg>")
    return "\n".join(out)


S, A, D, E = "start", "act", "dec", "end"
DIAGRAMS = {}

# ---------------- Gambar 3.1 Psikotes tertulis (keterangan pengelola, BAB I 1.1) ----------------
DIAGRAMS["g3_1_activity_psikotes_tertulis"] = {
    "lanes": [("Pengelola", 205), ("Calon Peserta", 205), ("Pengawas", 205), ("Petugas Penilai", 215)],
    "nodes": {
        "S": (S, 0, 0),
        "L1": (A, 0, 1, "Mencetak buku soal\ndan lembar jawaban\nuntuk satu periode"),
        "P1": (A, 1, 2, "Datang ke lokasi\ndan mendaftar"),
        "P2": (A, 1, 3, "Mengerjakan subtes\npada lembar jawaban"),
        "W1": (A, 2, 4, "Mengatur waktu\nsubtes"),
        "W2": (D, 2, 5, "Masih ada\nsubtes?"),
        "W3": (A, 2, 6, "Mengumpulkan\nlembar jawaban"),
        "N1": (A, 3, 7, "Mencocokkan jawaban\ndengan kunci"),
        "N2": (A, 3, 8, "Menjumlahkan skor\nmentah subtes dan\nskor kuesioner"),
        "N3": (A, 3, 9, "Menghitung usia\npeserta"),
        "N4": (A, 3, 10, "Membaca skor IQ dan\nkualifikasi pada\ntabel norma usia"),
        "N5": (D, 3, 11, "Ada kesalahan\nsaat diperiksa\nulang?"),
        "N6": (A, 3, 12, "Menyalin hasil ke\nlembar rekap"),
        "L2": (A, 0, 13, "Menerima rekap\n(2–3 hari kerja\nsetelah tes)"),
        "L3": (A, 0, 14, "Menetapkan dan\nmengumumkan\nhasil seleksi"),
        "E": (E, 0, 15),
    },
    "edges": [
        ("S", "L1"), ("L1", "P1"), ("P1", "P2"), ("P2", "W1"), ("W1", "W2"),
        ("W2", "P2", "Ya", {"from": "left", "to": "right", "cx": "P2.r+16"}),
        ("W2", "W3", "Tidak"), ("W3", "N1"), ("N1", "N2"), ("N2", "N3"), ("N3", "N4"), ("N4", "N5"),
        ("N5", "N1", "Ya", {"from": "right", "to": "right", "cx": "N5.r+14"}),
        ("N5", "N6", "Tidak"), ("N6", "L2"), ("L2", "L3"), ("L3", "E"),
    ],
}

# ---------------- Gambar 3.2 Sistem yang berjalan (aplikasi web) ----------------
DIAGRAMS["g3_2_activity_sistem_berjalan"] = {
    "lanes": [("Admin", 185), ("User (penguji)", 205), ("Peserta", 210), ("Sistem", 250)],
    "nodes": {
        "S": (S, 0, 0),
        "A1": (A, 0, 1, "Mengelola batch,\nakun peserta,\nakun User, dan\npsikotes"),
        "U1": (A, 1, 2, "Menyusun part tes,\ninstruksi, dan paket\nmerge tes"),
        "P1": (A, 2, 3, "Mendaftar atau\nmenerima akun\ndari Admin"),
        "P2": (A, 2, 4, "Login dan membuka\ndashboard"),
        "P3": (A, 2, 5, "Memilih paket tes\n(Kerjakan)"),
        "P4": (A, 2, 6, "Membaca instruksi\ndan contoh soal"),
        "P5": (A, 2, 7, "Mengerjakan part\nberwaktu"),
        "Y1": (A, 3, 7, "Menyimpan jawaban,\nmenandai part\nselesai"),
        "P6": (D, 3, 8, "Masih ada part\nbelum selesai?"),
        "P7": (A, 2, 9, "Melihat halaman\nselesai"),
        "U2": (A, 1, 10, "Membuka laporan\nhasil per batch"),
        "Y2": (A, 3, 10, "Menilai otomatis,\nmenghitung IQ dan\nskor kepribadian"),
        "U3": (A, 1, 11, "Menafsirkan hasil\ndi luar sistem"),
        "E": (E, 1, 12),
    },
    "edges": [
        ("S", "A1"), ("A1", "U1"), ("U1", "P1"), ("P1", "P2"), ("P2", "P3"), ("P3", "P4"), ("P4", "P5"),
        ("P5", "Y1"), ("Y1", "P6"),
        ("P6", "P4", "Ya", {"from": "right", "to": "right", "cx": "P6.r+12"}),
        ("P6", "P7", "Tidak", {"from": "left", "to": "top", "kind": "hv"}),
        ("P7", "U2"), ("U2", "Y2"), ("Y2", "U3", "", {"from": "bottom", "to": "right", "kind": "vh"}),
        ("U3", "E"),
    ],
}

# ---------------- Gambar 4.2 Login (AuthController@login) ----------------
DIAGRAMS["g4_2_activity_login"] = {
    "lanes": [("Pengguna", 290), ("Sistem", 540)],
    "nodes": {
        "S": (S, 0, 0),
        "B": (A, 0, 1, "Membuka halaman\n/login"),
        "C": (A, 0, 2, "Mengisi email dan\npassword, menekan\nLogin"),
        "X": (A, 1, 3, "Mencari email berturut-turut pada\ntabel admins, guru, lalu siswa", {"dx": 110}),
        "D1": (D, 1, 4, "Akun\nditemukan?", {"dx": 110}),
        "D2": (D, 1, 5, "Akun aktif? (khusus\nUser dan Peserta)", {"dx": 110}),
        "D3": (D, 1, 6, "Password\ncocok?", {"dx": 110}),
        "M": (A, 1, 5, "Menampilkan pesan:\nAkun tidak ditemukan /\nakun tidak aktif /\nPassword salah", {"dx": -155}),
        "R": (A, 0, 5, "Membaca pesan\nkesalahan"),
        "OK": (A, 1, 7, "Menyimpan session (id, email, role):\n1 Admin, 2 User, 3 Peserta", {"dx": 110}),
        "K": (A, 0, 8, "Masuk ke dashboard\nsesuai peran"),
        "E": (E, 0, 9),
    },
    "edges": [
        ("S", "B"), ("B", "C"), ("C", "X"),
        ("X", "D1", "", {"from": "bottom", "to": "top", "kind": "zv"}),
        ("D1", "D2", "Ya"), ("D2", "D3", "Ya"),
        ("D1", "M", "Tidak", {"from": "left", "to": "top", "kind": "hv"}),
        ("D2", "M", "Tidak", {"from": "left", "to": "right"}),
        ("D3", "M", "Tidak", {"from": "left", "to": "bottom", "kind": "hv"}),
        ("M", "R", "", {"from": "left", "to": "right"}),
        ("R", "B", "", {"from": "left", "to": "left", "kind": "c", "cx": "R.l-18"}),
        ("D3", "OK", "Ya", {"from": "bottom", "to": "top", "kind": "zv"}),
        ("OK", "K", "", {"from": "left", "to": "top", "kind": "hv"}),
        ("K", "E"),
    ],
}

# ---------------- Gambar 4.3 Registrasi (AuthController@register_, RegistrasiApiController, RegistrasiSiswaService) ----
DIAGRAMS["g4_3_activity_registrasi"] = {
    "lanes": [("Calon Peserta", 330), ("Sistem", 490)],
    "nodes": {
        "S": (S, 0, 0),
        "B": (A, 0, 1, "Membuka formulir registrasi\n(web /register atau layar\nDaftar di aplikasi Android)"),
        "C": (A, 1, 2, "Mengambil daftar batch aktif\n(Android: GET /api/kelas)"),
        "D": (A, 0, 3, "Mengisi nama, email, tempat\ndan tanggal lahir, jenis\nkelamin, batch, password"),
        "E1": (A, 0, 4, "Menekan tombol Daftar"),
        "F": (D, 1, 5, "Lolos validasi? (isian wajib,\nemail:dns, email unik,\ntanggal valid)"),
        "G": (A, 1, 6, "Menampilkan pesan validasi\n(web: di bawah isian;\nAPI: HTTP 422)", {"dx": -100}),
        "H": (A, 0, 6, "Memperbaiki isian\nsesuai pesan"),
        "I": (A, 1, 7, "Membuat hash password (bcrypt)\ndan menyimpan ke tabel siswa", {"dx": 60}),
        "J": (D, 1, 8, "Verifikasi email\naktif?", {"dx": 60}),
        "K": (A, 1, 9, "is_active = 1", {"dx": -90}),
        "L": (A, 1, 9, "is_active = 0, membuat token\n(60 menit), mengirim email", {"dx": 130}),
        "Z1": (A, 0, 10, "Membaca pesan berhasil"),
        "E": (E, 0, 11),
    },
    "edges": [
        ("S", "B"), ("B", "C"), ("C", "D"), ("D", "E1"), ("E1", "F"),
        ("F", "G", "Tidak", {"from": "left", "to": "top", "kind": "hv"}),
        ("G", "H", "", {"from": "left", "to": "right"}),
        ("H", "E1", "", {"from": "left", "to": "left", "kind": "c", "cx": "H.l-18"}),
        ("F", "I", "Ya", {"from": "right", "to": "top", "kind": "hv"}),
        ("I", "J"),
        ("J", "K", "Tidak", {"from": "left", "to": "top", "kind": "hv"}),
        ("J", "L", "Ya", {"from": "right", "to": "top", "kind": "hv"}),
        ("K", "Z1", "", {"from": "bottom", "to": "right", "kind": "vh"}),
        ("L", "Z1", "", {"from": "bottom", "to": "right", "kind": "pts", "via": [("L.x", "Z1.y+8"), ("Z1.r", "Z1.y+8")]}),
        ("Z1", "E"),
    ],
}

# ---------------- Gambar 4.4 Pengelolaan tes dan merge tes (UjianGuruController, MergeUjianController) ----
DIAGRAMS["g4_4_activity_kelola_merge_tes"] = {
    "lanes": [("User (penguji)", 390), ("Sistem", 430)],
    "nodes": {
        "S": (S, 0, 0),
        "B": (A, 0, 1, "Membuka menu Tes"),
        "C": (A, 0, 2, "Memilih jenis part: pilihan ganda\ngambar, visual, isian, atau kuesioner"),
        "D": (A, 0, 3, "Mengisi soal, opsi, kunci, durasi\n(jam, menit), dan opsi acak; atau\nmengimpor soal PG dari Excel"),
        "S1": (A, 1, 4, "Menyimpan ke tabel ujian\ndan detail_*"),
        "E1": (A, 0, 5, "Menambah instruksi dan\ncontoh soal"),
        "S2": (A, 1, 6, "Menyimpan ke intruksi_ujians\ndan tabel simulasi"),
        "F": (A, 0, 7, "Membuka Merge Tes, menekan\nTambah, dan memilih batch"),
        "S3": (A, 1, 8, "Menyimpan merge_ujian\n(kode acak 30 karakter, kelas_id)"),
        "G": (A, 0, 9, "Memilih part sesuai urutan"),
        "S4": (A, 1, 10, "POST /api/guru/merge_ujian/\nrelasi_merge_ujian: menyimpan\nrelasi_ujian_merge (urutan)"),
        "E": (E, 1, 11),
    },
    "edges": [("S", "B"), ("B", "C"), ("C", "D"), ("D", "S1"), ("S1", "E1"), ("E1", "S2"), ("S2", "F"),
              ("F", "S3"), ("S3", "G"), ("G", "S4"), ("S4", "E")],
}

# ---------------- Gambar 4.5 Pelaksanaan tes (SiswaController, UjianSiswaController, UjianServiceController) ----
DIAGRAMS["g4_5_activity_pelaksanaan_tes"] = {
    "lanes": [("Peserta", 360), ("Sistem", 470)],
    "nodes": {
        "S": (S, 0, 0),
        "B": (A, 0, 1, "Login dan membuka dashboard"),
        "B1": (A, 1, 2, "Membuat baris waktu_ujian untuk\nsetiap part paket (bila belum ada)"),
        "C": (A, 0, 3, "Menekan Kerjakan dan\nmenyetujui konfirmasi"),
        "D1": (D, 1, 4, "Part pertama yang belum\nselesai punya instruksi?"),
        "IE": (A, 0, 5, "Membaca instruksi dan\nmencoba contoh soal"),
        "G": (A, 1, 6, "Membuat lembar jawaban\n(diacak bila acak = 1)"),
        "G1": (A, 1, 7, "Menetapkan waktu_berakhir =\nwaktu mulai + durasi (sekali)"),
        "H": (A, 0, 8, "Menjawab, menandai ragu-ragu,\nberpindah nomor soal"),
        "H1": (A, 1, 8, "Menyimpan jawaban per soal\n(AJAX)"),
        "T": (D, 1, 9, "Waktu habis?"),
        "I": (A, 0, 10, "Menekan Next pada\nsoal terakhir"),
        "T1": (A, 1, 10, "Mengirim formulir\notomatis", {"dx": 120}),
        "J": (A, 1, 11, "Menyimpan jawaban,\nwaktu_ujian.selesai = 1", {"dx": -40}),
        "K": (D, 1, 12, "Masih ada part yang\nbelum selesai?", {"dx": -40}),
        "Q": (A, 0, 13, "Melihat halaman selesai"),
        "E": (E, 0, 14),
    },
    "edges": [
        ("S", "B"), ("B", "B1"), ("B1", "C"), ("C", "D1"),
        ("D1", "IE", "Ya", {"from": "left", "to": "top", "kind": "hv"}),
        ("D1", "G", "Tidak"), ("IE", "G", "", {"from": "bottom", "to": "left", "kind": "vh"}),
        ("G", "G1"), ("G1", "H"), ("H", "H1", "", {"from": "right", "to": "left"}), ("H1", "T"),
        ("T", "I", "Tidak", {"from": "left", "to": "top", "kind": "hv"}),
        ("T", "T1", "Ya", {"from": "right", "to": "top", "kind": "hv"}),
        ("I", "J", "", {"from": "bottom", "to": "left", "kind": "vh"}),
        ("T1", "J", "", {"from": "bottom", "to": "right", "kind": "vh"}),
        ("J", "K"),
        ("K", "D1", "Ya", {"from": "right", "to": "right", "kind": "c", "cx": "T1.r+14"}),
        ("K", "Q", "Tidak", {"from": "left", "to": "top", "kind": "hv"}),
        ("Q", "E"),
    ],
}

# ---------------- Gambar 4.6 Laporan hasil tes (LaporanController, laporan_ujian_siswa.blade.php, LaporanApiController) ----
DIAGRAMS["g4_6_activity_laporan"] = {
    "lanes": [("User (penguji)", 400), ("Sistem", 430)],
    "nodes": {
        "S": (S, 0, 0),
        "B": (A, 0, 1, "Membuka menu Laporan"),
        "C": (A, 0, 2, "Memilih batch, mengisi pencarian,\nmenekan Search"),
        "D": (A, 1, 3, "GET /api/laporan/siswa, lalu\nGET /api/laporan/siswa/{id}/\nsemua-nilai untuk setiap peserta"),
        "D2": (A, 1, 4, "Menilai jawaban dan menghitung\nskor IQ, facet, domain, skala"),
        "E1": (A, 0, 5, "Melihat tabel laporan: IQ CFIT,\nskor IQ, kualifikasi, domain,\nfacet, dan skala"),
        "F": (D, 0, 6, "Perlu rincian\npeserta?"),
        "G": (A, 0, 7, "Menekan tombol\nHasil Tes", {"dx": -100}),
        "H": (A, 1, 7, "Menyusun jendela Hasil Tes\ndan grafik Chart.js"),
        "J": (D, 0, 8, "Cetak PDF?", {"dx": -100}),
        "K1": (A, 1, 8, "html2pdf.js membuat PDF\ndi peramban"),
        "MG": (D, 0, 9, "", {"dx": 100, "w": 30}),
        "L": (D, 0, 10, "Unduh Excel?", {"dx": 100}),
        "M1": (A, 1, 10, "Membuat berkas Excel\ndi peramban"),
        "E": (E, 0, 11, "", {"dx": 100}),
    },
    "edges": [
        ("S", "B"), ("B", "C"), ("C", "D"), ("D", "D2"), ("D2", "E1"), ("E1", "F"),
        ("F", "G", "Ya", {"from": "left", "to": "top", "kind": "hv"}),
        ("F", "MG", "Tidak", {"from": "right", "to": "top", "kind": "hv"}),
        ("G", "H", "", {"from": "right", "to": "left"}),
        ("H", "J", "", {"from": "bottom", "to": "top", "kind": "zv", "ym": "J.t-12"}),
        ("J", "K1", "Ya", {"from": "right", "to": "left"}),
        ("J", "MG", "Tidak", {"from": "bottom", "to": "left", "kind": "vh"}),
        ("K1", "MG", "", {"from": "bottom", "to": "right", "kind": "vh"}),
        ("MG", "L"),
        ("L", "M1", "Ya", {"from": "right", "to": "left"}),
        ("L", "E", "Tidak"),
        ("M1", "E", "", {"from": "bottom", "to": "right", "kind": "vh"}),
    ],
}

T, P, IO = "term", "proc", "io"

# ---------------- Gambar 4.15 Flowchart pelaksanaan tes per part (UjianSiswaController, UjianServiceController) ----
DIAGRAMS["g4_15_flowchart_ujian"] = {
    "flow": True,
    "lanes": [("", 820)],
    "nodes": {
        "A": (T, 0, 0, "Mulai"),
        "B": (IO, 0, 1, "Peserta membuka /siswa/instruksi/{kode_merge}"),
        "C": (D, 0, 2, "Ada part dengan\nwaktu_ujian.selesai ≠ 1?"),
        "Z1": (P, 0, 2, "Tampilkan halaman selesai", {"dx": 280}),
        "Z": (T, 0, 3, "Selesai", {"dx": 280}),
        "D0": (P, 0, 3, "Ambil part dengan urutan\nterkecil yang belum selesai"),
        "E1": (D, 0, 4, "Ada instruksi atau\ncontoh soal?"),
        "F": (IO, 0, 4, "Tampilkan instruksi\ndan contoh soal", {"dx": 260}),
        "G": (P, 0, 5, "Buka lembar soal sesuai jenis part:\n0 PG, 1 isian, 2 kuesioner, 3 visual"),
        "I": (D, 0, 6, "Lembar jawaban\nsudah ada?"),
        "J": (D, 0, 7, "ujian.acak = 1?", {"dx": 230}),
        "J1": (P, 0, 8, "Buat lembar jawaban\ndengan urutan acak", {"dx": 140}),
        "J2": (P, 0, 8, "Buat lembar jawaban\nurut id soal", {"dx": 330}),
        "K": (IO, 0, 9, "Kirim waktu mulai dari\njam perangkat peserta"),
        "L": (D, 0, 10, "waktu_berakhir\nmasih kosong?"),
        "L1": (P, 0, 10, "waktu_berakhir = waktu_mulai\n+ jam + menit part", {"dx": 270}),
        "M": (P, 0, 11, "Hitung mundur sampai\nwaktu_berakhir"),
        "N": (D, 0, 12, "Next pada soal terakhir\natau waktu habis?"),
        "O": (IO, 0, 12, "Peserta menjawab /\nmenandai ragu-ragu", {"dx": 270}),
        "Q": (P, 0, 13, "Simpan jawaban;\nwaktu_ujian.selesai = 1"),
    },
    "edges": [
        ("A", "B"), ("B", "C"),
        ("C", "Z1", "Tidak", {"from": "right", "to": "left"}), ("Z1", "Z"),
        ("C", "D0", "Ya"), ("D0", "E1"),
        ("E1", "F", "Ya", {"from": "right", "to": "left"}),
        ("F", "G", "", {"from": "bottom", "to": "right", "kind": "vh"}),
        ("E1", "G", "Tidak"), ("G", "I"),
        ("I", "J", "Tidak", {"from": "right", "to": "top", "kind": "hv"}),
        ("J", "J1", "Ya", {"from": "left", "to": "top", "kind": "hv"}),
        ("J", "J2", "Tidak", {"from": "right", "to": "top", "kind": "hv"}),
        ("J1", "K", "", {"from": "bottom", "to": "right", "kind": "pts", "via": [("J1.x", "K.y-6"), ("K.r", "K.y-6")]}),
        ("J2", "K", "", {"from": "bottom", "to": "right", "kind": "pts", "via": [("J2.x", "K.y+6"), ("K.r-8", "K.y+6")]}),
        ("I", "K", "Ya"),
        ("K", "L"),
        ("L", "L1", "Ya", {"from": "right", "to": "left"}),
        ("L1", "M", "", {"from": "bottom", "to": "right", "kind": "vh"}),
        ("L", "M", "Tidak"), ("M", "N"),
        ("N", "O", "Belum", {"from": "right", "to": "left"}),
        ("O", "M", "", {"from": "top", "to": "right", "kind": "pts", "via": [("O.x", "M.y")]}),
        ("N", "Q", "Ya"),
        ("Q", "C", "", {"from": "left", "to": "left", "kind": "c", "cx": "C.l-40"}),
    ],
}

# ---------------- Gambar 4.16 Flowchart algoritma penilaian (LaporanApiController) ----------------
DIAGRAMS["g4_16_flowchart_penilaian"] = {
    "flow": True,
    "lanes": [("", 840)],
    "nodes": {
        "A": (T, 0, 0, "Mulai: GET /api/laporan/siswa/{id}/semua-nilai"),
        "B": (IO, 0, 1, "Ambil jawaban dan kunci part 1.1 s.d. 5.3"),
        "C": (D, 0, 2, "Jenis part"),
        "P1": (P, 0, 3, "PG (1.1, 1.3, 1.4, 2):\nnilai 1 bila\njawaban = kunci\n(tanpa beda huruf)", {"dx": -315}),
        "V1": (P, 0, 3, "Visual (1.2):\nnilai 1 bila kedua\njawaban termasuk\n{kunci_1, kunci_2}", {"dx": -105}),
        "E1": (P, 0, 3, "Isian (3, 4): nilai\nkunci yang cocok\n(number: sama persis;\ntext: LIKE %jawaban%)", {"dx": 105}),
        "K1": (P, 0, 3, "Kuesioner (5.1–5.3):\nskor butir Likert\natau B/S; jumlah per\nfacet, domain, skala", {"dx": 315}),
        "S1": (P, 0, 4, "Simpan nilai butir (bila kosong atau 0);\njumlahkan nilai per part"),
        "R": (P, 0, 5, "Skor mentah CFIT = part 1.1 + 1.2 + 1.3 + 1.4"),
        "U": (P, 0, 6, "Usia = tahun penuh + (bulan penuh mod 12) / 12,\ndihitung sampai tanggal laporan dibuka"),
        "N": (P, 0, 7, "Cari baris skor_kalenders: total_raw_score =\nskor mentah dan usia dalam rentang usia baris"),
        "Q": (D, 0, 8, "Baris\nditemukan?"),
        "Q1": (P, 0, 9, "IQ = kolom nilai", {"dx": -150}),
        "Q2": (P, 0, 9, "IQ = 0", {"dx": 150}),
        "KL": (P, 0, 10, "Kualifikasi = klasifikasi_iqs dengan\niq_min ≤ IQ ≤ iq_max (atau iq_max kosong)"),
        "O": (IO, 0, 11, "Kirim JSON: skor mentah, IQ, kualifikasi,\nskor part, facet, domain, dan skala"),
        "Z": (T, 0, 12, "Selesai"),
    },
    "edges": [
        ("A", "B"), ("B", "C"),
        ("C", "P1", "", {"from": "left", "to": "top", "kind": "hv"}),
        ("C", "V1", "", {"from": "bottom", "to": "top", "kind": "zv", "ym": "C.b+16"}),
        ("C", "E1", "", {"from": "bottom", "to": "top", "kind": "zv", "ym": "C.b+16"}),
        ("C", "K1", "", {"from": "right", "to": "top", "kind": "hv"}),
        ("P1", "S1", "", {"from": "bottom", "to": "top", "kind": "zv", "ym": "S1.t-14"}),
        ("V1", "S1", "", {"from": "bottom", "to": "top", "kind": "zv", "ym": "S1.t-14"}),
        ("E1", "S1", "", {"from": "bottom", "to": "top", "kind": "zv", "ym": "S1.t-14"}),
        ("K1", "S1", "", {"from": "bottom", "to": "top", "kind": "zv", "ym": "S1.t-14"}),
        ("S1", "R"), ("R", "U"), ("U", "N"), ("N", "Q"),
        ("Q", "Q1", "Ya", {"from": "left", "to": "top", "kind": "hv"}),
        ("Q", "Q2", "Tidak", {"from": "right", "to": "top", "kind": "hv"}),
        ("Q1", "KL", "", {"from": "bottom", "to": "top", "kind": "zv", "ym": "KL.t-14"}),
        ("Q2", "KL", "", {"from": "bottom", "to": "top", "kind": "zv", "ym": "KL.t-14"}),
        ("KL", "O"), ("O", "Z"),
    ],
}

if __name__ == "__main__":
    outdir = sys.argv[1]
    for name, spec in DIAGRAMS.items():
        p = os.path.join(outdir, name + ".svg")
        open(p, "w", encoding="utf-8").write(build(spec))
        print("OK", p)
