# RP23_BLMD

RP23系を利用したブラシレスモータ用モータドライバ

# Ver情報（概要）

| ver  | 機能                                                      |
| ---- | --------------------------------------------------------- |
| v0.1 | 実験基板、Rasberry Pi Picoを用いたプログラム/基板動作確認 |

# 基板情報（詳細）
## v0.1
マイコン：Rasberry Pi Pico2(RP2350)

### ピンアサイン@Pico
以下に今回のBLMDにおけるリファレンスとのピン配置を比較整理する。


| 名称     | 要求機能                      | （今回）Pico | （リファレンス）ESP版 |
| -------- | ----------------------------- | ------------ | --------------------- |
| RX0      | Serial                        | GP1          | RX0                   |
| TX0      | Serial                        | GP0          | TX0                   |
| SCLK     | SPI                           | GP18         | IO18                  |
| SDO MISO | SPI                           | GP16         | IO19                  |
| SDI MOSI | SPI                           | GP19         | IO23                  |
| NSCS     | SPI (ゲートドライバ セレクト) | GP17         | IO05                  |
| ENCCS    | SPI (位置センサ セレクト)     |              | IO16                  |
| EN       | GPIO (出力、ゲート有効)       |              | IO2                   |
| INLx     | PWN (ローサイド用)            |              | IO14                  |
| INHA     | PWM (ハイサイドA用)           |              | IO27                  |
| INHB     | PWM (ハイサイドB用)           |              | IO26                  |
| INHC     | PWM (ハイサイドC用)           |              | IO25                  |
| nFault   | GPIO (入力、要外部プルアップ) |              | IO4                   |
| A        | GPIO (入力)                   |              | IO32                  |
| B        | GPIO (入力)                   |              | IO33                  |
| Z        | GPIO (入力)                   |              | IO15                  |
| SO1      | ADC (電流計測)                |              | IO34                  |
| SO2      | ADC (電流計測)                |              | IO35                  |
| SO3      | ADC (電流計測)                |              | IO36                  |
| Vtemp    | ADC (温度計測)                |              | IO39                  |
| Vbus     | ADC (VDD電圧計測、分圧)       |              | IO33                  |

### 使用した主な素子
| 型番（リンク：データシート）                                                                                                                                                                 | メーカ             | 主な機能                               |
| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------ | -------------------------------------- |
| [DRV8305NPHPR](https://www.ti.com/jp/lit/ds/symlink/drv8305.pdf?ts=1762057744305&ref_url=https%253A%252F%252Fwww.ti.com%252Fproduct%252Fja-jp%252FDRV8305%252Fpart-details%252FDRV8305NPHPR) | TEXAS INSTRUMENTS  | 3相ゲートドライバ/電圧レギュレータ付き |
| [AS5147P-HTSM](https://look.ams-osram.com/m/292a62bf288ae88a/original/AS5147P-DS000328.pdf)                                                                                                  | ams-OSRAM USA INC. | 磁気式ロータリー位置センサ             |
| [STLM20W87F](https://www.st.com/content/ccc/resource/technical/document/datasheet/61/83/f6/8b/2f/2a/47/35/CD00119601.pdf/files/CD00119601.pdf/jcr:content/translations/en.CD00119601.pdf)    | STMicroelectronics | アナログ温度センサ                     |
| [TPH1R403NL](https://toshiba.semicon-storage.com/info/TPH1R403NL_datasheet_ja_20191030.pdf?did=14297&prodName=TPH1R403NL)                                                                    | TOSHIBA            | Nch MOSFET                             |

### VDD電圧計測（R10/R11抵抗選定）
MAX30Vを仮定、30Vの時に約3.29Vとなるように選定

> Vout=(R10/(R10+R11))×Vin=(10/92)×Vin
> 
> Vin=(92×Vout)/10

### TODO
- 温度センサがディスコン、素子に変更の必要あり

# 参考


[Dagor-Brushless-Controller@GitHub](https://github.com/byDagor/Dagor-Brushless-Controller)

<img width="80%" alt="Schematic_Dagor-Brushless-Controller-Alpha_2024-06-19-1.png (335.6 kB)" src="https://img.esa.io/uploads/production/attachments/20345/2025/10/19/58952/78abc7b9-13df-4e50-8095-81374b05a24b.png">
<img width="80%" alt="Schematic_Dagor-Brushless-Controller-Alpha_2024-06-19-2.png (411.6 kB)" src="https://img.esa.io/uploads/production/attachments/20345/2025/10/19/58952/d46ca9e8-8649-4f21-97c3-d142a7a2807d.png">
