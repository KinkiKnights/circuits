// RP2350 固有の情報: チップ ID、コアの状態、書き込まれている FW の binary_info。

import { DapError, hex } from "./cmsis-dap.js";
import { MemAp } from "./adi.js";

const FLASH_BASE = 0x10000000;
const FLASH_END = 0x11000000;

const CPU_PARTS = { 0xd21: "Cortex-M33", 0xc60: "Cortex-M0+", 0xd20: "Cortex-M23" };
const CHIP_PARTS = { 0x0002: "RP2040", 0x0004: "RP2350" };

/** CPUID が読める AHB の MEM-AP を探す（RP2350 では最初のものがコア 0） */
export async function findCoreAp(adi, components, log = () => {}) {
  const aps = components.filter(c => c.isMemAp && [0x1, 0x5, 0x8].includes(c.apType));
  for (const c of aps) {
    try {
      const mem = new MemAp(adi, c.base);
      await mem.init();
      const cpuid = await mem.read32(0xe000ed00);
      if (cpuid !== 0 && cpuid !== 0xffffffff) {
        log(`MEM-AP ${hex(c.base)}: CSW = ${hex(mem.cswValue)}、CPUID = ${hex(cpuid)}`);
        mem.cpuid = cpuid;
        return mem;
      }
    } catch (e) {
      log(`MEM-AP ${hex(c.base)} は使えません: ${e.message}`);
      await adi.clearErrors();
    }
  }
  throw new DapError("CPU に接続できる MEM-AP が見つかりません");
}

async function tryRead(mem, addr) {
  try { return await mem.read32(addr); } catch { return null; }
}

export async function chipInfo(mem) {
  const info = {};
  const cpuid = mem.cpuid;
  info.cpu = {
    raw: cpuid,
    name: (cpuid >>> 24) === 0x41 ? (CPU_PARTS[(cpuid >>> 4) & 0xfff] || `Arm ${hex((cpuid >>> 4) & 0xfff, 3)}`) : hex(cpuid),
    rev: `r${(cpuid >>> 20) & 0xf}p${cpuid & 0xf}`,
  };

  const dhcsr = await tryRead(mem, 0xe000edf0);
  if (dhcsr !== null) {
    const st = [];
    if (dhcsr & (1 << 19)) st.push("ロックアップ");
    if (dhcsr & (1 << 17)) st.push("停止中（halt）");
    else if (dhcsr & (1 << 18)) st.push("スリープ");
    else st.push("動作中");
    if (dhcsr & (1 << 25)) st.push("リセットあり");
    info.core = { raw: dhcsr, text: st.join("・") };
  }
  const dscsr = await tryRead(mem, 0xe000ee08);
  if (dscsr !== null) info.security = (dscsr & (1 << 16)) ? "セキュア" : "非セキュア";

  const chipId = await tryRead(mem, 0x40000000);
  if (chipId !== null) {
    const part = (chipId >>> 12) & 0xffff;
    info.chip = {
      raw: chipId, part, name: CHIP_PARTS[part] || `不明（PART ${hex(part, 4)}）`,
      manufacturer: (chipId >>> 1) & 0x7ff, revision: chipId >>> 28,
    };
  }
  const rom = await tryRead(mem, 0x00000010);
  if (rom !== null && (rom & 0xffff) === 0x754d) { // 'M','u'
    info.bootrom = { chip: (rom >>> 16) & 0xff, version: rom >>> 24 };
  }
  return info;
}

// binary_info（pico-sdk の pico/binary_info/defs.h・structure.h）
const BI_MARKER_START = 0x7188ebf2;
const BI_MARKER_END = 0xe71aa390;
const BI_TYPE_ID_AND_INT = 5;
const BI_TYPE_ID_AND_STRING = 6;
const BI_TAG_RP = 0x5052;
const BI_IDS = {
  0x02031c86: "name",
  0x11a9bc3a: "version",
  0x9da22254: "buildDate",
  0x1856239a: "url",
  0xb6a07c19: "description",
  0xa1f4b453: "feature",
  0x4275f0d3: "buildAttribute",
  0x5360b3ab: "sdkVersion",
  0xb63cffbb: "board",
  0x7f8882e1: "boot2",
  0x68f465de: "binaryEnd",
};

const inFlash = a => a >= FLASH_BASE && a < FLASH_END;

