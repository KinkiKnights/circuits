#!/usr/bin/env python3
"""リリースサイト生成ツールのエントリポイント。

使い方（リポジトリのルートで実行）:
  python site/build.py check                       # board.yml / firmware.yml の検証
  python site/build.py matrix                      # FW ビルドマトリクス(JSON)を出力
  python site/build.py kicad [--board ID ...]      # KiCad から PDF・画像・ネットリストを生成
  python site/build.py firmware --fw ID --variant V # FW を1バリアントだけビルド
  python site/build.py render                      # HTML を site/_site に出力
  python site/build.py all                         # 上記をすべてローカルで実行
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from generator.cli import main  # noqa: E402

if __name__ == "__main__":
    sys.exit(main())
