#!/bin/sh
# shellcheck disable=SC1007

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PROJECT_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/../.." && pwd)

if readelf -d "$PROJECT_ROOT/"build/release/librsmc.so | grep -q NEEDED
then
    echo 'Found dependency!'
    readelf -d "$PROJECT_ROOT/"build/release/librsmc.so
    exit 1
fi


for df in "$SCRIPT_DIR"/*.Dockerfile; do
    docker build -t rsmc-test -f "$df" "$(dirname -- "$df")"
    if ! docker run --rm -v "$PROJECT_ROOT:/workdir" rsmc-test sh "/workdir/test/portability/test-precompiled.sh"
    then
        echo "FAIL on $df"
        exit 1
    fi
done