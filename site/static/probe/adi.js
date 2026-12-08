// Arm Debug Interface（SWD）。RP2350 は ADIv6（DPv3）で、AP はアドレスで指定する。
// 参考: Arm ADIv6.0 仕様、pyOCD（Apache-2.0）の coresight 実装。

import { DapError, TransferError, hex } from "./cmsis-dap.js";

// DP レジスタ（A[3:2]）
const DP_IDR = 0x0;     // bank0: DPIDR, bank1: DPIDR1, bank2: BASEPTR0, bank3: BASEPTR1
const DP_ABORT = 0x0;   // 書き込み
const DP_CTRL = 0x4;    // bank0: CTRL/STAT, bank5: SELECT1
const DP_SELECT = 0x8;
const DP_RDBUFF = 0xc;

const CSYSPWRUPREQ = 1 << 30, CDBGPWRUPREQ = 1 << 28;
const CSYSPWRUPACK = 1 << 31, CDBGPWRUPACK = 1 << 29;
const PWRUPACK = (CSYSPWRUPACK | CDBGPWRUPACK) >>> 0;

const dpReq = (read, addr) => (read ? 2 : 0) | (addr & 0xc);
const apReq = (read, addr) => 1 | (read ? 2 : 0) | (addr & 0xc);

// SWJ シーケンス（LSB から送出）。pyOCD の SWJSequenceSender と同じ。
const SEQ = {
  lineReset: [51, 0x7ffffffffffffn],
  jtagToDormant: [39, 0x33bbbbban],
  swdToDormant: [16, 0xe3bcn],
  selectionAlert: [136, 0x19bc0ea2e3ddafe986852d956209f392ffn],
  swdActivation: [12, 0x01a0n],
  idle: [2, 0n],
};

const DESIGNERS = { 0x23b: "Arm", 0x493: "Raspberry Pi", 0x093: "Raspberry Pi" };

export class Adi {
  constructor(dap, log = () => {}) {
    this.dap = dap;
    this.log = log;
    this.selAddr = null; // SELECT[31:4] のキャッシュ（AP アドレス）
    this.selBank = null; // SELECT[3:0]
  }

  async sendSequence(names) {
    for (const n of names) await this.dap.swjSequence(SEQ[n][0], SEQ[n][1]);
  }

  /** SWD に切り替えて DPIDR を読む。休止（dormant）状態からの起こし方を 2 通り試す。 */
  async connect(clockHz) {
    const dap = this.dap;
    await dap.connectSwd();
    await dap.swjClock(clockHz);
    await dap.transferConfigure(0, 100, 0);
    await dap.swdConfigure(0);

    const variants = [
      ["JTAG→休止→SWD", ["lineReset", "jtagToDormant", "selectionAlert", "swdActivation", "lineReset", "idle"]],
      ["SWD→休止→SWD", ["lineReset", "swdToDormant", "selectionAlert", "swdActivation", "lineReset", "idle"]],
      ["ラインリセットのみ", ["lineReset", "idle"]],
    ];
    let dpidr = null, lastErr = null;
    for (const [label, seq] of variants) {
      try {
        await this.sendSequence(seq);
        [dpidr] = await dap.transfer([{ req: dpReq(true, DP_IDR) }]);
        this.log(`SWD 接続（${label}）: DPIDR = ${hex(dpidr)}`);
        break;
      } catch (e) {
        lastErr = e;
        this.log(`SWD 接続（${label}）: 失敗 ${e.message}`);
      }
    }
    if (dpidr === null) {
      const hint = lastErr instanceof TransferError && (lastErr.ack & 7) === 7
        ? "ターゲットが応答しません。SWCLK / SWDIO / GND の配線と、基板の電源を確認してください。"
        : "SWD の通信に失敗しました。";
      throw new DapError(hint + (lastErr ? `（${lastErr.message}）` : ""));
    }

    // エラーフラグを消して SELECT を既知の値に。DPIDR を読み直す（SELECT の bank が 0 以外だった場合に備える）
    await dap.transfer([{ req: dpReq(false, DP_ABORT), data: 0x1e }, { req: dpReq(false, DP_SELECT), data: 0 }]);
    this.selAddr = 0; this.selBank = 0;
    [dpidr] = await dap.transfer([{ req: dpReq(true, DP_IDR) }]);
    this.dpidr = dpidr;
    this.dpVersion = (dpidr >>> 12) & 0xf;
    const designer = (dpidr >>> 1) & 0x7ff;
    this.dpInfo = {
      dpidr, version: this.dpVersion, designer, designerName: DESIGNERS[designer] || hex(designer, 3),
      partno: (dpidr >>> 20) & 0xff, revision: dpidr >>> 28,
    };

    // デバッグ電源をオン
    await dap.transfer([{ req: dpReq(false, DP_CTRL), data: CSYSPWRUPREQ | CDBGPWRUPREQ }]);
    let stat = 0;
    for (let i = 0; i < 100; i++) {
      [stat] = await dap.transfer([{ req: dpReq(true, DP_CTRL) }]);
      if (((stat & PWRUPACK) >>> 0) === PWRUPACK) break;
    }
    if ((stat & CDBGPWRUPACK) === 0) throw new DapError(`デバッグ電源がオンになりません（CTRL/STAT = ${hex(stat)}）`);
    this.log(`デバッグ電源オン: CTRL/STAT = ${hex(stat)}`);

    if (this.dpVersion < 3) {
      throw new DapError(`DP のバージョンが ${this.dpVersion} です。この試作は ADIv6（RP2350）のみ対応しています（RP2040 は未対応）。`);
    }
    const idr1 = await this.readDp(DP_IDR, 1);
    this.addrSize = idr1 & 0x7f;
    const base0 = await this.readDp(DP_IDR, 2);
    await this.setSelect(0, 0);
    if (!(base0 & 1)) throw new DapError("DP の BASEPTR が無効です（ROM テーブルの場所が分かりません）");
    this.basePtr = (base0 & 0xfffff000) >>> 0;
    this.log(`DPIDR1 = ${hex(idr1)}（アドレス幅 ${this.addrSize} bit）、BASEPTR0 = ${hex(base0)}`);
    return this.dpInfo;
  }

