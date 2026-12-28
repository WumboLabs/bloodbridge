# BloodBridge

<p align="center"><img src="https://raw.githubusercontent.com/WumboLabs/bloodbridge/v0.1.1/assets/bloodbridge-mascot.png" width="200" alt="BloodBridge mascot, a friendly crimson bridge-shaped robot with connector arms"></p>

Bring a Blood component into an existing Python or Go project, without rewriting the application.

BloodBridge is a small, independent binding generator for Blood's native C ABI. It takes a **trusted C header and shared library emitted together by the Blood compiler**, validates an explicitly selected ABI subset, then produces a native C shim and ready-to-import Python and Go bindings.

**Status: v0.2.0, experimental Blood-native release.** The generator itself is now written in Blood. Generated C/Python/Go interoperability code remains in the appropriate consumer language. Native generator qualified on Fedora 44 x86-64 using Blood 0.0.23; the historical v0.1.1 Python package remains available unchanged. Historical v0.1.1 compatibility passed with Blood 0.0.19, 0.0.20, 0.0.21 and 0.0.23; 0.0.22 was not qualified. This is not a compiler, package manager, runtime sandbox, production-safety claim, or performance benchmark.

## Why?

A developer can keep orchestration, existing libraries and UI in Python or Go, while experimenting with one native Blood data-processing component. Both consumers call the same actual Blood library. The generator doesn't substitute a C implementation of the Blood function.

The C shim checks the embedding runtime's trap status immediately on the calling native thread, so a zero result from a trapped operation is not silently treated as success. Python validates integer sizes; both languages accept ordinary byte buffers instead of exposing raw pointers.

## Requirements

