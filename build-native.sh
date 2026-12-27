#!/bin/sh
set -eu
if [ "$#" -ne 2 ]; then
    echo "Usage: build-native.sh /trusted/blood /new/path/to/bloodbridge" >&2
    exit 2
fi
blood=$(realpath "$1")
target=$(realpath -ms "$2")
repo=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
test -x "$blood" && test -d "$(dirname -- "$target")"
test ! -e "$target" && test ! -L "$target"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT HUP INT TERM
cp "$repo"/native/*.blood "$work/"
cd "$work"
export BLOOD_TOOLCHAIN=local
"$blood" build nativebridge.main --release -o bloodbridge
# No install to PATH and do not overwrite an existing file.
(set -C; cat bloodbridge > "$target")
chmod 755 "$target"
