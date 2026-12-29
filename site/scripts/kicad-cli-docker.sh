#!/usr/bin/env bash
# kicad-cli を公式 Docker イメージで実行するラッパー。
# リポジトリを同じ絶対パスでマウントするので、ホスト側のパスをそのまま渡せる。
set -euo pipefail

IMAGE="${KICAD_IMAGE:-kicad/kicad:10.0}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

exec docker run --rm \
  -u "$(id -u):$(id -g)" \
  -e HOME=/tmp \
  -v "$ROOT:$ROOT" \
  -w "$ROOT" \
  "$IMAGE" kicad-cli "$@"
