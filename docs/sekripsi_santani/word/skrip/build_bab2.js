// Membuat BAB II dalam format Word dari BAB_II_LANDASAN_TEORI.md.
// Pemakaian: node build_bab2.js <markdown> <output.docx> [--final] [--mulai N]
// --final: catatan penyusunan (baris "> ") tidak dimuat sebagai komentar Word.
// --mulai N: nomor halaman pertama bab (bawaan 9, melanjutkan BAB I yang berisi 8 halaman).
// BAB II tidak memuat gambar. Baris "Sumber:" sesudah tabel dicetak sebagai keterangan sumber tabel.
const fs = require("fs");
const {
  Document, Packer, Paragraph, TextRun, ImageRun, Table, TableRow, TableCell,
  AlignmentType, HeadingLevel, WidthType, BorderStyle, ShadingType, LevelFormat,
  Header, Footer, PageNumber, NumberFormat, VerticalAlign,
  CommentRangeStart, CommentRangeEnd, CommentReference,
} = require("docx");

const [mdPath, outPath, ...flags] = process.argv.slice(2);
const FINAL = flags.includes("--final");
const START = flags.includes("--mulai") ? parseInt(flags[flags.indexOf("--mulai") + 1], 10) : 9;
if (!Number.isInteger(START) || START < 1) throw new Error("Nilai --mulai tidak valid");
const md = fs.readFileSync(mdPath, "utf8").split("\n");

const FONT = "Times New Roman";
const CM = 567; // DXA per cm
const PAGE_W = 11906, PAGE_H = 16838; // A4
const M = { top: 4 * CM, left: 4 * CM, bottom: 3 * CM, right: 3 * CM };
const CONTENT_W = PAGE_W - M.left - M.right; // 7937
const LANG = { value: "id-ID" };

// ---------- inline: **tebal**, *miring*, `kode`, [placeholder] di-highlight ----------
function runs(text, base = {}) {
  const out = [];
  let open = true; // kutip lurus -> kutip tipografis
  text = text.replace(/"/g, () => { const q = open ? "“" : "”"; open = !open; return q; });
  let bold = !!base.bold, italics = !!base.italics, code = false, bracket = 0;
  let buf = "";
  const size = base.size;
  const flush = () => {
    if (!buf) return;
    // tebal/miring hanya ditulis bila aktif, agar tidak menimpa gaya heading/caption
    const o = { text: buf, font: code ? "Courier New" : FONT };
    if (bold) o.bold = true;
    if (italics) o.italics = true;
    if (size) o.size = size;
    if (bracket > 0) o.highlight = "yellow";
    out.push(new TextRun(o));
    buf = "";
  };
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (c === "`") { flush(); code = !code; continue; }
    if (!code && c === "*" && text[i + 1] === "*") { flush(); bold = !bold; i++; continue; }
    if (!code && c === "*") { flush(); italics = !italics; continue; }
    if (!code && c === "[") { flush(); bracket++; buf += c; continue; }
    if (!code && c === "]" && bracket > 0) { buf += c; flush(); bracket--; continue; }
    buf += c;
  }
  flush();
  return out;
}

// ---------- komentar (catatan penyusunan) ----------
const comments = [];
function addComment(text) {
  const id = comments.length;
  comments.push({
    id, author: "Catatan penyusunan", initials: "CP", date: new Date("2026-12-07T00:00:00"),
    children: [new Paragraph({ children: runs(text) })],
  });
  return id;
}
function withComment(id, children) {
  return [new CommentRangeStart(id), ...children, new CommentRangeEnd(id),
    new TextRun({ children: [new CommentReference(id)] })];
}

// ---------- blok ----------
const LINE15 = { line: 360, before: 0, after: 0 };
const body = (text) => new Paragraph({
  children: runs(text), alignment: AlignmentType.JUSTIFIED,
  indent: { firstLine: Math.round(1.25 * CM) }, spacing: LINE15,
});

let listInstance = 0;
const numbered = (text, inst) => new Paragraph({
  children: runs(text), alignment: AlignmentType.JUSTIFIED,
  numbering: { reference: "angka", level: 0, instance: inst }, spacing: LINE15,
});

const caption = (text, keepNext) => new Paragraph({
  style: "Caption", children: runs(text), keepNext: !!keepNext,
});

const border = { style: BorderStyle.SINGLE, size: 4, color: "000000" };
const borders = { top: border, bottom: border, left: border, right: border };

const ALIGN = { L: AlignmentType.LEFT, C: AlignmentType.CENTER };
function cellParas(text, header, size, align, keepNext) {
  return [new Paragraph({
    keepNext: !!keepNext,
    children: runs(text, { bold: header, size }),
    alignment: header ? AlignmentType.CENTER : ALIGN[align || "L"],
    spacing: { line: 240, before: 40, after: 40 },
  })];
}

