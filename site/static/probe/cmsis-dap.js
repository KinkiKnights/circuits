// CMSIS-DAP v2（USB バルク転送）を WebUSB で扱う。
// 対象: Raspberry Pi Debug Probe / debugprobe を書いた Pico など、CMSIS-DAP v2 のプローブ。
// 仕様: https://arm-software.github.io/CMSIS_5/DAP/html/group__DAP__Commands__gr.html

export class DapError extends Error {}

/** DAP_Transfer / DAP_TransferBlock の ACK 異常 */
export class TransferError extends DapError {
  constructor(message, ack, done) {
    super(message);
    this.ack = ack;    // 1: OK, 2: WAIT, 4: FAULT, 7: 応答なし, bit3: パリティ等のプロトコルエラー
    this.done = done;  // 正常に終わった転送の数
  }
  get isFault() { return (this.ack & 7) === 4; }
}

export const CMD = {
  INFO: 0x00, HOST_STATUS: 0x01, CONNECT: 0x02, DISCONNECT: 0x03,
  TRANSFER_CONFIGURE: 0x04, TRANSFER: 0x05, TRANSFER_BLOCK: 0x06,
  RESET_TARGET: 0x0a, SWJ_PINS: 0x10, SWJ_CLOCK: 0x11, SWJ_SEQUENCE: 0x12, SWD_CONFIGURE: 0x13,
};

export const INFO = {
  VENDOR: 0x01, PRODUCT: 0x02, SERIAL: 0x03, PROTOCOL_VERSION: 0x04, FW_VERSION: 0x09,
  CAPABILITIES: 0xf0, PACKET_COUNT: 0xfe, PACKET_SIZE: 0xff,
};

// requestDevice のフィルタ（どれかに当てはまる USB 機器が選択肢に出る）
export const PROBE_FILTERS = [
  { vendorId: 0x2e8a, productId: 0x000c }, // Raspberry Pi Debug Probe / debugprobe
  { vendorId: 0x2e8a },                     // その他の Raspberry Pi 製（picoprobe など）
  { vendorId: 0x0d28 },                     // Arm DAPLink
  { vendorId: 0xc251 },                     // Keil ULINK
];

const ACK_TEXT = { 1: "OK", 2: "WAIT", 4: "FAULT", 7: "応答なし" };
export function ackText(ack) {
  const base = ACK_TEXT[ack & 7] || `0x${(ack & 7).toString(16)}`;
  return (ack & 8) ? `${base}（パリティ/プロトコルエラー）` : base;
}

const hex = (v, n = 8) => "0x" + (v >>> 0).toString(16).padStart(n, "0");
export { hex };

function withTimeout(promise, ms, what) {
  let timer;
  return Promise.race([
    promise,
    new Promise((_, reject) => { timer = setTimeout(() => reject(new DapError(`${what} がタイムアウトしました（${ms}ms）`)), ms); }),
  ]).finally(() => clearTimeout(timer));
}

/** WebUSB の 1 台のプローブ。transfer() で 1 コマンド送って 1 応答を受け取る。 */
export class WebUsbTransport {
  constructor(device) {
    this.device = device;
    this.readSize = 64;
  }

  static supported() { return typeof navigator !== "undefined" && !!navigator.usb; }

  static async request() {
    return new WebUsbTransport(await navigator.usb.requestDevice({ filters: PROBE_FILTERS }));
  }

  get name() {
    const d = this.device;
    return `${d.manufacturerName || ""} ${d.productName || ""}`.trim() || "USB 機器";
  }

  async open() {
    const d = this.device;
    if (!d.opened) await d.open();
    if (!d.configuration) await d.selectConfiguration(1);
    let best = null;
    for (const intf of d.configuration.interfaces) {
      for (const alt of intf.alternates) {
        if (alt.interfaceClass !== 0xff) continue;
        const outEp = alt.endpoints.find(e => e.direction === "out" && e.type === "bulk");
        const inEp = alt.endpoints.find(e => e.direction === "in" && e.type === "bulk");
        if (!outEp || !inEp) continue;
        const score = /CMSIS-DAP/i.test(alt.interfaceName || "") ? 2 : 1;
        if (!best || score > best.score) best = { intf, alt, outEp, inEp, score };
      }
    }
    if (!best) {
      throw new DapError("CMSIS-DAP v2 のインターフェースが見つかりません。Debug Probe のファームウェア（debugprobe）が古い可能性があります。");
    }
    try {
      await d.claimInterface(best.intf.interfaceNumber);
    } catch (e) {
      throw new DapError("プローブを使用できません。OpenOCD や VS Code など、ほかのソフトがプローブを使っていないか確認してください。（" + e.message + "）");
    }
    if (best.alt.alternateSetting) await d.selectAlternateInterface(best.intf.interfaceNumber, best.alt.alternateSetting);
    this.ifNum = best.intf.interfaceNumber;
    this.interfaceName = best.alt.interfaceName || "";
    this.outEp = best.outEp.endpointNumber;
    this.inEp = best.inEp.endpointNumber;
    this.readSize = best.inEp.packetSize || 64;
  }

