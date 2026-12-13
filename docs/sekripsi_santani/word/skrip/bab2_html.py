"""Membuat HTML siap cetak (PDF) dari BAB_II_LANDASAN_TEORI.md.

Format sama dengan build_bab2.js: A4, margin 4-4-3-3 cm, Times New Roman 12 pt,
spasi 1,5, nomor halaman di bawah tengah pada halaman pertama dan di kanan atas
pada halaman berikutnya. Nomor halaman pertama bawaan 9 (melanjutkan BAB I).
Catatan penyusunan (baris "> ") tidak dimuat. Baris "Sumber:" sesudah tabel
dicetak sebagai keterangan sumber tabel.

Pemakaian: python3 bab2_html.py <markdown> <output.html> [--mulai N]
Lalu cetak ke PDF dengan Chrome (lihat word/README.md).
"""
import html
import re
import sys

md_path, out_path = sys.argv[1:3]
flags = sys.argv[3:]
START = int(flags[flags.index("--mulai") + 1]) if "--mulai" in flags else 9
if START < 1:
    raise SystemExit("Nilai --mulai tidak valid")
md = open(md_path, encoding="utf-8").read().split("\n")

# Lebar kolom (DXA), perataan kolom isi, dan ukuran huruf sama dengan build_bab2.js.
TABLES = {
# "utuh": tabel pendek tidak dipotong ke halaman berikutnya.
    "Tabel 2.1": {"widths": [1350, 1900, 4687], "align": "CLL", "utuh": True},
    "Tabel 2.2": {"widths": [2150, 2650, 1550, 1587], "align": "LLCC", "utuh": True},
    "Tabel 2.3": {"widths": [2350, 3787, 1800], "align": "LLL", "utuh": True},
    "Tabel 2.4": {"widths": [550, 1850, 3037, 2500], "align": "CLLL", "utuh": True},
    "Tabel 2.5": {"widths": [450, 1300, 1850, 1250, 1400, 1687], "align": "CLLLLL", "size": 10},
}


def inline(text):
    """**tebal**, *miring*, `kode`, kutip tipografis, [placeholder] disorot."""
    state = {"open": True}

    def quote(_):
        q = "\u201c" if state["open"] else "\u201d"
        state["open"] = not state["open"]
        return q

    text = re.sub('"', quote, text)
    out, buf = [], ""
    bold = italic = code = False
    bracket = 0

    def flush():
        nonlocal buf
        if buf:
            out.append(html.escape(buf, quote=False))
            buf = ""

    def toggle(tag, on):
        flush()
        out.append(f"<{tag}>" if on else f"</{tag}>")

    i = 0
    while i < len(text):
        c = text[i]
        if c == "`":
            code = not code
            toggle("code", code)
        elif not code and c == "*" and text[i + 1:i + 2] == "*":
            bold = not bold
            toggle("strong", bold)
            i += 1
        elif not code and c == "*":
            italic = not italic
            toggle("em", italic)
        elif not code and c == "[":
            flush()
            bracket += 1
            out.append("<mark>[")
        elif not code and c == "]" and bracket > 0:
            flush()
            bracket -= 1
            out.append("]</mark>")
        else:
            buf += c
        i += 1
    flush()
    return "".join(out)


def split_row(line):
    return [c.strip() for c in line.strip().strip("|").split("|")]


body = []
i = 0
chapter_done = False
last_table_caption = None
list_open = False


def close_list():
    global list_open
    if list_open:
        body.append("</ol>")
        list_open = False


