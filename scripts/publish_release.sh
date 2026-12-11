#!/usr/bin/env bash
set -euo pipefail

version=$(cat VERSION)
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+([-+][A-Za-z0-9.+-]+)?$ ]] || {
  echo "Invalid VERSION" >&2
  exit 1
}

targets=(x86_64_linux arm64_linux arm64_macos x86_64_windows arm64_windows)

task_tag() {
  local file task highest=000
  for file in docs/tasks/"$version"_*.md; do
    [[ -f $file ]] || continue
    task=${file#"docs/tasks/${version}_"}
    [[ $task =~ ^([0-9]{3})_[A-Z0-9]+(_[A-Z0-9]+)*\.md$ ]] || continue
    if [[ ${BASH_REMATCH[1]} > $highest ]]; then
      highest=${BASH_REMATCH[1]}
    fi
  done
  if [[ $highest == 000 ]]; then
    echo "No matching tasks for v$version" >&2
    return 1
  fi
  echo "v$version-build-$highest"
}

create_draft() (
  local tag notes base releases
  tag=$(task_tag)
  releases=$(gh api --paginate "repos/$GITHUB_REPOSITORY/releases" --jq '.[].tag_name')
  if git show-ref --verify --quiet "refs/tags/$tag" || grep -Fxq "$tag" <<< "$releases"; then
    echo "Tag or release already exists: $tag" >&2
    exit 1
  fi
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

  gh release create "$tag" --draft --target "$GITHUB_SHA" --title "$tag" --notes-file "$notes"
  echo "tag=$tag" >> "$GITHUB_OUTPUT"
)

upload_archive() {
  local archive="bin/release/$version/marble_${version}_$TARGET.tar.gz"
  [[ -s $archive ]] || { echo "Missing or empty archive: $archive" >&2; exit 1; }
  gh release upload "$RELEASE_TAG" "$archive"
}

publish_draft() {
  local expected
  expected=$(printf "marble_${version}_%s.tar.gz\n" "${targets[@]}" | LC_ALL=C sort)
  gh release view "$RELEASE_TAG" --json isDraft,targetCommitish,assets |
    jq -e --arg sha "$GITHUB_SHA" --arg expected "$expected" '
      .isDraft and .targetCommitish == $sha and
      ([.assets[].name] | sort) == ($expected | split("\n")) and
      all(.assets[]; .state == "uploaded" and .size > 0)
    ' >/dev/null || {
      echo "Draft commit or release assets failed verification" >&2
      exit 1
    }
  gh release edit "$RELEASE_TAG" --draft=false
}

case "$1" in
  draft) create_draft ;;
  upload) upload_archive ;;
  publish) publish_draft ;;
  *) exit 2 ;;
esac
