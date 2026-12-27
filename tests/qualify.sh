#!/bin/sh
set -eu
if [ "$#" -ne 2 ]; then
    printf 'Usage: tests/qualify.sh /trusted/extracted/blood /new/existing/empty/workdir\n' >&2
    exit 2
fi
blood=$(realpath "$1")
work=$(realpath "$2")
repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
[ -x "$blood" ] && [ -d "$work" ] || exit 2
[ -z "$(ls -A "$work")" ] || { echo "Use a fresh empty work directory." >&2; exit 2; }
cc=${CC:-cc}
export BLOOD_TOOLCHAIN=local GOPROXY=off GOSUMDB=off GOTOOLCHAIN=local
export CGO_ENABLED=1 CC="$cc"
export GOCACHE=${GOCACHE:-"$work/gocache"} GOPATH=${GOPATH:-"$work/gopath"}
go=${BLOODBRIDGE_GO:-go}
bridge() {
    if [ -n "${BLOODBRIDGE_CLI:-}" ]; then
        "$BLOODBRIDGE_CLI" "$@"
    else
        "$work/bloodbridge-native" "$@"
    fi
}
cd "$repo"
PYTHONPATH="$repo/tests/oracle" python3 -B -m unittest discover -s tests -v
sh "$repo/tests/verify-core.sh" "$blood"
if [ -z "${BLOODBRIDGE_CLI:-}" ]; then
    sh "$repo/build-native.sh" "$blood" "$work/bloodbridge-native"
fi
cp examples/bytes/*.blood "$work"
cd "$work"
"$blood" --version
"$blood" build bridge --release --emit cdylib --emit-header bridge.h -o libbridge.so
set -- --function bridge_add --function bridge_count --function bridge_div --function bridge_equal --function bridge_value
for t in i8 u8 i16 u16 i32 u32 i64 u64; do set -- "$@" --function "bridge_echo_$t"; done
bridge --header bridge.h --library libbridge.so "$@" --out generated --cc "$cc" --go-module example.local/native/component
mkdir exported consumer
mv generated exported/blood_component
module="$work/exported/blood_component"
cd consumer
"$cc" -Wall -Wextra -Werror -I"$module" "$repo/tests/c_consumer.c" -L"$module" "-Wl,-rpath,$module" -lbloodbridge_shim -o c_consumer
./c_consumer
PYTHONPATH="$work/exported" python3 -B "$repo/tests/python_consumer.py"
cp "$repo/tests/go_consumer.go" main.go
printf 'module local.consumer\n\ngo 1.23\n\nrequire example.local/native/component v0.0.0\nreplace example.local/native/component => ../exported/blood_component\n' > go.mod
"$go" version
"$go" run .
# A declaration not backed by the selected library must not deliver output.
cd "$work"
cp bridge.h incompatible.h
sed -i '/extern int32_t blood_thread_enter/i extern uint64_t bridge_missing(void);' incompatible.h
if bridge --header incompatible.h --library libbridge.so --function bridge_missing --out bad --cc "$cc"; then
    echo "Unexpected unmatched-symbol success." >&2; exit 1
fi
test ! -e bad
# Existing output must remain unchanged.
before=$(sha256sum "$module/bloodbridge.json")
if bridge --header bridge.h --library libbridge.so --function bridge_add --out "$module" --cc "$cc"; then
    echo "Unexpected overwrite." >&2; exit 1
fi
test "$(sha256sum "$module/bloodbridge.json")" = "$before"
echo "Native ABI coverage, downstream C/Python/Go, unsupported symbol and no-overwrite behavior PASS."
native_cli=${BLOODBRIDGE_CLI:-"$work/bloodbridge-native"}
python3 -B "$repo/tests/verify-package.py" "$work" "$native_cli" "$cc"
