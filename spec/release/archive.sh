#!/usr/bin/env bash
set -euo pipefail

target=$1
version=$(cat VERSION)
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
tar -xzf "bin/release/$version/marble_${version}_$target.tar.gz" -C "$temp"
cd "$temp"
for entry in configs/config.yaml configs/config.example.yaml assets/favicon.ico .keys/server.key .keys/server.cert; do
  test -s "$entry"
done
case "$target" in
  x86_64_linux) file server | grep -E 'ELF.*x86-64' ;;
  arm64_linux) file server | grep -E 'ELF.*(aarch64|arm64)' ;;
  arm64_macos) file server | grep 'Mach-O.*arm64' ;;
  x86_64_windows) file server.exe | grep 'PE32+.*x86-64'; test -s libyaml.dll; exit ;;
  arm64_windows) file server.exe | grep -Ei 'PE32\+.*(aarch64|arm64)'; test -s libyaml.dll; exit ;;
  *) exit 2 ;;
esac
./server --gen-config=generated.yaml
cmp configs/config.example.yaml generated.yaml
