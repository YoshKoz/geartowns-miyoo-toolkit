# Known issues

Open problems, in the order they block playability on a Miyoo Mini Plus.

## 1. No pad-to-keyboard bridge (biggest blocker)

FM Towns software expects a keyboard. On the handheld there is no keyboard at all, and the
Geartowns port only maps the controller to the **joypad** devices — there is no path from a
controller button to a keyboard scan code.

Consequences:

* No **Shift**, so characters that need it (e.g. `#`) cannot be typed at all.
* No **ESC** even after the `RETROK_ESCAPE -> GT_KEY_ESCAPE` fix: the device simply has no key
  to press. The Escape fix only helps on a desktop keyboard or an external/on-screen keyboard.
* Any game that asks for text entry (names, passwords, Wizardry's letter commands) can only be
  driven by letters that are reachable another way.

Ideas, untested:

* a core option that makes a controller button (L2 / R2 / Select) act as keyboard SHIFT while held;
* a minimal pad-driven "key board" overlay in the core (letters + ESC + SHIFT);
* RetroArch's on-screen keyboard, if the OnionOS build can open it in-game and it emits
  keyboard events to the core (worth verifying first, it is the cheapest option).

## 2. Escape on desktop (fixed here, not upstream)

Two separate bugs, see `docs/FINDINGS.md`:

* `input_exit_emulator = "escape"` in retroarch.cfg — Esc quits RetroArch;
* `RETROK_ESCAPE -> GT_KEY_BREAK` in `key_from_retro_key()` — Esc becomes BREAK, not ESC.

Patch: `patches/geartowns-esc-key.patch`. Still open upstream.

## 3. Playlists are invisible in OnionOS's FM Towns menu

`"extlist": "cue|chd|miyoocmd"` → add `m3u`. Without it, every floppy-boot game is unlaunchable
from the menu (you only get the `.cue`, and the game sits on "insert the floppy disk").

## 4. "Floppy required" titles need the shipped disk

A blank formatted 2HD image is rejected by Wizardry V; the game loops
`デュプリケイトディスクを作らないとこのゲームを遊べません` (*"you cannot play this game without
making a duplicate disk"*) and then waits forever on
*"place scenario diskette A in drive 0, then press ENTER"*.

Working: the user disk from a dump that ships it — `Wizardry V ... (Jp)[+UserDisk].zip`
(`archive.org/details/fmtownscdcollection`), loaded as the second line of an `.m3u`. The game
then boots straight to CASTLE / GILGAMESH'S TAVERN and runs at full speed.

Status: verified on a Windows host; staged for the device, not yet confirmed there.

## 5. Unverified performance concern

`miyoomini` is the only target built without `-DGT_ENABLE_CDROM_CUEBIN_READAHEAD`
(`platforms/libretro/Makefile`). Wizardry V is 18 tracks (1 data + 17 CD-DA). Nobody has shown
this causes stutter — do not "fix" it without an A/B on the device.
