"""Membangun naskah skripsi lengkap dari berkas Markdown.

Keluaran:
  - PDF per bagian dan SKRIPSI_LENGKAP.pdf (dicetak dengan Google Chrome headless);
  - ast.json: isi naskah terstruktur beserta nomor halaman, dipakai build_docx.js untuk berkas Word.

Format: A4, margin atas 4 cm, kiri 4 cm, bawah 3 cm, kanan 3 cm; Times New Roman 12 pt; spasi 1,5;
nomor halaman bab di bawah tengah pada halaman pertama dan di kanan atas pada halaman berikutnya;
halaman awal bernomor romawi kecil di bawah tengah. Daftar isi, gambar, tabel, dan lampiran diisi
nomor halaman yang dibaca dari PDF hasil cetak.

Pemakaian: python3 skripsi_build.py <folder_naskah> <folder_kerja> <folder_pdf_per_bab> <folder_final>
"""
import html
import json
import os
import re
import struct
import subprocess
import sys

ROOT, WORK, PDF_OUT, FINAL = [os.path.abspath(p) for p in sys.argv[1:5]]
os.makedirs(FINAL, exist_ok=True)
os.makedirs(WORK, exist_ok=True)
os.makedirs(PDF_OUT, exist_ok=True)
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
CONTENT_W = 7937  # DXA, lebar isi A4 dengan margin kiri 4 cm dan kanan 3 cm
CM_W = 13.9       # cm

CHAPTERS = [
    ("bab1", "BAB_I_PENDAHULUAN.md", "BAB_I_PENDAHULUAN"),
    ("bab2", "BAB_II_LANDASAN_TEORI.md", "BAB_II_LANDASAN_TEORI"),
    ("bab3", "BAB_III_ANALISA_SISTEM_YANG_BERJALAN.md", "BAB_III_ANALISA_SISTEM_YANG_BERJALAN"),
    ("bab4", "BAB_IV_RANCANGAN_SISTEM_YANG_DIUSULKAN.md", "BAB_IV_RANCANGAN_SISTEM_YANG_DIUSULKAN"),
    ("bab5", "BAB_V_PENUTUP.md", "BAB_V_PENUTUP"),
]

# Lebar kolom tabel BAB I dan BAB II sama dengan build_bab1.js dan build_bab2.js.
FIXED = {
    "Tabel 1.1": ([650, 1750, 5537], "CLL", None),
    "Tabel 1.2": ([650, 1500, 3237, 2550], "CLLL", None),
    "Tabel 1.3": ([2650, 5287], "LL", None),
    "Tabel 2.1": ([1350, 1900, 4687], "CLL", None),
    "Tabel 2.2": ([2150, 2650, 1550, 1587], "LLCC", None),
    "Tabel 2.3": ([2350, 3787, 1800], "LLL", None),
    "Tabel 2.4": ([550, 1850, 3037, 2500], "CLLL", None),
    "Tabel 2.5": ([450, 1300, 1850, 1250, 1400, 1687], "CLLLLL", 10),
}


# ------------------------------------------------------------------ parsing
def plain(t):
    t = re.sub(r"`([^`]*)`", r"\1", t)
    t = t.replace("\\*", "*")
    t = re.sub(r"\*+", "", t)
    return t.strip()


def split_row(line):
    cells, buf, esc = [], "", False
    s = line.strip()
    if s.startswith("|"):
        s = s[1:]
    if s.endswith("|"):
        s = s[:-1]
    for ch in s:
        if ch == "|" and not esc:
            cells.append(buf.strip())
            buf = ""
        else:
            buf += ch
    cells.append(buf.strip())
    return cells


def png_size(path):
    with open(path, "rb") as f:
        head = f.read(24)
    return struct.unpack(">II", head[16:24])


def is_group(r):
    filled = [c for c in r if c.strip()]
    return len(r) > 2 and len(filled) == 1 and filled[0].startswith("**")


