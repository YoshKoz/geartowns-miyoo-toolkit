# Findings

Field notes from porting Geartowns (FM Towns libretro core) to a Miyoo Mini Plus and testing
FM Towns software one title at a time.

## Emulator / frontend

### Game Focus is mandatory for keyboard input
The core logs `Enable Game Focus (Scroll Lock) to type on the FM Towns keyboard`. Without
Game Focus, RetroArch swallows the keystrokes as hotkeys and the guest sees nothing.

### Escape is doubly broken on desktop
1. `input_exit_emulator = "escape"` in retroarch.cfg — Esc quits RetroArch.
2. `RETROK_ESCAPE -> GT_KEY_BREAK` in the core — even if it arrives, it is BREAK, not ESC.

Fix both: `patches/geartowns-esc-key.patch` and `input_exit_emulator = "f4"`.

### Shift is fine; the guest does the rest
`keyboard_event()` ignores RetroArch's `key_modifiers`; the core tracks Shift itself in
`Keyboard::PushEvent()` and ORs `0x04` into the JIS message flags. Verified end to end with
key injection: `keycode 304 -> key 83` (= `GT_KEY_SHIFT`), then `keycode 51` (`GT_KEY_3`)
while held. Shifting to `#` is then the guest BIOS's business, not the core's.

### `pause_nonactive` silently invalidates unattended testing
Default `true`: the emulator freezes when the window loses focus. Unfocused captures show
black frames and a "hang" that does not exist. Set it to `false` before any automated run.

### RetroArch's built-in screenshot is black for this core
Use `PrintWindow`/`CopyFromScreen` on the OS window (`scripts/win-capture-lib.ps1`), raise the
window to topmost first, and OCR the result. Tesseract's `jpn` model helps: many FM Towns
screens are Japanese bitmap text.

### `SendKeys` is useless for automation here
Windows foreground rules drop it. `PostMessage(WM_KEYDOWN/WM_KEYUP)` straight at the SDL window
works even when unfocused — that is what `scripts/inject-keys.ps1` does.

## OnionOS / Miyoo Mini Plus

### `.m3u` is not in the FM Towns extension list
`Emu/FMTOWNS/config.json` ships `"extlist": "cue|chd|miyoocmd"`, so playlists are invisible in
the menu. Floppy-boot games can then only be started as `.cue` and stall at
*"insert the floppy disk"*. Add `m3u`.

### The launcher log is not where you think
`Emu/FMTOWNS/launch.sh` redirects to `Saves/geartowns-device.log`. `.tmp_update/logs/` does not
contain core or RetroArch output.

### A card rebuild can delete your core
The launcher points at `RetroArch/.retroarch/cores/geartowns_libretro.so`; after an OnionOS
rebuild the file was simply gone and every launch failed. Check it exists before a device test.

### Floppy writes go to a working copy
The core persists floppy changes in `saves/<core>/<name>.<crc>.<core>.d77`, not into the source
image. Inspect that file when a game writes to its user disk.

## Software behaviour

### Floppy-required titles (`GT_GAMEDB_FLOPPY_REQUIRED`)
* Blank formatted 2HD disks are rejected by Wizardry V; it wants the disk that shipped with it.
* The FM Towns CD dump for Wizardry V circulates in two flavours: Redump's (no disk) and
  `[+UserDisk]` (with the `.d88`). Only the latter works.
* Load it with a playlist: cue first, disk image second — `disk_load()` inserts the first
  non-CD image into Floppy 1 automatically.

### CD-DA heavy discs
Wizardry V's disc is 18 tracks (1 data + 17 CD-DA). The miyoomini target is the only platform
built *without* `-DGT_ENABLE_CDROM_CUEBIN_READAHEAD` (`platforms/libretro/Makefile`, filter
`unix osx win`). Not proven to matter yet — worth an A/B before anyone "fixes" it blindly.

### Copy protection is not always copy protection
Half a day went into "bypassing" Wizardry V's duplicate-disk screen. The real answer was a
missing file in the dump. Check for shipped user disks before assuming DRM.
