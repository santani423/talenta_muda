// Membuat semua berkas Word skripsi dari ast.json (keluaran skripsi_build.py).
// Pemakaian: node build_docx.js <ast.json> <folder_final> <folder_word>
// Format sama dengan PDF: A4, margin 4-4-3-3 cm, Times New Roman 12 pt, spasi 1,5; nomor halaman bab di
// bawah tengah pada halaman pertama dan di kanan atas pada halaman berikutnya; halaman awal romawi.
const fs = require("fs");
const path = require("path");
const {
  Document, Packer, Paragraph, TextRun, ImageRun, Table, TableRow, TableCell, AlignmentType, HeadingLevel,
  WidthType, BorderStyle, ShadingType, LevelFormat, Header, Footer, PageNumber, NumberFormat, VerticalAlign,
  TableOfContents, StyleLevel, TabStopType, TabStopPosition, LeaderType,
} = require("docx");

const [astPath, finalDir, wordDir] = process.argv.slice(2);
const ast = JSON.parse(fs.readFileSync(astPath, "utf8"));
const ROOT = ast.root;
const FONT = "Times New Roman";
const CM = 567;
const PAGE_W = 11906, PAGE_H = 16838;
const M = { top: 4 * CM, left: 4 * CM, bottom: 3 * CM, right: 3 * CM };
const CONTENT_W = PAGE_W - M.left - M.right; // 7937
const LANG = { value: "id-ID" };
const PX_PER_CM = 96 / 2.54;

