#!/usr/bin/env bash
set -euo pipefail

temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
make -n release > "$temp/commands"
for target in x86_64_linux arm64_linux arm64_macos x86_64_windows arm64_windows; do
  grep -Fxq "bash scripts/release.sh $target" "$temp/commands"
done
if bash scripts/release.sh arm64_unknown 2>/dev/null; then exit 1; fi
printf '../invalid' > "$temp/VERSION"
if (cd "$temp" && bash "$OLDPWD/scripts/release.sh" arm64_linux) 2>"$temp/error"; then exit 1; fi
grep -q 'Invalid VERSION' "$temp/error"

mkdir "$temp/package"
bash scripts/package.sh "$temp/package"
cmp assets/logo.svg "$temp/package/assets/logo.svg"
cmp assets/logo.png "$temp/package/assets/logo.png"
cd "$temp/package"
for icon in "$OLDPWD"/spec/assets/*.png "$OLDPWD"/spec/assets/favicon.ico; do
  cmp "$icon" "assets/${icon##*/}"
done
test -s configs/config.yaml
if cmp -s configs/config.yaml configs/config.example.yaml; then exit 1; fi
openssl verify -CAfile .keys/server.cert .keys/server.cert
diff <(openssl pkey -in .keys/server.key -pubout) <(openssl x509 -in .keys/server.cert -noout -pubkey)
