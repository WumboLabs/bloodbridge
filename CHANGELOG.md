# Changelog

## 0.1.0 (release candidate)

- Generate C shim, importable Python package, and local Go cgo module from selected compiler-generated fixed-width integer and read-only byte-slice exports.
- Record native/header/shim digests; reject unsupported signatures, missing linked symbols and existing output directories.
- Capture documented Blood trap statuses within the same native call; preserve Python and Go error semantics.
- Real downstream correctness suite across Blood 0.0.19 and 0.0.20 on Fedora x86-64. No automatic downloads or runtime component migration.
