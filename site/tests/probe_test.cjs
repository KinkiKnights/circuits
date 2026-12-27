// Debug Probe 接続テストページを、模擬プローブ（probe-mock.js）で動かして確認する。
//   python site/build.py render && node site/tests/probe_test.cjs [<.bin>]
// 実機の代わりにはならない（CMSIS-DAP の組み立て・パケット分割・binary_info の解析・照合の確認用）。
const http = require("http");
const fs = require("fs");
const path = require("path");
const { chromium } = require("playwright");

const SITE = path.resolve(__dirname, "../_site");
const MIME = { ".html": "text/html", ".js": "text/javascript", ".css": "text/css", ".json": "application/json", ".svg": "image/svg+xml" };

function findBin() {
  if (process.argv[2]) return process.argv[2];
  const c = JSON.parse(fs.readFileSync(path.join(SITE, "catalog.json"), "utf8"));
  for (const fw of c.firmware) for (const b of fw.builds) for (const f of b.files || []) {
    if (f.name.endsWith(".bin")) return path.join(SITE, f.url);
  }
  throw new Error("catalog.json に .bin がありません（firmware を先にビルド）");
}

function serve() {
  const server = http.createServer((req, res) => {
    let p = decodeURIComponent(new URL(req.url, "http://x").pathname);
    let file = path.join(SITE, p);
    if (!file.startsWith(SITE)) { res.writeHead(403); return res.end(); }
    if (fs.existsSync(file) && fs.statSync(file).isDirectory()) file = path.join(file, "index.html");
    if (!fs.existsSync(file)) { res.writeHead(404); return res.end(); }
    res.writeHead(200, { "Content-Type": MIME[path.extname(file)] || "application/octet-stream" });
    fs.createReadStream(file).pipe(res);
  });
  return new Promise(r => server.listen(0, "127.0.0.1", () => r(server)));
}

async function run(browser, base, name, cfg, check) {
  const page = await browser.newPage({ viewport: { width: 1280, height: 900 } });
  const pageErrors = [];
  page.on("pageerror", e => pageErrors.push(e.message));
  page.on("console", m => { if (m.type() === "error") pageErrors.push(m.text()); });
  await page.addInitScript(c => { window.__probeMockConfig = c; }, cfg);
  await page.addInitScript({ path: path.join(__dirname, "probe-mock.js") });
  await page.goto(base + "tools/probe/");
  await page.click("#btn-connect");
  await page.waitForFunction(() => /ok|error|warn/.test(document.querySelector("#probe-status").className), null, { timeout: 30000 });
  const status = await page.textContent("#probe-status");
  const result = { name, status, pageErrors };
  result.target = await page.textContent("#probe-target");
  result.fw = await page.textContent("#probe-fw");
  result.components = await page.$$eval("#probe-components tr", rows => rows.length);
  result.log = await page.textContent("#probe-log");
  if (cfg.match && !(await page.isDisabled("#btn-match"))) {
    await page.click("#btn-match");
    await page.waitForFunction(() => /一致|失敗/.test(document.querySelector("#probe-match").textContent), null, { timeout: 60000 });
    result.match = await page.textContent("#probe-match");
    if (cfg.screenshot) await page.screenshot({ path: cfg.screenshot, fullPage: true });
  }
  result.stats = await page.evaluate(() => window.__probeMockStats);
  await page.close();
  const problems = check(result);
  if (result.stats.errors.length) problems.push(...result.stats.errors);
  if (pageErrors.length) problems.push(...pageErrors.map(e => "ページのエラー: " + e));
  console.log(`${problems.length ? "NG" : "OK"} ${name}: ${status}`);
  for (const p of problems) console.log("   - " + p);
  if (problems.length || process.env.VERBOSE) console.log(result.log.split("\n").map(l => "     " + l).join("\n"));
  return problems.length === 0;
}

(async () => {
  const bin = findBin();
  const flashBase64 = fs.readFileSync(bin).toString("base64");
  const server = await serve();
  const base = `http://127.0.0.1:${server.address().port}/`;
  const browser = await chromium.launch();
  let ok = true;
  try {
    ok &= await run(browser, base, "休止状態から接続・照合", { flashBase64, startState: "dormant", match: true, screenshot: process.env.SHOT }, r => {
      const p = [];
      if (!/RP2350/.test(r.status)) p.push("状態表示に RP2350 がない");
      if (!/Cortex-M33/.test(r.target)) p.push("CPU が Cortex-M33 と表示されない");
      if (!/FWProgram/.test(r.fw)) p.push("プログラム名 FWProgram が読めていない");
      if (r.components < 5) p.push(`コンポーネントが ${r.components} 件`);
      if (!/一致しました/.test(r.match || "") || /一致しませんでした/.test(r.match || "")) p.push("照合で一致しない: " + r.match);
      if (r.stats.maxResponse > 64 || r.stats.maxRequest > 64) p.push("パケットサイズ超過");
      return p;
    });
    ok &= await run(browser, base, "SWD 状態から接続", { flashBase64, startState: "swd" }, r =>
      /RP2350/.test(r.status) ? [] : ["接続できない"]);
    ok &= await run(browser, base, "読み残しの応答がある", { flashBase64, startState: "swd", stale: true }, r =>
      /RP2350/.test(r.status) && /破棄/.test(r.log) ? [] : ["読み残しを処理できない"]);
    ok &= await run(browser, base, "フラッシュが空", { flashBase64: "", startState: "dormant" }, r =>
      /空/.test(r.fw) ? [] : ["空のフラッシュと表示されない: " + r.fw]);
    ok &= await run(browser, base, "ターゲット未接続", { flashBase64, startState: "none" }, r =>
      /応答しません/.test(r.status) ? [] : ["未接続のエラー表示がない"]);
  } finally {
    await browser.close();
    server.close();
  }
  process.exit(ok ? 0 : 1);
})();
