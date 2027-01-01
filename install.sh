#!/usr/bin/env bash
# opencode Termux 安装脚本（手机版 opencode / opencode termux）
# 在 Termux 里跑: bash install.sh
# 产物约 122MB 下载（官方 arm64-musl 二进制本体大），流量有限先想好再下。
set -eu
PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
REPO="plank-bbbl/opencode-termux"
HERE="$(cd "$(dirname "$0")" && pwd)"

case "$(uname -m)" in
  aarch64|arm64) ;;
  *) echo "只支持 arm64 手机，当前: $(uname -m)"; exit 1 ;;
esac

if command -v pkg >/dev/null 2>&1; then
  echo "装依赖: proot git ripgrep curl tar"
  pkg install -y proot git ripgrep curl tar || true
fi

# 本地已有解压好的包就直接装，否则从 GitHub Release 下载
SRC="$HERE"
if [ ! -f "$SRC/lib/opencode-termux/opencode-bin" ]; then
  echo "从 GitHub Release 下载（约122MB）…"
  TMP="$(mktemp -d)"
  URL="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" | grep -o '"browser_download_url": *"[^"]*arm64\.tar\.gz"' | cut -d'"' -f4 | head -1)"
  [ -n "$URL" ] || { echo "没找到 Release 产物"; exit 1; }
  curl -fL "$URL" -o "$TMP/pkg.tar.gz"
  tar xzf "$TMP/pkg.tar.gz" -C "$TMP"
  SRC="$(find "$TMP" -maxdepth 2 -name install.sh -exec dirname {} \; | head -1)"
fi

mkdir -p "$PREFIX/bin" "$PREFIX/lib/opencode-termux" "$PREFIX/share/opencode-termux" "$PREFIX/tmp"
cp "$SRC/lib/opencode-termux/"* "$PREFIX/lib/opencode-termux/"
cp "$SRC/share/free-models.txt" "$PREFIX/share/opencode-termux/"
for f in opencode opencode-chat; do
  sed "1s|.*|#!$PREFIX/bin/bash|" "$SRC/bin/$f" > "$PREFIX/bin/$f"
  chmod +x "$PREFIX/bin/$f"
done
chmod +x "$PREFIX/lib/opencode-termux/opencode-bin" "$PREFIX/lib/opencode-termux/ld-musl-aarch64.so.1"

echo "验证:"
"$PREFIX/bin/opencode" --version
cat <<'EOF'

装好了。命令:
  opencode-chat --free     对话模式，自动选免费模型（可白嫖）
  opencode-chat            对话模式（/free 看免费模型列表，FREE/可白嫖 自动标注）
  opencode                 原版 TUI
  opencode auth            登录/填 key（用免费模型可先不填）
没钱用模型就选标 FREE/可白嫖 的。
EOF