while i < len(md):
    line = md[i]
    if line.strip() == "":
        close_list()
        i += 1
        continue

    if line.startswith("> "):  # catatan penyusunan: tidak dicetak
        i += 1
        continue

    if not chapter_done and line.startswith("# "):
        t1 = line[2:].strip()
        t2 = md[i + 1][2:].strip() if md[i + 1].startswith("# ") else ""
        i += 2 if t2 else 1
        body.append(f'<h1>{html.escape(t1)}<br>{html.escape(t2)}</h1>')
        chapter_done = True
        continue

    h = re.match(r"^(#{2,4}) (.*)$", line)
    if h:
        close_list()
        lvl = len(h.group(1))
        body.append(f"<h{lvl}>{inline(h.group(2))}</h{lvl}>")
        i += 1
        continue

    if re.match(r"^!\[(.*)\]\((.*)\)$", line):
        raise SystemExit(f"Gambar tidak didukung skrip BAB II, baris {i + 1}")

    cap = re.match(r"^\*\*(Gambar|Tabel) (\d+\.\d+)(.*)\*\*$", line)
    if cap:
        close_list()
        if cap.group(1) == "Tabel":
            last_table_caption = f"Tabel {cap.group(2)}"
            body.append(f'<p class="caption tabel">{inline(line)}</p>')
            i += 1
            continue
        body.append(f'<p class="caption">{inline(line)}</p>')
        i += 1
        if i < len(md) and md[i].startswith("Sumber:"):
            src = re.sub(r"\s*Berkas sumber:.*$", "", md[i]).strip()
            body.append(f'<p class="sumber">{inline(src)}</p>')
            i += 1
        continue

    if line.strip().startswith("|"):
        rows = []
        while i < len(md) and md[i].strip().startswith("|"):
            if not re.match(r"^\s*\|[\s:\-|]+\|\s*$", md[i]):
                rows.append(split_row(md[i]))
            i += 1
        spec = TABLES.get(last_table_caption)
        if not spec or len(spec["widths"]) != len(rows[0]) or any(len(r) != len(rows[0]) for r in rows):
            raise SystemExit(f"Lebar kolom tidak cocok: {last_table_caption}")
        widths, align = spec["widths"], spec["align"]
        total = sum(widths)
        cols = "".join(f'<col style="width:{w / total * 100:.2f}%">' for w in widths)
        head = "".join(f"<th>{inline(c)}</th>" for c in rows[0])
        rows_html = "".join(
            "<tr>" + "".join(
                f'<td{" class=c" if align[ci] == "C" else ""}>{inline(c)}</td>'
                for ci, c in enumerate(r)) + "</tr>" for r in rows[1:])
        size = f' style="font-size:{spec["size"]}pt"' if "size" in spec else ""
        cls = ' class="utuh"' if spec.get("utuh") else ""
        body.append(f"<table{cls}{size}><colgroup>{cols}</colgroup><thead><tr>{head}</tr></thead>"
                    f"<tbody>{rows_html}</tbody></table>")
        # baris "Sumber:" sesudah tabel -> keterangan sumber tabel
        j = i
        while j < len(md) and md[j].strip() == "":
            j += 1
        if j < len(md) and md[j].startswith("Sumber:"):
            # tabel dan sumbernya dibungkus agar tidak terpisah halaman
            tbl = body.pop().replace("<table", "<table data-sumber", 1)
            blok = ' class="utuh"' if spec.get("utuh") else ""
            body.append(f'<div{blok}>{tbl}<p class="sumber-tabel">{inline(md[j].strip())}</p></div>')
            i = j + 1
        last_table_caption = None
        continue

    li = re.match(r"^\d+\. (.*)$", line)
    if li:
        if not list_open:
            body.append("<ol>")
            list_open = True
        body.append(f"<li>{inline(li.group(1))}</li>")
        i += 1
        continue

    text = line
    while (i + 1 < len(md) and md[i + 1].strip() != ""
           and not re.match(r"^(#|>|\||!\[|\d+\. |\*\*(Gambar|Tabel) )", md[i + 1])):
        text += " " + md[i + 1]
        i += 1
    close_list()
    body.append(f"<p>{inline(text)}</p>")
    i += 1

close_list()

CSS = """
@page {
  size: A4;
  margin: 4cm 3cm 3cm 4cm;
  @top-right { content: counter(page); font: 12pt "Times New Roman", serif;
               vertical-align: top; padding-top: 2cm; }
}
@page :first {
  counter-set: page __START__;
  @top-right { content: none; }
  @bottom-center { content: counter(page); font: 12pt "Times New Roman", serif;
                   vertical-align: bottom; padding-bottom: 1.5cm; }
}
html { font: 12pt/1.5 "Times New Roman", serif; color: #000; }
body { margin: 0; orphans: 2; widows: 2; }
p { margin: 0; text-align: justify; text-indent: 1.25cm; }
h1, h2, h3, h4 { font-size: 12pt; font-weight: bold; line-height: 1.5;
                 margin: 12pt 0 6pt; break-after: avoid; break-inside: avoid; }
h1 { font-size: 14pt; text-align: center; margin: 0 0 24pt; }
em { font-style: italic; }
strong { font-weight: bold; }
code { font-family: "Courier New", monospace; font-size: 1em; }
mark { background: yellow; }
ol { margin: 0; padding-left: 1cm; text-align: justify; }
ol li { padding-left: 0; }
p.caption { text-align: center; text-indent: 0; line-height: 1.15;
            margin: 6pt 0 3pt; }
p.caption.tabel { break-after: avoid; }
p.gambar { text-align: center; text-indent: 0; margin: 6pt 0 3pt;
           break-after: avoid; line-height: 1; }
p.gambar img { width: 13.9cm; }
p.sumber { text-align: center; text-indent: 0; font-size: 10pt;
           line-height: 1.15; margin: 0 0 12pt; }
table { width: 100%; border-collapse: collapse; table-layout: fixed;
        margin: 0 0 18pt; font-size: 11pt; line-height: 1.15; }
th, td { border: 0.5pt solid #000; padding: 2pt 4.5pt; vertical-align: middle;
         text-align: left; overflow-wrap: break-word; }
th { background: #d9d9d9; text-align: center; font-weight: bold; }
td.c { text-align: center; }
table[data-sumber] { margin-bottom: 3pt; }
table.utuh, div.utuh { break-inside: avoid; }
p.sumber-tabel { text-indent: 0; font-size: 10pt; line-height: 1.15; margin: 0 0 12pt;
                 break-before: avoid; }
tr { break-inside: avoid; }
"""

doc = f"""<!DOCTYPE html>
<html lang="id"><head><meta charset="utf-8">
<title>BAB II LANDASAN TEORI</title>
<meta name="author" content="Santani">
<style>{CSS.replace("__START__", str(START))}</style></head>
<body>
{chr(10).join(body)}
</body></html>
"""
open(out_path, "w", encoding="utf-8").write(doc)
print("OK", out_path)