def table_layout(key, rows):
    ncol = len(rows[0])
    if key in FIXED:
        w, al, size = FIXED[key]
        return w, al, size or 11
    size = 11 if ncol <= 4 else 10 if ncol <= 6 else 9 if ncol <= 8 else 8
    char = {11: 100, 10: 92, 9: 84, 8: 76}[size]
    body = [r for r in rows[1:] if not is_group(r)] or rows
    weights, aligns, mins = [], "", []
    for j in range(ncol):
        lens = [len(plain(r[j])) for r in body]
        words = [len(w) for r in rows for w in re.split(r"[\s/]+", plain(r[j])) if w]
        longest = min(max(words, default=2), 12)
        mins.append(max(longest * char + 320, 600))
        mx, avg = max(lens), sum(lens) / len(lens)
        weights.append(max(min(max(avg * 1.15, mx * 0.45), 60), 2.5))
        aligns += "C" if all(len(plain(r[j])) <= 5 for r in body) else "L"
    if sum(mins) > CONTENT_W:
        mins = [m * CONTENT_W * 0.9 / sum(mins) for m in mins]
    tot = sum(weights)
    widths = [CONTENT_W * w / tot for w in weights]
    for _ in range(8):
        small = [i for i in range(ncol) if widths[i] < mins[i] - 0.5]
        if not small:
            break
        extra = sum(mins[i] - widths[i] for i in small)
        for i in small:
            widths[i] = mins[i]
        big = [i for i in range(ncol) if i not in small and widths[i] > mins[i]]
        room = sum(widths[i] - mins[i] for i in big)
        for i in big:
            widths[i] -= extra * (widths[i] - mins[i]) / room
    widths = [int(round(w)) for w in widths]
    widths[-1] += CONTENT_W - sum(widths)
    return widths, aligns, size


def fig_size(path):
    """Lebar dan tinggi gambar (cm) pada halaman."""
    w, h = png_size(path)
    if "/screenshots/android/" in path:
        width = 6.0
    elif "/screenshots/web/" in path:
        width = CM_W
    else:
        width = CM_W
    height = width * h / w
    maxh = 19.5
    if height > maxh:
        width, height = maxh * w / h, maxh
    return round(width, 2), round(height, 2)


