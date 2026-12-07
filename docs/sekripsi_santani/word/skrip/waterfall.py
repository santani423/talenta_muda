"""Gambar 1.1 Tahapan Model Waterfall (diolah dari Sommerville, 2016; Royce, 1970)."""
import sys
from PIL import Image, ImageDraw, ImageFont

OUT = sys.argv[1]
FD = "/System/Library/Fonts/Supplemental/"
f_bold = ImageFont.truetype(FD + "Times New Roman Bold.ttf", 64)
f_ital = ImageFont.truetype(FD + "Times New Roman Italic.ttf", 54)
f_lab = ImageFont.truetype(FD + "Times New Roman Italic.ttf", 54)

STAGES = [
    ("Analisis dan Definisi Kebutuhan", "(Requirements Analysis and Definition)"),
    ("Desain Sistem dan Perangkat Lunak", "(System and Software Design)"),
    ("Implementasi dan Pengujian Unit", "(Implementation and Unit Testing)"),
    ("Integrasi dan Pengujian Sistem", "(Integration and System Testing)"),
    ("Operasi dan Pemeliharaan", "(Operation and Maintenance)"),
]

W, H = 1090, 215          # ukuran kotak
DX, DY = 270, 255        # pergeseran tiap tahap
X0, Y0 = 230, 40
LINE = 5
img = Image.new("RGB", (X0 + 4 * DX + W + 60, Y0 + 4 * DY + H + 60), "white")
d = ImageDraw.Draw(img)


def arrow_head(x, y, direction, size=26):
    if direction == "down":
        pts = [(x, y), (x - size * 0.6, y - size), (x + size * 0.6, y - size)]
    else:  # right
        pts = [(x, y), (x - size, y - size * 0.6), (x - size, y + size * 0.6)]
    d.polygon(pts, fill="black")


def dashed(p1, p2, dash=24, gap=16):
    (x1, y1), (x2, y2) = p1, p2
    length = abs(x2 - x1) + abs(y2 - y1)
    sx = (x2 > x1) - (x2 < x1)
    sy = (y2 > y1) - (y2 < y1)
    t = 0
    while t < length:
        e = min(t + dash, length)
        d.line([(x1 + sx * t, y1 + sy * t), (x1 + sx * e, y1 + sy * e)], fill="black", width=LINE)
        t = e + gap


boxes = []
for i, (ind, eng) in enumerate(STAGES):
    x, y = X0 + i * DX, Y0 + i * DY
    boxes.append((x, y))
    d.rounded_rectangle([x, y, x + W, y + H], radius=22, outline="black", width=LINE, fill="white")
    tw = d.textlength(ind, font=f_bold)
    ew = d.textlength(eng, font=f_ital)
    d.text((x + (W - tw) / 2, y + 36), ind, font=f_bold, fill="black")
    d.text((x + (W - ew) / 2, y + 120), eng, font=f_ital, fill="black")

# panah antartahap: keluar dari sisi kanan, turun ke sisi atas tahap berikutnya
for i in range(4):
    x, y = boxes[i]
    nx, ny = boxes[i + 1]
    ex = nx + int(W * 0.9)
    cy = y + H // 2
    d.line([(x + W, cy), (ex, cy)], fill="black", width=LINE)
    d.line([(ex, cy), (ex, ny - 4)], fill="black", width=LINE)
    arrow_head(ex, ny, "down")

# umpan balik (garis putus-putus) dari tahap terakhir ke tahap pertama
lx, ly = boxes[4]
fx = 70
yb = ly + H // 2
yt = boxes[0][1] + H // 2
dashed((lx, yb), (fx, yb))
dashed((fx, yb), (fx, yt))
dashed((fx, yt), (boxes[0][0] - 28, yt))
arrow_head(boxes[0][0], yt, "right")
d.text((fx + 30, yb - 72), "umpan balik", font=f_lab, fill="black")

img.save(OUT, dpi=(300, 300))
print(OUT, img.size)
