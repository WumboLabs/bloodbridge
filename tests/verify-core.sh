#!/bin/sh
set -eu
[ "$#" = 1 ] || { echo "Usage: tests/verify-core.sh /trusted/blood" >&2; exit 2; }
blood=$(realpath "$1")
repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT HUP INT TERM
cp "$repo/native/package.blood" "$work/"
# Same implementation; expose only the test entry in a temporary package.
sed -e 's/pub fn main()/fn cli_main()/' -e 's/pub fn test_emit()/pub fn main()/' "$repo/native/main.blood" > "$work/main.blood"
cd "$work"
BLOOD_TOOLCHAIN=local "$blood" build nativebridge.main --release -o emitter
python3 -B "$repo/tests/verify_core.py" "$work/emitter"
