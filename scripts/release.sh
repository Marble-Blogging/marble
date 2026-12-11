#!/usr/bin/env bash
set -euo pipefail

target=$1
version=$(cat VERSION)
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+([-+][A-Za-z0-9.+-]+)?$ ]] || {
  echo "Invalid VERSION" >&2
  exit 1
}
root=bin/release/$version
mkdir -p "$root"
stage=$(mktemp -d "$root/.build.XXXXXX")
trap 'rm -rf "$stage"' EXIT

case "$target" in
  arm64_linux|x86_64_linux)
    platform=arm64
    [[ $target == x86_64_linux ]] && platform=amd64
    docker build --platform "linux/$platform" -f docker/linux.Dockerfile \
      --output "type=local,dest=$stage" .
    ;;
  arm64_macos)
    [[ $(uname -sm) == 'Darwin arm64' ]] || { echo "Requires Apple Silicon macOS" >&2; exit 1; }
    bash scripts/macos.sh "$stage"
    ;;
  arm64_windows|x86_64_windows)
    docker build -f docker/windows.Dockerfile --build-arg "ARCH=${target%_*}" \
      --output "type=local,dest=$stage" .
    ;;
  *) echo "Unsupported target: $target" >&2; exit 1 ;;
esac

bash scripts/package.sh "$stage"
destination=$root/server_$target
rm -rf "$destination"
mv "$stage" "$destination"
tar -czf "$root/marble_${version}_$target.tar.gz" -C "$destination" .
