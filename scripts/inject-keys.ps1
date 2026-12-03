param([string]$Keys = "G", [string]$Method = "postmessage", [string]$ProcName = "retroarch")
Add-Type -AssemblyName System.Windows.Forms
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Inj {
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern uint MapVirtualKey(uint code, uint mapType);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool attach);
  [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
}
"@
$p = Get-Process -Name $ProcName -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
if (-not $p) { "no retroarch window"; exit 1 }
$h = $p.MainWindowHandle
if ($Method -eq "sendinput") {
  $fg = [Inj]::GetForegroundWindow()
  $null = [Inj]::ShowWindow($h, 9)
  $t1 = [Inj]::GetCurrentThreadId()
  $pidFg = 0
  $t2 = [Inj]::GetWindowThreadProcessId($fg, [ref]$pidFg)
  [Inj]::AttachThreadInput($t1, $t2, $true) | Out-Null
  [Inj]::SetForegroundWindow($h) | Out-Null
  Start-Sleep -Milliseconds 300
  [Inj]::AttachThreadInput($t1, $t2, $false) | Out-Null
}
foreach ($k in $Keys.Split("+")) {
  $spec = $k.Split(":")
  $vk = [Convert]::ToInt32($spec[1], 16)
  $sc = [Inj]::MapVirtualKey([uint32]$vk, 0)
  if ($Method -eq "postmessage") {
    $down = [IntPtr](1 -bor ($sc -shl 16))
    $up = [IntPtr](0xC0000001 -bor ($sc -shl 16))
    $null = [Inj]::PostMessage($h, 0x100, [IntPtr]$vk, $down)
    Start-Sleep -Milliseconds 120
    $null = [Inj]::PostMessage($h, 0x101, [IntPtr]$vk, $up)
  } else {
    [System.Windows.Forms.SendKeys]::SendWait($spec[2])
  }
  Start-Sleep -Milliseconds 250
}
"injected: $Keys via $Method"