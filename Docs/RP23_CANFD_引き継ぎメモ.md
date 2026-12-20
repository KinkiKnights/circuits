# RP2350テンプレート CAN FD化・電源SMD化 引き継ぎメモ

作成: 2026-12-12（クラウドセッションでの検討結果。KiCad作業はMac上で実施する）

## 1. 目的
- `RP_Board/RP23_MinimalV4`（RP2350テンプレート）を **CAN FD対応** に変更する
- 部品を **表面実装中心** にして省スペース化する（JLCPCB実装前提、Basic部品優先）
- 電流量の基準はモータードライバ基板（`RP23_VNH7070AY` / `RP23_SingleMD_V2` のロジック側）＋ **AMT102 ×2台**

## 2. 現状（V4）の要点
| 項目 | 内容 |
|---|---|
| 基板 | 50×50mm、2層 |
| MCU | RP2350B QFN-80（QSPI未接続＝内蔵フラッシュ品、LCSC C39843328） |
| CAN | MCP25625（CAN2.0、QFN-28 6×6、U7）＋ 16MHzセラロック CSTLS16M0X55（Y2、THT・ピンヘッダ形状） |
| CAN SPI | SPI1: GPIO28=RX(MISO) / GPIO29=CS / GPIO30=SCK / GPIO31=TX(MOSI) |
| CAN割込み | GPIO33=CAN_INT, GPIO34=RX0BF, GPIO35=RX1BF, CAN_RST(U7 pin2) |
| 電源 | VCC → AZ1084-5.0 (U4, TO-252) → +5V → AZ1084-3.3 (U5, TO-252) → +3.3V。両方B面、BOMにLCSC番号なし（手はんだ） |
| THT部品 | Y2（セラロック）、D6（5mm LED）、J6（終端用1×2ピンヘッダ）、XHコネクタ類、J1（2×14ヘッダ） |
| CANコネクタ | J2/J4: 1=VCC, 2=CAN_L, 3=CAN_H, 4=GND（VCCとCAN_Lが隣接） |
| 未使用GPIO | 13, 18, 19, 22, 36〜39 |

MD基板のエンコーダ入力: AMT102を+5Vで駆動し、74LVC14（3.3V電源、5V耐圧入力）で受けている。この方式は流用可。

## 3. 決定事項

### 3.1 ロジック電源条件（ユーザー確認済み）
- ロジックバッテリー: **最大13V**、最低 **9.5V**（10Vまでの動作でも可）

### 3.2 CAN FD 構成
| 機能 | 部品 | パッケージ | LCSC | 分類 |
|---|---|---|---|---|
| CAN FDコントローラ（**最終**） | MCP2518FDT-E/QBB | VDFN-14-EP 3×4.5 | C621395 | Extended |
| トランシーバ（**最終**） | **TCAN1462VDRBRQ1**（VCC 5V + VIO 3.3V、8Mbps、SIC付） | SON-8 3×3（JLC表記） | C5215833 | Extended |
| クロック（**最終**） | 40MHz 水晶 X322540MPB4SI | SMD3225-4P | C9010 | Extended |
| トランシーバ（不採用） | TCAN334GDCNR（3.3V単電源、5Mbps、バス耐圧±14V） | SOT-23-8 | C191005 | Extended |
| コントローラ（低コスト代替） | MCP2518FDT-E/SL | SOIC-14 | C626758 | Extended |

JLCPCB在庫・単価（2026-12-12 JLCPCB部品検索API）:
| 部品 | 在庫 | 1個 | 10個 | 30個 | 100個 |
|---|---|---|---|---|---|
| MCP2518FDT-E/QBB | 9,901 | $2.565 | $2.160 | $1.907 | $1.647 |
| MCP2518FDT-E/SL | 10,356 | $1.397 | $1.216 | $1.042 | $0.915 |
| TCAN1462VDRBRQ1 | 6,070 | $1.389 | $1.153 | $1.023 | $0.876 |
| TCAN334GDCNR | 1,074 | $2.872 | $2.465 | $2.209 | $1.947 |
| X322540MPB4SI（1〜49個 $0.107、50個〜 $0.085） | 56,918 | $0.107 | $0.107 | $0.107 | $0.085 |