- Linux ELF, qualified on x86-64 Fedora 44. Blood 0.0.23 with the matching support files and toolchain for building this release; [official release](https://github.com/anomalyco/blood/releases).
- Python 3.11+ only for the optional Python consumer and regression tests. The native generator does not run Python.
- C compiler and linker (Clang and GCC tested). Go 1.23+ with cgo for the optional Go consumer (Go 1.26.12 tested).
- Dependencies of the specific native Blood library must be present on the target machine.

The generator is a compiled Blood executable and has no Python runtime dependency. It does not install Blood, download native dependencies or modify global configuration. Compile trusted Blood source first with the official compiler.

## Install or build the native generator

Download the Linux x86-64 archive and SHA256SUMS from the [v0.2.0 release](https://github.com/WumboLabs/bloodbridge/releases/tag/v0.2.0), verify the checksum, extract, and run the included executable from its directory. The binary was built and qualified on Fedora 44 x86-64 (glibc 2.43); other systems are unqualified.

To build from the v0.2.0 source checkout with the verified Blood compiler available:

```sh
mkdir -p build
./build-native.sh /absolute/path/to/blood "$PWD/build/bloodbridge"
./build/bloodbridge --version
```

This builds a local executable without installing anything globally. Place it on PATH only if you deliberately want to use it. The published v0.1.1 wheel is unchanged and is not the native release. The old Python source exists solely as a differential test oracle in `tests/oracle/`.

## Quick start

Use your own compiler-generated header and matching library. For the runnable example below, use the examples from this release checkout:

```sh
project="$PWD"
bridge="$project/build/bloodbridge"
work=$(mktemp -d)
cp "$project"/examples/bytes/*.blood "$work/"
cd "$work"
blood build bridge --release --emit cdylib --emit-header bridge.h -o libbridge.so

"$bridge" \
  --header bridge.h --library libbridge.so \
  --function bridge_count --function bridge_add --function bridge_div \
  --out blood_component --go-module example.local/native/component
```

The actual example has an exported function taking a read-only Blood byte slice and counting occurrences of one byte. The generated bindings use both the pointer and length, so embedded zero bytes are supported.

### Python

```python
from blood_component import bridge_count, bridge_add, bridge_div, BloodError

assert bridge_count(b"a\x00aba", ord("a")) == 3
assert bridge_add(7, 5) == 12
try:
    bridge_div(5, 0)
except BloodError as exc:
    print(exc)
```

Run from the parent of `blood_component` or copy the full generated package into your existing application's import path. The native libraries are resolved next to the Python package. Do not rename or discard individual generated parts.

### Go

Create a separate consumer next to the generated package:

```sh
mkdir consumer && cd consumer
go mod init example.local/consumer
go mod edit -require=example.local/native/component@v0.0.0
go mod edit -replace=example.local/native/component=../blood_component
```

Save this as `main.go`:

```go
package main

import (
    "fmt"
    native "example.local/native/component"
)

func main() {
    n, err := native.BridgeCount([]byte("a\x00aba"), 'a')
    if err != nil {
        panic(err)
    }
    fmt.Println(n) // 3
}
```

`GOPROXY=off GOSUMDB=off GOTOOLCHAIN=local CGO_ENABLED=1 go run .`

The module builds against the local generated shared shim, using a build-time package-directory RUNPATH. Rebuild on the destination before redistributing a Go consumer. Packaging a relocatable Go executable is outside the supported scope.

## Native trust boundary

- **FFI:** The example package exports explicitly selected Blood functions through the compiler's C ABI. The generated shim calls the matching native library; Python uses ctypes and Go uses cgo. This native boundary is the purpose of BloodBridge, not an isolated or audited execution environment.
- **Compiler execution:** The generator invokes the operator-selected C compiler (`--cc`, default `cc`) directly with a structured argument vector, not a shell command. Build flags are fixed and the linked library's basename is constrained to `lib[A-Za-z0-9_]+.so`. Use only a trusted compiler, PATH, environment, header and matching library; a header is still C input to the compiler. The child has a 60-second timeout.
- **SHA-256:** Blood's unaudited `std.crypto.Sha256` produces the header, library and generated shim fingerprints in `bloodbridge.json` for reproducibility. These hashes do not authenticate artifacts, protect secrets, or establish that an input library is safe. Verify downloaded release artifacts using an independently trusted SHA-256 implementation before executing them.

## What is supported?

| Blood C ABI shape | Python | Go |
|---|---|---|
| Signed/unsigned 8/16/32/64-bit scalar arguments and results | checked `int` | exact-width integer |
| Read-only `[u8]`, compiler-emitted const pointer + size | immutable `bytes` copy | `[]byte` copied to C memory |
| No-argument scalar functions | yes | yes |
| Native trap status | `BloodError` | returned `error` |

Explicitly unsupported: floats, bools, structs, C strings, mutable buffers, pointer returns, callbacks, varargs, generic and arbitrary C declarations, multiple independent Blood libraries in one process, macOS/Windows/WASM, Node, distribution of generated native bindings as wheels or binaries. Unsupported selected signatures fail generation rather than being guessed. One generated package per process for this release.

See [ABI and limitations](https://github.com/WumboLabs/bloodbridge/blob/v0.1.1/docs/ABI.md) for assumptions and trust boundaries.

## Real qualification

```sh
work=$(mktemp -d)
CC=clang tests/qualify.sh /absolute/path/to/trusted/blood "$work"
```

This is the actual test entry point. It compiles 13 Blood exports, generates the wrappers, relocates the generated package, then runs independent C, Python and Go consumers. It tests empty and binary inputs, integer boundaries, multiple byte slices, native trap reporting and post-trap recovery, concurrent consumers and missing-symbol/no-overwrite behavior. The suite installs nothing. The test was executed in isolated offline workspaces, not on production applications.

Read [native generator qualification](docs/NATIVE-PORT.md) and the historical [v0.1.1 qualification](docs/QUALIFICATION.md). These are correctness and portability observations on the stated systems, not speed measurements or a promise of universal ABI compatibility.

## Project status

See the [upstream Blood FFI guide](https://github.com/anomalyco/blood/blob/dev/docs/guide/ffi.md) and [Blood](https://github.com/anomalyco/blood). Blood is pre-alpha and can change between releases. BloodBridge is independent and not affiliated with Anomaly. Recompile and retest when changing the compiler or ABI.

License: MIT (see LICENSE). Blood's own compiler and dependencies remain under their own licenses.

Development, test preparation and documentation were AI-assisted; the reported tests were executed against actual local Blood shared libraries.
