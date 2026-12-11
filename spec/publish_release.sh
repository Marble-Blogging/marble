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
mkdir archives
cat > gh <<'CLI'
#!/usr/bin/env bash
set -eu
printf '%s\n' "$@" > arguments
test "$1 $2" = "release create"
test "$4" = --target
test "$5" = "$GITHUB_SHA"
test "$6" = --title
test "$7" = "$3"
test "$8" = --notes-file
cp "$9" notes
shift 9
test "$#" = 5
for archive in "$@"; do tar -tzf "$archive" >/dev/null; done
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

prepare_archives() {
  echo "$1" > VERSION
  for target in x86_64_linux arm64_linux arm64_macos x86_64_windows arm64_windows; do
    tar -czf "archives/marble_${1}_$target.tar.gz" VERSION
  done
}

expect_failure() {
  rm -f arguments
  if bash "$publisher" 2>error; then exit 1; fi
  grep -q "$1" error
  test ! -f arguments
}

prepare_archives 1.2.3
git -c tag.gpgSign=false tag v1.2.3-build-008
git -c tag.gpgSign=false tag v1.2.3-build-099
git -c tag.gpgSign=false tag v1.2.3-build-999-draft
git -c tag.gpgSign=false tag v1.2.30-build-500
bash "$publisher"
grep -Fxq v1.2.3-build-100 arguments
diff -u - notes <<'EXPECTED'
Current changes
Tasks:
- [Example](https://github.com/example/marble/blob/v1.2.3-build-100/docs/tasks/example.md)
EXPECTED
grep '^archives/' arguments | sort > attached
ls archives/*.tar.gz | sort | diff -u - attached

prepare_archives 1.2.4
bash "$publisher"
grep -Fxq v1.2.4-build-001 arguments
grep -Fxq 'New version' notes
: > archives/marble_1.2.4_arm64_windows.tar.gz
expect_failure 'Missing or empty archive'
prepare_archives 2.0.0
expect_failure 'Missing or empty changelog'
printf '## v2.0.0\n\n' >> CHANGELOG.md
expect_failure 'Missing or empty changelog'
echo 'Release publishing checks passed'