- 最終的にTCAN1462Vを採用した理由: TCAN334Gより安く（10個で約半額）、在庫も多い。8Mbps・SIC付き。
  5Vは降圧（TPS5430）で既に作るため、VCC 5V＋VIO 3.3Vの2電源でも負担にならない。サイズもほぼ同じ。
- TCAN334Gは3.3V単電源が利点だが、価格・在庫・耐圧余裕（±14V vs VCC最大13V）で劣るため不採用。
- 面積よりコストを優先する場合は、コントローラをSOIC-14版（約半額、本体約8.7×6mm）にできる。
- 一体型 MCP251863T-E/9PX（C20295647）は在庫0・高価のため不採用。
- JLCPCB BasicにCAN FD対応素子は無い（調査範囲）。

### 3.3 ピン割当（案）
| RP2350 | 信号 | MCP2518FD |
|---|---|---|
| GPIO28 (SPI1 RX) | SDO | SDO |
| GPIO29 (SPI1 CSn) | nCS | nCS |
| GPIO30 (SPI1 SCK) | SCK | SCK |
| GPIO31 (SPI1 TX) | SDI | SDI |
| GPIO33 | nINT | INT |
| GPIO34 | nINT0（送信系 TXIF） | INT0/GPIO0/XSTBY |
| GPIO35 | nINT1（受信系 RXIF） | INT1/GPIO1 |
| GPIO32 | トランシーバ STB（10kプルダウン、旧CAN_RSTのGPIOを流用） | — |
| — | CAN_RST は削除（MCP2518FDにリセットピン無し、SPIコマンドでリセット） | — |
| — | CLKO/SOF は未接続 | — |

- MCP2518FD TXCAN/RXCAN ↔ TCAN1462V TXD/RXD（VIO=3.3Vなので直結）
- TCAN1462V: VCC=+5V、VIO=+3.3V、各ピンにパスコン0.1µF。STB→GPIO32（10kプルダウン、Low=通常モード）
- 終端: 既存の 120Ω/スプリット構成を流用。J6（ピンヘッダ）→ はんだジャンパに変更

### 3.3.1 配線詳細（ピン番号はデータシートで最終確認すること）
MCP2518FD（SOIC-14 / VDFN-14 共通）:
| ピン | 名前 | 接続 |
|---|---|---|
| 1 | TXCAN | TCAN1462V TXD(1) |
| 2 | RXCAN | TCAN1462V RXD(4) |
| 3 | CLKO/SOF | 未接続（テストパッド可） |
| 4 | nINT | RP2350 GPIO33 |
| 5 | OSC2 | 40MHz水晶、22pF C0G→GND |
| 6 | OSC1 | 40MHz水晶、22pF C0G→GND（水晶CL=15pF） |
| 7 | VSS | GND |
| 8 | nINT1/GPIO1（受信 RXIF） | RP2350 GPIO35 |
| 9 | nINT0/GPIO0/XSTBY（送信 TXIF） | RP2350 GPIO34 |
| 10 | SCK | RP2350 GPIO30（SPI1 SCK） |
| 11 | SDI | RP2350 GPIO31（SPI1 TX） |
| 12 | SDO | RP2350 GPIO28（SPI1 RX） |
| 13 | nCS | RP2350 GPIO29（ソフトウェアCS推奨） |
| 14 | VDD | +3.3V、0.1µFを直近に |
| EP | （VDFNのみ） | GND |

TCAN1462V（SON-8）: 1 TXD←TXCAN / 2 GND / 3 VCC=+5V（0.1µF） / 4 RXD→RXCAN / 5 VIO=+3.3V（0.1µF） / 6 CANL / 7 CANH / 8 STB←GPIO32（10kでGND） / EP=GND

