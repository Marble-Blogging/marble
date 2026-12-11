#!/usr/bin/env bash
set -euo pipefail

case "$1" in
  x86_64) arch=x86_64; repo=clang64 ;;
  arm64) arch=aarch64; repo=clangarm64 ;;
  *) exit 2 ;;
esac
output=$2
cache=bin/toolchains/$repo
mkdir -p "$cache"
while read -r digest package; do
  [[ $package == "$repo/"* ]] || continue
  archive=$cache/${package##*/}
  if [[ ! -f $archive ]]; then
    curl -fsSL --retry 3 "https://repo.msys2.org/mingw/$package" -o "$archive.part"
    mv "$archive.part" "$archive"
  fi
  echo "$digest  $archive" | shasum -a 256 -c -
  zstd -dc "$archive" | tar -xf - -C "$cache" "$repo/lib"
  if [[ $package == *-libyaml-* ]]; then
    zstd -dc "$archive" | tar -xf - -C "$cache" "$repo/bin"
    cp "$cache/$repo/bin/"*.dll "$(dirname "$output")/"
  fi
done < scripts/windows-libs.txt

crystal build src/apps/server/main.cr --release --cross-compile \
  --target "$arch-w64-windows-gnu" -o "$cache/server.o"
compiler=$(bash scripts/mingw.sh)
"$compiler/$arch-w64-mingw32-clang" -O2 -static -municode -Wl,--stack,0x800000 \
  "$cache/server.o" -L"$cache/$repo/lib" "$cache/$repo/lib/libyaml.dll.a" -lpcre2-8 -lgc -liconv \
  -lssl -lcrypto -lz -luser32 -lcrypt32 -lntdll -liphlpapi -lmswsock \
  -ladvapi32 -lshell32 -lole32 -lws2_32 -lkernel32 -lbcrypt -lunwind -o "$output"
