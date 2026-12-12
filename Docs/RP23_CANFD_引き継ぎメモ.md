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
| CAN FDコントローラ | MCP2518FDT-E/QBB | VDFN-14 3×4.5 | C621395 | Extended |
| トランシーバ（第一候補） | **TCAN334GDCNR**（3.3V単電源、5Mbps、STB/SHDN付） | SOT-23-8 | C191005 | Extended |
| トランシーバ（代替） | TCAN1462VDRBRQ1（5V+VIO、8Mbps、SIC付） | VSON-8 3×3 | C5215833 | Extended |
| クロック | 40MHz 水晶 3225（X322540MPB4SI 等） | 3.2×2.5 | C9010 | 要確認 |

- TCAN334Gを選んだ理由: VCC最大13V ＜ バス耐圧±14V（余裕は小さいがOK）、5V不要、最小サイズ。
  データ相は2Mbps程度を想定。5Mbps以上を狙う・配線が悪い場合はTCAN1462Vに切替。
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
| GPIO34 | INT0（RX FIFO割込み） | INT0/GPIO0 |
| GPIO35 | INT1（TX割込み） | INT1/GPIO1 |
| GPIO36 | トランシーバ STB（10kプルダウン） | — |
| — | CAN_RST は削除（MCP2518FDにリセットピン無し、SPIコマンドでリセット） | — |
| — | CLKO/SOF は未接続 | — |

- MCP2518FD TXCAN/RXCAN ↔ TCAN334G TXD/RXD（3.3V同士で直結）
- TCAN334G SHDN: 内部プルダウンのため未接続で可（必要ならGPIO37）
- 終端: 既存の 120Ω/スプリット構成を流用。J6（ピンヘッダ）→ はんだジャンパに変更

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
| | TCAN334G（ドミナント時） | 60mA |
| | フォトカプラ TLP291-4 ×2 LED | 40mA |
| | LED・74LVC14・余裕 | 25mA |
| | **合計** | **約190mA** |
| 5V | AMT102 ×2（6mA typ / 10mA max） | 20mA |
| | 3.3V LDO入力 | 190mA |
| | **合計** | **約210mA** |

## 4. その他のSMD化
- D6 5mm LED → 0603 LED（C2286）
- J6 終端ジャンパ → 0603 はんだジャンパ
- Y2 セラロック → 40MHz水晶（上記）
- J1（2×14）、CAN/電源のXHコネクタは互換性のため維持

## 5. コスト差分（1枚、LCSC単価・2026-12時点の参考値）
| 項目 | 差額 |
|---|---|
| MCP25625 削除 | −$2.13（1個） |
| CSTLS16M0X55 削除 | −$0.1〜0.2（推定） |
| MCP2518FD 追加 | +$1.71〜1.81 |
| トランシーバ追加 | TCAN1462V +$1.55（TCAN334Gの単価は未取得） |
| 40MHz水晶＋C | +$0.1 |
| TPS5430 | +$0.59 |
| AMS1117-3.3 | +$0.11 |
| L・D・C類 | 数十セント |
| AZ1084 ×2 削除 | 手はんだ作業も削減 |
| JLC拡張部品手数料 | 約+$3〜6 / 注文 |

## 6. 未確認・要確認事項（Mac上で確認）
- [ ] TCAN334GDCNR（C191005）の在庫・単価・Basic/Extended表示
- [ ] 40MHz水晶 C9010 の分類と負荷容量（CL）→ 負荷コンデンサ値の決定
- [ ] ショットキー（B5819W等）とインダクタ15µHのLCSC番号・分類
- [ ] TPS5430 データシートの5V設計例と照合し、L/Cout（LC共振周波数が推奨範囲内か）とFB抵抗値を決定
- [ ] MCP2518FD の SPI上限（40MHzクロック時 約17MHz）と VDD/デカップリング推奨
- [ ] TCAN1462Vのバス耐圧（±58V想定、未確認）

## 7. 注意点
1. **バス混在**: MCP25625（CAN2.0専用）ノードはFDフレームにエラーフレームを返す。全ノードFD化まではCAN2.0モードで運用。`RP23_CANHAT2`（MCP25625×2）も要FD化。
2. **FW**: MCP2518FDはレジスタ体系が全く異なる。既存 `FW/*/include/mcp25625` ドライバは流用不可、新ドライバが必要。
   CAN2.0のままでも FIFO（2KB RAM）・32フィルタ・タイムスタンプ・ECC/CRC の恩恵あり（`083c7ff` の受信遅延問題の根本対策になる）。
3. TCAN334G採用時、VCC（最大13V）がCAN線に短絡しても±14V以内だが余裕は小さい。

## 8. Mac上での作業手順（案）
1. `RP_Board/RP23_MinimalV4` を `RP_Board/RP23_MinimalV5_CANFD` に複製（プロジェクト名もリネーム）
2. 回路図: U7/Y2/CAN_RST を削除 → MCP2518FD + TCAN334G + 40MHz水晶を追加、3.3節のピン割当で接続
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
