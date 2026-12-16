# リリースのバージョン

> For the English version, see [release.md](release.md).

[リリース手順](../../README.ja.md)では、バージョンを数字の `X.Y.Z` で指定する。
CMake が `buildspec.json` のバージョンを渡す `project(VERSION)` は各部分に数字を求める。
手動で送ったプレリリースのタグを判別する処理はあるが、リリース手順でプレリリースは作らない。
