# Compatibility

| # | Game | Host boot | Device | Input | Speed | Audio | Notes |
|---|------|-----------|--------|-------|-------|-------|-------|
| 0 | Morita Shougi II (Japan) | yes | yes | D-Pad mouse, unverified clicks | ok, 0 dropped frames | unknown | mouse game; D-Pad mouse override applied |
| 1 | Wizardry V - Heart of the Maelstrom (Japan) | yes | staged, not yet run | unknown | no stutter on host | n/a | needs the shipped `[UserDisk].d88`; blank 2HD disks are rejected. Reaches CASTLE / GILGAMESH'S TAVERN. |
| 2 | Vain Dream II (Japan) | yes | staged, not yet run | unknown | unknown | unknown | floppy-boot: `.m3u` = cue + System Disk image; menu only shows `.m3u` after the `extlist` fix |

Legend: *host boot* = reaches the game's own first screen on a Windows host with the same core
build; *device* = tested on the Miyoo Mini Plus.

See `docs/FINDINGS.md` for the two device-level blockers (m3u extension list, Escape mapping).
