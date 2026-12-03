param([string]$Core, [string]$Content, [string]$Log, [string]$Tag = "play", [string]$At = "30,55,80", [string]$Keys = "", [string]$Net = "")
. "C:\Development\Miyoo\scripts\win-capture-lib.ps1"
Add-Type -AssemblyName System.Windows.Forms
$points = $At.Split(",") | ForEach-Object { [int]$_ }
$keyPoints = @{}
if ($Keys) { foreach ($k in $Keys.Split(";")) { $pair = $k.Split(":"); $keyPoints[[int]$pair[0]] = $pair[1] } }
$netPoints = @{}
if ($Net) { foreach ($n in $Net.Split(";")) { $pair = $n.Split(":"); $netPoints[[int]$pair[0]] = $pair[1] } }
$p = Start-Process -PassThru 'C:\Tools\RetroArch-Win64\retroarch.exe' -ArgumentList '-L', ('"' + $Core + '"'), ('"' + $Content + '"'), '--verbose', '--log-file', ('"' + $Log + '"')
$start = Get-Date
$sent = @{}
$udp = New-Object System.Net.Sockets.UdpClient
foreach ($t in ($points | Sort-Object)) {
  $wait = $t - ((Get-Date) - $start).TotalSeconds
  if ($wait -gt 0) { Start-Sleep -Seconds ([int]$wait) }
  foreach ($n in $netPoints.Keys) {
    if ($n -le $t -and -not $sent.ContainsKey("n$n")) {
      $b = [Text.Encoding]::ASCII.GetBytes($netPoints[$n])
      $udp.Send($b, $b.Length, "127.0.0.1", 55355) | Out-Null
      $sent["n$n"] = $true
      "netcmd at $n s: $($netPoints[$n])"
    }
  }
  foreach ($k in $keyPoints.Keys) {
    if ($k -le $t -and -not $sent.ContainsKey("k$k")) {
      $ws = New-Object -ComObject WScript.Shell; $ws.AppActivate($p.Id) | Out-Null; Start-Sleep -Milliseconds 500; try { [System.Windows.Forms.SendKeys]::SendWait($keyPoints[$k]) } catch { "key error: $($_.Exception.Message)" }
      $sent["k$k"] = $true
      "key at $k s"
    }
  }
  $out = "C:\Development\Miyoo\logs\" + $Tag + "-" + $t + "s.png"
  Capture-Window -Out $out | Out-Null
  "captured $t s"
}
$udp.Close()
if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force }
'run done'
