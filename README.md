# KINKI KNIGHTS 基板リポジトリ
<<<<<<< HEAD
- download_lib：外部シンボル・フットプリントライブラリ（`download_lib/JLCPCB` は lcsc2kicad で生成）
- Tools：補助ツール（`Tools/lcsc2kicad`：LCSC番号から KiCad ライブラリを生成）
=======

> **リリースサイト**: 基板・FW の情報（回路図 PDF、ペリフェラル、製造データ、FW バイナリ）は
> GitHub Pages で公開しています。基板ディレクトリに `board.yml`、FW ディレクトリに `firmware.yml` を置くと
> 自動で掲載されます。書き方は [site/README.md](./site/README.md) を参照してください。

- download_lib：外部シンボル・フットプリントライブラリ
>>>>>>> d3712b36bdc17bcf46e9f42a2273d9e2492ac83b
- EX_Board：マイコンを搭載しない変換基板
- RP_Board：RP系マイコンの基板
- ST_Board：ST系マイコンの基板

# 基板一覧
## RP_Board
### RP23_MinimalBoard
RP2350の最小構成基板

### RP23_Minimal_DebugController
デバッグ用コントローラ基板 (最小構成基板を使用)

機能
- LED x 4個
- ボタン x 12個
- LCD(I2C)

### RP23_MinimalBoard2Extension
機能試験用基板 (最小構成基板を使用)

機能
- LED x 4個
- ボタン x 3個
- エンコーダポート (インバータ有) x 1
- エンコーダポート (直接入力) x 1
- ADCポート x 4
- I2Cポート x 1
- UARTポート x 1

## ST_Board

### BLD1
マブチモーターのブラシレスドライバ

### CoREINterFace
CoRE2025用のUART、IOインターフェイス基板

### HAT3
RaspberryPi4用のCAN Hat基板

### LED
PWM式のLEDテープ駆動基板

### MD_Mini3.1
VNH7070AY式モータードライバ

### MD_RS555
FET式モータードライバ

### Odometer Board
自己位置推定基板(運用実績無し)

### PWM_Ver3
PWMサーボ駆動基板

# 基板詳細ドキュメント
## 目次
- [非常停止基板](./Docs/Emergency.md)

<img width="300px" alt="image" src="https://github.com/user-attachments/assets/6c071a83-ca02-4b9a-bf86-8759cc417c95" />

- [リレー基板](./Docs/Relay.md)

<img width="300px" alt="リレー駆動基板" src="https://github.com/user-attachments/assets/19f2bf25-6052-4ac3-8972-e10b85a3c3ba" />