TPS5430（SOIC-8-EP）: 1 BOOT─10nF─PH / 2,3 NC / 4 VSENSE＝分圧点（上10k C25744・下3.3k C25890、どちらもBasic、Vout≈4.92V。4.99Vが必要なら下側を3.24k C11457（Extended）） / 5 ENA 開放（内部プルアップで動作） / 6 GND / 7 VIN=VCC（10µF/25V×2を直近） / 8 PH→15µH→+5V、PH─B5819W（カソードPH、アノードGND） / PowerPAD=GND（ビア多数）。+5Vに22µF/25V×3

AMS1117-3.3（SOT-223）: 1 GND / 2・タブ VOUT=+3.3V（22µF） / 3 VIN=+5V（10µF）

CANバス: CANH/CANL→J2・J4（1 VCC / 2 CAN_L / 3 CAN_H / 4 GND）。終端120Ω（またはスプリット 60Ω×2＋4.7nF）をはんだジャンパで有効化。

nINT系の注意: いずれもLowアクティブで、要因フラグが立っている間Lowを保持（レベル保持）。リセット直後のINT0/INT1はGPIO入力の可能性があり、IOCONで割込みピンに設定する（リセット値はデータシートで確認）。受信はnINT1がHighに戻るまでFIFOを読み切る。

RP2350側FW設定: SPI1 モード0、15MHz（clk_peri 150MHz/10）、CSはGPIO制御、GPIO33〜35は入力＋内部プルアップ・立下り割込み、GPIO32は出力Low。

概略回路図: [RP23_CANFD_概略回路図.svg](./RP23_CANFD_概略回路図.svg)（電源部・CAN FD部。KiCad入力時の参照用）

### 3.4 電源構成（決定）
```
VCC 9.5〜13V
 └ TPS5430DDAR (C9864, Basic) SOIC-8-EP, 5.5〜36V入力, 500kHz
     ├ L: 15µH 4mm角級 Isat≥1A           ← Extended
     ├ D: ショットキー 20〜40V 1A SOD-123 (例 B5819W) ← Basicか要確認
     ├ Cin 10µF/25V以上, BOOT 10nF
     ├ Cout 22µF ×2〜4（セラミック）
     └ FB分圧（0402, Basic）→ +5V ─┬ AMT102 ×2, J1の+5V出力
                                    └ AMS1117-3.3 (C6186, Basic, SOT-223) → +3.3V
```
- 3.3VをLDO経由にする理由: ADC（AD1〜8）とCANクロック系へのスイッチングノイズ低減
- 損失: 13V入力時 合計約0.6W（LDO約0.3W）。DPAK×2の現行より低発熱
- 面積: 電源部 約115〜120mm²（現行DPAK×2 約134mm²）
- 全LDO構成（AMS1117-5.0→AMS1117-3.3）は13Vで5V側1.7Wとなり **不可**
- 省スペース最優先の代替: TPS563201DDCR（C116592, Extended, 4.5〜17V, 同期整流）→ 電源部約70mm²

### 3.5 電流見積り（VNH7070AY基板ロジック側基準、最大値）
| 系統 | 負荷 | 電流 |
|---|---|---|
| 3.3V | RP2350 | 50mA |
| | MCP2518FD | 15mA |
| | フォトカプラ TLP291-4 ×2 LED | 40mA |
| | LED・74LVC14・余裕 | 25mA |
| | **合計** | **約130mA** |
| 5V | AMT102 ×2（6mA typ / 10mA max） | 20mA |
| | TCAN1462V VCC（ドミナント時、目安） | 70mA |
| | 3.3V LDO入力 | 130mA |
| | **合計** | **約220mA** |

## 4. その他のSMD化
- D6 5mm LED → 0603 LED（C2286）
- J6 終端ジャンパ → 0603 はんだジャンパ
- Y2 セラロック → 40MHz水晶（上記）
- J1（2×14）、CAN/電源のXHコネクタは互換性のため維持