function table(rows, widths, size, aligns, utuh, adaSumber) {
  return new Table({
    width: { size: CONTENT_W, type: WidthType.DXA },
    columnWidths: widths,
    rows: rows.map((r, ri) => new TableRow({
      tableHeader: ri === 0,
      cantSplit: true,
      children: r.map((t, ci) => new TableCell({
        borders,
        width: { size: widths[ci], type: WidthType.DXA },
        shading: ri === 0 ? { fill: "D9D9D9", type: ShadingType.CLEAR, color: "auto" } : undefined,
        verticalAlign: VerticalAlign.CENTER,
        margins: { top: 40, bottom: 40, left: 90, right: 90 },
        // keepNext: baris tetap bersama baris berikutnya (tabel utuh); baris terakhir
        // tetap bersama keterangan sumber di bawah tabel
        children: cellParas(t, ri === 0, size, aligns && aligns[ci],
          (utuh && ri < rows.length - 1) || (adaSumber && ri === rows.length - 1)),
      })),
    })),
  });
}

// Lebar kolom per tabel (jumlah = CONTENT_W = 7937), perataan kolom isi (L/C),
// dan ukuran huruf (half-point; bawaan 22 = 11 pt)
const TABLES = {
// utuh: tabel pendek dijaga tetap di satu halaman (keepNext pada setiap baris kecuali terakhir).
  "Tabel 2.1": { widths: [1350, 1900, 4687], align: ["C", "L", "L"], utuh: true },
  "Tabel 2.2": { widths: [2150, 2650, 1550, 1587], align: ["L", "L", "C", "C"], utuh: true },
  "Tabel 2.3": { widths: [2350, 3787, 1800], align: ["L", "L", "L"], utuh: true },
  "Tabel 2.4": { widths: [550, 1850, 3037, 2500], align: ["C", "L", "L", "L"], utuh: true },
  "Tabel 2.5": { widths: [450, 1300, 1850, 1250, 1400, 1687], align: ["C", "L", "L", "L", "L", "L"], size: 20 },
};
for (const [k, t] of Object.entries(TABLES)) {
  const sum = t.widths.reduce((a, b) => a + b, 0);
  if (sum !== CONTENT_W) throw new Error(`Lebar ${k} = ${sum}, harus ${CONTENT_W}`);
}

// ---------- parse markdown ----------
const children = [];
let i = 0;
let chapterDone = false;
let pendingChapterNote = null;
let lastTableCaption = null;
let inList = false;

const isTableLine = (l) => l.trim().startsWith("|");
const splitRow = (l) => l.trim().replace(/^\|/, "").replace(/\|$/, "").split("|").map((s) => s.trim());