def parse_blocks(lines, kind):
    """Mengubah baris Markdown menjadi daftar blok."""
    blocks, i = [], 0
    last_caption = None
    while i < len(lines):
        line = lines[i]
        if line.strip() == "" or line.startswith("> ") or line.strip() == "---":
            i += 1
            continue
        if line.startswith("```"):
            j = i + 1
            buf = []
            while not lines[j].startswith("```"):
                buf.append(lines[j])
                j += 1
            blocks.append({"t": "code", "text": "\n".join(buf)})
            i = j + 1
            continue
        m = re.match(r"^(#{1,4}) (.*)$", line)
        if m:
            lvl = len(m.group(1))
            if lvl == 1:
                titles = [m.group(2).strip()]
                while i + 1 < len(lines) and lines[i + 1].startswith("# "):
                    i += 1
                    titles.append(lines[i][2:].strip())
                blocks.append({"t": "chapter", "lines": titles})
            else:
                blocks.append({"t": "h", "level": lvl, "text": m.group(2).strip()})
            i += 1
            continue
        m = re.match(r"^!\[(.*)\]\((.*)\)$", line)
        if m:
            path = os.path.join(ROOT, m.group(2))
            j = i + 1
            while lines[j].strip() == "":
                j += 1
            cap = re.match(r"^\*\*(Gambar (\d+\.\d+))(.*)\*\*$", lines[j])
            if not cap:
                raise SystemExit(f"Gambar tanpa keterangan: {line}")
            src = lines[j + 1] if j + 1 < len(lines) and lines[j + 1].startswith("Sumber:") else None
            if src:
                src = re.sub(r"\s*Berkas sumber:.*$", "", src).strip()
            w, h = fig_size(path)
            blocks.append({"t": "fig", "path": path, "key": cap.group(1), "caption": lines[j].strip()[2:-2],
                           "source": src, "w": w, "h": h})
            i = j + (2 if src else 1)
            continue
        cap = re.match(r"^\*\*(Tabel (\d+\.\d+))(.*)\*\*$", line)
        if cap:
            last_caption = (cap.group(1), line.strip()[2:-2])
            i += 1
            continue
        if line.strip().startswith("|"):
            rows = []
            while i < len(lines) and lines[i].strip().startswith("|"):
                if not re.match(r"^\s*\|[\s:\-|]+\|\s*$", lines[i]):
                    rows.append(split_row(lines[i]))
                i += 1
            if any(len(r) != len(rows[0]) for r in rows):
                raise SystemExit(f"Jumlah kolom tidak sama: {rows[0]}")
            key, caption = last_caption if last_caption else (None, None)
            j = i
            while j < len(lines) and lines[j].strip() == "":
                j += 1
            src = None
            if j < len(lines) and lines[j].startswith("Sumber:"):
                src = lines[j].strip()
                i = j + 1
            widths, aligns, size = table_layout(key, rows)
            identity = len(rows[0]) == 2 and [plain(c) for c in rows[0]] == ["Keterangan", "Isi"]
            sign = any("(tanda tangan)" in c or "(meterai" in c for r in rows for c in r)
            nchar = sum(len(plain(c)) for r in rows for c in r)
            blocks.append({"t": "table", "key": key, "caption": caption, "rows": rows, "source": src,
                           "widths": widths, "align": aligns, "size": size,
                           "keep": len(rows) <= 11 and nchar < 1100,
                           "style": "identity" if identity else "sign" if sign else "grid"})
            last_caption = None
            continue
        if re.match(r"^\d+\. ", line):
            items = []
            while i < len(lines) and re.match(r"^\d+\. ", lines[i]):
                items.append(re.sub(r"^\d+\. ", "", lines[i]).strip())
                i += 1
            blocks.append({"t": "ol", "items": items, "start": int(re.match(r"^(\d+)\.", line).group(1))})
            continue
        if line.startswith("- "):
            items = []
            while i < len(lines) and lines[i].startswith("- "):
                items.append(lines[i][2:].strip())
                i += 1
            blocks.append({"t": "ul", "items": items})
            continue
        text = line.strip()
        while (i + 1 < len(lines) and lines[i + 1].strip() != ""
               and not re.match(r"^(#|>|\||!\[|\d+\. |- |```|\*\*(Gambar|Tabel) )", lines[i + 1])):
            i += 1
            text += " " + lines[i].strip()
        if kind == "pustaka":
            blocks.append({"t": "ref", "text": text})
        else:
            sub = bool(re.match(r"^\*\*[^*].*\*\*$", text)) and text.count("**") == 2
            blocks.append({"t": "p", "text": text, "sub": sub})
        i += 1
    return blocks


def read(name):
    return open(os.path.join(ROOT, name), encoding="utf-8").read().split("\n")


def front_sections():
    lines = read("HALAMAN_AWAL.md")
    secs, cur = [], None
    for ln in lines[1:]:
        m = re.match(r"^## (.*)$", ln)
        if m:
            cur = {"title": m.group(1).strip(), "lines": []}
            secs.append(cur)
        elif cur is not None:
            cur["lines"].append(ln)
    for s in secs:
        s["blocks"] = parse_blocks(s["lines"], "front")
        del s["lines"]
    return secs


# ------------------------------------------------------------------ HTML
def inline(text, highlight=True):
    state = {"open": True}

    def quote(_):
        q = "\u201c" if state["open"] else "\u201d"
        state["open"] = not state["open"]
        return q

    out, buf = [], ""
    bold = italic = code = False
    i = 0
    while i < len(text):
        c = text[i]
        if c == "\\" and text[i + 1:i + 2] == "*":
            buf += "*"
            i += 2
            continue
        if c == "`":
            esc = html.escape(buf, quote=False)
            out.append(re.sub(r"([/_.])", r"\1<wbr>", esc) if code else esc)
            buf = ""
            code = not code
            out.append("<code>" if code else "</code>")
        elif not code and text.startswith("{sym:", i):
            j = text.index("}", i)
            out.append(html.escape(buf, quote=False))
            buf = ""
            out.append(f'<img class="sym" src="file://{ROOT}/diagram/png/simbol/sym_{text[i + 5:j]}.png">')
            i = j
        elif not code and c == "*" and text[i + 1:i + 2] == "*":
            out.append(html.escape(buf, quote=False))
            buf = ""
            bold = not bold
            out.append("<strong>" if bold else "</strong>")
            i += 1
        elif not code and c == "*":
            out.append(html.escape(buf, quote=False))
            buf = ""
            italic = not italic
            out.append("<em>" if italic else "</em>")
        elif not code and c == '"':
            buf += quote(None)
        elif not code and c == "[" and text.startswith("[MEMERLUKAN", i) and highlight:
            out.append(html.escape(buf, quote=False))
            buf = ""
            j = text.index("]", i)
            out.append("<mark>" + html.escape(text[i:j + 1], quote=False) + "</mark>")
            i = j
        else:
            buf += c
        i += 1
    out.append(html.escape(buf, quote=False))
    if bold or italic or code:
        print("PERINGATAN: penanda format tidak berpasangan:", text[:90])
    return "".join(out)


