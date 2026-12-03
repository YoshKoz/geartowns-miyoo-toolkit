#!/usr/bin/env bash
# Build mkblank: creates a blank, formatted 2HD FM Towns floppy in the Geartowns container format.
# Used for GT_GAMEDB_FLOPPY_REQUIRED titles that accept a user disk.
set -euo pipefail

GEARTOWNS_DIR="${GEARTOWNS_DIR:-/mnt/c/Development/Miyoo/repos/Geartowns}"
OUT="${1:-./mkblank}"

g++ -O1 -std=c++11 \
    -I "$GEARTOWNS_DIR/src" \
    -I "$GEARTOWNS_DIR/platforms/shared/dependencies/miniz" \
    "$(dirname "$0")/mkblank.cpp" \
    "$GEARTOWNS_DIR/src/drive/floppy_image.cpp" \
    "$GEARTOWNS_DIR/platforms/shared/dependencies/miniz/miniz.c" \
    -o "$OUT"

echo "built $OUT"
echo "usage: $OUT user-disk.img    # 2HD 1232KB, formatted, labelled USERDISK"