while (i < md.length) {
  const line = md[i];

  if (line.trim() === "") { inList = false; i++; continue; }

  // Judul bab: "# BAB I" + "# PENDAHULUAN"
  if (!chapterDone && line.startsWith("# ")) {
    const t1 = line.slice(2).trim();
    const t2 = md[i + 1].startsWith("# ") ? md[i + 1].slice(2).trim() : "";
    i += t2 ? 2 : 1;
    // catatan penyusunan sesudah judul dijadikan komentar pada judul
    let j = i; while (j < md.length && md[j].trim() === "") j++;
    if (md[j].startsWith("> ") && FINAL) {
      i = j + 1;
    } else if (md[j].startsWith("> ")) {
      pendingChapterNote = addComment(md[j].slice(2).replace(/^Catatan penyusunan[^:]*:\s*/, ""));
      i = j + 1;
    }
    const titleRuns = [new TextRun({ text: t1, font: FONT }), new TextRun({ text: t2, font: FONT, break: 1 })];
    children.push(new Paragraph({
      heading: HeadingLevel.HEADING_1,
      children: pendingChapterNote !== null ? withComment(pendingChapterNote, titleRuns) : titleRuns,
    }));
    chapterDone = true;
    continue;
  }

  // Subjudul
  const h = line.match(/^(#{2,4}) (.*)$/);
  if (h) {
    const level = { 2: HeadingLevel.HEADING_2, 3: HeadingLevel.HEADING_3, 4: HeadingLevel.HEADING_4 }[h[1].length];
    children.push(new Paragraph({ heading: level, children: runs(h[2]) }));
    i++; continue;
  }

  // Catatan penyusunan lain -> komentar pada paragraf sebelumnya (keterangan gambar)
  if (line.startsWith("> ")) {
    if (FINAL) { i++; continue; }
    const id = addComment(line.slice(2).replace(/^Catatan penyusunan[^:]*:\s*/, ""));
    const prev = children[children.length - 1];
    if (!prev.__commentTarget) throw new Error("Catatan penyusunan di posisi tak terduga, baris " + (i + 1));
    // bangun ulang paragraf sebelumnya dengan jangkar komentar
    children[children.length - 1] = new Paragraph({
      style: prev.__style,
      children: withComment(id, runs(prev.__text)),
    });
    i++; continue;
  }

  // Gambar: BAB II tidak memuat gambar
  if (/^!\[(.*)\]\((.*)\)$/.test(line)) throw new Error("Gambar tidak didukung skrip BAB II, baris " + (i + 1));

  // Keterangan gambar / tabel
  const cap = line.match(/^\*\*(Gambar|Tabel) (\d+\.\d+)(.*)\*\*$/);
  if (cap) {
    if (cap[1] === "Tabel") {
      lastTableCaption = `Tabel ${cap[2]}`;
      children.push(caption(line, true));
      i++; continue;
    }
    // Gambar: keterangan di bawah gambar; baris "Sumber:" berikutnya jadi paragraf terpisah
    children.push(caption(line, false));
    i++;
    if (md[i] && md[i].startsWith("Sumber:")) {
      const src = md[i].replace(/\s*Berkas sumber:.*$/, "").trim();
      const p = new Paragraph({ style: "SumberGambar", children: runs(src) });
      p.__commentTarget = true; p.__text = src; p.__style = "SumberGambar";
      children.push(p);
      i++;
    }
    continue;
  }

  // Tabel
  if (isTableLine(line)) {
    const rows = [];
    while (i < md.length && isTableLine(md[i])) {
      if (!/^\s*\|[\s:\-|]+\|\s*$/.test(md[i])) rows.push(splitRow(md[i]));
      i++;
    }
    const spec = TABLES[lastTableCaption];
    if (!spec || spec.widths.length !== rows[0].length || rows.some((r) => r.length !== rows[0].length))
      throw new Error("Lebar kolom tidak cocok: " + lastTableCaption);
    // baris "Sumber:" sesudah tabel (dipisah satu baris kosong) -> keterangan sumber tabel
    let j = i; while (j < md.length && md[j].trim() === "") j++;
    const adaSumber = j < md.length && md[j].startsWith("Sumber:");
    children.push(table(rows, spec.widths, spec.size || 22, spec.align, spec.utuh, adaSumber));
    if (adaSumber) {
      const p = new Paragraph({ style: "SumberTabel", children: runs(md[j].trim()) });
      p.__commentTarget = true; p.__text = md[j].trim(); p.__style = "SumberTabel";
      children.push(p);
      i = j + 1;
    } else {
      children.push(new Paragraph({ spacing: { before: 0, after: 120 }, children: [] }));
    }
    lastTableCaption = null;
    continue;
  }

  // Daftar bernomor
  const li = line.match(/^\d+\. (.*)$/);
  if (li) {
    if (!inList) { listInstance++; inList = true; }
    children.push(numbered(li[1], listInstance));
    i++; continue;
  }

  // Paragraf biasa (gabungkan baris lanjutan)
  let text = line;
  while (i + 1 < md.length && md[i + 1].trim() !== "" && !/^(#|>|\||!\[|\d+\. |\*\*(Gambar|Tabel) )/.test(md[i + 1])) {
    text += " " + md[i + 1]; i++;
  }
  children.push(body(text));
  i++;
}

// ---------- dokumen ----------
const heading = (size, align, extra = {}) => ({
  run: { font: FONT, size, bold: true, color: "000000", language: LANG },
  paragraph: { alignment: align, spacing: { before: 240, after: 120, line: 360 }, keepNext: true, keepLines: true, ...extra },
});

const pageNum = (align) => [new Paragraph({
  alignment: align,
  children: [new TextRun({ children: [PageNumber.CURRENT], font: FONT, size: 24 })],
})];

const doc = new Document({
  creator: "Santani",
  title: "BAB II LANDASAN TEORI",
  comments: { children: comments },
  styles: {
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
      { id: "Caption", name: "Caption", basedOn: "Normal", next: "Normal", quickFormat: true,
        run: { font: FONT, size: 24, bold: false, italics: false, color: "000000" },
        paragraph: { alignment: AlignmentType.CENTER, spacing: { before: 120, after: 60, line: 240 } } },
      { id: "SumberGambar", name: "Sumber Gambar", basedOn: "Normal", next: "Normal",
        run: { font: FONT, size: 20 },
        paragraph: { alignment: AlignmentType.CENTER, spacing: { before: 0, after: 240, line: 240 } } },
      { id: "SumberTabel", name: "Sumber Tabel", basedOn: "Normal", next: "Normal",
        run: { font: FONT, size: 20 },
        paragraph: { alignment: AlignmentType.JUSTIFIED, spacing: { before: 60, after: 240, line: 240 } } },
    ],
  },
  numbering: {
    config: [{
      reference: "angka",
      levels: [{
        level: 0, format: LevelFormat.DECIMAL, text: "%1.", alignment: AlignmentType.LEFT,
        style: { paragraph: { indent: { left: 567, hanging: 425 } } },
      }],
    }],
  },
  sections: [{
    properties: {
      titlePage: true,
      page: {
        size: { width: PAGE_W, height: PAGE_H },
        margin: { ...M, header: Math.round(2 * CM), footer: Math.round(1.5 * CM) },
        pageNumbers: { start: START, formatType: NumberFormat.DECIMAL },
      },
    },
    headers: { default: new Header({ children: pageNum(AlignmentType.RIGHT) }), first: new Header({ children: [] }) },
    footers: { default: new Footer({ children: [] }), first: new Footer({ children: pageNum(AlignmentType.CENTER) }) },
    children,
  }],
});

Packer.toBuffer(doc).then((buf) => {
  fs.writeFileSync(outPath, buf);
  console.log("OK", outPath, buf.length, "byte;", comments.length, "komentar;", listInstance, "daftar bernomor; halaman mulai", START);
});