  async transfer(data, timeout = 3000) {
    const out = await withTimeout(this.device.transferOut(this.outEp, data), timeout, "プローブへの送信");
    if (out.status !== "ok") throw new DapError(`送信に失敗しました（${out.status}）`);
    return this.receive(timeout);
  }

  async receive(timeout = 3000) {
    const res = await withTimeout(this.device.transferIn(this.inEp, this.readSize), timeout, "プローブからの受信");
    if (res.status !== "ok") throw new DapError(`受信に失敗しました（${res.status}）`);
    return new Uint8Array(res.data.buffer, res.data.byteOffset, res.data.byteLength);
  }

  async close() {
    try { if (this.ifNum !== undefined) await this.device.releaseInterface(this.ifNum); } catch { /* 無視 */ }
    try { await this.device.close(); } catch { /* 無視 */ }
  }
}

const u32 = (b, o) => (b[o] | (b[o + 1] << 8) | (b[o + 2] << 16) | (b[o + 3] << 24)) >>> 0;
const le32 = v => [v & 0xff, (v >>> 8) & 0xff, (v >>> 16) & 0xff, (v >>> 24) & 0xff];

/** CMSIS-DAP コマンド。log(msg) を渡すと送受信の概要を記録する。 */
export class CmsisDap {
  constructor(transport, log = () => {}) {
    this.t = transport;
    this.log = log;
    this.packetSize = 64;
  }

  async cmd(bytes) {
    let res = await this.t.transfer(Uint8Array.from(bytes));
    // 前回の接続で読み残した応答が先に届いた場合は読み捨てる
    for (let i = 0; i < 4 && res.length && res[0] !== bytes[0]; i++) {
      this.log(`読み残しの応答（コマンド ${hex(res[0], 2)}）を破棄しました`);
      res = await this.t.receive(500);
    }
    if (res.length === 0 || res[0] !== bytes[0]) {
      throw new DapError(`プローブの応答が不正です（コマンド ${hex(bytes[0], 2)} に対して ${res.length ? hex(res[0], 2) : "空"}）`);
    }
    return res;
  }

  async info(id) {
    const r = await this.cmd([CMD.INFO, id]);
    return r.subarray(2, 2 + r[1]);
  }

  async infoString(id) {
    const b = await this.info(id);
    const end = b.indexOf(0);
    return new TextDecoder().decode(end >= 0 ? b.subarray(0, end) : b);
  }

  async init() {
    const size = await this.info(INFO.PACKET_SIZE);
    if (size.length >= 2) this.packetSize = size[0] | (size[1] << 8);
    // 応答が USB パケットより長くなることがあるプローブに備えて受信長を合わせる
    this.t.readSize = Math.max(this.t.readSize, this.packetSize);
    const caps = await this.info(INFO.CAPABILITIES);
    this.caps = caps[0] || 0;
    if (!(this.caps & 0x01)) throw new DapError("このプローブは SWD に対応していません");
  }

  async probeInfo() {
    const out = {};
    for (const [key, id] of [["vendor", INFO.VENDOR], ["product", INFO.PRODUCT], ["serial", INFO.SERIAL],
      ["protocol", INFO.PROTOCOL_VERSION], ["firmware", INFO.FW_VERSION]]) {
      try { out[key] = await this.infoString(id); } catch { out[key] = ""; }
    }
    out.packetSize = this.packetSize;
    return out;
  }

  async connectSwd() {
    const r = await this.cmd([CMD.CONNECT, 1]);
    if (r[1] !== 1) throw new DapError("SWD モードに切り替えられません");
  }

  async disconnect() { await this.cmd([CMD.DISCONNECT]); }

  async hostStatus(connected) { await this.cmd([CMD.HOST_STATUS, 0, connected ? 1 : 0]); }

