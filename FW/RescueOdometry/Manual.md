# 自己位置推定（オドメトリ）センサ FW（RescueOdometry）

## 概要

エンコーダ 2ch（PIO による 4 逓倍カウント）と BNO055 ジャイロの YAW 角を読み取り、CAN（ID `0x20`）へ 10 ms ごとに送信するファームウェアです。

- エンコーダのカウントは 32 bit 符号付き整数で保持し、CAN には下位 16 bit を送ります。
- YAW 角は 0.1° 単位の int16 で送ります（コメントや PinAssign.md では「×100」ですが、実装は ×10 です）。
- 自己位置（オドメトリ）の計算ロジックは**未実装**です。計算済みデータ用の ID `0x21`（`CAN_ID_CALC_DATA_TX`）は定義のみで、送信していません（送信処理はコメントアウトされたサンプルのみ）。
- CAN 制御（MCP25625）はコア 1、センサ読み出し・送信データ作成・LED 制御はコア 0 で動きます。

## 対応基板

- **RP23_Odometer**（MCU: RP2350 QFN-80、U1）
- CAN コントローラ: MCP25625（U7、16 MHz 発振子 Y2）
- エンコーダ入力: コネクタ J7（ENC1）/ J9（ENC2）→ 120 Ω → シュミットインバータ SN74LVC14（U10）→ MCU。MCU には**反転した信号**が入ります（基板上のネット名も `_ENC1A` のようにアンダースコア付き）。
- BNO055: コネクタ J5（3.3V / GND / SDA / SCL / RST）

## ピンアサイン

| 機能 | GPIO | 基板上の名前 | 備考 |
|------|------|--------------|------|
| エンコーダ1 A相 | GPIO6 | `_ENC1A` | PIO0 SM0。J7-2 から U10 経由（反転）。内部プルアップ有効 |
| エンコーダ1 B相 | GPIO7 | `_ENC1B` | 同上。J7-3 から |
| エンコーダ2 A相 | GPIO4 | `_ENC2A` | PIO0 SM1。J9-2 から U10 経由（反転）。内部プルアップ有効 |
| エンコーダ2 B相 | GPIO5 | `_ENC2B` | 同上。J9-3 から |
| LED エンコーダ1 正転（FW: `ENC1_FWD_LED`） | GPIO8 | `ENC1_FWD` | |
| LED エンコーダ1 逆転（FW: `ENC1_BWD_LED`） | GPIO9 | `ENC1_REV` | 名前が FW と基板で異なる（BWD / REV） |
| LED エンコーダ2 正転（FW: `ENC2_FWD_LED`） | GPIO2 | `ENC2_FWD` | |
| LED エンコーダ2 逆転（FW: `ENC2_BWD_LED`） | GPIO3 | `ENC2_REV` | 名前が FW と基板で異なる（BWD / REV） |
| BNO055 SDA | GPIO46 | `SDA` | I2C1、内部プルアップ有効。J5-3 |
| BNO055 SCL | GPIO47 | `SCL` | I2C1、内部プルアップ有効。J5-4 |
| BNO055 リセット | GPIO45 | `Gyr_RST` | LOW でリセット。通常は HIGH 出力。J5-5 |
| LED ジャイロ受信（FW: `BNO055_RX_LED`） | GPIO0 | `GYR_RX` | |
| LED ジャイロ変化（FW: `BNO055_RUN_LED`） | GPIO1 | `GYR_RUN` | |
| デバッグ UART TX | GPIO20 | `UART_TX` | UART1（stdio）。J3-4 |
| （デバッグ UART RX） | GPIO21 | `UART_RX` | J3-5。FW では未使用（`PICO_STDIO_UART_NO_RX=1`） |
| Button1 | GPIO23 | `SW1` | 入力・内部プルアップ設定のみで、FW では読んでいない。基板は 10 kΩ プルダウン＋押下で 3.3V（押下時 HIGH） |
| Button2 | GPIO24 | `SW2` | 同上 |
| LED_RUN（FW 名） | GPIO27 | `LED3` | FW の LED_RUN は基板の LED3 |
| LED1（FW 名） | GPIO25 | `LED2` | **FW の LED1 は基板の LED2** |
| LED2（FW 名） | GPIO26 | `LED1` | **FW の LED2 は基板の LED1** |
| CAN SPI MISO | GPIO28 | `CAN_SPIRX` | SPI1、10 MHz |
| CAN SPI CS | GPIO29 | `CAN_SPICS` | |
| CAN SPI SCK | GPIO30 | `CAN_SPISCK` | |
| CAN SPI MOSI | GPIO31 | `CAN_SPITX` | |
| CAN リセット | GPIO32 | `Net-(U1-GPIO32)` → 10 kΩ → `CAN_RST` | 起動時に HIGH を出力 |
| （CAN 割り込み） | GPIO33 | `CAN_INT` | FW では未使用（ポーリング） |
| （CAN RX0BF） | GPIO34 | `CAN_RX0BF_INT` | FW では未使用 |
| （CAN RX1BF） | GPIO35 | `CAN_RX1BF_INT` | FW では未使用 |

