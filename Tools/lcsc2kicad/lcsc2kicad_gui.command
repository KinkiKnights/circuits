#!/bin/zsh
# Finder からダブルクリックで lcsc2kicad GUI を起動する (macOS)
cd "$(dirname "$0")"
export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"
if ! command -v uv >/dev/null 2>&1; then
  echo "uv が見つかりません。 brew install uv でインストールしてください。"
  read -k1 "?何かキーを押すと閉じます"
  exit 1
fi
exec uv run --script lcsc2kicad_gui.py
