# ST_ADC

STM32F042F6P6を使ったCAN通信のADCセンサー基板です。

- ADC入力:4ch
- 通信:CAN、またはUART-TX(同じピンを時分割で使用)
- 電源:CANポートの12Vから基板内で作る

状態:回路図の作成とフットプリントの割り付けまで完了しています。PCBのレイアウトは未着手です。

## 構成

| ブロック | 部品 | 備考 |
|---|---|---|
| MCU | STM32F042F6P6TR (TSSOP20) | HSE 16MHz水晶(Y1)を使う。PLLで48MHzに逓倍 |
| CAN | SN65HVD230DR | 3.3V単電源。Rs端子(PA4)で送信を停止できる |
| 電源 | SS14 → L78M05 → XC6206P332 | 12V → 5V → 3.3V |
| ADC | JST XA 3P ×4 | 1kΩ + 100nFのRCフィルタ。入力範囲は0〜3.3V |
| UART | 2.54mmピンヘッダ 2P(J3) | 1:GND、2:TX(ST→外部)。100Ωを直列に挿入 |
| デバッグ | 2.54mmピンヘッダ 4P(J4) | 既存基板のDebugPortと同じ並び(1:UART_TX 2:SWCLK 3:SWDIO 4:GND) |

## ピン割当

ST公式資料で確認しました:データシートDS10360のTable 13/14、リファレンスマニュアルRM0091。

| ピン | 信号 | 用途 |
|---|---|---|
| 1 | PB8-BOOT0 | 10kΩでGNDへ(Flashから起動) |
| 2 / 3 | PF0 / PF1 | HSE用水晶 16MHz |
| 4 | NRST | 100nFでGNDへ |
| 5 | VDDA | フェライトビーズ + 1µF + 10nF |
| 6〜9 | PA0〜PA3 | ADC_IN0〜3(J6〜J9) |
| 10 | PA4 | CAN_STB → SN65HVD230 Rs(10kΩでプルアップ、High=スタンバイ) |
| 11 | PA5 | ステータスLED |
| 12, 13, 14 | PA6, PA7, PB1 | 未使用 |
| 17 | PA9 / **PA11** | CAN_RX(PA11、AF4) |
| 18 | PA10 / **PA12** | CAN_TX(PA12、AF4)/ UART_TX(PA10、USART1 SWAP) |
| 19 / 20 | PA13 / PA14 | SWDIO / SWCLK |

## CANとUARTのピン共用(ファームウェア側の設定)

ピン18は、CAN_TX・トランシーバーのD端子・UARTコネクタ(J3)に分岐しています。CANとUARTは同時には使いません。

- **CANを使う場合**
  - `SYSCFG_CFGR1.PA11_PA12_RMP = 1` にして、ピン17/18をPA11/PA12に切り替える。
  - PA11/PA12をAF4(CAN)に設定する。
  - PA4をLowにして、トランシーバーを通常モードにする。
- **UARTを使う場合**
  - `PA11_PA12_RMP = 0` のままにする(ピン18 = PA10)。
  - USART1を無効にした状態で `USART1_CR2.SWAP = 1` を設定してから有効にする。これでPA10(AF1)がTXになる。
  - **PA4はHighのまま**にする(トランシーバーはスタンバイで送信停止)。こうすると、UARTの信号がCANバスに出ない。
- Rsのプルアップにより、リセット直後やファームウェアが動き出す前もトランシーバーはスタンバイです。
- J5:CANバスの終端に当たる基板だけショートします(120Ω)。

## 電源と消費電流

- 想定負荷は100mA以下:MCU 25mA以下 + SN65HVD230 17mA以下(無負荷時) + LED 約3mA + センサー。
- L78M05の損失 ≈ (11.5V − 5V) × I です。100mAで約0.65W(DPAK、RthJA 100℃/W)。
- XC6206の損失 ≈ 1.7V × I です。最大200mAですが、SOT-23で消費できる電力は250mWまでです。
- センサーの消費電流が大きい場合は、スイッチング降圧(例:TPS54202、JLCではExtended)への変更を検討してください。

## JLCPCB部品

ExtendedはU1の1点だけです(U4はPreferred Extendedなので追加費用なし)。各部品のLCSC番号は回路図のシンボルの `LCSC` フィールドに入っています。

| Ref | 部品 | LCSC | 区分 |
|---|---|---|---|
| U1 | STM32F042F6P6TR | C2969989 | Extended |
| U4 | SN65HVD230DR | C12084 | Preferred Extended |
| U2 | L78M05ABDT-TR | C58069 | Basic |
| U3 | XC6206P332MR-G | C5446 | Basic |
| Y1 | X322516MLB4SI 16MHz | C13738 | Basic |
| D1 | SS14 | C2480 | Basic |
| D2, D3 | KT-0603R | C2286 | Basic |
| FB1 | BLM18PG121SN1D | C14709 | Basic |
| C/R | 0603/0805/1206 各種 | C14663, C15849, C19666, C15850, C13585, C57112, C1634, C25804, C21190, C22787, C22775 | Basic |
| J1〜J9 | XHコネクタ / XAコネクタ / ピンヘッダ | なし | 手はんだ想定(MPNフィールドあり) |

## 検証

KiCad 9.0の `kicad-cli` で以下を確認しました。

- ERC:違反0件。
- ネットリスト:全34ネットが設計どおり。
- シンボルのピンとフットプリントのパッドの対応:全部品一致。
