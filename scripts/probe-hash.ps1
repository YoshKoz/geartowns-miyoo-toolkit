param(
  [string]$Core = "C:\Development\Miyoo\repos\Geartowns\platforms\libretro\geartowns_libretro.dll",
  [string]$Content = "C:\Development\Miyoo\media\games\Wizardry-V - Heart of the Maelstrom (Japan)\wiz-userdisk.m3u",
  [string]$Log = "C:\Development\Miyoo\logs\probe-hash.log"
)
. "C:\Development\Miyoo\scripts\win-capture-lib.ps1"
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class KP {
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern uint MapVirtualKey(uint code, uint mapType);
}
"@
$Tess = "C:\Program Files\Tesseract-OCR\tesseract.exe"
function Grab([string]$tag) { $o = "C:\Development\Miyoo\logs\probe-" + $tag + ".png"; Capture-Window -Out $o | Out-Null; return $o }
function Ocr([string]$png) { if (-not (Test-Path $png)) { return "" }; return ((& $Tess $png stdout --psm 6 --tessdata-dir C:\Development\Miyoo\tessdata -l eng 2>$null) -join " ") }
function Post-Key([IntPtr]$h, [int]$vk, [bool]$down) {
  $sc = [KP]::MapVirtualKey([uint32]$vk, 0)
  $lp = if ($down) { [IntPtr](1 -bor ($sc -shl 16)) } else { [IntPtr](0xC0000001 -bor ($sc -shl 16)) }
  $msg = if ($down) { 0x100 } else { 0x101 }
  $null = [KP]::PostMessage($h, $msg, [IntPtr]$vk, $lp)
  Start-Sleep -Milliseconds 150
}
function Tap([IntPtr]$h, [int]$vk) { Post-Key $h $vk $true; Post-Key $h $vk $false; Start-Sleep -Milliseconds 250 }
function TypeHash([IntPtr]$h) {
  Post-Key $h 0x10 $true
  Start-Sleep -Milliseconds 250
  Tap $h 0x33
  Post-Key $h 0x10 $false
  Start-Sleep -Milliseconds 400
}
Get-Process retroarch -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 2
$p = Start-Process -PassThru "C:\Tools\RetroArch-Win64\retroarch.exe" -ArgumentList "-L", ('"' + $Core + '"'), ('"' + $Content + '"'), "--verbose", "--log-file", ('"' + $Log + '"')
"launched $($p.Id)"
while (-not (Select-String -Path $Log -Pattern "Machine: FM Towns" -Quiet -ErrorAction SilentlyContinue)) { Start-Sleep -Seconds 2 }
$u = New-Object System.Net.Sockets.UdpClient
$b = [Text.Encoding]::ASCII.GetBytes("GAME_FOCUS_TOGGLE")
$u.Send($b, $b.Length, "127.0.0.1", 55355) | Out-Null
$u.Close()
$ready = $false
for ($i = 0; $i -lt 14; $i++) { $t = Ocr (Grab "poll"); if ($t -match "TAVERN|CASTLE|GILGAMESH") { $ready = $true; break }; Start-Sleep -Seconds 10 }
"tavern: $ready"
$h = (Get-Process retroarch | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1).MainWindowHandle
"--- stage 1: tavern ---"
Ocr (Grab "s1-tavern")
"--- stage 2: press A (add character) ---"
Tap $h 0x41
Start-Sleep -Seconds 3
Ocr (Grab "s2-add")
"--- stage 3: type SHIFT+3 ---"
TypeHash $h
Start-Sleep -Seconds 2
Ocr (Grab "s3-hash")
"--- stage 4: type digits 1-3 plainly then SHIFT+3 again ---"
Tap $h 0x31; Tap $h 0x32; Tap $h 0x33
TypeHash $h
Start-Sleep -Seconds 2
Ocr (Grab "s4-more")
Stop-Process -Id $p.Id -Force
"probe done; screens in logs\probe-s*.png"