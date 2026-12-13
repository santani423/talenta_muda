"""Gambar 4.1 Use Case Diagram dalam notasi UML (aktor, elips, batas sistem) sebagai SVG.

Isi diagram sama dengan Tabel 4.1 dan Tabel 4.2 (17 use case, 4 aktor), disusun dari
routes/web.php, routes/api.php, menu navbar, dan aplikasi Flutter.
Pemakaian: python3 use_case_svg.py <output.svg>
"""
import html
import sys

OUT = sys.argv[1]
FONT = "Times New Roman, Times, serif"

W, H = 1180, 1010
BX, BY, BW, BH = 230, 30, 720, 960          # batas sistem
COL_L, COL_R = BX + 205, BX + 545          # pusat kolom use case
RX, RY = 150, 30                            # jari-jari elips

# (id, teks baris, kolom, y)
Y0, DY = 115, 66
left = [
    ("UC03", ["Kelola Peserta"]), ("UC04", ["Kelola User"]), ("UC05", ["Kelola Batch"]),
    ("UC06", ["Kelola Psikotes"]), ("UC07", ["Kelola Relasi", "User–Batch–Psikotes"]),
    ("UC01", ["Login"]), ("UC02", ["Logout"]), ("UC15", ["Kelola Profil"]),
    ("UC08", ["Kelola Tes per Part"]), ("UC09", ["Kelola Instruksi", "dan Simulasi"]),
    ("UC10", ["Kelola Merge Tes"]), ("UC11", ["Reset Tes Peserta"]),
    ("UC12", ["Lihat Laporan", "Hasil Tes"]),
]
right = [
    ("UC13", ["Registrasi Akun"], Y0 + 1 * DY),
    ("UC14", ["Mengerjakan Tes", "Berwaktu"], Y0 + 2 * DY),
    ("UC16", ["Registrasi lewat", "REST API"], Y0 + 9 * DY),
    ("UC17", ["Simulasi Ujian dan Riwayat", "(dalam pengembangan)"], Y0 + 10 * DY),
]
pos = {}
for k, (uid, lines) in enumerate(left):
    pos[uid] = (COL_L, Y0 + k * DY, lines)
for uid, lines, y in right:
    pos[uid] = (COL_R, y, lines)

actors = {
    "Admin": (110, Y0 + 2.6 * DY, ["Admin"]),
    "User": (110, Y0 + 9.4 * DY, ["User", "(penguji)"]),
    "PesertaWeb": (1065, Y0 + 3.2 * DY, ["Peserta", "(web)"]),
    "PesertaAndroid": (1065, Y0 + 9.6 * DY, ["Peserta", "(aplikasi Android)"]),
}
links = {
    "Admin": ["UC03", "UC04", "UC05", "UC06", "UC07", "UC01", "UC02", "UC15"],
    "User": ["UC08", "UC09", "UC10", "UC11", "UC12", "UC01", "UC02", "UC15"],
    "PesertaWeb": ["UC13", "UC14", "UC01", "UC02", "UC15"],
    "PesertaAndroid": ["UC16", "UC17"],
}

svg = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}" '
       f'font-family="{FONT}">', '<rect width="100%" height="100%" fill="#fff"/>']
svg.append(f'<rect x="{BX}" y="{BY}" width="{BW}" height="{BH}" fill="#fbfbfb" stroke="#000" stroke-width="1.6"/>')
svg.append(f'<text x="{BX + BW / 2}" y="{BY + 30}" font-size="19" font-weight="bold" text-anchor="middle">'
           'Sistem Psikotes Talenta Muda (Web dan Android)</text>')


def edge_point(cx, cy, tx, ty):
    """Titik pada tepi elips menuju (tx, ty)."""
    import math
    ang = math.atan2(ty - cy, tx - cx)
    return cx + RX * math.cos(ang), cy + RY * math.sin(ang)


# garis asosiasi lebih dulu agar berada di bawah elips
for a, uids in links.items():
    ax, ay, _ = actors[a]
    sx = ax + (22 if ax < W / 2 else -22)
    sy = ay - 10
    for u in uids:
        cx, cy, _ = pos[u]
        ex, ey = edge_point(cx, cy, sx, sy)
        svg.append(f'<line x1="{sx:.1f}" y1="{sy:.1f}" x2="{ex:.1f}" y2="{ey:.1f}" stroke="#000" stroke-width="1.1"/>')

for uid, (cx, cy, lines) in pos.items():
    dash = ' stroke-dasharray="7 5"' if uid == "UC17" else ""
    svg.append(f'<ellipse cx="{cx}" cy="{cy}" rx="{RX}" ry="{RY}" fill="#fff" stroke="#000" stroke-width="1.4"{dash}/>')
    n = len(lines)
    for i, t in enumerate(lines):
        y = cy + (i - (n - 1) / 2) * 19 + 6
        svg.append(f'<text x="{cx}" y="{y:.1f}" font-size="17" text-anchor="middle">{html.escape(t)}</text>')


def stick(x, y, label):
    head = 13
    out = [f'<circle cx="{x}" cy="{y - 58}" r="{head}" fill="#fff" stroke="#000" stroke-width="1.6"/>',
           f'<line x1="{x}" y1="{y - 45}" x2="{x}" y2="{y - 5}" stroke="#000" stroke-width="1.6"/>',
           f'<line x1="{x - 24}" y1="{y - 32}" x2="{x + 24}" y2="{y - 32}" stroke="#000" stroke-width="1.6"/>',
           f'<line x1="{x}" y1="{y - 5}" x2="{x - 20}" y2="{y + 25}" stroke="#000" stroke-width="1.6"/>',
           f'<line x1="{x}" y1="{y - 5}" x2="{x + 20}" y2="{y + 25}" stroke="#000" stroke-width="1.6"/>']
    for i, t in enumerate(label):
        out.append(f'<text x="{x}" y="{y + 48 + i * 19}" font-size="17" text-anchor="middle">{html.escape(t)}</text>')
    return out


for a, (x, y, label) in actors.items():
    svg += stick(x, y, label)

svg.append("</svg>")
open(OUT, "w", encoding="utf-8").write("\n".join(svg))
print("OK", OUT)
