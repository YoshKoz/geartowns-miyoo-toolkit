param(
  [string]$Core = "C:\Development\Miyoo\repos\Geartowns\platforms\libretro\geartowns_libretro.dll",
  [string]$Content = "C:\Development\Miyoo\media\games\Wizardry-V - Heart of the Maelstrom (Japan)\wiz-userdisk.m3u",
  [string]$Log = "C:\Development\Miyoo\logs\input-suite.log",
  [int]$BootTimeoutSec = 150
)
$ErrorActionPreference = "Continue"
. "C:\Development\Miyoo\scripts\win-capture-lib.ps1"
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class K {
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern uint MapVirtualKey(uint code, uint mapType);
}
"@
$Tess = "C:\Program Files\Tesseract-OCR\tesseract.exe"
$TessData = "C:\Development\Miyoo\tessdata"
function Get-RaWindow {
  $p = Get-Process -Name retroarch -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
  if ($p) { return $p.MainWindowHandle } else { return [IntPtr]::Zero }
}
function Post-Key([IntPtr]$h, [int]$vk, [bool]$down) {
  $sc = [K]::MapVirtualKey([uint32]$vk, 0)
  $lp = if ($down) { [IntPtr](1 -bor ($sc -shl 16)) } else { [IntPtr](0xC0000001 -bor ($sc -shl 16)) }
  $msg = if ($down) { 0x100 } else { 0x101 }
  $null = [K]::PostMessage($h, $msg, [IntPtr]$vk, $lp)
  Start-Sleep -Milliseconds 140
}
function Tap-Key([IntPtr]$h, [int]$vk) { Post-Key $h $vk $true; Post-Key $h $vk $false }
function Send-Net([string]$cmd) {
  $u = New-Object System.Net.Sockets.UdpClient
  $b = [Text.Encoding]::ASCII.GetBytes($cmd)
  $u.Send($b, $b.Length, "127.0.0.1", 55355) | Out-Null
  $u.Close()
  Start-Sleep -Milliseconds 400
}
function Grab([string]$tag) {
  $out = "C:\Development\Miyoo\logs\suite-" + $tag + ".png"
  Capture-Window -Out $out | Out-Null
  return $out
}
function Ocr([string]$png) {
  if (-not (Test-Path $png)) { return "" }
  return (& $Tess $png stdout --psm 6 --tessdata-dir $TessData -l eng 2>$null) -join " "
}
Get-Process retroarch -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 2
if (Test-Path $Log) { Remove-Item $Log -Force }
$p = Start-Process -PassThru "C:\Tools\RetroArch-Win64\retroarch.exe" -ArgumentList "-L", ('"' + $Core + '"'), ('"' + $Content + '"'), "--verbose", "--log-file", ('"' + $Log + '"')
"launched pid $($p.Id)"
$deadline = (Get-Date).AddSeconds($BootTimeoutSec)
while ((Get-Date) -lt $deadline) {
  if ((Test-Path $Log) -and (Select-String -Path $Log -Pattern "Machine: FM Towns" -Quiet -ErrorAction SilentlyContinue)) { break }
  Start-Sleep -Seconds 2
}
Send-Net "GAME_FOCUS_TOGGLE"
$ready = $false
for ($i = 0; $i -lt 12; $i++) {
  $probe = Grab "probe"
  $ptext = Ocr $probe
  if ($ptext -match "TAVERN|CASTLE|GILGAMESH") { $ready = $true; break }
  Start-Sleep -Seconds 10
}
"tavern detected: $ready"
Start-Sleep -Seconds 1
$h = Get-RaWindow
if ($h -eq [IntPtr]::Zero) { "no window"; exit 1 }
$results = @()
function Report($name, $ok, $detail) {
  $script:results += [pscustomobject]@{ Test = $name; Result = $(if ($ok) { "PASS" } else { "FAIL" }); Detail = $detail }
}

# T1: game reaches the castle/tavern screen
$img = Grab "t1-tavern"
$text = Ocr $img
$ok = $text -match "TAVERN|CASTLE|GILGAMESH"
Report "T1 game reaches castle/tavern" $ok ($text -replace "\s+", " ").Substring(0, [Math]::Min(80, ($text -replace "\s+", " ").Length))

# T2: key path end-to-end - A opens Add Character
$mark = (Get-Content $Log | Measure-Object -Line).Lines
Tap-Key $h 0x41
Start-Sleep -Seconds 3
$img2 = Grab "t2-addchar"
$text2 = Ocr $img2
$lines = Get-Content $Log | Select-Object -Skip $mark | Where-Object { $_ -match "KEYS diag" }
$changed = ($text2 -ne $text)
Report "T2 keystroke reaches the game (screen reacts to A)" ($changed -and ($lines.Count -gt 0)) ("core events: " + $lines.Count + "; screen changed: " + $changed)

# T3: SHIFT modifier reaches the core as GT_KEY_SHIFT (83)
$mark = (Get-Content $Log | Measure-Object -Line).Lines
Post-Key $h 0x10 $true
Start-Sleep -Milliseconds 200
Tap-Key $h 0x33
Post-Key $h 0x10 $false
Start-Sleep -Seconds 1
$lines = Get-Content $Log | Select-Object -Skip $mark | Where-Object { $_ -match "KEYS diag" }
$shiftSeen = ($lines | Where-Object { $_ -match "key 83 " }).Count -gt 0
$threeSeen = ($lines | Where-Object { $_ -match "keycode 51 " }).Count -gt 0
Report "T3 SHIFT reaches core as GT_KEY_SHIFT" $shiftSeen (($lines -join " | ") -replace ".*KEYS diag: ", "")
Report "T4 SHIFT+3 delivers the 3 key" $threeSeen (($lines | Where-Object { $_ -match "keycode 51 " }) -join " | ")

# T5: ESC reaches core and leaves the screen (back to previous)
$mark = (Get-Content $Log | Measure-Object -Line).Lines
Tap-Key $h 0x1B
Start-Sleep -Seconds 3
$img3 = Grab "t3-esc"
$text3 = Ocr $img3
$lines = Get-Content $Log | Select-Object -Skip $mark | Where-Object { $_ -match "KEYS diag" }
$escSeen = ($lines | Where-Object { $_ -match "keycode 27 " }).Count -gt 0
Report "T5 ESC reaches core" $escSeen (($lines -join " | ") -replace ".*KEYS diag: ", "")
Report "T6 ESC changes the game screen" ($text3 -ne $text2) ("after: " + ($text3 -replace "\s+", " ").Substring(0, [Math]::Min(80, ($text3 -replace "\s+", " ").Length)))

Stop-Process -Id $p.Id -Force
""
"================ REPORT ================"
$results | Format-Table -AutoSize | Out-String -Width 220
"screens: logs\suite-t1-tavern.png, logs\suite-t2-addchar.png, logs\suite-t3-esc.png"
"failures: " + ($results | Where-Object { $_.Result -eq "FAIL" }).Count