def table_html(b):
    w = b["widths"]
    tot = sum(w)
    cols = "".join(f'<col style="width:{x / tot * 100:.2f}%">' for x in w)
    rows = b["rows"]
    style = b["style"]
    if style == "identity":
        body = "".join(f"<tr><td>{inline(r[0])}</td><td class=c>:</td><td>{inline(r[1])}</td></tr>"
                       for r in rows[1:])
        return f'<table class="identity"><colgroup><col style="width:28%"><col style="width:3%">' \
               f'<col style="width:69%"></colgroup><tbody>{body}</tbody></table>'
    if style == "sign":
        body = "".join("<tr>" + "".join(
            f'<td class="{"ttd" if "(tanda tangan)" in c or "(meterai" in c else ""}">{inline(c)}</td>'
            for c in r) + "</tr>" for r in rows)
        return f'<table class="sign"><tbody>{body}</tbody></table>'
    head = "".join(f"<th>{inline(c)}</th>" for c in rows[0])
    body = "".join(
        (f'<tr class="grp"><td colspan="{len(r)}">{inline(next(c for c in r if c.strip()))}</td></tr>'
         if is_group(r) else
         "<tr>" + "".join(f'<td{" class=c" if b["align"][j] == "C" else ""}>{inline(c)}</td>'
                          for j, c in enumerate(r)) + "</tr>")
        for r in rows[1:])
    cls = ' class="keep"' if b["keep"] else ""
    return f'<table{cls} style="font-size:{b["size"]}pt"><colgroup>{cols}</colgroup>' \
           f"<thead><tr>{head}</tr></thead><tbody>{body}</tbody></table>"


def blocks_html(blocks, kind):
    out = []
    first_lamp = True
    for b in blocks:
        t = b["t"]
        if t == "chapter":
            out.append("<h1>" + "<br>".join(html.escape(x) for x in b["lines"]) + "</h1>")
        elif t == "h":
            cls = ""
            if kind == "lampiran" and b["level"] == 2:
                cls = ' class="lamp"' + ("" if first_lamp else ' style="break-before:page"')
                first_lamp = False
            out.append(f'<h{b["level"]}{cls}>{inline(b["text"])}</h{b["level"]}>')
        elif t == "p":
            cls = ' class="sub"' if b["sub"] else ""
            out.append(f"<p{cls}>{inline(b['text'])}</p>")
        elif t == "ref":
            out.append(f'<p class="ref">{inline(b["text"])}</p>')
        elif t in ("ol", "ul"):
            tag = t
            start = f' start="{b["start"]}"' if t == "ol" and b.get("start", 1) != 1 else ""
            out.append(f"<{tag}{start}>" + "".join(f"<li>{inline(x)}</li>" for x in b["items"]) + f"</{tag}>")
        elif t == "code":
            out.append(f'<pre class="kode">{html.escape(b["text"])}</pre>')
        elif t == "fig":
            src = f'<p class="sumber">{inline(b["source"])}</p>' if b["source"] else ""
            out.append(f'<div class="fig"><p class="gambar"><img src="file://{b["path"]}" '
                       f'style="width:{b["w"]}cm;height:{b["h"]}cm"></p>'
                       f'<p class="caption">{inline(b["caption"])}</p>{src}</div>')
        elif t == "table":
            cap = f'<p class="caption tabel">{inline(b["caption"])}</p>' if b["caption"] else ""
            src = f'<p class="sumber-tabel">{inline(b["source"])}</p>' if b["source"] else ""
            keep = " keep" if b["keep"] else ""
            out.append(f'<div class="tbl{keep}">{cap}{table_html(b)}{src}</div>')
        elif t == "toc":
            out.append(toc_html(b["entries"]))
        elif t == "list":
            out.append(list_html(b))
    return "\n".join(out)


