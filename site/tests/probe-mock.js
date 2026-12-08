// テスト用: navigator.usb を、debugprobe（CMSIS-DAP v2）＋ RP2350 を模擬したものに差し替える。
// probe_test.cjs が addInitScript で読み込む。設定は window.__probeMockConfig:
//   flashBase64: フラッシュの内容（.bin）
//   startState:  "dormant"（休止状態から起こす必要がある）/ "swd" / "none"（ターゲット未接続）
// 実機の RP2350 の値は推測を含むので、これはプロトコルの組み立て・分割・解析の確認用。
(() => {
  const cfg = window.__probeMockConfig || {};
  const PACKET = 64;
  const b64 = s => Uint8Array.from(atob(s || ""), c => c.charCodeAt(0));
  const flash = b64(cfg.flashBase64);
  const stats = { transfers: 0, maxRequest: 0, maxResponse: 0, errors: [] };
  window.__probeMockStats = stats;

  const bitsOf = (value, n) => { const out = []; let v = BigInt(value); for (let i = 0; i < n; i++) { out.push(Number(v & 1n)); v >>= 1n; } return out.join(""); };
  const ALERT = bitsOf(0x19bc0ea2e3ddafe986852d956209f392n, 128);
  const ACTIVATE = ALERT + "0000" + bitsOf(0x1a, 8);
  const SWD_TO_DORMANT = "1".repeat(50) + bitsOf(0xe3bc, 16);

  // ---- RP2350 の模擬 ----
  const target = {
    state: cfg.startState || "dormant", // dormant / lockout / reset / swd / none
    history: "",
    ones: 0,
    select: 0,
    ctrl: 0,
    sticky: false,
    csw: { 0x2000: 0x03800040, 0x4000: 0x03800040, 0xa000: 0x00800042 },
    tar: { 0x2000: 0, 0x4000: 0, 0xa000: 0 },
  };

  function swjBit(b) {
    if (target.state === "none") return;
    target.history = (target.history + b).slice(-200);
    target.ones = b ? target.ones + 1 : 0;
    if (target.state === "dormant") {
      if (target.history.endsWith(ACTIVATE)) target.state = "lockout";
      return;
    }
    if (target.history.endsWith(SWD_TO_DORMANT)) { target.state = "dormant"; return; }
    if (target.ones >= 50) target.state = "reset";
  }

  const comp = (cls, devarch, part) => ({ cidr: [0x0d, cls << 4, 0x05, 0xb1], pidr: [part & 0xff, 0xb0 | (part >> 8), 0x0b, 0x00], pidr4: 0x04, devarch });
  const COMPONENTS = {
    0x0000: { ...comp(9, 0x47700af7, 0x4c7), rom: [0x2003, 0x4003, 0x8003, 0xa003, 0] },
    0x2000: { ...comp(9, 0x47700a17, 0x9e3), idr: 0x34770005 },
    0x4000: { ...comp(9, 0x47700a17, 0x9e3), idr: 0x34770005 },
    0x8000: { cidr: [0x0d, 0x90, 0x05, 0xb1], pidr: [0x01, 0x30, 0x0c, 0], pidr4: 0x09, devarch: 0 },
    0xa000: { ...comp(9, 0x47700a17, 0x9e3), idr: 0x24770006 },
  };

  const MEM = { 0xe000ed00: 0x411fd210, 0xe000edf0: 0x01000000, 0xe000ee08: 0x00010000, 0x40000000: 0x20004927, 0x00000010: 0x0202754d };
  function memRead(addr) {
    addr >>>= 0;
    if (addr & 3) return null;
    if (addr in MEM) return MEM[addr] >>> 0;
    if (addr >= 0x10000000 && addr < 0x11000000) {
      const o = addr - 0x10000000;
      let v = 0;
      for (let i = 3; i >= 0; i--) v = (v << 8) | (o + i < flash.length ? flash[o + i] : 0xff);
      return v >>> 0;
    }
    return null; // バスエラー
  }

  function apAccess(read, a, data) {
    const addr = ((target.select & ~0xf) | (a & 0xc)) >>> 0;
    const base = addr & ~0xfff, reg = addr & 0xfff;
    const c = COMPONENTS[base];
    if (!c) return { ack: 1, value: 0 };
    if (reg >= 0xff0) return { ack: 1, value: c.cidr[(reg - 0xff0) >> 2] };
    if (reg >= 0xfe0) return { ack: 1, value: c.pidr[(reg - 0xfe0) >> 2] };
    if (reg === 0xfd0) return { ack: 1, value: c.pidr4 };
    if (reg === 0xfbc) return { ack: 1, value: c.devarch };
    if (c.rom && reg < 0x800) return { ack: 1, value: c.rom[reg >> 2] ?? 0 };
    if (c.idr !== undefined) {
      if (reg === 0xdfc) return { ack: 1, value: c.idr };
      if (reg === 0xd00) {
        if (!read) target.csw[base] = (data & ~0x40) | 0x40;
        return { ack: 1, value: target.csw[base] };
      }
      if (reg === 0xd04) { if (!read) target.tar[base] = data >>> 0; return { ack: 1, value: target.tar[base] }; }
      if (reg === 0xd0c) {
        if (base === 0xa000) return { ack: 1, value: 0 };
        const t = target.tar[base];
        let value = 0;
        if (read) {
          const v = memRead(t);
          if (v === null) { target.sticky = true; return { ack: 4 }; }
          value = v;
        }
        if ((target.csw[base] & 0x30) === 0x10) target.tar[base] = ((t & ~0x3ff) | ((t + 4) & 0x3ff)) >>> 0; // 1KB で折り返す
        return { ack: 1, value };
      }
    }
    return { ack: 1, value: 0 };
  }

  function swdTransfer(req, data) {
    if (target.state === "none" || target.state === "dormant" || target.state === "lockout") return { ack: 7 };
    const apndp = req & 1, read = (req >> 1) & 1, a = req & 0xc;
    if (target.state === "reset") {
      if (apndp || !read || a !== 0) return { ack: 7 };
      target.state = "swd";
    }
    if (!apndp) {
      const bank = target.select & 0xf;
      if (read) {
        if (a === 0x0) return { ack: 1, value: [0x4c013477, 0x00000020, 0x00000001, 0][bank] ?? 0 };
        if (a === 0x4) {
          let v = target.ctrl;
          if (v & (1 << 30)) v |= 1 << 31;
          if (v & (1 << 28)) v |= 1 << 29;
          if (target.sticky) v |= 1 << 5;
          return { ack: 1, value: v >>> 0 };
        }
        if (a === 0xc) return { ack: 1, value: 0 };
        return { ack: 1, value: 0 };
      }
      if (a === 0x0) { if (data & 0x4) target.sticky = false; return { ack: 1 }; }
      if (a === 0x4) { if (bank === 0) target.ctrl = data >>> 0; return { ack: 1 }; }
      if (a === 0x8) { target.select = data >>> 0; return { ack: 1 }; }
      return { ack: 1 };
    }
    if (target.sticky) return { ack: 4 };
    return apAccess(read, a, data >>> 0);
  }

  // ---- CMSIS-DAP の模擬 ----
  const u32 = (b, o) => (b[o] | (b[o + 1] << 8) | (b[o + 2] << 16) | (b[o + 3] << 24)) >>> 0;
  const le32 = v => [v & 0xff, (v >>> 8) & 0xff, (v >>> 16) & 0xff, (v >>> 24) & 0xff];
  const str = s => { const b = [...new TextEncoder().encode(s), 0]; return [b.length, ...b]; };
  const INFO = { 0x01: str("Raspberry Pi"), 0x02: str("Debugprobe on Pico (CMSIS-DAP)"), 0x03: str("E6614C311B5C7E2B"),
    0x04: str("2.1.0"), 0x09: str("2.2.1"), 0xf0: [1, 0x01], 0xfe: [1, 1], 0xff: [2, PACKET & 0xff, PACKET >> 8] };

  function handle(req) {
    const cmd = req[0];
    switch (cmd) {
      case 0x00: return [0x00, ...(INFO[req[1]] || [0])];
      case 0x01: case 0x03: case 0x04: case 0x11: case 0x13: return [cmd, 0];
      case 0x02: return [0x02, req[1] === 1 ? 1 : 0];
      case 0x10: return [0x10, 0xff];
      case 0x12: {
        const n = req[1] || 256;
        for (let i = 0; i < n; i++) swjBit((req[2 + (i >> 3)] >> (i & 7)) & 1);
        return [0x12, 0];
      }
      case 0x05: {
        const count = req[2];
        let p = 3, done = 0, ack = 1;
        const data = [];
        for (let i = 0; i < count; i++) {
          const r = req[p++];
          let w = 0;
          if (!(r & 2)) { w = u32(req, p); p += 4; }
          const res = swdTransfer(r, w);
          ack = res.ack;
          if (ack !== 1) break;
          if (r & 2) data.push(...le32(res.value));
          done++;
        }
        stats.transfers += done;
        return [0x05, done, ack, ...data];
      }
      case 0x06: {
        const count = req[2] | (req[3] << 8), r = req[4];
        let done = 0, ack = 1;
        const data = [];
        for (let i = 0; i < count; i++) {
          const res = swdTransfer(r, (r & 2) ? 0 : u32(req, 5 + i * 4));
          ack = res.ack;
          if (ack !== 1) break;
          if (r & 2) data.push(...le32(res.value));
          done++;
        }
        stats.transfers += done;
        return [0x06, done & 0xff, done >> 8, ack, ...data];
      }
      default: return [0xff];
    }
  }

  // stale: 前回の接続の読み残しを模擬（最初の IN 転送で古い応答が返る）
  const queue = cfg.stale ? [Uint8Array.from([0x05, 1, 1, 0, 0, 0, 0])] : [];
  const device = {
    vendorId: 0x2e8a, productId: 0x000c, manufacturerName: "Raspberry Pi", productName: "Debugprobe on Pico (CMSIS-DAP)",
    opened: false, configuration: null,
    async open() { this.opened = true; },
    async close() { this.opened = false; },
    async selectConfiguration() {
      this.configuration = { configurationValue: 1, interfaces: [
        { interfaceNumber: 0, alternates: [{ alternateSetting: 0, interfaceClass: 0xff, interfaceName: "CMSIS-DAP v2 Interface",
          endpoints: [{ endpointNumber: 4, direction: "out", type: "bulk", packetSize: 64 }, { endpointNumber: 5, direction: "in", type: "bulk", packetSize: 64 }] }] },
        { interfaceNumber: 1, alternates: [{ alternateSetting: 0, interfaceClass: 0x02, interfaceName: "CDC-ACM UART Interface", endpoints: [] }] },
      ] };
    },
    async claimInterface(n) { if (n !== 0) throw new Error("wrong interface"); },
    async releaseInterface() {},
    async selectAlternateInterface() {},
    async transferOut(ep, data) {
      const req = new Uint8Array(data.buffer ? data.buffer.slice(data.byteOffset, data.byteOffset + data.byteLength) : data);
      if (ep !== 4) stats.errors.push(`OUT endpoint ${ep}`);
      if (req.length > PACKET) stats.errors.push(`要求が ${req.length} バイト（> ${PACKET}）: cmd 0x${req[0].toString(16)}`);
      stats.maxRequest = Math.max(stats.maxRequest, req.length);
      queue.push(Uint8Array.from(handle(req)));
      return { status: "ok", bytesWritten: req.length };
    },
    async transferIn(ep, length) {
      if (ep !== 5) stats.errors.push(`IN endpoint ${ep}`);
      const pending = queue.shift();
      if (!pending) { stats.errors.push("応答待ちのない IN 転送"); return new Promise(() => {}); }
      if (pending.length > PACKET) stats.errors.push(`応答が ${pending.length} バイト（> ${PACKET}）: cmd 0x${pending[0].toString(16)}`);
      stats.maxResponse = Math.max(stats.maxResponse, pending.length);
      const res = pending.slice(0, length);
      return { status: "ok", data: new DataView(res.buffer) };
    },
  };

  const usb = {
    async requestDevice() { return device; },
    async getDevices() { return [device]; },
    addEventListener() {}, removeEventListener() {},
  };
  Object.defineProperty(Navigator.prototype, "usb", { get: () => usb, configurable: true });
})();
