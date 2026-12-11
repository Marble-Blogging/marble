# Changelog

Notable changes to this project are recorded here.

## Unreleased

No unreleased changes.

## v0.0.1

Marble now builds server archives for Linux and Windows on x86_64 and ARM64
and for macOS on Apple Silicon. GitHub Actions runs tests on pushes and pull
requests. Manual releases run the same tests before building and publishing
all five archives under a numbered tag. The build number matches the highest
task number for that version. Each platform uploads directly to
a draft GitHub Release. The release becomes public once all five uploads
have been verified. The release integration tests now live together in
`spec/release/`. The monochrome Marble logo is available as an editable SVG
and a 512×512 PNG. Browser favicons and mobile icons use the same artwork.
The README and social preview now feature the Marble logo.

Tasks:
- [Versioned Marble server releases](docs/tasks/0.0.1_001_RELEASE_BUILDS.md)
- [GitHub Actions testing and release checks](docs/tasks/0.0.1_002_GITHUB_ACTIONS_TESTING.md)
- [GitHub release publishing](docs/tasks/0.0.1_003_GITHUB_RELEASE_PUBLISHING.md)
- [Direct uploads to GitHub Releases](docs/tasks/0.0.1_004_DIRECT_RELEASE_UPLOADS.md)
- [Release test organization](docs/tasks/0.0.1_005_RELEASE_TEST_ORGANIZATION.md)
- [Marble logo assets](docs/tasks/0.0.1_006_LOGO_ASSETS.md)
- [Repository branding](docs/tasks/0.0.1_007_REPOSITORY_BRANDING.md)