// ---------------------------------------------------------------- inline
function runs(text, base = {}) {
  const out = [];
  let open = true;
  let bold = !!base.bold, italics = !!base.italics, code = false;
  let buf = "";
  const size = base.size;
  const flush = (hl) => {
    if (!buf) return;
    const o = { text: buf, font: code ? "Courier New" : FONT };
    if (bold) o.bold = true;
    if (italics) o.italics = true;
    if (size) o.size = code ? Math.max(size - 2, 14) : size;
    else if (code) o.size = 22;
    if (hl) o.highlight = "yellow";
    if (base.color) o.color = base.color;
    out.push(new TextRun(o));
    buf = "";
  };
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (c === "\\" && text[i + 1] === "*") { buf += "*"; i++; continue; }
    if (c === "`") { flush(); code = !code; continue; }
    if (!code && text.startsWith("{sym:", i)) {
      flush();
      const j = text.indexOf("}", i);
      const name = text.slice(i + 5, j);
      const img = fs.readFileSync(path.join(ROOT, "diagram/png/simbol", `sym_${name}.png`));
      out.push(new ImageRun({ type: "png", data: img, transformation: { width: 57, height: 32 } }));
      i = j; continue;
    }
    if (!code && c === "*" && text[i + 1] === "*") { flush(); bold = !bold; i++; continue; }
    if (!code && c === "*") { flush(); italics = !italics; continue; }
    if (!code && c === '"') { buf += open ? "“" : "”"; open = !open; continue; }
    if (!code && c === "[" && text.startsWith("[MEMERLUKAN", i)) {
      flush();
      const j = text.indexOf("]", i);
      buf = text.slice(i, j + 1);
      flush(true);
      i = j; continue;
    }
    buf += c;
  }
  flush();
  return out;
}
const plain = (t) => t.replace(/`([^`]*)`/g, "$1").replace(/\\\*/g, "*").replace(/\*+/g, "").trim();

// ---------------------------------------------------------------- blok
const LINE15 = { line: 360, before: 0, after: 0 };
const border = { style: BorderStyle.SINGLE, size: 4, color: "000000" };
const borders = { top: border, bottom: border, left: border, right: border };
const none = { style: BorderStyle.NONE, size: 0, color: "FFFFFF" };
const noBorders = { top: none, bottom: none, left: none, right: none };

let numberingConfigs = new Map(); // start -> reference
let listInstance = 0;
function numRef(kind, start) {
  const key = `${kind}_${start}`;
  if (!numberingConfigs.has(key)) {
    numberingConfigs.set(key, {
      reference: key,
      levels: [{
        level: 0,
        format: kind === "ol" ? LevelFormat.DECIMAL : LevelFormat.BULLET,
        text: kind === "ol" ? "%1." : "•",
        start,
        alignment: AlignmentType.LEFT,
        style: { paragraph: { indent: { left: 567, hanging: 425 } } },
      }],
    });
  }
  return key;
}

function cellPara(text, opts) {
  return new Paragraph({
    keepNext: !!opts.keepNext,
    children: runs(text, { bold: opts.header, size: opts.size }),
    alignment: opts.header || opts.align === "C" ? AlignmentType.CENTER : AlignmentType.LEFT,
    spacing: { line: 240, before: 30, after: 30 },
  });
}

const isGroup = (r) => { const f = r.filter((c) => c.trim()); return r.length > 2 && f.length === 1 && f[0].startsWith("**"); };
function gridTable(b) {
  const rows = b.rows;
  const size = b.size * 2;
  return new Table({
    width: { size: CONTENT_W, type: WidthType.DXA },
    columnWidths: b.widths,
    rows: rows.map((r, ri) => isGroup(r) && ri > 0 ? new TableRow({
      cantSplit: true,
      children: [new TableCell({
        borders, columnSpan: r.length, width: { size: CONTENT_W, type: WidthType.DXA },
        shading: { fill: "F0F0F0", type: ShadingType.CLEAR, color: "auto" },
        margins: { top: 30, bottom: 30, left: 80, right: 80 },
        children: [cellPara(r.find((c) => c.trim()), { size, keepNext: true })],
      })],
    }) : new TableRow({
      tableHeader: ri === 0,
      cantSplit: true,
      children: r.map((t, ci) => new TableCell({
        borders,
        width: { size: b.widths[ci], type: WidthType.DXA },
        shading: ri === 0 ? { fill: "D9D9D9", type: ShadingType.CLEAR, color: "auto" } : undefined,
        verticalAlign: VerticalAlign.CENTER,
        margins: { top: 30, bottom: 30, left: 80, right: 80 },
        children: [cellPara(t, {
          header: ri === 0, size, align: b.align[ci],
          keepNext: (b.keep && ri < rows.length - 1) || (b.source && ri === rows.length - 1),
        })],
      })),
    })),
  });
}

function identityTable(b) {
  const w = [Math.round(CONTENT_W * 0.28), Math.round(CONTENT_W * 0.03)];
  w.push(CONTENT_W - w[0] - w[1]);
  return new Table({
    width: { size: CONTENT_W, type: WidthType.DXA },
    columnWidths: w,
    rows: b.rows.slice(1).map((r) => new TableRow({
      children: [r[0], ":", r[1]].map((t, ci) => new TableCell({
        borders: noBorders, width: { size: w[ci], type: WidthType.DXA },
        children: [new Paragraph({ children: runs(t), spacing: { line: 300, before: 20, after: 20 } })],
      })),
    })),
  });
}

function signTable(b) {
  const n = b.rows[0].length;
  const w = Array(n).fill(Math.floor(CONTENT_W / n));
  w[n - 1] += CONTENT_W - w.reduce((a, x) => a + x, 0);
  return new Table({
    width: { size: CONTENT_W, type: WidthType.DXA },
    columnWidths: w,
    rows: b.rows.map((r) => new TableRow({
      children: r.map((t, ci) => {
        const ttd = /\(tanda tangan\)|\(meterai/.test(t);
        return new TableCell({
          borders: noBorders, width: { size: w[ci], type: WidthType.DXA },
          children: [new Paragraph({
            alignment: AlignmentType.CENTER,
            children: runs(t, ttd ? { color: "666666" } : {}),
            spacing: ttd ? { before: 600, after: 600 } : { before: 40, after: 40 },
          })],
        });
      }),
    })),
  });
}

function figure(b) {
  const img = fs.readFileSync(b.path);
  const out = [new Paragraph({
    alignment: AlignmentType.CENTER, keepNext: true, spacing: { before: 120, after: 0 },
    children: [new ImageRun({
      type: "png", data: img,
      transformation: { width: Math.round(b.w * PX_PER_CM), height: Math.round(b.h * PX_PER_CM) },
    })],
  }), new Paragraph({ style: "CaptionGambar", keepNext: !!b.source, children: runs(b.caption) })];
  if (b.source) out.push(new Paragraph({ style: "SumberGambar", children: runs(b.source) }));
  return out;
}

function listTable(head, rows, pct) {
  const w = pct.map((p) => Math.round(CONTENT_W * p / 100));
  w[2] = CONTENT_W - w[0] - w[1];
  const all = [head, ...rows.map((r) => [r[0], r[1], String(r[2])])];
  return new Table({
    width: { size: CONTENT_W, type: WidthType.DXA },
    columnWidths: w,
    rows: all.map((r, ri) => new TableRow({
      tableHeader: ri === 0, cantSplit: true,
      children: r.map((t, ci) => new TableCell({
        borders, width: { size: w[ci], type: WidthType.DXA },
        shading: ri === 0 ? { fill: "D9D9D9", type: ShadingType.CLEAR, color: "auto" } : undefined,
        margins: { top: 30, bottom: 30, left: 80, right: 80 },
        children: [new Paragraph({
          alignment: ri === 0 || ci === 2 ? AlignmentType.CENTER : AlignmentType.LEFT,
          spacing: { line: 240, before: 20, after: 20 },
          children: runs(t, { bold: ri === 0, size: 22 }),
        })],
      })),
    })),
  });
}

function blocks(bl, kind, opts = {}) {
  const out = [];
  let firstLamp = true;
  for (const b of bl) {
    switch (b.t) {
      case "chapter":
        out.push(new Paragraph({
          heading: HeadingLevel.HEADING_1,
          children: b.lines.flatMap((l, i) => [new TextRun({ text: l, font: FONT, break: i ? 1 : 0 })]),
        }));
        break;
      case "h": {
        const lvl = { 2: HeadingLevel.HEADING_2, 3: HeadingLevel.HEADING_3, 4: HeadingLevel.HEADING_4 }[b.level];
        const pb = kind === "lampiran" && b.level === 2 && !firstLamp;
        if (kind === "lampiran" && b.level === 2) firstLamp = false;
        if (kind === "lampiran" && b.level === 2) {
          out.push(new Paragraph({ style: "JudulLampiran", pageBreakBefore: pb, children: runs(b.text) }));
        } else {
          out.push(new Paragraph({ heading: lvl, pageBreakBefore: pb, children: runs(b.text) }));
        }
        break;
      }
      case "p":
        out.push(new Paragraph({
          children: runs(b.text), alignment: AlignmentType.JUSTIFIED, keepNext: b.sub,
          indent: b.sub ? undefined : { firstLine: Math.round(1.25 * CM) },
          spacing: b.sub ? { line: 360, before: 120, after: 0 } : LINE15,
        }));
        break;
      case "ref":
        out.push(new Paragraph({
          children: runs(b.text), alignment: AlignmentType.LEFT,
          indent: { left: Math.round(1.25 * CM), hanging: Math.round(1.25 * CM) },
          spacing: { line: 276, before: 0, after: 220 },
        }));
        break;
      case "ol":
      case "ul": {
        listInstance++;
        const ref = numRef(b.t, b.start || 1);
        for (const it of b.items) {
          out.push(new Paragraph({
            children: runs(it), alignment: AlignmentType.JUSTIFIED, spacing: LINE15,
            numbering: { reference: ref, level: 0, instance: listInstance },
          }));
        }
        break;
      }
      case "code": {
        const lines = b.text.split("\n");
        lines.forEach((ln, i) => out.push(new Paragraph({
          spacing: { line: 240, before: i === 0 ? 80 : 0, after: i === lines.length - 1 ? 200 : 0 },
          shading: { fill: "F4F4F4", type: ShadingType.CLEAR, color: "auto" },
          children: [new TextRun({ text: ln || " ", font: "Courier New", size: 17 })],
        })));
        break;
      }
      case "fig":
        out.push(...figure(b));
        break;
      case "table":
        if (b.caption) out.push(new Paragraph({ style: "CaptionTabel", keepNext: true, children: runs(b.caption) }));
        out.push(b.style === "identity" ? identityTable(b) : b.style === "sign" ? signTable(b) : gridTable(b));
        if (b.source) out.push(new Paragraph({ style: "SumberTabel", children: runs(b.source) }));
        else out.push(new Paragraph({ spacing: { before: 0, after: 120 }, children: [] }));
        break;
      case "toc":
        out.push(new TableOfContents("Daftar Isi", { hyperlink: true, headingStyleRange: "1-3",
          stylesWithLevels: [new StyleLevel("JudulLampiran", 2)] }));
        break;
      case "list":
        if (opts.fieldLists) {
          const style = { "Judul Gambar": "CaptionGambar", "Judul Tabel": "CaptionTabel" }[b.head[1]] || "JudulLampiran";
          out.push(new TableOfContents(b.head[1], { hyperlink: true, stylesWithLevels: [new StyleLevel(style, 1)] }));
        } else {
          out.push(listTable(b.head, b.rows, b.w || [16, 72, 12]));
        }
        break;
      default:
        throw new Error("Blok tidak dikenal: " + b.t);
    }
  }
  return out;
}

// ---------------------------------------------------------------- halaman awal
function coverBlocks(sec) {
  return sec.blocks.map((b) => {
    const t = b.text;
    if (/logo institusi/.test(t)) {
      return new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 600, after: 600 }, children: runs(t) });
    }
    const judul = t.startsWith("**RANCANG");
    return new Paragraph({
      alignment: AlignmentType.CENTER,
      spacing: judul ? { before: 400, after: 700, line: 320 } : { before: 0, after: 360 },
      children: runs(t, judul ? { size: 28 } : {}),
    });
  });
}

function frontSection(sec, opts) {
  if (sec.title === "SAMPUL") return coverBlocks(sec);
  const title = new Paragraph({ heading: HeadingLevel.HEADING_1, children: runs(sec.title) });
  return [title, ...blocks(sec.blocks, "front", opts)];
}

// ---------------------------------------------------------------- dokumen
const pageNum = (align, fmt) => [new Paragraph({
  alignment: align, children: [new TextRun({ children: [PageNumber.CURRENT], font: FONT, size: 24 })],
})];
const heading = (size, align, extra = {}) => ({
  run: { font: FONT, size, bold: true, color: "000000", language: LANG },
  paragraph: { alignment: align, spacing: { before: 240, after: 120, line: 360 }, keepNext: true, keepLines: true, ...extra },
});
const STYLES = {
  default: { document: { run: { font: FONT, size: 24, language: LANG } } },
  paragraphStyles: [
    { id: "Heading1", name: "Heading 1", basedOn: "Normal", next: "Normal", quickFormat: true,
      ...heading(28, AlignmentType.CENTER, { spacing: { before: 0, after: 480, line: 360 }, outlineLevel: 0 }) },
    { id: "Heading2", name: "Heading 2", basedOn: "Normal", next: "Normal", quickFormat: true,
      ...heading(24, AlignmentType.LEFT, { outlineLevel: 1 }) },
    { id: "Heading3", name: "Heading 3", basedOn: "Normal", next: "Normal", quickFormat: true,
      ...heading(24, AlignmentType.LEFT, { outlineLevel: 2 }) },
    { id: "Heading4", name: "Heading 4", basedOn: "Normal", next: "Normal", quickFormat: true,
      ...heading(24, AlignmentType.LEFT, { outlineLevel: 3 }) },
    { id: "JudulLampiran", name: "Judul Lampiran", basedOn: "Normal", next: "Normal", quickFormat: true,
      ...heading(24, AlignmentType.LEFT, { outlineLevel: 1 }) },
    { id: "CaptionGambar", name: "Caption Gambar", basedOn: "Normal", next: "Normal", quickFormat: true,
      run: { font: FONT, size: 24, color: "000000" },
      paragraph: { alignment: AlignmentType.CENTER, spacing: { before: 120, after: 40, line: 240 } } },
    { id: "CaptionTabel", name: "Caption Tabel", basedOn: "Normal", next: "Normal", quickFormat: true,
      run: { font: FONT, size: 24, color: "000000" },
      paragraph: { alignment: AlignmentType.CENTER, spacing: { before: 200, after: 80, line: 240 } } },
    { id: "SumberGambar", name: "Sumber Gambar", basedOn: "Normal", next: "Normal",
      run: { font: FONT, size: 20 },
      paragraph: { alignment: AlignmentType.CENTER, spacing: { before: 0, after: 240, line: 240 } } },
    { id: "SumberTabel", name: "Sumber Tabel", basedOn: "Normal", next: "Normal",
      run: { font: FONT, size: 20 },
      paragraph: { alignment: AlignmentType.JUSTIFIED, spacing: { before: 60, after: 240, line: 240 } } },
  ],
};
const pageProps = (start, fmt, titlePage) => ({
  titlePage,
  page: {
    size: { width: PAGE_W, height: PAGE_H },
    margin: { ...M, header: Math.round(2 * CM), footer: Math.round(1.5 * CM) },
    pageNumbers: start ? { start, formatType: fmt } : { formatType: fmt },
  },
});

function chapterSection(children, start) {
  return {
    properties: pageProps(start, NumberFormat.DECIMAL, true),
    headers: { default: new Header({ children: pageNum(AlignmentType.RIGHT) }), first: new Header({ children: [] }) },
    footers: { default: new Footer({ children: [] }), first: new Footer({ children: pageNum(AlignmentType.CENTER) }) },
    children,
  };
}

function romanSection(children, start) {
  return {
    properties: pageProps(start, NumberFormat.LOWER_ROMAN, false),
    headers: { default: new Header({ children: [] }) },
    footers: { default: new Footer({ children: pageNum(AlignmentType.CENTER) }) },
    children,
  };
}

function plainSection(children) {
  return {
    properties: { page: { size: { width: PAGE_W, height: PAGE_H }, margin: { ...M, header: Math.round(2 * CM), footer: Math.round(1.5 * CM) } } },
    headers: { default: new Header({ children: [] }) },
    footers: { default: new Footer({ children: [] }) },
    children,
  };
}

async function save(sections, outPath, title, extra = {}) {
  const doc = new Document({
    creator: "Santani", title, styles: STYLES, features: extra.updateFields ? { updateFields: true } : undefined,
    numbering: { config: [...numberingConfigs.values()] },
    sections,
  });
  const buf = await Packer.toBuffer(doc);
  fs.writeFileSync(outPath, buf);
  console.log("OK", path.basename(outPath), (buf.length / 1024).toFixed(0), "KB");
}

const part = (id) => ast.parts.find((p) => p.id === id);
const frontByTitle = Object.fromEntries(ast.front.map((s) => [s.title, s]));

function pageBreakJoin(arrays) {
  const out = [];
  arrays.forEach((a, i) => {
    if (i && a.length) {
      const first = a[0];
      // halaman baru untuk setiap bagian halaman awal
      out.push(new Paragraph({ pageBreakBefore: true, children: [] }));
    }
    out.push(...a);
  });
  return out;
}

(async () => {
  fs.mkdirSync(finalDir, { recursive: true });
  fs.mkdirSync(wordDir, { recursive: true });

  // 1. naskah lengkap
  {
    const secs = [];
    secs.push(plainSection(pageBreakJoin(ast.unnumbered.map((t) => frontSection(frontByTitle[t], {})))));
    secs.push(romanSection(pageBreakJoin(ast.roman.map((t) => frontSection(frontByTitle[t], { fieldLists: true }))), 1));
    ast.parts.forEach((p, i) => secs.push(chapterSection(blocks(p.blocks, p.kind), i === 0 ? 1 : undefined)));
    await save(secs, path.join(finalDir, "SKRIPSI_LENGKAP.docx"),
      "Rancang Bangun Sistem Psikotes Berbasis Web dan Android dengan Penilaian Otomatis", { updateFields: true });
  }
  // 2. BAB III sampai BAB V
  {
    const secs = ["bab3", "bab4", "bab5"].map((id, i) => chapterSection(blocks(part(id).blocks, "chapter"), i === 0 ? part(id).start : undefined));
    await save(secs, path.join(finalDir, "SKRIPSI_LENGKAP_BAB_III_V.docx"), "BAB III sampai BAB V");
  }
  // 3. daftar gambar dan daftar tabel (nomor halaman sesuai SKRIPSI_LENGKAP.pdf)
  {
    const dg = frontByTitle["DAFTAR GAMBAR"].blocks[0], dt = frontByTitle["DAFTAR TABEL"].blocks[0];
    const pg = ast.front_pages;
    const children = [
      new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun({ text: "DAFTAR GAMBAR", font: FONT })] }),
      listTable(dg.head, dg.rows, dg.w),
      new Paragraph({ heading: HeadingLevel.HEADING_1, pageBreakBefore: true, children: [new TextRun({ text: "DAFTAR TABEL", font: FONT })] }),
      listTable(dt.head, dt.rows, dt.w),
    ];
    const startRoman = { i: 1, ii: 2, iii: 3, iv: 4, v: 5, vi: 6, vii: 7, viii: 8, ix: 9, x: 10, xi: 11, xii: 12 }[pg["DAFTAR GAMBAR"]] || 1;
    await save([romanSection(children, startRoman)], path.join(finalDir, "DAFTAR_GAMBAR_DAN_TABEL.docx"), "Daftar Gambar dan Daftar Tabel");
  }
  // 4. daftar pustaka dan 5. lampiran
  await save([chapterSection(blocks(part("pustaka").blocks, "pustaka"), part("pustaka").start)],
    path.join(finalDir, "DAFTAR_PUSTAKA.docx"), "Daftar Pustaka");
  await save([chapterSection(blocks(part("lampiran").blocks, "lampiran"), part("lampiran").start)],
    path.join(finalDir, "LAMPIRAN_SKRIPSI.docx"), "Lampiran");
  // 6. berkas per bab di folder word/
  for (const p of ast.parts) {
    await save([chapterSection(blocks(p.blocks, p.kind), p.start)], path.join(wordDir, p.file + ".docx"), p.title);
  }
  {
    const secs = [plainSection(pageBreakJoin(ast.unnumbered.map((t) => frontSection(frontByTitle[t], {})))),
      romanSection(pageBreakJoin(ast.roman.map((t) => frontSection(frontByTitle[t], { fieldLists: true }))), 1)];
    await save(secs, path.join(wordDir, "HALAMAN_AWAL.docx"), "Halaman Awal", { updateFields: true });
  }
})();
