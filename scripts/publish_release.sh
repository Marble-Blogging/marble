#!/usr/bin/env bash
set -euo pipefail

version=$(cat VERSION)
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+([-+][A-Za-z0-9.+-]+)?$ ]] || {
  echo "Invalid VERSION" >&2
  exit 1
}

archives=()
for target in x86_64_linux arm64_linux arm64_macos x86_64_windows arm64_windows; do
  archive="archives/marble_${version}_$target.tar.gz"
  [[ -s $archive ]] || { echo "Missing or empty archive: $archive" >&2; exit 1; }
  archives+=("$archive")
done

prefix="v$version-build-"
tag=$(git tag --list "$prefix*" | awk -v prefix="$prefix" '
  {
    number = substr($0, length(prefix) + 1)
    if (number ~ /^[0-9]+$/ && number + 0 > highest) highest = number + 0
  }
  END { printf "%s%03d", prefix, highest + 1 }
')

notes=$(mktemp)
trap 'rm -f "$notes"' EXIT
base="$GITHUB_SERVER_URL/$GITHUB_REPOSITORY/blob/$tag"
awk -v heading="## v$version" -v base="$base" '
  /^## / {
    if (selected) exit
    selected = ($0 == heading)
    next
  }
  selected {
    gsub(/\]\(docs\/tasks\//, "](" base "/docs/tasks/")
    print
  }
' CHANGELOG.md > "$notes"
grep -q '[^[:space:]]' "$notes" || {
  echo "Missing or empty changelog for v$version" >&2
  exit 1
}

gh release create "$tag" --target "$GITHUB_SHA" --title "$tag" \
  --notes-file "$notes" "${archives[@]}"
