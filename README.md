# Geartowns on Miyoo Mini Plus — port notes & test toolkit

Everything learned while getting the **Geartowns** FM Towns libretro core running on a
**Miyoo Mini Plus** (OnionOS), plus the small automation I used because device round-trips are
slow and ADB/SSH was not reachable.

No game data, BIOS files or ROM images are included. Bring your own dumps.

---

## Current status

| # | Game | Host boot | Device | Notes |
|---|------|-----------|--------|-------|
| 0 | Morita Shougi II (Japan) | yes | **yes** | mouse game, D-Pad-as-mouse works |
| 1 | Wizardry V - Heart of the Maelstrom (Japan) | yes | staged | **solved**: needs the shipped user disk, see below |
| 2 | Vain Dream II (Japan) | yes | staged | floppy-boot title, needs the System Disk image |
| 3+ | 931 more Redump dumps | — | — | queued one at a time |

Tested on a single unit: Miyoo Mini Plus, OnionOS, RetroArch (dingux/armv7 hard-float).

---

## The three findings that actually mattered

### 1. `.m3u` playlists are invisible in the FM Towns menu

`Emu/FMTOWNS/config.json` ships

```json
"extlist": "cue|chd|miyoocmd"
```

so any floppy-boot game that needs a playlist (cue + disk image) cannot be launched from the
menu at all — you only see the `.cue`, and the game then sits forever on
*"insert the floppy disk"*. Fix:

```json
"extlist": "cue|chd|m3u|miyoocmd"
```

### 2. PC Escape does not reach the FM Towns

In `platforms/libretro/libretro.cpp`, `key_from_retro_key()` maps

```
RETROK_ESCAPE    -> GT_KEY_BREAK     // wrong for a desktop keyboard
RETROK_BACKQUOTE -> GT_KEY_ESCAPE
```

Worse, RetroArch itself ships `input_exit_emulator = "escape"`, so pressing Esc **quits
RetroArch** instead of reaching the core. Two fixes, both in `patches/`:

* core: `RETROK_ESCAPE -> GT_KEY_ESCAPE` (`patches/geartowns-esc-key.patch`)
* frontend: `input_exit_emulator = "f4"` (or any other key)

Note the core's keyboard model is correct otherwise: it emits JIS keyboard *messages*
(`key + flags`), so shifted characters such as `#` are produced by the guest BIOS.
Verified with the tooling here that `keycode 304 -> GT_KEY_SHIFT (0x53)` reaches the core.

### 3. "Floppy required" titles need the right disk, not a blank one

The core's game database flags titles `GT_GAMEDB_FLOPPY_REQUIRED`. A freshly formatted 2HD
disk (`FloppyImage::CreateBlank(FLOPPY_BLANK_2HD_1232, true)`) is **not** accepted by
Wizardry V: the game prints

```
デュプリケイトディスクを作らないとこのゲームを遊べません
 W)デュプリケイトディスクを作る   S)ゲームを始める
```

(*"you cannot play this game without making a duplicate disk"*), then demands
*"place scenario diskette A in drive 0, then press ENTER"* forever. What works is the
**user disk that ships with the game**: dump it next to the cue and load both:

```
Wizardry-V - Heart of the Maelstrom (Japan).cue
Wizardry-V (UserDisk).d88
```

Redump's 2025 set does **not** contain that file; a dump that does is
`archive.org/details/fmtownscdcollection` →
`Wizardry V ... (Jp)[+UserDisk].zip`.

---

## What's in this repo

```
scripts/        host-side harness (launch, capture, OCR, key injection, test suite, disk tools)
patches/        the one-line core fix, as a patch against upstream Geartowns
docs/           runbook, findings, known issues, compatibility table
data/queue.csv  the 934-title Redump work queue with per-game status
```

**Start with [`docs/KNOWN-ISSUES.md`](docs/KNOWN-ISSUES.md)** if you want to know what is still broken (short version: no pad-to-keyboard bridge, so Shift and ESC cannot be typed on the handheld).

### Host harness

