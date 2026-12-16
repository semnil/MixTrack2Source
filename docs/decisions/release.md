# Release versions

> 日本語版は [release.ja.md](release.ja.md) を参照してください.

Follow the [release procedure](../../README.md) with a numeric `X.Y.Z` version.
CMake passes the version from `buildspec.json` to `project(VERSION)`, which requires numeric components.
The tag handler can recognize a manually pushed prerelease tag, but the release procedure does not produce prereleases.
