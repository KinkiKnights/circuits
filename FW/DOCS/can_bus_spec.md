# CAN バス データ仕様（ROS 受信用）

本リポジトリの各基板が流す CAN フレームの仕様。ROS ノードでバスを受信してトピック化する
際の参照用にまとめたもの。

**出典**: `FW/` 配下の各ファームウェアのソースコードから起こしたもので、実機のバス
ダンプによる検証は行っていない。実装の一次情報は各 `main.cpp` を参照すること。

---

## 1. 物理層 / バス設定

| 項目 | 値 | 根拠 |
|------|-----|------|
| ビットレート | **1 Mbps** | 全基板の `subCore.hpp`: `setBitrate(CAN_1000KBPS, MCP_16MHZ)` |
| ID 形式 | **標準 11bit のみ**（拡張 29bit は未使用） | `can_frame.can_id` に 11bit 値のみ設定 |
| CAN FD | 未使用（Classical CAN、DLC 0–8） | コントローラが MCP25625 |
| コントローラ | MCP25625（16MHz 発振子） | `subCore.hpp` |

SocketCAN の設定例:

```bash
sudo ip link set can0 type can bitrate 1000000
sudo ip link set up can0
```

> **注意**: 受信フィルタは全基板で全通過設定（`setFilterMask(MASK0, false, 0x0)`）のため、
> フィルタリングは各ノード側で行う。

---

## 2. ID マップ

| CAN ID | DLC | 方向 | 内容 | 送信元 |
|--------|-----|------|------|--------|
| `0x005` | 3 | → | 非常停止 / HIT 状態 | Core2026Interface |
| **`0x010`** | 8 | → | **多義（§4 参照）**: モーター Duty 配列 **または** ゲームパッド入力 | Core2026Interface / **WirelessCAN** |
| `0x011` | 8 | → | ESP 上り（device→PC）の折り返し | WirelessCAN |
| `0x012` | 2 | → | シューター指令 | Core2026Interface |
| `0x020` | 7 | → | コントローラ指令（**旧世代フォーマット**） | Core2026Interface |
| `0x100`–`0x10F` | 1–8 | → | MD Duty 制御（`DOCS/can_protocol.md`） | — |
| `0x101` | 2 | ← | MD 接続確認（現在コメントアウト） | FetMD |
| `0x200` / `0x201` | 8 | → | サーボ指令（ch 0–7 / ch 8–15） | — |
| `0x210` / `0x211` | 8 | ← | サーボ現在値フィードバック | Res2026ServoPWM |
| `0x220` | 1 | ← | 各基板の生存情報（ハートビート） | 全基板 |

---

## 3. ⚠️ ID `0x010` の衝突（ROS 化の前に要確認）

`0x10` と `0x010` は同一の 11bit ID（10 進 16）だが、**2 種類の異なるデータが同じ ID・
同じ DLC 8 で流れている**。フレームだけでは区別できない。

| 送信元 | 内容 |
|--------|------|
| Core2026Interface_20260321 ([main.cpp:230](../Core2026Interface_20260321/main.cpp:230)) | モーター Duty 配列（8 モーター分） |
| **WirelessCAN** ([main.cpp:217](../WirelessCan/main.cpp:217)) | **ゲームパッド入力**（ボタン bitmask + スティック） |

受信側は全て「モーター Duty 配列」として解釈する:

- Core2026Motor ([main.cpp:209](../Core2026Motor/main.cpp:209)) → PWM 出力
- Res2026Temp ([main.cpp:144](../Res2026Temp/main.cpp:144)) → リレー駆動
- Res2026Relay ([main.cpp:161](../Res2026Relay/main.cpp:161)) → リレー駆動
- Res2026ServoPWM ([main.cpp:227](../Res2026ServoPWM/main.cpp:227)) → LED2 トリガとしてのみ使用