def toc_html(entries):
    rows = []
    for e in entries:
        rows.append(f'<div class="toc l{e["level"]}"><span class="tt">{inline(e["text"], False)}</span>'
                    f'<span class="dots"></span><span class="pg">{e["page"]}</span></div>')
    return "\n".join(rows)


def list_html(b):
    rows = "".join(f'<tr><td>{inline(r[0])}</td><td>{inline(r[1], False)}</td><td class=c>{r[2]}</td></tr>'
                   for r in b["rows"])
    w = b.get("w", (20, 68, 12))
    return (f'<table class="daftar"><colgroup><col style="width:{w[0]}%"><col style="width:{w[1]}%">'
            f'<col style="width:{w[2]}%"></colgroup><thead><tr><th>{b["head"][0]}</th><th>{b["head"][1]}</th>'
            f'<th>{b["head"][2]}</th></tr></thead><tbody>{rows}</tbody></table>')


BASE_CSS = """
html { font: 12pt/1.5 "Times New Roman", serif; color: #000; }
body { margin: 0; orphans: 2; widows: 2; }
p { margin: 0; text-align: justify; text-indent: 1.25cm; }
p.sub { text-indent: 0; margin-top: 6pt; break-after: avoid; }
h1, h2, h3, h4 { font-size: 12pt; font-weight: bold; line-height: 1.5; margin: 12pt 0 6pt;
                 break-after: avoid; break-inside: avoid; }
h1 { font-size: 14pt; text-align: center; margin: 0 0 24pt; }
h2.lamp { margin-top: 0; }
em { font-style: italic; }
strong { font-weight: bold; }
code { font-family: "Courier New", monospace; font-size: 0.92em; }
mark { background: #fff200; }
ol, ul { margin: 0; padding-left: 1cm; text-align: justify; }
li { margin: 0; }
p.caption { text-align: center; text-indent: 0; line-height: 1.15; margin: 6pt 0 3pt; }
p.caption.tabel { break-after: avoid; margin-top: 10pt; }
div.fig { break-inside: avoid; margin: 8pt 0 10pt; }
p.gambar { text-align: center; text-indent: 0; margin: 0; line-height: 1; }
p.gambar img { object-fit: contain; }
p.sumber { text-align: center; text-indent: 0; font-size: 10pt; line-height: 1.15; margin: 0; }
div.tbl { margin: 0 0 12pt; }
div.tbl.keep { break-inside: avoid; }
table { width: 100%; border-collapse: collapse; table-layout: fixed; font-size: 11pt; line-height: 1.15; }
th, td { border: 0.5pt solid #000; padding: 2pt 4pt; vertical-align: middle; text-align: left;
         overflow-wrap: anywhere; }
th { background: #d9d9d9; text-align: center; font-weight: bold; }
td.c { text-align: center; }
tr.grp td { background: #f0f0f0; }
tr { break-inside: avoid; }
thead { display: table-header-group; }
p.sumber-tabel { text-indent: 0; font-size: 10pt; line-height: 1.15; margin: 3pt 0 0; break-before: avoid; }
pre.kode { font: 8.5pt/1.2 "Courier New", monospace; background: #f4f4f4; border: 0.5pt solid #999;
           padding: 5pt 6pt; margin: 4pt 0 12pt; white-space: pre-wrap; overflow-wrap: anywhere; }
p.ref { text-indent: -1.25cm; padding-left: 1.25cm; text-align: left; line-height: 1.15; margin: 0 0 11pt;
        overflow-wrap: anywhere; }
table.identity, table.identity td, table.sign, table.sign td { border: none; }
table.identity { margin: 6pt 0 12pt; font-size: 12pt; line-height: 1.4; }
table.identity td { vertical-align: top; padding: 1pt 2pt; }
table.sign { margin: 12pt 0; font-size: 12pt; }
table.sign td { text-align: center; padding: 2pt; }
table.sign td.ttd { height: 2.4cm; vertical-align: middle; color: #666; }
img.sym { height: 0.85cm; vertical-align: middle; }
div.toc { display: flex; align-items: baseline; line-height: 1.5; text-indent: 0; }
div.toc .tt { flex: 0 1 auto; }
div.toc .dots { flex: 1 1 auto; border-bottom: 1pt dotted #000; margin: 0 4pt; min-width: 1cm;
                transform: translateY(-3pt); }
div.toc .pg { flex: 0 0 auto; min-width: 0.9cm; text-align: right; }
div.toc.l1 { font-weight: bold; margin-top: 6pt; }
div.toc.l2 { padding-left: 0.8cm; }
div.toc.l3 { padding-left: 1.8cm; }
div.toc.l4 { padding-left: 2.9cm; }
table.daftar { font-size: 11pt; margin-bottom: 12pt; }
table.daftar td:first-child { white-space: nowrap; }
section.front { break-after: page; }
section.front:last-child { break-after: auto; }
.cover { text-align: center; }
.cover p { text-align: center; text-indent: 0; margin: 0 0 18pt; }
.cover .judul { font-size: 14pt; font-weight: bold; margin: 1cm 0 1.2cm; line-height: 1.4; }
.cover .logo { display: inline-block; border: 1pt dashed #999; padding: 1.2cm 0.6cm; margin: 0.6cm 0; }
"""