  async swjClock(hz) {
    const r = await this.cmd([CMD.SWJ_CLOCK, ...le32(hz)]);
    if (r[1] !== 0) throw new DapError(`SWD クロック ${hz}Hz を設定できません`);
  }

  async transferConfigure(idleCycles = 0, waitRetry = 100, matchRetry = 0) {
    await this.cmd([CMD.TRANSFER_CONFIGURE, idleCycles, waitRetry & 0xff, waitRetry >> 8, matchRetry & 0xff, matchRetry >> 8]);
  }

  async swdConfigure(cfg = 0) { await this.cmd([CMD.SWD_CONFIGURE, cfg]); }

  /** SWDIO/TMS に bits ビットを出力（LSB から）。value は BigInt。 */
  async swjSequence(bits, value) {
    let v = BigInt(value);
    while (bits > 0) {
      const n = Math.min(bits, 256);
      const bytes = [];
      for (let i = 0; i < Math.ceil(n / 8); i++) { bytes.push(Number(v & 0xffn)); v >>= 8n; }
      const r = await this.cmd([CMD.SWJ_SEQUENCE, n === 256 ? 0 : n, ...bytes]);
      if (r[1] !== 0) throw new DapError("SWJ シーケンスの送信に失敗しました");
      bits -= n;
    }
  }

  /** nRESET などのピン操作。戻り値は現在のピン状態。 */
  async swjPins(output, select, waitUs = 0) {
    const r = await this.cmd([CMD.SWJ_PINS, output, select, ...le32(waitUs)]);
    return r[1];
  }

  /**
   * DAP_Transfer。ops は { req, data? } の配列（req は CMSIS-DAP の転送要求バイト）。
   * パケットに収まるよう自動で分割し、読み出し値を順に返す。
   */
  async transfer(ops) {
    const results = [];
    let i = 0;
    while (i < ops.length) {
      const pkt = [CMD.TRANSFER, 0, 0];
      let reads = 0;
      const start = i;
      while (i < ops.length && pkt[2] < 255) {
        const op = ops[i];
        const isRead = (op.req & 2) !== 0;
        const reqLen = isRead ? 1 : 5;
        if (pkt.length + reqLen > this.packetSize || 3 + (reads + (isRead ? 1 : 0)) * 4 > this.packetSize) break;
        pkt.push(op.req);
        if (!isRead) pkt.push(...le32(op.data >>> 0));
        else reads++;
        pkt[2]++;
        i++;
      }
      const r = await this.cmd(pkt);
      const done = r[1], ack = r[2];
      if (done !== pkt[2] || ack !== 1) {
        throw new TransferError(`SWD 転送に失敗しました（${start + done + 1} 番目の転送: ${ackText(ack)}）`, ack, start + done);
      }
      for (let k = 0; k < reads; k++) results.push(u32(r, 3 + k * 4));
    }
    return results;
  }

  /** 同じレジスタを count 回読む（DAP_TransferBlock）。 */
  async readBlock(req, count) {
    const out = new Uint32Array(count);
    const perPacket = Math.floor((this.packetSize - 4) / 4);
    let done = 0;
    while (done < count) {
      const n = Math.min(perPacket, count - done);
      const r = await this.cmd([CMD.TRANSFER_BLOCK, 0, n & 0xff, n >> 8, req | 2]);
      const got = r[1] | (r[2] << 8), ack = r[3];
      if (got !== n || ack !== 1) throw new TransferError(`ブロック読み出しに失敗しました（${ackText(ack)}）`, ack, done + got);
      for (let k = 0; k < n; k++) out[done + k] = u32(r, 4 + k * 4);
      done += n;
    }
    return out;
  }

  /** 同じレジスタに書く（DAP_TransferBlock）。 */
  async writeBlock(req, words) {
    const perPacket = Math.floor((this.packetSize - 5) / 4);
    let done = 0;
    while (done < words.length) {
      const n = Math.min(perPacket, words.length - done);
      const pkt = [CMD.TRANSFER_BLOCK, 0, n & 0xff, n >> 8, req & ~2];
      for (let k = 0; k < n; k++) pkt.push(...le32(words[done + k]));
      const r = await this.cmd(pkt);
      const got = r[1] | (r[2] << 8), ack = r[3];
      if (got !== n || ack !== 1) throw new TransferError(`ブロック書き込みに失敗しました（${ackText(ack)}）`, ack, done + got);
      done += n;
    }
  }
}