## 動作

### 起動時

1. `stdio_init_all()`（デバッグ出力用 UART1 を初期化）
2. コア 1 を起動（CAN 初期化とループ。詳細は「通信」）
3. LED 出力（すべて LOW で初期化）とボタン入力を初期化
4. PIO0 にエンコーダプログラムをロードし、エンコーダ 2ch を初期化（DMA チャネル 0/1 を ENC1、2/3 を ENC2 に使用）
5. I2C1 を 100 kHz で初期化し、BNO055 の RST を HIGH にする
6. BNO055 を初期化（「I2C」参照）。結果をデバッグ出力
   - 成功: `BNO055 OK chip_id=0x.. I2C1 SDA=46 SCL=47 RST=45`
   - 失敗: `BNO055 init failed (retry every 5000 ms)`
7. `RescueOdometry boot: enc1=GPIO6/7 enc2=GPIO4/5 CAN TX=0x20` を出力してメインループへ

メインループは「処理 + `sleep_ms(2)`」で回り、毎ループ次を行います。

- エンコーダ 2ch の現在値を取得し、前ループとの差分を計算
- BNO055 から YAW 角を読み出し
- 10 ms 以上経過していればセンサデータを CAN 送信
- 200 ms 以上経過していればデバッグ出力
- CAN 受信バッファを処理
- 2000 ms 以上経過していればハートビート送信
- LED 更新

各周期処理は「前回から指定時間以上経過したら実行」なので、実際の周期はループ時間の分だけ指定値より長くなることがあります。

### ボタン操作

なし（Button1/2 は初期化のみで、動作には使っていません）。

### LED 表示

| LED（FW 名 / 基板名） | GPIO | 表示 |
|------|------|------|
| LED_RUN / `LED3` | GPIO27 | 200 ms ごとにトグル（点滅） |
| LED1 / `LED2` | GPIO25 | CAN フレームを 1 つ受信するたびにトグル（ID を問わない） |
| LED2 / `LED1` | GPIO26 | ID `0x20` のフレームを受信するたびにトグル |
| ENC1 FWD / BWD | GPIO8 / GPIO9 | ENC1 のカウントが前ループより増えたら FWD、減ったら BWD を点滅（200 ms ごとに ON/OFF が切り替わる点滅位相で表示）。変化なしなら両方消灯 |
| ENC2 FWD / BWD | GPIO2 / GPIO3 | ENC2 について同上 |
| ジャイロ RX / `GYR_RX` | GPIO0 | BNO055 の読み出しに成功するたびにトグル（毎ループ） |
| ジャイロ RUN / `GYR_RUN` | GPIO1 | 基準角から YAW が 5° 以上変化するたびにトグルし、その時点の角度を新しい基準にする（最初に読めた角度が初期基準） |

- エンコーダ LED の正転/逆転判定はループ 1 回（約 2 ms + 処理時間）あたりの差分で行うため、ゆっくり回すと点滅が途切れて見えることがあります。
- 差分の正負と実際の回転方向の対応は、配線（U10 で反転）と PIO の A/B 解釈で決まります。

### 安全動作・タイムアウト

- **BNO055 起動失敗時**: メインループで 5000 ms（`IMU_BOOT_RETRY_MS`）ごとに再初期化を試みます。成功すると `BNO055 init OK chip_id=0x..` を出力します。
- **BNO055 読み出し失敗時**: 連続 10 回（`IMU_FAIL_REINIT_COUNT`）失敗し、かつ前回の再初期化から 3000 ms（`IMU_REINIT_COOLDOWN_MS`）以上経過していれば、`BNO055: read fail, reinit...` を出力して再初期化します。再初期化に失敗すると上記の起動失敗時と同じ 5000 ms ごとのリトライに移ります。
- 再初期化ではリセットパルスと待ち時間（約 0.7 秒）がかかり、その間メインループ（CAN 送信を含む）は止まります。
- I2C の各転送にはタイムアウトがあるため、BNO055 が応答しなくてもメインループは止まり続けません（「I2C」参照）。
- YAW が読めなかった周期は、CAN の YAW 値を 0 として送信します。
- CAN の受信内容による動作の変化はありません（LED 表示のみ）。