**したがって WirelessCAN とモーター基板を同一バスに載せると、ボタン bitmask や
スティック値がモーター Duty として解釈される。** これは今回のプロトコル変更以前から
存在する定義であり、変更で持ち込まれたものではない。

ROS 化にあたっては、次のいずれかを先に決める必要がある:

1. WirelessCAN のゲームパッド出力を **別 ID（例 `0x030`）へ移す** ← 推奨
2. WirelessCAN とモーター基板を同一バスに載せない運用とする
3. ペイロード先頭にタグを持たせて区別する（既存受信側の変更が必要）

以下 §4 では両方の解釈を併記する。

---

## 4. フレーム定義

### 4.1 `0x010` — ゲームパッド入力（WirelessCAN 送信時）

ESP-NOW Gamepad Bridge の payload `[1..8]` をそのまま転送したもの。
詳細は [`WirelessCan/docs/ESP-NOW_Gamepad_Bridge.md`](../WirelessCan/docs/ESP-NOW_Gamepad_Bridge.md)。

| byte | 型 | 内容 | 範囲 |
|------|-----|------|------|
| `data[0]` | u8 | ボタン bit 0–7 | bitmask |
| `data[1]` | u8 | ボタン bit 8–15 | bitmask |
| `data[2]` | **int8** | 左スティック X | -127 … 127 |
| `data[3]` | **int8** | 左スティック Y | -127 … 127 |
| `data[4]` | **int8** | 右スティック X | -127 … 127 |
| `data[5]` | **int8** | 右スティック Y | -127 … 127 |
| `data[6]` | u8 | LT（アナログ） | 0 … 255 |
| `data[7]` | u8 | RT（アナログ） | 0 … 255 |

ボタンビット割り当て:

| bit | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|-----|---|---|---|---|---|---|---|---|
| **`data[0]`** | 左 | 上 | 右 | 下 | X | Y | B | A |

| bit | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 |
|-----|---|---|----|----|----|----|----|----|
| **`data[1]`** | LB | RB | L3 | R3 | View | Menu | Home | 予約 |

正規化: `stick / 127.0`、`trigger / 255.0`

**送信周期**: ESP から有効フレームを受けるたび（ゲームパッド由来、50Hz 前後が典型）。
**seq は CAN に載らない** — UART 段で消費され、CAN へは転送されない。

**フェイルセーフ時**: 有効フレームが 250ms 途切れると、実データの代わりに
**全バイト 0 の中立フレーム**を 100ms 周期で送出し続ける
([WirelessCan/main.cpp:303](../WirelessCan/main.cpp:303))。

> ⚠️ **無入力（スティック中立・ボタン非押下）と通信断が同じ全 0 フレームになり、
> CAN 上では区別できない。** ROS 側で通信断を検出したい場合は、`0x220` の
> WirelessCAN ハートビート（§4.7）だけでは不十分（フェイルセーフ中もハートビートは
> 出続ける）。区別が必要なら FW 側にリンク状態フラグを追加する必要がある。

### 4.2 `0x010` — モーター Duty 配列（Core2026Interface 送信時）

`data[n]` が **モーター番号 n**（0–7）の指令値。各基板は自分に割り当てられた
`M1` / `M2` の添字だけを見る。

バイト値の意味は**受信基板の種類によって異なる**:

**PWM モーター基板**（Core2026Motor [main.cpp:77](../Core2026Motor/main.cpp:77)）:

| 値 | 動作 |
|----|------|
| `0` | 停止（Duty 0）※安全側 |
| `1` | 全力 逆転 |
| `2`–`120` | 逆転（値が小さいほど高 Duty） |
| `121`–`135` | ブレーキ（両相 High） |
| `128` | 停止 |
| `136`–`254` | 正転（値が大きいほど高 Duty） |
| `255` | 全力 正転 |

**リレー基板**（Res2026Temp / Res2026Relay [main.cpp:40](../Res2026Temp/main.cpp:40)）:

