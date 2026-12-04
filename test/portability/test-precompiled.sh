#!/bin/sh
# shellcheck disable=SC1007

# Build rsmc release, then run this script inside a container to check if binary will work on a different system
# e.g. build release on Ubuntu and pass this script to an Alpine container
# make sure container has all tools (cmake 3.29+, clang, lld, ninja etc)

set -eu
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PROJECT_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/../.." && pwd)
TEMP_DIR="$(mktemp -d)"

cleanup(){
    rm -rf "${TEMP_DIR:?}/"
}

trap cleanup EXIT INT TERM

cp -Rp "$PROJECT_ROOT"/. "${TEMP_DIR:?}/"
CDPATH= cd -- "${TEMP_DIR:?}/" || exit 1

mkdir -p dist
mv "${TEMP_DIR:?}/"build/release/librsmc.so* "${TEMP_DIR:?}/"dist/

rm -rf "${TEMP_DIR:?}/"build
cmake --workflow --preset build-release

rm "${TEMP_DIR:?}/"build/release/librsmc.so*
mv "${TEMP_DIR:?}/"dist/librsmc.so* "${TEMP_DIR:?}/"build/release/

ctest --preset release
