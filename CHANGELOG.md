# Changelog

## 0.2.0 (2026-12-27)

- Rewrite selected-export parsing, C/Python/Go generation, CLI, staging, compiler
  invocation and manifest hashing in Blood.
- Keep the prior Python implementation only as a differential regression oracle.
- Build a native executable instead of a Python wheel; preserve v0.1.1 publicly.

## 0.1.1 (2026-12-23)

- Standard Python distribution with a `bloodbridge` console command and no runtime Python dependencies.
- Install from the release wheel using pipx or uv, without unpacking a source archive.
- No change to the supported Blood ABI, generator behavior, or native runtime requirements.

## 0.1.0 (2026-12-23)

- Generate C shim, importable Python package, and local Go cgo module from selected compiler-generated fixed-width integer and read-only byte-slice exports.
- Record native/header/shim digests; reject unsupported signatures, missing linked symbols and existing output directories.
- Capture documented Blood trap statuses within the same native call; preserve Python and Go error semantics.
- Real downstream correctness suite across Blood 0.0.19 and 0.0.20 on Fedora x86-64. No automatic downloads or runtime component migration.