## 通信

### CAN 共通

- コントローラ: MCP25625（SPI1、10 MHz）、ビットレート **1 Mbps**（発振子 16 MHz 設定）
- 標準 ID（11 bit）で送信
- 受信フィルタ: マスク 0 / フィルタ 0 を 0 に設定（全 ID 受信）
- コア 1 がポーリングで送受信します（割り込みピンは未使用）。エラーフラグ検出時は RXnOVR / MERR / ERRIF をクリアします。
- 送受信はそれぞれ 100 段のリングバッファ経由（実際に格納できるのは 99 件）。バッファが満杯のとき、また MCP25625 の送信バッファ 3 つがすべて使用中のときは、そのフレームを捨てます。
- CAN 初期化（リセット・ビットレート・フィルタ・ノーマルモード）のいずれかに失敗すると、`CAN reset failed` などを出力してコア 1 が終了し、以後 CAN の送受信は行われません。

### CAN 送信

#### センサデータ（ID `0x20`）

| 項目 | 値 |
|------|----|
| ID | `0x20`（`CAN_ID_DATA_TX`） |
| DLC | 8 |
| 周期 | 10 ms（`SENSOR_TX_PERIOD_MS`。10 ms 以上経過したループで送信） |

| バイト | 内容 | 型 | エンディアン | 単位・スケール |
|--------|------|----|--------------|----------------|
| 0–1 | エンコーダ1（ENC1、GPIO6/7、J7）のカウント | int16 | リトルエンディアン | 4 逓倍カウント。32 bit カウントの下位 16 bit をそのまま入れる（飽和しない。±32767 を超えると折り返す） |
| 2–3 | エンコーダ2（ENC2、GPIO4/5、J9）のカウント | int16 | リトルエンディアン | 同上 |
| 4–5 | YAW 角 | int16 | リトルエンディアン | **0.1°/LSB**（`round(heading[°] × 10)`）。BNO055 の Heading をそのまま使用。int16 範囲で飽和。読み出し失敗時は 0 |
| 6 | 予約 | — | — | 常に 0 |
| 7 | 予約 | — | — | 常に 0 |

- エンコーダのカウントは起動時 0 から始まり、リセットする手段はありません。
- `data[0..1]` は FW 内の `getEncoder(0)`（= ENC1）、`data[2..3]` は `getEncoder(1)`（= ENC2）です。ピン番号の小さい GPIO4/5 が ENC2 である点に注意してください。

#### 計算済みデータ（ID `0x21`）

未実装（送信しません）。

#### ハートビート（ID `0x200`）

| 項目 | 値 |
|------|----|
| ID | `0x200`（`CAN_ID_HEARTBEAT`） |
| DLC | 2 |
| 周期 | 2000 ms |
| data[0] | 基板種別 `0x09`（`BOARD_TYPE`） |
| data[1] | 基板番号 `0x00`（`BOARD_NUMBER`） |

### CAN 受信

全 ID を受信しますが、内容は使いません。受信は LED 表示（LED1: 全フレーム、LED2: ID `0x20`）にのみ反映されます。

### UART

デバッグ出力のみです（「ビルドと書き込み」参照）。200 ms ごとに次の形式で出力します。

```
enc0=<ENC1 の 32bit カウント> enc1=<ENC2 の 32bit カウント> yaw=<度、小数 2 桁>
enc0=<...> enc1=<...> yaw=(read err)      ← YAW 読み出し失敗時
```

### I2C（BNO055）

| 項目 | 値 |
|------|----|
| バス | I2C1（SDA=GPIO46、SCL=GPIO47）、内部プルアップ有効 |
| クロック | 100 kHz（`BNO055_I2C_HZ`） |
| アドレス | `0x28`（`BNO055_I2C_ADDR`）。チップ ID が読めない場合は `0x29` も試す |
| タイムアウト | 書き込み 100 ms、読み出し 100 ms + 50 ms × バイト数 |

**初期化手順**（`Bno055::init`）

1. RST: HIGH → 5 ms → LOW → 10 ms → HIGH → 650 ms 待ち
2. `CHIP_ID`（0x00）を読み、`0xA0` であることを確認（違えばもう一方のアドレスで再確認）
3. `OPR_MODE`（0x3D）= `0x00`（CONFIG）→ 20 ms 待ち
4. `PWR_MODE`（0x3E）= `0x00`（NORMAL）→ 10 ms 待ち
5. `OPR_MODE`（0x3D）= `0x0C`（NDOF：9 軸フュージョン）→ 50 ms 待ち

