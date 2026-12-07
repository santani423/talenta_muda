// Menjalankan build web aplikasi Flutter pada Chrome headless berukuran layar ponsel
// lalu mengambil tangkapan layar. Elemen diketuk berdasarkan label semantik.
// Pemakaian: node flutter_shot.mjs <plan.json> <folder-keluaran>
import { spawn } from "node:child_process";
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { setTimeout as sleep } from "node:timers/promises";

const [planFile, outDir] = process.argv.slice(2);
const plan = JSON.parse(readFileSync(planFile, "utf8"));
mkdirSync(outDir, { recursive: true });
const PORT = 9900 + Math.floor(Math.random() * 90);
const chrome = spawn("/Applications/Google Chrome.app/Contents/MacOS/Google Chrome", [
  "--headless=new", `--remote-debugging-port=${PORT}`,
  `--user-data-dir=/private/tmp/claude-501/s/899184545598/scratchpad/uji/chrome-flutter-${PORT}`,
  "--no-first-run", "--hide-scrollbars", "--force-renderer-accessibility", "about:blank",
], { stdio: "ignore" });

let ws, seq = 0;
const pending = new Map();
const send = (method, params = {}) => new Promise((res, rej) => {
  const id = ++seq; pending.set(id, { res, rej, method });
  ws.send(JSON.stringify({ id, method, params }));
});
const evaluate = async (expr) => (await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true })).result?.value;

const LABELS = `(() => {
  const out = [];
  for (const el of document.querySelectorAll('flt-semantics, [role], input, textarea')) {
    const r = el.getBoundingClientRect();
    if (r.width < 2 || r.height < 2) continue;
    const label = (el.getAttribute('aria-label') || el.textContent || el.getAttribute('placeholder') || '').trim().replace(/\\s+/g, ' ');
    if (!label && !['INPUT', 'TEXTAREA'].includes(el.tagName)) continue;
    out.push({ tag: el.tagName, role: el.getAttribute('role') || '', label: label.slice(0, 80), x: Math.round(r.x + r.width / 2), y: Math.round(r.y + r.height / 2), w: Math.round(r.width), h: Math.round(r.height) });
  }
  return out;
})()`;

async function tap(x, y) {
  for (const type of ["mouseMoved", "mousePressed", "mouseReleased"]) {
    await send("Input.dispatchMouseEvent", { type, x, y, button: "left", clickCount: 1 });
    await sleep(40);
  }
}

async function findAndTap(label, { exact = false, index = 0, role } = {}) {
  for (let attempt = 0; attempt < 20; attempt++) {
    const items = (await evaluate(LABELS)) || [];
    const m = items.filter((i) => (exact ? i.label === label : i.label.includes(label)) && (!role || i.role === role || i.tag === role));
    // pilih elemen terkecil (paling spesifik) yang cocok
    m.sort((a, b) => a.w * a.h - b.w * b.h);
    if (m[index]) { await tap(m[index].x, m[index].y); return m[index]; }
    await sleep(300);
  }
  throw new Error(`Label tidak ditemukan: ${label}`);
}

async function main() {
  for (let i = 0; i < 50; i++) {
    try {
      const t = (await (await fetch(`http://127.0.0.1:${PORT}/json`)).json()).find((x) => x.type === "page");
      if (t) { ws = new WebSocket(t.webSocketDebuggerUrl); break; }
    } catch {}
    await sleep(200);
  }
  await new Promise((r) => (ws.onopen = r));
  ws.onmessage = (m) => {
    const msg = JSON.parse(m.data);
    if (msg.id && pending.has(msg.id)) {
      const p = pending.get(msg.id); pending.delete(msg.id);
      msg.error ? p.rej(new Error(`${p.method}: ${msg.error.message}`)) : p.res(msg.result);
    } else if (msg.method === "Page.javascriptDialogOpening") {
      send("Page.handleJavaScriptDialog", { accept: true });
    }
  };
  await send("Page.enable"); await send("Runtime.enable");
  await send("Emulation.setDeviceMetricsOverride", plan.viewport);
  await send("Emulation.setTouchEmulationEnabled", { enabled: false });
  const log = [];
  for (const s of plan.steps) {
    try {
      if (s.goto) { await send("Page.navigate", { url: plan.base + s.goto }); await sleep(s.wait ?? 6000); }
      if (s.semantics) {
        await evaluate(`(() => { const p = document.querySelector('flt-semantics-placeholder'); if (p) { p.click(); return 'klik'; } return 'tidak ada'; })()`);
        await sleep(800);
      }
      if (s.tap) { const m = await findAndTap(s.tap, s); log.push({ tap: s.tap, at: m }); await sleep(s.after ?? 1200); }
      if (s.tapXY) { await tap(s.tapXY[0], s.tapXY[1]); await sleep(s.after ?? 1200); }
      if (s.type !== undefined) { await send("Input.insertText", { text: s.type }); await sleep(s.after ?? 400); }
      if (s.key) {
        await send("Input.dispatchKeyEvent", { type: "keyDown", key: s.key, code: s.key, windowsVirtualKeyCode: s.keyCode || 0 });
        await send("Input.dispatchKeyEvent", { type: "keyUp", key: s.key, code: s.key, windowsVirtualKeyCode: s.keyCode || 0 });
        await sleep(s.after ?? 600);
      }
      if (s.scroll) {
        await send("Input.dispatchMouseEvent", { type: "mouseWheel", x: s.scroll[0], y: s.scroll[1], deltaX: 0, deltaY: s.scroll[2] });
        await sleep(s.after ?? 1000);
      }
      if (s.wait && !s.goto) await sleep(s.wait);
      if (s.dump) { const items = await evaluate(LABELS); log.push({ dump: s.dump, items }); console.log("DUMP", s.dump, JSON.stringify(items.map((i) => `${i.role || i.tag}:${i.label}@${i.x},${i.y}`))); }
      if (s.shot) {
        const r = await send("Page.captureScreenshot", { format: "png" });
        writeFileSync(`${outDir}/${s.shot}`, Buffer.from(r.data, "base64"));
        console.log("OK", s.shot); log.push({ shot: s.shot });
      }
    } catch (e) {
      console.log("GAGAL", JSON.stringify(s), e.message); log.push({ gagal: s, error: e.message });
      if (s.required !== false) break;
    }
  }
  writeFileSync(`${outDir}/_log_flutter_${plan.name}.json`, JSON.stringify(log, null, 1));
}
main().catch((e) => { console.error(e); process.exitCode = 1; }).finally(() => { try { ws?.close(); } catch {} chrome.kill(); });
