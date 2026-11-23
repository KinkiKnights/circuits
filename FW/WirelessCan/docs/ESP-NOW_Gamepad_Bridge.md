# ESP-NOW Gamepad Bridge — device 側 UART 仕様（本基板の実装メモ）

出典: <https://g2e.s-phere.dev/docs>（2026-09-05 時点）

```
Web app ── gamepad ──> ESP(PC側) ── ESP-NOW ──> ESP(device側) ── UART ──> 本基板(RP2350) ── CAN ──> 各基板
```

## 物理層

- **115200 8N1**
- ESP 側は **UART1**
  - ESP32-C3: TX = GPIO21 / RX = GPIO20
  - ESP32-S3: TX = GPIO43 / RX = GPIO44
- 本基板側は UART0 GP0(TX) / GP1(RX)

ファームウェアは PC 側・device 側で同一のものを書き込む。

## フレーム

```
payload 10B ──(+ CRC-8 1B)──> 11B ──(COBS 符号化 + 0x00 区切り)──> UART フレーム
```

- CRC-8 は **payload 10 byte** に対して計算する（poly `0x07` / init `0x00` / 非反転）
- COBS により本体に `0x00` が現れないため、`0x00` がフレーム境界として一意に定まる

### payload レイアウト

| offset | 型 | 内容 |
|--------|-----|------|
| `[0]` | u8 | kind: `0xA1` = USB(PC)からの入力 / `0xA2` = UART からの入力 |
| `[1]` | u8 | ボタン bit0-7 |
| `[2]` | u8 | ボタン bit8-15 |
| `[3]` | int8 | 左スティック X（-127..127、正規化は `/127.0f`） |
| `[4]` | int8 | 左スティック Y |
| `[5]` | int8 | 右スティック X |
| `[6]` | int8 | 右スティック Y |
| `[7]` | u8 | LT（0..255） |
| `[8]` | u8 | RT（0..255） |
| `[9]` | u8 | seq（フレーム毎に +1、8bit ラップ） |

ボタンビット位置:

| bit | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|-----|---|---|---|---|---|---|---|---|
| | 左 | 上 | 右 | 下 | X | Y | B | A |

| bit | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 |
|-----|---|---|----|----|----|----|----|----|
| | LB | RB | L3 | R3 | View | Menu | Home | 予約 |

`[1..8]` の 8 バイトがそのまま CAN のデータ 8 バイトとして使える設計になっている。

## 上り（device → PC）

同一ファームウェアのため device 側 ESP の UART へ書き込んだデータは PC 側へ届く。
その際 `[0]` は device 側 ESP が UART 入口で `0xA2` を打つため、**送信時は `[0]` を 0 のままにする**。

```
inner[0]  = 0;                 // kind は ESP が 0xA2 を打つ
inner[1..8] = CAN 8 バイト;
inner[9]  = seq++;
inner[10] = crc8(inner, 10);
encode(inner, 11) を UART へ書く（末尾 0x00 区切りを含む）
```

本基板では上り送信は未使用だが、符号化関数 `bridge::cobs::encode()` は
`include/bridge/cobs_crc8.hpp` に用意してある。

## 実装

| ファイル | 役割 |
|----------|------|
| `include/bridge/cobs_crc8.hpp` | CRC-8 / COBS encode・decode / ストリーム `Reader` |
| `main.cpp` | UART 受信 → フレーム検証 → CAN 転送、フェイルセーフ |

`include/bridge/cobs_crc8.hpp` は公式リファレンス実装（`device-cobs-reference.hpp`, C++20 /
`std::span`）と同一アルゴリズムを、本プロジェクトの C++17 設定に合わせて
ポインタ + 長さの API に書き直したもの。

## フェイルセーフ（仕様書の要求）

仕様書は device 側での実装を要求している。本基板の対応:

| 要求 | 実装 |
|------|------|
| 有効フレームが一定時間（例: 送信周期の 3 倍）来なければ中立 / 停止 | `FAILSAFE_TIMEOUT_MS`(250ms) 無受信で中立を送出し LED4 点灯。復帰まで 100ms ごとに再送 |
| seq で停滞・重複・欠落を検出して中立 / 停止 | 前回と同じ seq のフレームは鮮度を更新せず破棄 → 停滞が続けばタイムアウトへ落ちる。欠落は差分をカウンタに加算 |
| CRC 不一致・COBS 不正・バッファ超過のフレーム破棄 | `esp_on_frame()` で長さ・CRC・kind を検証。COBS 不正と Cap 超過は `Reader` が捨てて次の `0x00` まで再同期 |

送信周期はツール側の設定次第だが、ゲームパッドは 50Hz(20ms) 前後のため
3 倍の 60ms では厳しいと判断し、余裕を見て 250ms としている。