- レジスタアクセスの前に毎回 `PAGE_ID`（0x07）= 0 を書き込みます。
- `UNIT_SEL` や軸リマップ、キャリブレーション関連のレジスタは設定しません（BNO055 の既定値のまま）。キャリブレーション状態の確認や保存もしていません。

**読み出し**

- 毎ループ、`EUL_Heading_LSB`（0x1A）から 6 バイト（Heading / Roll / Pitch、各 int16 リトルエンディアン、1 LSB = 1/16°）を読み出します。
- 使用するのは Heading のみで、YAW[°] = Heading / 16 とします。Roll / Pitch は読むだけで使いません。

## ビルド時パラメータ

`main.cpp` の `#define`:

| 名前 | 値 | 意味 |
|------|----|------|
| `BOARD_TYPE` | `0x09` | ハートビートの基板種別 |
| `BOARD_NUMBER` | `0x00` | ハートビートの基板番号 |
| `CAN_ID_DATA_TX` | `0x20` | センサデータ送信 ID |
| `CAN_ID_CALC_DATA_TX` | `0x21` | 計算済みデータ送信 ID（未使用） |
| `CAN_ID_HEARTBEAT` | `0x200` | ハートビート ID |
| `SENSOR_TX_PERIOD_MS` | 10 | センサデータ送信周期 |
| `ENCODER_DEBUG_PERIOD_MS` | 200 | デバッグ出力周期 |
| `HEARTBEAT_PERIOD_MS` | 2000 | ハートビート周期 |
| `LED_RUN_BLINK_PERIOD_MS` | 200 | LED_RUN のトグル間隔 |
| `ENC_LED_BLINK_PERIOD_MS` | 200 | エンコーダ LED の点滅トグル間隔 |
| `IMU_FAIL_REINIT_COUNT` | 10 | 再初期化までの連続読み出し失敗回数 |
| `IMU_REINIT_COOLDOWN_MS` | 3000 | 読み出し失敗による再初期化の最短間隔 |
| `IMU_BOOT_RETRY_MS` | 5000 | 初期化失敗時のリトライ間隔 |
| `GYRO_RUN_TOGGLE_DEG` | 5.0 | ジャイロ RUN LED をトグルする角度変化 |

`pins.hpp` にはピン番号のほか `BNO055_I2C_ADDR`（0x28）、`BNO055_I2C_HZ`（100000）が定義されています。`DEBUG_UART_INST` / `DEBUG_UART_TX_PIN` / `DEBUG_UART_BAUD` も定義されていますが、コードからは参照されていません（デバッグ UART の設定は CMakeLists.txt 側）。

エンコーダの PIO 最大ステップレートは `main.cpp` で 200000 ステップ/秒を指定しています。

CMake 引数: なし（基板ごとに切り替えるパラメータはありません）。

## ビルドと書き込み

- Pico SDK 2.2.0（toolchain 14_2_Rel1）
- `PICO_BOARD=rp2350_80pin`。`boards/rp2350_80pin.h` のカスタムボード定義（RP2350B / 48 GPIO、`PICO_BOARD_HEADER_DIRS` で指定）を使います。さらに `PICO_RP2350A=0` をコンパイル定義で強制しています。
- ビルド:

  ```
  cmake -S . -B build -G Ninja
  cmake --build build
  ```

  生成物は `build/FWProgram.elf`（プロジェクト名 `FWProgram`。.uf2 なども同時に生成されます）。`quadrature_encoder.pio` からヘッダが自動生成されます。
- 書き込み: RP23 系の基板は RP2350 の USB_DP / USB_DM が未接続のため、BOOTSEL での .uf2 コピーはできません。基板のデバッグコネクタ J3（1: SWCLK、2: SWDIO、3: GND、4: UART_TX、5: UART_RX）に CMSIS-DAP（Raspberry Pi Debug Probe など）をつなぎ、OpenOCD で .elf を書き込みます（VS Code の Pico 拡張の Flash タスクと同じ内容です）。

  ```
  openocd -f interface/cmsis-dap.cfg -f target/rp2350.cfg -c "adapter speed 5000; program build/FWProgram.elf verify reset exit"
  ```

  ビルド済みの .elf はリリースサイトからダウンロードできます。
- デバッグ出力（printf）は UART のみです: UART1 TX = GPIO20（J3-4）、ボーレートは SDK 既定（115200 bps）。受信は無効（`PICO_STDIO_UART_NO_RX=1`）。CMakeLists.txt では USB CDC（`pico_enable_stdio_usb`）も有効になっていますが、この基板では USB が未接続のため使えません。