| script | purpose |
|---|---|
| `host-launch.ps1` | launch RetroArch with a core + content, detached |
| `host-run-capture.ps1` | launch, capture the window at given seconds, kill |
| `win-capture-lib.ps1` | restore + raise a window and grab it (RetroArch's own screenshot is black for this core) |
| `ra-netcmd.ps1` | send RetroArch network commands (`GAME_FOCUS_TOGGLE`, `SCREENSHOT`, ...) |
| `inject-keys.ps1` | inject keystrokes with `PostMessage` — works even unfocused, unlike `SendKeys` |
| `input-suite.ps1` | automated end-to-end test: boot → OCR → inject → assert |
| `probe-hash.ps1` | exploratory driver: walk the game and OCR each screen |
| `ascii-art.ps1`, `png-stats.ps1` | when OCR fails (bitmap text), inspect a frame numerically |
| `bin2iso.py` | strip 2352→2048 to open a Mode1/2352 track with 7-Zip |
| `patch_autoexec3.py`, `make_patched_cue.py` | patch a CD's AUTOEXEC.BAT on a copy (same byte count) |
| `mkblank.cpp`, `build-mkblank.sh` | build a blank formatted 2HD floppy in the core's container format |
| `ia-search.ps1`, `ia-files.ps1` | archive.org metadata queries |
| `build-core-win.sh` | MSYS2/UCRT64 host build |
| `build-device.sh` | WSL miyoomini build + strip |

Typical loop (one game at a time):

```powershell
# 1. host check: does it boot at all?
pwsh -File scripts/host-run-capture.ps1 -Core <core.dll> -Content <game.m3u> -Log logs\g.log -Tag g -At "60,90,120"
# 2. read the frames
& "C:\Program Files\Tesseract-OCR\tesseract.exe" logs\g-90s.png stdout --psm 6

# 3. automated input/regression pass
pwsh -File scripts/input-suite.ps1
```

### Environment variables / paths

Scripts default to `C:\Development\Miyoo\...` and `C:\Tools\RetroArch-Win64`. All paths are
parameters or one-line constants at the top — change them for your machine.

### Traps that cost me hours

* `pause_nonactive = "true"` (RetroArch default) freezes the emulator the moment the window
  loses focus. Unattended runs *must* set it to `false`, otherwise you measure a paused VM and
  screenshot black frames.
* RetroArch's `SCREENSHOT` command returns a solid black PNG for this core; capture the OS
  window instead.
* Keyboard input only reaches the core with **Game Focus on** (default toggle: Scroll Lock).
* `input_exit_emulator = "escape"` closes RetroArch when you are trying to send Esc to the game.
* Never judge "stutter" from a machine that never reached gameplay — see the Wizardry V story.

---

## Building the core

Host (Windows, MSYS2 UCRT64 — static is required):

```bash
make -C platforms/libretro platform=win -j16 CXX='g++ -static' CC='gcc -static'
```

Miyoo Mini Plus (WSL + miyoomini toolchain in `/opt/miyoomini-toolchain`):

```bash
cd platforms/libretro
make platform=miyoomini clean && make platform=miyoomini -j16
/opt/miyoomini-toolchain/bin/arm-linux-gnueabihf-strip -o geartowns_libretro.so geartowns_libretro.so
```

Host and device builds **share object files**: always `clean` when switching platform.

Device layout used:

```
E:\RetroArch\.retroarch\cores\geartowns_libretro.so
E:\Roms\FMTOWNS\<Game Name>\           (cue + tracks + .m3u + disk images)
E:\Saves\CurrentProfile\config\Geartowns\Geartowns.opt
E:\Saves\geartowns-device.log           (launcher stdout/stderr)
```

---

## Credits & license

* **Geartowns** — Ignacio Sanchez (drhelius), GPLv3 — <https://github.com/drhelius/Geartowns>
* **Tsugaru** — CaptainYS, the emulator this work was compared against
* The patch in `patches/` is GPLv3 (it is a derivative of Geartowns source).
* Everything else here (scripts, docs) is MIT — see `LICENSE`.

No ROMs, no BIOS, no game images. FM Towns system ROMs and game dumps must come from your own
hardware or your own legally obtained copies.
