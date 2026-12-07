// Tangkapan layar lewat Chrome DevTools Protocol (Chrome headless).
// Pemakaian: node shot.mjs <plan.json> <folder-keluaran>
import { spawn } from "node:child_process";
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { setTimeout as sleep } from "node:timers/promises";

const [planFile, outDir] = process.argv.slice(2);
const plan = JSON.parse(readFileSync(planFile, "utf8"));
mkdirSync(outDir, { recursive: true });

const CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome";
const PORT = 9333 + Math.floor(Math.random() * 500);
const profile = `/private/tmp/claude-501/s/899184545598/scratchpad/uji/chrome-profile-${PORT}`;
const chrome = spawn(CHROME, [
  "--headless=new", `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`,
  "--no-first-run", "--no-default-browser-check", "--disable-gpu", "--hide-scrollbars", "about:blank",
], { stdio: "ignore" });

let ws, seq = 0;
const pending = new Map();
const listeners = [];
function send(method, params = {}) {
  const id = ++seq;
  ws.send(JSON.stringify({ id, method, params }));
  return new Promise((res, rej) => pending.set(id, { res, rej, method }));
}
function waitEvent(name, timeout = 30000) {
  return new Promise((res) => {
    const t = setTimeout(() => res(null), timeout);
    listeners.push({ name, cb: (p) => { clearTimeout(t); res(p); } });
  });
}

async function connect() {
  for (let i = 0; i < 50; i++) {
    try {
      const list = await (await fetch(`http://127.0.0.1:${PORT}/json`)).json();
      const page = list.find((t) => t.type === "page");
      if (page) return page.webSocketDebuggerUrl;
    } catch {}
    await sleep(200);
  }
  throw new Error("Chrome tidak dapat dihubungi");
}

async function evaluate(expr) {
  const r = await send("Runtime.evaluate", { expression: expr, awaitPromise: true, returnByValue: true });
  return r.result?.value;
}

async function navigate(url, wait = 1500) {
  const loaded = waitEvent("Page.loadEventFired");
  await send("Page.navigate", { url });
  await loaded;
  await sleep(wait);
}

async function main() {
  ws = new WebSocket(await connect());
  await new Promise((r) => (ws.onopen = r));
  ws.onmessage = (m) => {
    const msg = JSON.parse(m.data);
    if (msg.id && pending.has(msg.id)) {
      const p = pending.get(msg.id); pending.delete(msg.id);
      msg.error ? p.rej(new Error(`${p.method}: ${msg.error.message}`)) : p.res(msg.result);
    } else if (msg.method === "Page.javascriptDialogOpening") {
      console.log("DIALOG", msg.params.type, JSON.stringify(msg.params.message));
      send("Page.handleJavaScriptDialog", { accept: true });
    } else if (msg.method) {
      for (let i = listeners.length - 1; i >= 0; i--) {
        if (listeners[i].name === msg.method) { listeners[i].cb(msg.params); listeners.splice(i, 1); }
      }
    }
  };
  await send("Page.enable");
  await send("Runtime.enable");
  const dialogs = [];
  listeners.push({ name: "__dialog__", cb: () => {} });
  const vp = plan.viewport || { width: 1366, height: 768, mobile: false, deviceScaleFactor: 1 };
  await send("Emulation.setDeviceMetricsOverride", vp);
  const log = [];
  for (const step of plan.steps) {
    if (step.clearCookies) await send("Network.clearBrowserCookies").catch(async () => { await send("Network.enable"); await send("Network.clearBrowserCookies"); });
    if (step.url) await navigate(plan.base + step.url, step.wait ?? 1500);
    if (step.eval) {
      const loaded = step.waitNav ? waitEvent("Page.loadEventFired") : null;
      const v = await evaluate(step.eval);
      if (loaded) { await loaded; await sleep(step.wait ?? 1500); } else { await sleep(step.after ?? 800); }
      log.push({ step: step.name || step.url, eval: v });
    }
    if (step.shot) {
      let params = { format: "png" };
      if (step.full) {
        const m = await send("Page.getLayoutMetrics");
        const h = Math.min(Math.ceil(m.cssContentSize.height), step.maxHeight || 4000);
        params = { format: "png", captureBeyondViewport: true, clip: { x: 0, y: 0, width: vp.width, height: h, scale: 1 } };
      }
      const r = await send("Page.captureScreenshot", params);
      writeFileSync(`${outDir}/${step.shot}`, Buffer.from(r.data, "base64"));
      const title = await evaluate("document.title + ' | ' + location.pathname");
      log.push({ shot: step.shot, page: title });
      console.log("OK", step.shot, title);
    }
  }
  writeFileSync(`${outDir}/_log_${plan.name}.json`, JSON.stringify(log, null, 1));
}

main().catch((e) => { console.error(e); process.exitCode = 1; }).finally(() => { try { ws?.close(); } catch {} chrome.kill(); });
