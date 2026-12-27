# Blood-native BloodBridge v0.2.0

The native generator rewrite was qualified on December 26, 2026.
The runtime generator is now native Blood. The Python v0.1.1 generator has been
moved unchanged to a test-only oracle; Python, Go and C generated consumers
remain language-appropriate. The published v0.1.1 wheel remains available as a legacy release.

The supported ABI remains narrow: trusted compiler-generated headers and matching
Linux ELF shared libraries, explicitly selected exports, integer scalars and
read-only byte slice pairs, immediate same-thread native trap handling. The
native CLI validates header and module identifiers, emits native C and downstream
bindings, stages beside the destination, invokes a compiler without a shell with
a 60-second timeout, streams SHA-256 hashes and publishes into a fresh directory.
No automatic dependency installation, existing application integration, or GPU
use. Exact legacy output format is preserved except the native manifest version.

Build with the verified official Blood v0.0.23 toolchain using `build-native.sh`.
Run `tests/qualify.sh /absolute/path/to/trusted/blood /empty/workdir` with
`CC=clang` or `CC=gcc` to exercise the native entry point, the differential
oracle, actual C/Python/Go consumers, relocation, traps, concurrency and failures.
The four compiler-generated header fixtures are from accepted WumboLabs
qualification runs with versions 0.0.19, .20, .21 and .23.

## Qualification evidence
- Compiler official release archive SHA-256
  `22bc7b4896607dfc0d69dab91db54416b94367b81646e77d12054f682866ec9a`, executable
  `94a976eface5c6d2aa6e47ecc67791e0efbd041c6cc01b56c430428855e3d654`.
- Native build ELF x86-64, linked to libc and loader only; no Python
  or Blood compiler dependency at runtime. Fully qualified compiler/toolchain
  remains necessary to build from source.
- 113 differential cases, 90 accepted and four emitted source files byte-equal
  per accepted case; 23 refusals without output. Includes all signed and unsigned
  return/input sizes, no arguments, slices, multiline and whitespace variations,
  duplicate/colliding identifiers, unsupported declarations and real headers.
- Existing regression suite: 18 oracle tests; native C six calls; 1,000
  combined differential byte-count cases; 800 combined concurrent calls/traps/
  recovery cycles; integer boundaries, binary buffers and relocation.
- Entire generated package equal to oracle except version in the manifest;
  reject missing symbol, existing output, dangling symlink, invalid Go module,
  non-ELF, nonexistent compiler; paths with spaces and equals-style CLI options.
- Native child timeout measured 60 seconds, exit 2 and no output or staging
  directory, with a harmless sleep-only child.
- Not qualified on Windows/macOS, other architectures or native compiler versions,
  arbitrary C headers, untrusted libraries, or production applications. The existing v0.1.1 tag and wheel are preserved.

Both development qualification checkout runs (Clang and GCC) passed the complete suite,
including all 113 parser/emitter cases and exact 10-file package comparison
with manifest version as the sole semantic difference. The frozen Python
oracle is byte-identical to the v0.1.1 source. The v0.1.1 release and installed commands were not modified during qualification. The v0.2.0 release verification on December 27 repeated both full suites against the exact final executable. Fresh archive extraction, isolated PATH without Python, CLI version, real package generation and optional Python consumer all passed. The manifest reports 0.2.0. Archive SHA-256: `7a3a1de011591d41a4a7136173e1a7dedf4d1a33a2a04d3f80eb7e5e8a04fa6f`; executable SHA-256: `951269939cf7403aba93562ec325aa1b9576d1b6ccc1453a6c8629c91c7029f1`.
