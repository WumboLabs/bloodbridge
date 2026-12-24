# Qualification record
December 23, 2026. Original v0.1.0 qualification record (source-only release).

## Actual matrix
Fedora 44 x86-64, glibc 2.43, Python 3.14.11, Clang 22.1.8, Go 1.26.12. The tested Blood toolchains were previously verified official release binaries. The entire source build, generation and downstream tests were run in isolated CPU-only workspaces without network egress. A separate C/Go compiler and copied Python package check are below.

| Test | Blood 0.0.19 (#5e13f0cd) | Blood 0.0.20 (#46d1449e) |
|---|---|---|
| Generator unit tests | 18/18 | 18/18 |
| Real 13-export shared library | PASS | PASS |
| Independent C consumer (6 calls) | PASS | PASS |
| Python integer bounds, empty, binary and multi-slice checks | PASS | PASS |
| Python seeded differential byte-count cases | 500/500 | 500/500 |
| Python four-thread call/trap/recovery cycles | 400/400 | 400/400 |
| Go typed boundaries, empty, binary and multi-slice checks | PASS | PASS |
| Go seeded differential byte-count cases | 500/500 | 500/500 |
| Go four-goroutine call/trap/recovery cycles | 400/400 | 400/400 |
| Link rejects unsupported/missing native symbol; no output left | PASS | PASS |
| Existing output is not overwritten | PASS | PASS |
| Generated package relocated before downstream use | PASS | PASS |

Each concurrency cycle includes a byte count, a deliberately invalid arithmetic operation exercising the language's documented trap status, and a subsequent correct addition. These are correctness tests, not throughput benchmarks.

Additional independently executed checks on 0.0.20: GCC 16.2.1 built a new shim, Python and Go consumers both passed their complete suites from a generated package path containing spaces. Exact copied Clang-built package verified its three receipt digests and passed the complete Python consumer suite on a second Fedora 44 x86-64 machine without installing a compiler or dependencies.

## Identities
Official local executable SHA-256:
- 0.0.19: `64eca06fd298496edcc7b99600f6f7dbee20939b64cfa46b2c255155e76c573d`
- 0.0.20: `f54cf4814a6193ece63b8525ee6fb782a3195273b76768053d1bf0027186eed7`

Observed example native library SHA-256:
- 0.0.19: `637b243d8edfd53107ae9f132ecd94dc98f3d16a484d048d43e862afaa06c525`
- 0.0.20: `ea0eab108f66156051d0201d5ee326bc0b43f8e903e5fa6e9e5431a9f73f1a82`

Common observed generated header SHA-256: `fac846bfd8178bd699933b41fa5db4a31f36c973de5d6ce5af04f9b7a68f92a1`; Clang-generated shim SHA-256: `6707f7a94460e74fabb2eb4eb7051eaaf631a937603ec603d2eec6d61176e9d6`. These identify observed artifacts, not guaranteed reproducible binary hashes on every host. No binary/compiler is distributed with this source-only candidate.

## Limits
No broader OS/architecture claims. An available Ubuntu 24.04 host lacked the required existing Clang, Go and isolation tooling; no installation was performed. No macOS, Windows, ARM, Node, mutable buffers, pointers/structs/floats/callbacks or multiple-library composition tests are claimed. Sanitizer and PGO build use remain distinct upstream compiler issues on Fedora; this candidate does not claim to fix them. No production CAST or PlanFerry integration, real user records, security audit or performance claim. See ABI.md.

## v0.1.1 packaging qualification

The distribution adds a standard Python console entry point and changes the version only; the native ABI and behavior are unchanged. The wheel contains only the generator, entry point, metadata and MIT license. It has no runtime Python dependencies. The source distribution includes the source, native tests, docs and artwork source, without private artifacts.

On Fedora 44 x86-64 two independently isolated tool installations from the wheel were exercised: uv and pipx. The installed command reported 0.1.1 and both matched compiler identities above. The complete existing native qualification suite was exercised via the installed command: Blood 0.0.19 with uv, Blood 0.0.20 with pipx; all 18 source regressions and downstream C, Python and Go checks passed per release, including each 500-case differential and 400-cycle concurrent consumer, missing symbols and existing output preservation. No runtime dependency, toolchain, or global configuration was installed. The generator still requires a trusted matching Blood-produced header/library and a C compiler.

The packaging artwork was produced by a separate Blood 0.0.20 executable (test PASS, check PASS, zero lint findings, release build PASS). The SVG source and generated SVG documents are included; the art generator is not part of the wheel.
