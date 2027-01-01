#!/usr/bin/env bash
# 打包 Termux 产物: 官方 opencode linux-arm64-musl + Alpine musl/libstdc++/libgcc
set -eu
cd "$(dirname "$0")/.."
VERSION="${OPENCODE_VERSION:-v2.7.0}"
PKGVER="${PKG_VERSION:-0.1.0}"
ALPINE="${ALPINE:-v3.21}"
OUT="dist/opencode-termux-$PKGVER"
mkdir -p build "$OUT/lib/opencode-termux" "$OUT/bin" "$OUT/share"

cd build
[ -f opencode-linux-arm64-musl.tar.gz ] || gh release download "$VERSION" -R sst/opencode -p 'opencode-linux-arm64-musl.tar.gz' -p SHA256SUMS --clobber
sha256sum -c SHA256SUMS --ignore-missing
mkdir -p arm64 && tar xzf opencode-linux-arm64-musl.tar.gz -C arm64
for p in "musl-1.2.5-r12" "libstdc++-14.2.0-r4" "libgcc-14.2.0-r4"; do
  [ -f "$p.apk" ] || curl -fsSL -o "$p.apk" "https://dl-cdn.alpinelinux.org/alpine/$ALPINE/main/aarch64/$p.apk"
  tar xzf "$p.apk" -C musl-arm64 2>/dev/null || { mkdir -p musl-arm64; tar xzf "$p.apk" -C musl-arm64; }
done
cd ..

cp build/arm64/opencode "$OUT/lib/opencode-termux/opencode-bin"
cp build/musl-arm64/lib/ld-musl-aarch64.so.1 "$OUT/lib/opencode-termux/"
cp build/musl-arm64/usr/lib/libstdc++.so.6.0.33 "$OUT/lib/opencode-termux/libstdc++.so.6"
cp build/musl-arm64/usr/lib/libgcc_s.so.1 "$OUT/lib/opencode-termux/"
cp bin/opencode bin/opencode-chat "$OUT/bin/"
cp share/free-models.txt "$OUT/share/"
cp install.sh README.md LICENSE NOTICE "$OUT/"
chmod +x "$OUT/bin/"* "$OUT/install.sh" "$OUT/lib/opencode-termux/opencode-bin" "$OUT/lib/opencode-termux/ld-musl-aarch64.so.1"

tar czf "dist/opencode-termux-$PKGVER-arm64.tar.gz" -C dist "opencode-termux-$PKGVER"
cd dist && sha256sum "opencode-termux-$PKGVER-arm64.tar.gz" > SHA256SUMS && ls -lh && cat SHA256SUMS