/** フラッシュ先頭から binary_info を探して、プログラム名・版数などを返す。見つからなければ null。 */
export async function binaryInfo(mem, log = () => {}) {
  const head = await mem.readWords(FLASH_BASE, 256);
  let at = -1;
  for (let i = 0; i + 4 < head.length; i++) {
    if (head[i] === BI_MARKER_START && head[i + 4] === BI_MARKER_END) { at = i; break; }
  }
  if (at < 0) {
    const blank = head.every(w => w === 0xffffffff);
    log(blank ? "フラッシュの先頭が消去状態（0xFF）です" : "フラッシュの先頭 1KB に binary_info がありません");
    return blank ? { blank: true } : null;
  }
  const [start, end, mapAddr] = [head[at + 1], head[at + 2], head[at + 3]];
  if (!inFlash(start) || end < start || end - start > 4096) {
    log(`binary_info の範囲が不正です（${hex(start)}〜${hex(end)}）`);
    return null;
  }

  // RAM にコピーされるデータ用のアドレス変換表（source, dest_start, dest_end の 0 終端配列）
  const maps = [];
  if (inFlash(mapAddr)) {
    const t = await mem.readWords(mapAddr, 30);
    for (let i = 0; i + 2 < t.length && t[i] !== 0; i += 3) maps.push([t[i], t[i + 1], t[i + 2]]);
  }
  const tr = p => {
    for (const [src, ds, de] of maps) if (p >= ds && p < de) return (src + (p - ds)) >>> 0;
    return p;
  };
  const readString = async p => {
    const a = tr(p);
    if (!inFlash(a)) return null;
    let s = new Uint8Array(0);
    for (let len = 64; len <= 512; len *= 2) {
      s = await mem.readBytes(a, len);
      const z = s.indexOf(0);
      if (z >= 0) return new TextDecoder().decode(s.subarray(0, z));
    }
    return new TextDecoder().decode(s);
  };

  const ptrs = await mem.readWords(start, (end - start) / 4);
  const out = { features: [], raw: [] };
  for (const p0 of ptrs) {
    const p = tr(p0);
    if (!inFlash(p)) continue;
    const [typeTag, id, value] = await mem.readWords(p, 3);
    const type = typeTag & 0xffff, tag = typeTag >>> 16;
    if (tag !== BI_TAG_RP) continue;
    const key = BI_IDS[id];
    if (type === BI_TYPE_ID_AND_STRING) {
      const str = await readString(value);
      if (str === null) continue;
      if (key === "feature") out.features.push(str);
      else if (key) out[key] = str;
      else out.raw.push([hex(id), str]);
    } else if (type === BI_TYPE_ID_AND_INT && key === "binaryEnd") {
      out.binaryEnd = value >>> 0;
    }
  }
  log(`binary_info: ${ptrs.length} 項目（${hex(start)}）`);
  return out;
}

/** サイトの catalog.json にある .bin と、フラッシュの内容を SHA-256 で比べる */
export async function matchFirmware(mem, catalog, onProgress) {
  const candidates = [];
  for (const fw of catalog.firmware) {
    const add = (label, variant, files) => {
      for (const f of files || []) {
        if (f.name.endsWith(".bin") && f.sha256 && f.size) {
          candidates.push({ fw: fw.id, fwName: fw.name, label, variant, size: f.size, sha256: f.sha256, url: fw.url });
        }
      }
    };
    for (const b of fw.builds || []) if (b.ok) add(`開発版 ${b.version || ""}`.trim(), b.variant, b.files);
    for (const r of fw.releases || []) for (const v of r.variants || []) add(`v${r.version}`, v.variant, v.files);
  }
  if (!candidates.length) return { candidates: 0, matches: [] };
  const maxSize = Math.min(Math.max(...candidates.map(c => c.size)), 4 * 1024 * 1024);
  const t0 = performance.now();
  const data = await mem.readBytes(FLASH_BASE, maxSize, (done, total) => onProgress && onProgress(done / total));
  const seconds = (performance.now() - t0) / 1000;
  const cache = new Map();
  const matches = [];
  for (const c of candidates) {
    if (c.size > data.length) continue;
    if (!cache.has(c.size)) {
      const digest = await crypto.subtle.digest("SHA-256", data.subarray(0, c.size));
      cache.set(c.size, [...new Uint8Array(digest)].map(b => b.toString(16).padStart(2, "0")).join(""));
    }
    if (cache.get(c.size) === c.sha256) matches.push(c);
  }
  return { candidates: candidates.length, matches, bytes: maxSize, seconds };
}