def page_css(mode, start):
    if mode == "chapter":
        return f"""
@page {{ size: A4; margin: 4cm 3cm 3cm 4cm;
  @top-right {{ content: counter(page); font: 12pt "Times New Roman", serif; vertical-align: top; padding-top: 2cm; }} }}
@page :first {{ counter-set: page {start};
  @top-right {{ content: none; }}
  @bottom-center {{ content: counter(page); font: 12pt "Times New Roman", serif; vertical-align: bottom;
                    padding-bottom: 1.5cm; }} }}
"""
    if mode == "roman":
        return f"""
@page {{ size: A4; margin: 4cm 3cm 3cm 4cm;
  @bottom-center {{ content: counter(page, lower-roman); font: 12pt "Times New Roman", serif;
                    vertical-align: bottom; padding-bottom: 1.5cm; }} }}
@page :first {{ counter-set: page {start}; }}
"""
    return "@page { size: A4; margin: 4cm 3cm 3cm 4cm; }"


def write_html(name, body, mode, start, title):
    doc = (f'<!DOCTYPE html><html lang="id"><head><meta charset="utf-8"><title>{html.escape(title)}</title>'
           f'<meta name="author" content="Santani"><style>{page_css(mode, start)}{BASE_CSS}</style></head>'
           f"<body>{body}</body></html>")
    p = os.path.join(WORK, name + ".html")
    open(p, "w", encoding="utf-8").write(doc)
    return p


def to_pdf(html_path, pdf_path):
    subprocess.run([CHROME, "--headless", "--no-pdf-header-footer", "--disable-gpu",
                    f"--print-to-pdf={pdf_path}", "file://" + html_path],
                   check=True, capture_output=True)
    return pdf_pages(pdf_path)


def pdf_pages(pdf_path):
    out = subprocess.run(["pdfinfo", pdf_path], capture_output=True, text=True).stdout
    return int(re.search(r"Pages:\s+(\d+)", out).group(1))


def page_texts(pdf_path):
    txt = subprocess.run(["pdftotext", "-enc", "UTF-8", pdf_path, "-"], capture_output=True, text=True).stdout
    pages = txt.split("\f")
    return [re.sub(r"\s+", " ", p) for p in pages]


def norm(t):
    return re.sub(r"\s+", " ", plain(t).replace("\u201c", '"').replace("\u201d", '"')).strip()


def find_page(texts, needle, start_idx=0):
    n = norm(needle)
    for cut in (60, 40, 25, 14):
        probe = n[:cut]
        for k in range(start_idx, len(texts)):
            if probe in texts[k].replace("\u201c", '"').replace("\u201d", '"'):
                return k
    return None