  async setSelect(addr, bank) {
    addr = (addr & 0xfffffff0) >>> 0;
    if (addr === this.selAddr && bank === this.selBank) return;
    await this.dap.transfer([{ req: dpReq(false, DP_SELECT), data: (addr | bank) >>> 0 }]);
    this.selAddr = addr; this.selBank = bank;
  }

  async readDp(addr, bank = 0) {
    await this.setSelect(this.selAddr ?? 0, bank);
    const [v] = await this.dap.transfer([{ req: dpReq(true, addr) }]);
    return v;
  }

  async clearErrors() {
    await this.dap.transfer([{ req: dpReq(false, DP_ABORT), data: 0x1e }]);
  }

  /** AP アドレス空間の 1 ワード */
  async apRead(addr) {
    await this.setSelect(addr, 0);
    const [v] = await this.dap.transfer([{ req: apReq(true, addr) }]);
    return v;
  }

  async apWrite(addr, value) {
    await this.setSelect(addr, 0);
    await this.dap.transfer([{ req: apReq(false, addr), data: value }]);
  }

  /** AP アドレス空間の連続ワード（16 バイトごとに SELECT を切り替える）。1 回の DAP_Transfer にまとめる。 */
  async apReadRange(addr, count) {
    const ops = [];
    let sel = this.selAddr, bank = this.selBank;
    for (let i = 0; i < count; i++) {
      const a = (addr + i * 4) >>> 0;
      if ((a & ~0xf) >>> 0 !== sel || bank !== 0) {
        sel = (a & ~0xf) >>> 0; bank = 0;
        ops.push({ req: dpReq(false, DP_SELECT), data: sel });
      }
      ops.push({ req: apReq(true, a) });
    }
    try {
      return await this.dap.transfer(ops);
    } finally {
      this.selAddr = null; // 途中で失敗した場合も含め、次回は SELECT を書き直す
    }
  }

  /** CoreSight コンポーネントの識別情報 */
  async readComponent(base) {
    const cidr = await this.apReadRange(base + 0xff0, 4);
    const preamble = (cidr[0] & 0xff) === 0x0d && (cidr[2] & 0xff) === 0x05 && (cidr[3] & 0xff) === 0xb1;
    const cls = (cidr[1] >>> 4) & 0xf;
    const pidr = await this.apReadRange(base + 0xfe0, 4);
    const [pidr4] = await this.apReadRange(base + 0xfd0, 1);
    const jep = ((pidr[2] & 0x7) << 4) | ((pidr[1] >>> 4) & 0xf);
    const designer = ((pidr4 & 0xf) << 7) | jep;
    const part = (pidr[0] & 0xff) | ((pidr[1] & 0xf) << 8);
    const c = { base, preamble, cls, designer, part, revision: (pidr[2] >>> 4) & 0xf, devarch: 0, archid: 0 };
    if (preamble && cls === 0x9) {
      [c.devarch] = await this.apReadRange(base + 0xfbc, 1);
      if (c.devarch & (1 << 20)) c.archid = c.devarch & 0xffff;
    }
    c.isRomTable = preamble && (cls === 0x1 || (cls === 0x9 && c.archid === 0x0af7));
    c.isMemAp = preamble && cls === 0x9 && c.archid === 0x0a17;
    return c;
  }

