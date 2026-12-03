# Per-game runbook

The loop I use for every title. One game at a time; SD transfers are the slow part, so the host
does as much work as possible first.

## Facts (corrected after real runs)

* Host core build (MSYS2 UCRT64): `make -C platforms/libretro platform=win -j16 CXX='g++ -static' CC='gcc -static'`
  — static matters, RetroArch's bundled libwinpthread lacks `*64` symbols.
  Invoke MSYS2 as:
  `& C:\msys64\usr\bin\env.exe MSYSTEM=UCRT64 CHERE_INVOKING=1 C:\msys64\usr\bin\bash.exe -l '<cmd>'`
* Device core build (WSL): `make platform=miyoomini clean && make platform=miyoomini -j16`, then
  strip with `/opt/miyoomini-toolchain/bin/arm-linux-gnueabihf-strip`.
  Host and device builds share object files — **always clean when switching platform**.
* Device paths:
  * core: `E:/RetroArch/.retroarch/cores/geartowns_libretro.so` (+ `.info`)
  * games: `E:/Roms/FMTOWNS/<Game Name>/`
  * core options: `E:/Saves/CurrentProfile/config/Geartowns/Geartowns.opt`
  * device log: `E:/Saves/geartowns-device.log`
  * menu: `E:/Emu/FMTOWNS/config.json` — `extlist` must contain `m3u`
* Host rig: `pause_nonactive = "false"`, `input_exit_emulator = "f4"`,
  `network_cmd_enable = "true"` (for `GAME_FOCUS_TOGGLE`).
* BIOS: FM Towns Model 1/2 ROMs in `<core system dir>/geartowns` on host and `E:/BIOS/geartowns` on device.

## Steps per game

1. **Pick** the next `pending` row from `data/queue.csv` (lowest `n`).
2. **Fetch**: `aria2c` the zip, verify md5, extract into `media/games/<Game Name>/`, keep cue/bin
   names unchanged.
3. **Classify** from the cue: number of tracks (CD-DA heavy?), and check the core's game database
   for `FLOPPY_REQUIRED` / `FLOPPY_BOOT` / `HDD` flags.
4. **Floppy titles**: find the shipped disk (archive.org `*-system-disk`, or a dump with
   `[+UserDisk]`), then build an `.m3u` = cue first, disk image second.
5. **Host test** (60–120 s) with `scripts/host-run-capture.ps1`; OCR the frames with Tesseract.
   Judge only what the OCR/text shows — screenshots alone lie (black frames).
6. **Automated input pass**: `scripts/input-suite.ps1` (boot → OCR → inject → assert).
7. **Stage** to SD: game folder, `.m3u`, and any disk image; verify sizes; eject the volume
   properly (`(New-Object -ComObject Shell.Application).Namespace(17).ParseName('E:\').InvokeVerb('Eject')`).
8. **Device test**: launch the `.m3u` (not the `.cue`), report what happens, then read
   `E:/Saves/geartowns-device.log`.
9. **Record**: `data/queue.csv` status + `docs/COMPATIBILITY.md` row + notes.
10. **Clean up**: unless the user keeps it, delete the game from `E:/Roms/FMTOWNS`; after both tests
    delete the host zip/extracted folder (md5 + URL allow re-download).

## Queue status values

`pending`, `downloading`, `host-ok`, `host-fail`, `on-sd`, `device-ok`, `device-fail`,
`skipped`.

## Rules that saved time

* Max 3 attempts per step, then record the failure and move on.
* Research budget: at most ~10 read/grep calls on a problem, then write the hypothesis down and
  test it with one command.
* Never write your own parsers for binaries; use `7z`, `readelf`, `objdump`, `strings`.
* Core source changes only when the failure is clearly a core bug — keep them one line and
  rebuild both platforms.
* Never trust "stutter" from a run that never reached gameplay.