def roman(n):
    vals = [(10, "x"), (9, "ix"), (5, "v"), (4, "iv"), (1, "i")]
    out = ""
    for v, s in vals:
        while n >= v:
            out += s
            n -= v
    return out


# ------------------------------------------------------------------ bangun
parts = []
for key, fname, out in CHAPTERS:
    parts.append({"id": key, "kind": "chapter", "file": out, "blocks": parse_blocks(read(fname), "chapter")})
parts.append({"id": "pustaka", "kind": "pustaka", "file": "DAFTAR_PUSTAKA",
              "blocks": parse_blocks(read("DAFTAR_PUSTAKA.md"), "pustaka")})
parts.append({"id": "lampiran", "kind": "lampiran", "file": "LAMPIRAN",
              "blocks": parse_blocks(read("LAMPIRAN.md"), "lampiran")})

# 1. bab, daftar pustaka, dan lampiran: nomor halaman berlanjut mulai 1
start = 1
for p in parts:
    title = " ".join(p["blocks"][0]["lines"]) if p["blocks"][0]["t"] == "chapter" else p["file"]
    p["title"] = title
    h = write_html(p["id"], blocks_html(p["blocks"], p["kind"]), "chapter", start, title)
    pdf = os.path.join(PDF_OUT, p["file"] + ".pdf")
    n = to_pdf(h, pdf)
    p.update({"start": start, "pages": n, "pdf": pdf})
    texts = page_texts(pdf)
    # nomor halaman setiap judul, gambar, dan tabel
    k = 0
    for b in p["blocks"]:
        needle = None
        if b["t"] == "h":
            needle = b["text"]
        elif b["t"] == "fig":
            needle = b["caption"]
        elif b["t"] == "table" and b["caption"]:
            needle = b["caption"]
        elif b["t"] == "chapter":
            b["page"] = start
            continue
        if needle:
            found = find_page(texts, needle, k)
            if found is None:
                print("TIDAK DITEMUKAN di PDF:", p["id"], needle[:70])
                found = k
            k = found
            b["page"] = start + found
    print(f"{p['file']}: halaman {start}–{start + n - 1} ({n} halaman)")
    start += n

# 2. daftar isi, gambar, tabel, lampiran
figs = [(b["key"], b["caption"], b["page"]) for p in parts for b in p["blocks"] if b["t"] == "fig"]
tabs = [(b["key"], b["caption"], b["page"]) for p in parts for b in p["blocks"] if b["t"] == "table" and b["key"]]
lamps = [(b["text"], b["page"]) for b in parts[-1]["blocks"] if b["t"] == "h" and b["level"] == 2]


def split_caption(key, cap):
    rest = plain(cap)[len(key):].strip()
    return key, rest


front = front_sections()
by_title = {s["title"]: s for s in front}
# urutan halaman awal bernomor romawi
roman_titles = ["ABSTRAK", "*ABSTRACT*", "KATA PENGANTAR", "DAFTAR ISI", "DAFTAR GAMBAR", "DAFTAR TABEL",
                "DAFTAR SIMBOL", "DAFTAR LAMPIRAN"]
by_title["DAFTAR ISI"] = {"title": "DAFTAR ISI", "blocks": []}
by_title["DAFTAR GAMBAR"] = {"title": "DAFTAR GAMBAR", "blocks": [
    {"t": "list", "head": ("Nomor", "Judul Gambar", "Halaman"), "w": (19, 69, 12),
     "rows": [(k, t, pg) for k, c, pg in figs for (k, t) in [split_caption(k, c)]]}]}
by_title["DAFTAR TABEL"] = {"title": "DAFTAR TABEL", "blocks": [
    {"t": "list", "head": ("Nomor", "Judul Tabel", "Halaman"), "w": (16, 72, 12),
     "rows": [(k, t, pg) for k, c, pg in tabs for (k, t) in [split_caption(k, c)]]}]}