  /** ROM テーブルをたどってコンポーネント一覧を作る */
  async discover() {
    const found = [];
    const walk = async (base, depth) => {
      const c = await this.readComponent(base);
      c.depth = depth;
      found.push(c);
      if (c.isMemAp) {
        c.idr = await this.apRead(base + 0xdfc);
        c.apType = c.idr & 0xf;
        c.apClass = (c.idr >>> 13) & 0xf;
      }
      if (!c.isRomTable || depth > 3) return;
      const maxEntries = c.cls === 0x9 ? 512 : 960;
      for (let i = 0; i < maxEntries; i += 16) {
        const entries = await this.apReadRange(base + i * 4, 16);
        for (const e of entries) {
          if (e === 0) return;
          const present = c.cls === 0x9 ? (e & 3) === 3 : (e & 1) === 1;
          if (!present) continue;
          const child = (base + (e & 0xfffff000)) >>> 0;
          try {
            await walk(child, depth + 1);
          } catch (err) {
            this.log(`コンポーネント ${hex(child)} を読めません: ${err.message}`);
            await this.clearErrors();
            found.push({ base: child, depth: depth + 1, error: err.message });
          }
        }
      }
    };
    await walk(this.basePtr, 0);
    return found;
  }

  async close() {
    try { await this.setSelect(0, 0); } catch { /* 無視 */ }
  }
}

export const AP_TYPES = {
  0x1: "AHB3", 0x2: "APB2/3", 0x4: "AXI3/4", 0x5: "AHB5", 0x6: "APB4/5", 0x7: "AXI5", 0x8: "AHB5（HPROT 拡張）",
};

export function componentName(c) {
  if (c.error) return "読み出し失敗";
  if (!c.preamble) return "（CoreSight コンポーネントではない）";
  if (c.isRomTable) return "ROM テーブル";
  if (c.isMemAp) return `MEM-AP（${AP_TYPES[c.apType] || "type " + c.apType}）`;
  if (c.cls === 0x9) return c.archid ? `コンポーネント（ARCHID ${hex(c.archid, 4)}）` : "コンポーネント";
  return `CLASS ${hex(c.cls, 1)}`;
}

export function designerName(id) { return DESIGNERS[id] || hex(id, 3); }

/** MEM-APv2 経由のメモリアクセス */
export class MemAp {
  constructor(adi, base) {
    this.adi = adi;
    this.base = base;
    this.csw = base + 0xd00;
    this.tar = base + 0xd04;
    this.drw = base + 0xd0c;
  }

  async init() {
    const orig = await this.adi.apRead(this.csw);
    this.origCsw = orig;
    // 32bit アクセス・アドレス自動インクリメント。HPROT はデータ・特権アクセス（pyOCD と同じ）、HNONSEC は元の値のまま
    const want = ((orig & ~(0x3f000000 | 0x00000f3f)) | 0x03000000 | 0x12) >>> 0;
    await this.adi.apWrite(this.csw, want);
    let now = await this.adi.apRead(this.csw);
    if ((now & 0x37) !== 0x12) {
      await this.adi.apWrite(this.csw, ((orig & ~0x37) | 0x12) >>> 0);
      now = await this.adi.apRead(this.csw);
    }
    if ((now & 0x37) !== 0x12) throw new DapError(`MEM-AP の CSW を設定できません（${hex(now)}）`);
    this.cswValue = now;
    return now;
  }

  async read32(addr) {
    try {
      await this.adi.setSelect(this.csw, 0);
      const [v] = await this.adi.dap.transfer([
        { req: apReq(false, this.tar), data: addr >>> 0 },
        { req: apReq(true, this.drw) },
      ]);
      return v;
    } catch (e) {
      if (e instanceof TransferError && e.isFault) await this.adi.clearErrors();
      throw e;
    }
  }

  async write32(addr, value) {
    await this.adi.setSelect(this.csw, 0);
    await this.adi.dap.transfer([
      { req: apReq(false, this.tar), data: addr >>> 0 },
      { req: apReq(false, this.drw), data: value >>> 0 },
    ]);
  }

  /** words ワードを読む。TAR の自動インクリメントは 1KB 境界を越えないので区切って読む。 */
  async readWords(addr, words, onProgress) {
    const out = new Uint32Array(words);
    let done = 0;
    try {
      while (done < words) {
        const a = (addr + done * 4) >>> 0;
        const n = Math.min(words - done, (0x400 - (a & 0x3ff)) >>> 2);
        await this.adi.setSelect(this.csw, 0);
        await this.adi.dap.transfer([{ req: apReq(false, this.tar), data: a }]);
        out.set(await this.adi.dap.readBlock(apReq(true, this.drw), n), done);
        done += n;
        if (onProgress) onProgress(done, words);
      }
    } catch (e) {
      if (e instanceof TransferError && e.isFault) await this.adi.clearErrors();
      throw e;
    }
    return out;
  }

  async readBytes(addr, length, onProgress) {
    const start = addr & ~3;
    const words = Math.ceil((addr + length - start) / 4);
    const w = await this.readWords(start, words, onProgress);
    return new Uint8Array(w.buffer).subarray(addr - start, addr - start + length);
  }
}
