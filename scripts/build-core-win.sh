#!/usr/bin/env bash
cd /c/Development/Miyoo/repos/Geartowns
make -C platforms/libretro platform=win -j16 CXX='g++ -static' CC='gcc -static' 2>&1 | grep -E "error:" | head -5
ls -l platforms/libretro/geartowns_libretro.dll
printf 'diag strings present: '
strings platforms/libretro/geartowns_libretro.dll | grep -c 'KEYS diag' || true