## 5. コスト差分（1枚）
CAN部（コントローラ＋トランシーバ＋水晶、JLCPCB単価）:
| 組み合わせ | 1個 | 10個 | 30個 | 100個 |
|---|---|---|---|---|
| **QBB + TCAN1462V（最終）** | $4.06 | $3.42 | $3.04 | $2.61 |
| SOIC + TCAN1462V（低コスト） | $2.89 | $2.48 | $2.17 | $1.88 |
| QBB + TCAN334G（不採用） | $5.54 | $4.73 | $4.22 | $3.68 |

旧構成との差（MCP25625はLCSC過去値 1個$2.13 / 10個$1.85 / 100個$1.45、JLC未確認）:
| 項目 | 差額 |
|---|---|
| CAN部（最終構成） | 約+$1.6（10個）〜+$1.2（100個） |
| CSTLS16M0X55 削除 | −$0.1〜0.2（推定） |
| TPS5430 | +$0.59 |
| AMS1117-3.3 | +$0.11 |
| L・D・C類 | 数十セント |
| AZ1084 ×2 削除 | 手はんだ作業も削減 |
| JLC拡張部品手数料 | CAN部3種＋インダクタ等で約$12〜15 / 注文（MCP25625分$3は元々発生、実質+$9〜12） |

### 5.1 最小構成 10枚の見積り（2026-12-12 JLCPCB単価、Economic PCBA、送料別）
対象: RP2354B＋CAN FD部＋電源部＋書込みコネクタ（PH5 SMD）＋ボタン×3＋LED×4（パワーLED含む）＋CAN XH×2。J1や拡張コネクタは含まない。
| 項目 | 10枚 |
|---|---|
| 表面実装部品代（27品目、SMT 261接合/枚） | $81.22 |
| CAN XH コネクタ S4B-XH-A（C157925）×20 | $1.97 |
| セットアップ $8.18＋ステンシル $1.53 | $9.71 |
| 拡張部品手数料 $3.07 ×11種（SMT10種＋XH） | $33.77 |
| SMT接合（最低 $0.48/枚） | $4.80 |
| 手実装（XH 80接合 $1.31＋手はんだ作業料 $3.58） | $4.89 |
| 実装位置の確認 | $0.45 |
| 基板製造 50×50 2層 10枚（未確認） | 約$2〜7 |
| **合計** | **約$139〜144（1枚 約$14）** |
- オプション: QFN等のX線検査 3部品×10枚 → +$24.6
- **要対応**: RP2350用 3.3µHインダクタ C42411119 は在庫0 → 代替品の選定が必要
- コスト削減案: 22µF 0402（C3845593、拡張）→ 22µF 0805（C45783、Basic）で約−$7.6/10枚。XHコネクタを手はんだにすると約−$8/10枚

### 5.2 Extended→Basic 置き換え検討（RP2350周り、2026-12-20 JLCPCB確認）
| 部品 | 現行（Extended） | Basic候補 | 判断 |
|---|---|---|---|
| 22µF（C22:+5V / C24:+3.3V、LDO用） | C3845593 0402 $0.30 | C45783 0805 $0.073 | **置換**（新電源部の22µFと統合可） |
| ボタン SW1〜3 | C115357 SKRK $0.139 | C720477 TS-1088 4×3mm $0.050（C318884 5.1mm角 $0.020） | **置換**（フットプリント変更） |
| R3 33Ω（VREG_AVDDフィルタ） | **C131555 は実際は 3.0Ω（RK73B1ETTP3R0J）** | C25105 33Ω 0402 | **要修正**（下記） |
| 12MHz水晶 | C20625731 ABM8-272-T3 | C9002 X322512MSB4SI（CL 20pF・ESR 80Ω） | **据え置き**（Raspberry Piが強く推奨、CL/ESRが異なる） |
| VREG用3.3µH | C42411119 | なし | 据え置き（極性付き専用品） |
| 書込みコネクタ PH5 SMD | C265104 | Basicのコネクタなし | 据え置き。またはテストパッド＋ポゴピン治具で部品レス化 |
| RP2354B / MCP2518FD / TCAN1462V / 40MHz水晶 / 15µH | — | なし | 据え置き |

