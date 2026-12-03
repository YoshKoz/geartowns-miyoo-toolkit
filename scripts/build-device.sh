#!/usr/bin/env bash
# Build the libretro core for Miyoo Mini Plus (Cortex-A7, hard float) and strip it.
# Run inside WSL. Override paths with env vars.
set -euo pipefail

GEARTOWNS_DIR="${GEARTOWNS_DIR:-/mnt/c/Development/Miyoo/repos/Geartowns}"
OUT_DIR="${OUT_DIR:-/mnt/c/Development/Miyoo/dist}"
TOOLCHAIN="${TOOLCHAIN:-/opt/miyoomini-toolchain/bin/arm-linux-gnueabihf-}"

cd "$GEARTOWNS_DIR/platforms/libretro"

# host and device builds share object files, so always clean when switching platform
make platform=miyoomini clean
make platform=miyoomini -j"$(nproc)"

mkdir -p "$OUT_DIR"
"${TOOLCHAIN}strip" -o "$OUT_DIR/geartowns_libretro.so" geartowns_libretro.so
ls -l "$OUT_DIR/geartowns_libretro.so"
echo "copy it to <SD>/RetroArch/.retroarch/cores/geartowns_libretro.so"