| 値 | 動作 |
|----|------|
| `0` | NOP（前回状態を保持） |
| `1` | 正転 |
| `2` | 逆転 |
| その他 | 停止 |

> 同じ ID・同じバイトでも PWM 基板とリレー基板で解釈が違う。ROS 側で
> デコードする際は、どの基板がどのモーター番号を担当するかの割り当て表が別途必要。

**受信側タイムアウト**: 各モーター基板は `0x010` を 2 秒間受信しないと強制的に
中立（`128`）へ倒す（Core2026Motor [main.cpp:219](../Core2026Motor/main.cpp:219)）。

### 4.3 `0x011` — ESP 上り折り返し（WirelessCAN）

device 側 ESP の UART から入った（kind `0xA2`）フレームの payload `[1..8]`。
バイト構成は送信側アプリ依存で、本リポジトリ内に送信実装は存在しない。

### 4.4 `0x012` — シューター指令

| byte | 内容 |
|------|------|
| `data[0]` | トリガ: `0x01` = 発射 / `0x00` = 停止 |
| `data[1]` | ブースト時 `80` / 通常時 `150`（値が小さいほど強い） |

### 4.5 `0x005` — 非常停止 / HIT 状態

| byte | 内容 |
|------|------|
| `data[0]` | 通信状態: `0x01` = 正常 / `0x00` = 断絶（6 秒以上更新なし） |
| `data[1]` | HIT: `0x01` = HIT 検出 / `0x00` = 通常 |
| `data[2]` | コントローラからの非常停止: `0x01` = 停止要求 / `0x00` = 解除 |

### 4.6 `0x020` — コントローラ指令（旧世代フォーマット）

Core2026Interface_20260321 系が使う**旧フォーマット**。WirelessCAN の新フォーマット
（§4.1）とは**スティックのエンコードが異なる**（u8 中心 `0x80` / int8 中心 `0`）。

| byte | 内容 |
|------|------|
| `data[0]` | 通信状態フラグ |
| `data[1]`, `data[2]` | ボタン bitmask |
| `data[3]` | 左スティック X（**u8, 中心 `0x80`**） |
| `data[4]` | 左スティック Y（u8, 中心 `0x80`） |
| `data[5]` | 右スティック X（u8, 中心 `0x80`） |
| `data[6]` | 右スティック Y（u8, 中心 `0x80`） |

正規化: `(data[n] - 0x80) / 128.0`
**送信周期**: 50ms

### 4.7 `0x220` — ハートビート（生存情報）

DLC 1。`data[0]` が送信元の識別子。**識別子は基板ごとに重複しており、送信元の
一意識別には使えない。**

| `data[0]` | 送信元 |
|-----------|--------|
| `0x00` | Core2026Emergency |
| `0x02 + M1` | Core2026Motor / Res2026MotorPWM（`M1` = 担当モーター番号） |
| `0x10` | **WirelessCAN** / Core / Res2026Temp / Res2026Relay / Core2026ADCTest |
| `0x10 + M1` | Res2026ServoPWM / Res2026Hat |

**送信周期**: 原則 1 秒。ただし Res2026Temp は実装上 **100ms**
（[main.cpp:160](../Res2026Temp/main.cpp:160) — コメントは「1秒ごと」だが
`>= 100000` [µs] = 100ms。コメントと実装の不一致）。

### 4.8 `0x200` / `0x201` — サーボ指令、`0x210` / `0x211` — フィードバック

DLC 8。`data[i]` が ch `i`（`0x200`/`0x210` は ch 0–7、`0x201`/`0x211` は ch 8–15）。

| 値 | 意味 |
|----|------|
| `0` | 無出力（PWM 停止） |
| `1`–`255` | 制御位置 |

フィードバック（`0x210`/`0x211`）は現在の指令値を返すもので、実測角度ではない。

### 4.9 `0x100`–`0x10F` — MD Duty 制御

