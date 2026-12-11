#!/usr/bin/env bash
set -euo pipefail

publisher=$PWD/scripts/publish_release.sh
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
cd "$temp"
git init -q
git -c user.name=Tester -c user.email=test@example.org -c commit.gpgsign=false \
  commit -q --allow-empty -m fixture
export GITHUB_SHA=$(git rev-parse HEAD)
export GITHUB_SERVER_URL=https://github.com
export GITHUB_REPOSITORY=example/marble
export GITHUB_OUTPUT=$PWD/output
mkdir -p releases docs/tasks
cat > gh <<'CLI'
#!/usr/bin/env bash
set -eu
if [[ $1 == api ]]; then
  test "$3" = "repos/$GITHUB_REPOSITORY/releases"
  ls releases
  exit
fi
test "$1" = release
dir=releases/$3
case "$2" in
  create)
    test "$4 $5 $6" = "--draft --target $GITHUB_SHA"
    test "$7 $8 $9" = "--title $3 --notes-file"
    mkdir "$dir"
    cp "${10}" "$dir/notes"
    ;;
  upload)
    test -d "$dir"
    tar -tzf "$4" >/dev/null
    cp "$4" "$dir/"
    ;;
  view)
    test -d "$dir"
    shopt -s nullglob
    for file in "$dir"/*.tar.gz; do
      jq -n --arg name "${file##*/}" --argjson size "$(wc -c < "$file")" \
        --arg state "${STATE:-uploaded}" '{name:$name,size:$size,state:$state}'
    done | jq -s --arg sha "${COMMIT:-$GITHUB_SHA}" '{isDraft:true,targetCommitish:$sha,assets:.}'
    ;;
  edit)
    test "$4" = "--draft=false"
    test -z "${FAIL_EDIT:-}"
    touch "$dir/published"
    ;;
  *) exit 2 ;;
esac
CLI
chmod +x gh
export PATH="$PWD:$PATH"

cat > CHANGELOG.md <<'LOG'
# Changelog
## Unreleased
Future changes
## v1.2.4
New version
## v1.2.3
Current changes
Tasks:
- [Example](docs/tasks/example.md)
## v1.2.2
Old changes
LOG


expect_failure() {
  if bash "$publisher" "$1" 2>error; then exit 1; fi
  grep -q "$2" error
  test ! -f "releases/$RELEASE_TAG/published"
}

echo 1.2.3 > VERSION
export RELEASE_TAG=v1.2.3-build-004
touch docs/tasks/1.2.30_500_OTHER_VERSION.md docs/tasks/1.2.3_9999_INVALID.md
expect_failure draft 'No matching tasks'
touch docs/tasks/1.2.3_001_FIRST.md docs/tasks/1.2.3_004_DIRECT_UPLOADS.md
git -c tag.gpgSign=false tag v1.2.3-build-008
git -c tag.gpgSign=false tag v1.2.3-build-099
git -c tag.gpgSign=false tag v1.2.3-build-999-draft
git -c tag.gpgSign=false tag v1.2.30-build-500
bash "$publisher" draft
grep -Fxq "tag=$RELEASE_TAG" output
diff -u - "releases/$RELEASE_TAG/notes" <<'EXPECTED'
Current changes
Tasks:
- [Example](https://github.com/example/marble/blob/v1.2.3-build-004/docs/tasks/example.md)
EXPECTED

expect_failure draft "already exists: $RELEASE_TAG"
expect_failure publish 'failed verification'
TARGET=arm64_windows expect_failure upload 'Missing or empty archive'

mkdir -p bin/release/1.2.3
pids=()
for target in x86_64_linux arm64_linux arm64_macos x86_64_windows arm64_windows; do
  tar -czf "bin/release/1.2.3/marble_1.2.3_$target.tar.gz" VERSION
  TARGET=$target bash "$publisher" upload &
  pids+=("$!")
done
for pid in "${pids[@]}"; do wait "$pid"; done

STATE=starter expect_failure publish 'failed verification'
COMMIT=other expect_failure publish 'failed verification'
asset=marble_1.2.3_arm64_windows.tar.gz
: > "releases/$RELEASE_TAG/$asset"
expect_failure publish 'failed verification'
TARGET=arm64_windows bash "$publisher" upload
if FAIL_EDIT=1 bash "$publisher" publish; then exit 1; fi
test ! -f "releases/$RELEASE_TAG/published"
bash "$publisher" publish
test -f "releases/$RELEASE_TAG/published"

touch docs/tasks/1.2.3_008_EXISTING_TAG.md
export RELEASE_TAG=v1.2.3-build-008
expect_failure draft "already exists: $RELEASE_TAG"
echo 1.2.4 > VERSION
touch docs/tasks/1.2.4_001_NEW_VERSION.md
bash "$publisher" draft
export RELEASE_TAG=v1.2.4-build-001
grep -Fxq "tag=$RELEASE_TAG" output
grep -Fxq 'New version' "releases/$RELEASE_TAG/notes"
echo 2.0.0 > VERSION
touch docs/tasks/2.0.0_001_MISSING_NOTES.md
expect_failure draft 'Missing or empty changelog'
printf '## v2.0.0\n\n' >> CHANGELOG.md
expect_failure draft 'Missing or empty changelog'
echo 'Release publishing checks passed'
