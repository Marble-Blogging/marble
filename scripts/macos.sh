#!/usr/bin/env bash
set -euo pipefail

stage=$1
crystal build src/apps/server/main.cr --release --no-debug \
  --link-flags="-Wl,-headerpad_max_install_names" -o "$stage/server"

# Bundle non-system libraries so the archive works without Homebrew.
bundle_libraries() {
  local binary=$1 dependency name
  while read -r dependency; do
    case "$dependency" in
      /usr/lib/*|/System/*|@*) continue ;;
    esac
    name=${dependency##*/}
    if [[ ! -f $stage/$name ]]; then
      cp "$dependency" "$stage/$name"
      chmod u+w "$stage/$name"
      install_name_tool -id "@loader_path/$name" "$stage/$name"
      bundle_libraries "$stage/$name"
    fi
    install_name_tool -change "$dependency" "@loader_path/$name" "$binary"
  done < <(otool -L "$binary" | awk 'NR > 1 {print $1}')
  codesign --force --sign - "$binary"
}
bundle_libraries "$stage/server"
