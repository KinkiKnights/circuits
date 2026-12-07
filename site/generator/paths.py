"""パス定義。"""
from pathlib import Path

SITE_DIR = Path(__file__).resolve().parent.parent
REPO_ROOT = SITE_DIR.parent
BUILD_DIR = SITE_DIR / "_build"      # KiCad / FW の中間生成物
OUT_DIR = SITE_DIR / "_site"         # 公開する静的サイト
TEMPLATE_DIR = SITE_DIR / "templates"
STATIC_DIR = SITE_DIR / "static"