[`DOCS/can_protocol.md`](can_protocol.md) の定義:

| 値 | 意味 |
|----|------|
| `0` | NOP |
| `1`–`127` | −Duty |
| `128` | Free |
| `129`–`255` | +Duty |

> **未確定**: Res2026MotorPWM は `0x0100`（10 進 256）を受信条件にしている
> ([main.cpp:209](../Res2026MotorPWM/main.cpp:209)) 一方、同型の Core2026Motor は
> `0x010`（10 進 16）を見ている。どちらが意図した値か、実機で要確認。

---

## 5. ROS トピック化の指針

### 5.1 トピック割り当て案

| CAN ID | トピック | 型 |
|--------|----------|-----|
| `0x010`（ゲームパッド） | `/joy` | `sensor_msgs/Joy` |
| `0x010`（モーター Duty） | `/motor/duty_raw` | `std_msgs/UInt8MultiArray` |
| `0x005` | `/emergency_stop` | `std_msgs/Bool` ほか |
| `0x012` | `/shooter/command` | 自作 msg |
| `0x210` / `0x211` | `/servo/feedback` | `std_msgs/UInt8MultiArray` |
| `0x220` | `/board_heartbeat` | 自作 msg（`data[0]` + 受信時刻） |

`sensor_msgs/Joy` へのマッピング:

- `axes[0..3]` = 左X, 左Y, 右X, 右Y → `int8 / 127.0`
- `axes[4..5]` = LT, RT → `u8 / 255.0`
- `buttons[0..14]` = §4.1 のビット割り当て順

### 5.2 デコード例（python-can）

```python
import struct
import can

BTN = ["left", "up", "right", "down", "X", "Y", "B", "A",
       "LB", "RB", "L3", "R3", "View", "Menu", "Home"]

def decode_gamepad(data: bytes) -> dict:
    """CAN 0x010 をゲームパッド入力として解釈する（§3 の衝突に注意）"""
    assert len(data) == 8
    buttons = data[0] | (data[1] << 8)
    lx, ly, rx, ry = struct.unpack("<4b", data[2:6])   # int8
    lt, rt = data[6], data[7]                           # u8
    return {
        "axes": [lx / 127.0, ly / 127.0, rx / 127.0, ry / 127.0,
                 lt / 255.0, rt / 255.0],
        "buttons": [(buttons >> i) & 1 for i in range(15)],
        "names": {n: (buttons >> i) & 1 for i, n in enumerate(BTN)},
    }

bus = can.Bus(channel="can0", interface="socketcan")
for msg in bus:
    if msg.arbitration_id == 0x010 and msg.dlc == 8:
        print(decode_gamepad(msg.data))
```

### 5.3 ROS 側で実装すべきフェイルセーフ

FW 側のフェイルセーフはバス上の中立フレーム送出までで、ROS ノード側にも
同等の判定が必要:

- `0x010` が **250ms 以上**途絶えたら停止扱いにする（FW と同じ閾値）
- 全 0 の `0x010` は「無入力」と「通信断」の両方を意味しうる（§4.1 の警告）
- `0x220` の受信間隔で各基板の生存を監視する（周期は §4.7 のとおり基板差あり）
- `0x005` の `data[0]`（通信断絶）と `data[2]`（コントローラ非常停止）を最優先で扱う

---

## 6. 未確定事項

1. **`0x010` の多義性** — §3。ROS 化の前に ID 分離の可否を決める必要がある
2. **`0x0100` vs `0x010`** — Res2026MotorPWM と Core2026Motor で受信 ID が食い違う（§4.9）
3. **モーター番号の割り当て表** — どの基板が `data[]` の何番目を担当するかは
   各 FW の `M1` / `M2` 定義に散在しており、一覧が存在しない
4. **`0x220` の識別子重複** — 送信元を一意に識別できない（§4.7）
5. **`0x011` のペイロード** — 送信側の実装が存在しないため未定義
