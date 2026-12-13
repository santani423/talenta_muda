// Merender diagram Mermaid (.mmd) dan SVG menjadi PNG beresolusi tinggi lewat Chrome headless.
// Pemakaian (dari folder kerja yang berisi node_modules mermaid dan puppeteer-core):
//   node render_diagram.mjs <folder_src> <folder_png> [nama_berkas ...]
// Tanpa nama berkas, semua .mmd dan .svg di <folder_src> dirender (kecuali g1_1_waterfall.mmd,
// yang digambar dengan waterfall.py).
import { readFileSync, writeFileSync, readdirSync, mkdirSync } from "node:fs";
import { join, basename, resolve } from "node:path";
import { createRequire } from "node:module";
import puppeteer from "puppeteer-core";

const require = createRequire(import.meta.url);
const MERMAID = require.resolve("mermaid/dist/mermaid.min.js");
const CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";

const [srcDir, outDir, ...only] = process.argv.slice(2);
mkdirSync(outDir, { recursive: true });
const files = (only.length ? only : readdirSync(srcDir))
  .filter((f) => (f.endsWith(".mmd") || f.endsWith(".svg")) && f !== "g1_1_waterfall.mmd");

const CONFIG = {
  startOnLoad: false, theme: "base", securityLevel: "loose",
  themeVariables: {
    fontFamily: '"Times New Roman", Times, serif', fontSize: "17px",
    primaryColor: "#ffffff", primaryTextColor: "#000000", primaryBorderColor: "#000000",
    lineColor: "#000000", secondaryColor: "#f2f2f2", tertiaryColor: "#ffffff",
    clusterBkg: "#f6f6f6", clusterBorder: "#444444", edgeLabelBackground: "#ffffff",
    actorBkg: "#ffffff", actorBorder: "#000000", actorTextColor: "#000000",
    signalColor: "#000000", signalTextColor: "#000000", labelBoxBkgColor: "#ffffff",
    labelBoxBorderColor: "#000000", noteBkgColor: "#ffffff", noteBorderColor: "#000000",
    activationBkgColor: "#e8e8e8", activationBorderColor: "#000000",
  },
  flowchart: { useMaxWidth: false, htmlLabels: true, curve: "linear", nodeSpacing: 38, rankSpacing: 42, padding: 10 },
  sequence: { useMaxWidth: false, mirrorActors: false, messageFontSize: 16, actorFontSize: 16, noteFontSize: 15, wrap: false, width: 120, actorMargin: 22, boxMargin: 8, messageMargin: 34 },
  er: { useMaxWidth: false, fontSize: 15 },
  class: { useMaxWidth: false },
};

// Simbol UML activity diagram: status awal lingkaran hitam, status akhir lingkaran hitam bercincin.
function prepare(code) {
  const extra = [];
  for (const m of code.matchAll(/^\s*(\w+)@\{ shape: (sm-circ|fr-circ) \}/gm)) {
    extra.push(`    style ${m[1]} fill:#000,stroke:#000,color:#000`);
  }
  return extra.length ? code.trimEnd() + "\n" + extra.join("\n") + "\n" : code;
}

const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ["--no-sandbox"] });
const page = await browser.newPage();
await page.setViewport({ width: 2400, height: 1600, deviceScaleFactor: 2.5 });
const shell = join(resolve(outDir), "_render.html");
writeFileSync(shell, `<!DOCTYPE html><html><head><meta charset="utf-8">
<style>body{margin:0;background:#fff} #box{display:inline-block;padding:14px;background:#fff}
#box svg{display:block}</style>
<script src="file://${MERMAID}"></script></head><body><div id="box"></div></body></html>`);
await page.goto("file://" + shell, { waitUntil: "load" });
await page.evaluate((cfg) => window.mermaid.initialize(cfg), CONFIG);

for (const f of files) {
  const src = readFileSync(join(srcDir, f), "utf8");
  if (f.endsWith(".svg")) {
    await page.evaluate((s) => { document.getElementById("box").innerHTML = s; }, src);
  } else {
    const code = prepare(src);
    const err = await page.evaluate(async (c, id) => {
      try {
        const { svg } = await window.mermaid.render(id, c);
        document.getElementById("box").innerHTML = svg;
        return null;
      } catch (e) { return String(e && e.message || e); }
    }, code, "d" + Math.random().toString(36).slice(2));
    if (err) { console.error("GAGAL", f, err); continue; }
  }
  await page.evaluate(() => {
    // ukuran asli SVG (tanpa max-width bawaan Mermaid)
    const s = document.querySelector("#box svg");
    const vb = s && s.viewBox && s.viewBox.baseVal;
    if (vb && vb.width) {
      s.setAttribute("width", vb.width); s.setAttribute("height", vb.height); s.style.maxWidth = "none";
    }
  });
  await page.evaluate(() => document.fonts.ready);
  const el = await page.$("#box");
  const out = join(outDir, basename(f).replace(/\.(mmd|svg)$/, ".png"));
  await el.screenshot({ path: out });
  const box = await el.boundingBox();
  console.log("OK", out, Math.round(box.width) + "x" + Math.round(box.height));
}
await browser.close();