**BOM誤り**: V4ほか12個のBOM（`grep -r C131555`）で、R3「33Ω」に C131555 を指定しているが、JLCPCB上の実体は **3.0Ω**。
VREG_AVDDのRCフィルタ（33Ω＋4.7µF、公式設計）の効きが約1/10になっている。新設計では C25105 に修正すること。

## 6. 未確認・要確認事項（Mac上で確認）
- [ ] 40MHz水晶 C9010 の分類と負荷容量（CL）→ 負荷コンデンサ値の決定
- [ ] ショットキー（B5819W等）とインダクタ15µHのLCSC番号・分類
- [ ] TPS5430 データシートの5V設計例と照合し、L/Cout（LC共振周波数が推奨範囲内か）とFB抵抗値を決定
- [ ] MCP2518FD の SPI上限（40MHzクロック時 約17MHz）と VDD/デカップリング推奨
- [ ] TCAN1462Vのバス耐圧（±58V想定、未確認）

## 7. 注意点
1. **バス混在**: MCP25625（CAN2.0専用）ノードはFDフレームにエラーフレームを返す。全ノードFD化まではCAN2.0モードで運用。`RP23_CANHAT2`（MCP25625×2）も要FD化。
2. **FW**: MCP2518FDはレジスタ体系が全く異なる。既存 `FW/*/include/mcp25625` ドライバは流用不可、新ドライバが必要。
   CAN2.0のままでも FIFO（2KB RAM）・32フィルタ・タイムスタンプ・ECC/CRC の恩恵あり（`083c7ff` の受信遅延問題の根本対策になる）。
3. TCAN1462Vは5V電源を使う。5Vの負荷が約220mAになるため、TPS5430出力の設計電流は0.3A以上を想定する。

## 8. Mac上での作業手順（案）
1. `RP_Board/RP23_MinimalV4` を `RP_Board/RP23_MinimalV5_CANFD` に複製（プロジェクト名もリネーム）
2. 回路図: U7/Y2/CAN_RST を削除 → MCP2518FD + TCAN1462V + 40MHz水晶を追加、3.3節のピン割当で接続
3. 回路図: U4/U5（AZ1084）を削除 → TPS5430 + L/D/C + AMS1117-3.3 を追加
4. D6・J6 をSMD化
5. フットプリント・LCSC番号を設定 → PCB更新・配置配線（B面のDPAK跡を活用）
6. DRC → JLCPCB用 Gerber/BOM/CPL 出力
7. FW: MCP2518FDドライバを作成（まずCAN2.0モードで既存ノードと疎通確認）

## 参考リンク
- MCP2518FDT-E/QBB: https://lcsc.com/product-detail/image/MCP2518FDT-E-QBB_C621395.html
- TCAN334G: https://www.ti.com/product/TCAN334G / https://jlcpcb.com/partdetail/C191005
- TCAN1462VDRBRQ1: https://lcsc.com/product-detail/CAN-Transceivers_Texas-Instruments-TCAN1462VDRBRQ1_C5215833.html
- 40MHz水晶 C9010: https://lcsc.com/product-detail/Crystals_YXC-Crystal-Oscillators-X322540MPB4SI_C9010.html
- TPS5430DDAR (C9864): https://www.lcsc.com/product-detail/dc-dc-converters_texas-instruments-tps5430ddar_C9864.html
- AMS1117-3.3 (C6186): https://jlcpcb.com/partdetail/C6186
- TPS563201DDCR (C116592): https://jlcpcb.com/partdetail/C116592
- AMT10 データシート: https://www.mouser.lt/pdfDocs/amt10.pdf
