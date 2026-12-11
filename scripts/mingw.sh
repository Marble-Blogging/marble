#!/usr/bin/env bash
set -euo pipefail

case $(uname -sm) in
  Darwin*) host=macos-universal; digest=cbf33e0d169989c45f250c01e22f6db85471def1c53474a9b408419de2f2e4fa ;;
  'Linux x86_64') host=ubuntu-22.04-x86_64; digest=a6e2251b0e80035795726afe6b8f5be7c095826ff28434188ce18c4b82f0802b ;;
  'Linux aarch64') host=ubuntu-22.04-aarch64; digest=b2cf20bc5e8ca2a1c9a15b4d060ab8de51cde47df4c98dd3eb4e7fab755bf4b7 ;;
  *) exit 2 ;;
esac
mkdir -p bin/toolchains
cd bin/toolchains
name=llvm-mingw-20261202-ucrt-$host
if [[ ! -f $name/.ready ]]; then
  temp=$(mktemp -d)
  trap 'rm -rf "$temp"' EXIT
  curl -fsSL --retry 3 "https://github.com/mstorsjo/llvm-mingw/releases/download/20261202/$name.tar.xz" -o "$temp/compiler"
  echo "$digest  $temp/compiler" | shasum -a 256 -c - >&2
  tar -xf "$temp/compiler"
  touch "$name/.ready"
fi
echo "bin/toolchains/$name/bin"