by_title["DAFTAR LAMPIRAN"] = {"title": "DAFTAR LAMPIRAN", "blocks": [
    {"t": "list", "head": ("Lampiran", "Judul", "Halaman"), "w": (16, 70, 14),
     "rows": [(re.match(r"(Lampiran \d+)\.", t).group(1), re.sub(r"^Lampiran \d+\.\s*", "", t), pg)
              for t, pg in lamps]}]}
unnumbered = ["SAMPUL", "LEMBAR PENGESAHAN SKRIPSI", "LEMBAR PERSETUJUAN PEMBIMBING", "LEMBAR PERSETUJUAN PENGUJI",
              "LEMBAR KEASLIAN SKRIPSI"]


def toc_entries(front_pages):
    e = []
    for t in roman_titles:
        if t in ("DAFTAR ISI",) or t in front_pages:
            e.append({"level": 1, "text": t, "page": front_pages.get(t, "")})
    for p in parts:
        for b in p["blocks"]:
            if b["t"] == "chapter":
                e.append({"level": 1, "text": " ".join(b["lines"]), "page": b["page"]})
            elif b["t"] == "h" and (b["level"] <= 3 if p["kind"] == "chapter" else b["level"] == 2):
                lvl = b["level"] if p["kind"] == "chapter" else 2
                e.append({"level": lvl, "text": b["text"], "page": b["page"]})
    return e


def front_html(sec, cover=False):
    if cover:
        out = ['<section class="front cover">']
        for b in sec["blocks"]:
            txt = b["text"]
            if "logo institusi" in txt:
                out.append(f'<p><span class="logo">{inline(txt)}</span></p>')
            elif txt.startswith("**RANCANG"):
                out.append(f'<p class="judul">{inline(txt)}</p>')
            else:
                out.append(f"<p>{inline(txt)}</p>")
        out.append("</section>")
        return "\n".join(out)
    title = sec["title"]
    return f'<section class="front"><h1>{inline(title)}</h1>{blocks_html(sec["blocks"], "front")}</section>'


# halaman tanpa nomor
body = "\n".join(front_html(by_title[t], cover=(t == "SAMPUL")) for t in unnumbered)
h = write_html("awal_tanpa_nomor", body, "none", 1, "Halaman awal")
pdf_awal0 = os.path.join(WORK, "awal_tanpa_nomor.pdf")
to_pdf(h, pdf_awal0)

front_pages = {}
for it in range(3):
    by_title["DAFTAR ISI"]["blocks"] = [{"t": "toc", "entries": toc_entries(front_pages)}]
    body = "\n".join(front_html(by_title[t]) for t in roman_titles)
    h = write_html("awal_romawi", body, "roman", 1, "Halaman awal")
    pdf_awal1 = os.path.join(WORK, "awal_romawi.pdf")
    n_front = to_pdf(h, pdf_awal1)
    texts = page_texts(pdf_awal1)
    newp, k = {}, 0
    for t in roman_titles:
        f = next(i for i in range(k, len(texts)) if texts[i].strip().startswith(plain(t)))
        k = f
        newp[t] = roman(f + 1)
    print("halaman awal:", newp, n_front, "halaman")
    if newp == front_pages:
        break
    front_pages = newp

# 3. gabungkan
from pypdf import PdfWriter  # noqa: E402

wr = PdfWriter()
for f in [pdf_awal0, pdf_awal1] + [p["pdf"] for p in parts]:
    wr.append(f)
wr.add_metadata({"/Title": "Rancang Bangun Sistem Psikotes Berbasis Web dan Android dengan Penilaian Otomatis "
                           "Menggunakan Framework Laravel dan Flutter pada Talenta Muda", "/Author": "Santani"})
full = os.path.join(FINAL, "SKRIPSI_LENGKAP.pdf")
with open(full, "wb") as fh:
    wr.write(fh)
print("OK", full, pdf_pages(full), "halaman")

# 4. AST untuk Word
ast = {"root": ROOT, "parts": parts, "front": [by_title[t] for t in unnumbered + roman_titles],
       "unnumbered": unnumbered, "roman": roman_titles, "front_pages": front_pages,
       "figs": figs, "tabs": tabs, "lamps": lamps}
json.dump(ast, open(os.path.join(WORK, "ast.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("OK ast.json")
