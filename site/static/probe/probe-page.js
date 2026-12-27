// Debug Probe 接続テストページ（試作）

import { CmsisDap, WebUsbTransport, hex } from "./cmsis-dap.js";
import { Adi, componentName, designerName } from "./adi.js";
import { binaryInfo, chipInfo, findCoreAp, matchFirmware } from "./rp2350.js";

const $ = sel => document.querySelector(sel);
const root = document.body.dataset.root || "";

const state = { transport: null, dap: null, adi: null, mem: null, busy: false };

function log(msg) {
  const el = $("#probe-log");
  const t = new Date().toLocaleTimeString("ja-JP", { hour12: false });
  el.textContent += `[${t}] ${msg}\n`;
  el.scrollTop = el.scrollHeight;
}

function esc(s) {
  return String(s ?? "").replace(/[&<>"']/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
}

function spec(rows) {
  return '<dl class="spec">' + rows.filter(r => r && r[1] !== undefined && r[1] !== null && r[1] !== "")
    .map(([k, v, raw]) => `<dt>${esc(k)}</dt><dd>${raw ? v : esc(v)}</dd>`).join("") + "</dl>";
}

function show(id, html) {
  const el = $(id);
  el.innerHTML = html;
  el.closest(".probe-card").hidden = false;
}

function setStatus(text, kind = "") {
  const el = $("#probe-status");
  el.textContent = text;
  el.className = "probe-status " + kind;
}

function setBusy(busy) {
  state.busy = busy;
  $("#btn-connect").disabled = busy || !!state.dap;
  $("#btn-disconnect").disabled = busy || !state.dap;
  $("#btn-match").disabled = busy || !state.mem;
  $("#btn-reread").disabled = busy || !state.mem;
}

async function cleanup() {
  const { adi, dap, transport } = state;
  state.adi = state.dap = state.mem = state.transport = null;
  try { if (adi) await adi.close(); } catch { /* 無視 */ }
  try { if (dap) { await dap.hostStatus(false); await dap.disconnect(); } } catch { /* 無視 */ }
  if (transport) await transport.close();
}

function resetCards() {
  for (const el of document.querySelectorAll(".probe-card")) el.hidden = true;
  $("#probe-match").innerHTML = "";
}

async function readFirmwareInfo() {
  const bi = await binaryInfo(state.mem, log);
  if (!bi) {
    show("#probe-fw", '<p class="muted">binary_info が見つかりません（Pico SDK 以外でビルドされた FW か、フラッシュが壊れている可能性があります）。</p>');
  } else if (bi.blank) {
    show("#probe-fw", '<p class="muted">フラッシュは空です（消去状態）。</p>');
  } else {
    show("#probe-fw", spec([
      ["プログラム名", bi.name],
      ["版数", bi.version ? `<strong>${esc(bi.version)}</strong>` : "（なし）", true],
      ["ビルド日", bi.buildDate],
      ["ビルド種別", bi.buildAttribute],
      ["Pico SDK", bi.sdkVersion],
      ["PICO_BOARD", bi.board],
      ["機能", bi.features.join("、")],
      ["サイズ", bi.binaryEnd ? `${((bi.binaryEnd - 0x10000000) / 1024).toFixed(1)} KB` : null],
      ...bi.raw.map(([id, v]) => [id, v]),
    ]));
  }
}

async function connect() {
  if (!WebUsbTransport.supported()) return;
  resetCards();
  $("#probe-log").textContent = "";
  setBusy(true);
  setStatus("プローブを選んでください…");
  try {
    state.transport = await WebUsbTransport.request();
  } catch (e) {
    setStatus(e.name === "NotFoundError" ? "プローブが選ばれませんでした" : e.message, "warn");
    setBusy(false);
    return;
  }
  try {
    setStatus("プローブに接続中…");
    await state.transport.open();
    log(`USB: ${state.transport.name}（インターフェース「${state.transport.interfaceName || "-"}」）`);
    const dap = new CmsisDap(state.transport, log);
    await dap.init();
    state.dap = dap;
    const p = await dap.probeInfo();
    show("#probe-info", spec([
      ["製品", `${p.vendor} ${p.product}`.trim()],
      ["シリアル", p.serial],
      ["ファームウェア", p.firmware],
      ["CMSIS-DAP", p.protocol],
      ["パケットサイズ", `${p.packetSize} バイト`],
    ]));
    try { await dap.hostStatus(true); } catch { /* 非対応のプローブもある */ }

    setStatus("ターゲットに接続中…");
    const clock = Number($("#probe-clock").value);
    state.adi = new Adi(dap, log);
    const dp = await state.adi.connect(clock);
    log(`SWD クロック ${clock / 1e6} MHz`);

    const comps = await state.adi.discover();
    $("#probe-components").innerHTML = comps.map(c => `<tr>
        <td><code>${"&nbsp;&nbsp;".repeat(c.depth)}${hex(c.base)}</code></td>
        <td>${esc(componentName(c))}</td>
        <td class="small">${c.error ? esc(c.error) : c.preamble ? esc(designerName(c.designer)) + " / PART " + hex(c.part, 3) : ""}</td>
        <td class="small"><code>${c.idr !== undefined ? "IDR " + hex(c.idr) : c.devarch ? "DEVARCH " + hex(c.devarch) : ""}</code></td>
      </tr>`).join("");

    state.mem = await findCoreAp(state.adi, comps, log);
    const chip = await chipInfo(state.mem);
    show("#probe-target", spec([
      ["チップ", chip.chip ? `<strong>${esc(chip.chip.name)}</strong>（リビジョン ${chip.chip.revision}、CHIP_ID <code>${hex(chip.chip.raw)}</code>）` : "（読めません）", true],
      ["CPU", `${chip.cpu.name} ${chip.cpu.rev}`],
      ["コアの状態", chip.core ? chip.core.text : null],
      ["セキュリティ", chip.security],
      ["ブート ROM", chip.bootrom ? `版数 ${chip.bootrom.version}` : null],
      ["DP", `${hex(dp.dpidr)}（DPv${dp.version}、${dp.designerName}）`],
      ["MEM-AP", hex(state.mem.base)],
    ]));
    $("#probe-components").closest(".probe-card").hidden = false;

    setStatus("フラッシュを読んでいます…");
    try {
      await readFirmwareInfo();
    } catch (e) {
      log(`binary_info の読み出しに失敗: ${e.message}`);
      show("#probe-fw", `<p class="note">フラッシュを読めませんでした（${esc(e.message)}）。コアが停止・リセット中だとフラッシュが読めないことがあります。</p>`);
    }
    $("#probe-match-card").hidden = false;
    setStatus(chip.chip ? `接続しました: ${chip.chip.name}` : "接続しました", "ok");
  } catch (e) {
    log(`エラー: ${e.message}`);
    setStatus(e.message, "error");
    await cleanup();
  } finally {
    setBusy(false);
  }
}

async function disconnect() {
  setBusy(true);
  await cleanup();
  setStatus("切断しました");
  setBusy(false);
}

async function reread() {
  setBusy(true);
  try {
    await readFirmwareInfo();
    setStatus("読み直しました", "ok");
  } catch (e) {
    log(`エラー: ${e.message}`);
    setStatus(e.message, "error");
  } finally {
    setBusy(false);
  }
}

async function match() {
  setBusy(true);
  const out = $("#probe-match");
  const bar = $("#probe-progress");
  bar.hidden = false;
  bar.value = 0;
  try {
    const catalog = await (await fetch(root + "catalog.json", { cache: "no-cache" })).json();
    out.innerHTML = '<p class="muted small">フラッシュを読んでいます…</p>';
    const r = await matchFirmware(state.mem, catalog, f => { bar.value = f; });
    log(`照合: ${r.candidates} 件の .bin と比較（${(r.bytes / 1024).toFixed(0)} KB を ${r.seconds?.toFixed(1)} 秒で読み出し）`);
    if (!r.matches.length) {
      out.innerHTML = `<p>サイトにある FW（${r.candidates} 件）のどれとも一致しませんでした。手元でビルドした FW か、別の版の可能性があります。</p>`;
    } else {
      out.innerHTML = "<p>次の FW と一致しました。</p><ul>" + r.matches.map(m =>
        `<li><a href="${esc(root + m.url)}">${esc(m.fwName)}</a> — ${esc(m.label)}${m.variant !== "default" ? `（<code>${esc(m.variant)}</code>）` : ""}</li>`).join("") + "</ul>";
    }
    setStatus("照合しました", "ok");
  } catch (e) {
    log(`エラー: ${e.message}`);
    out.innerHTML = `<p class="note">照合に失敗しました: ${esc(e.message)}</p>`;
  } finally {
    bar.hidden = true;
    setBusy(false);
  }
}

function init() {
  if (!WebUsbTransport.supported()) {
    $("#probe-unsupported").hidden = false;
    $("#btn-connect").disabled = true;
    return;
  }
  if (!window.isSecureContext) {
    $("#probe-unsupported").hidden = false;
  }
  $("#btn-connect").addEventListener("click", connect);
  $("#btn-disconnect").addEventListener("click", disconnect);
  $("#btn-match").addEventListener("click", match);
  $("#btn-reread").addEventListener("click", reread);
  navigator.usb.addEventListener("disconnect", e => {
    if (state.transport && e.device === state.transport.device) {
      log("プローブが外されました");
      state.adi = state.dap = state.mem = state.transport = null;
      setStatus("プローブが外されました", "warn");
      setBusy(false);
    }
  });
  setBusy(false);
}

init();
