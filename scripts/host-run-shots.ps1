param([string]$Core, [string]$Content, [string]$Log, [string]$At = "40,75,110,140")
$points = $At.Split(",") | ForEach-Object { [int]$_ }
$p = Start-Process -PassThru 'C:\Tools\RetroArch-Win64\retroarch.exe' -ArgumentList '-L', ('"' + $Core + '"'), ('"' + $Content + '"'), '--verbose', '--log-file', ('"' + $Log + '"')
$udp = New-Object System.Net.Sockets.UdpClient
$start = Get-Date
foreach ($t in $points) {
  $wait = $t - ((Get-Date) - $start).TotalSeconds
  if ($wait -gt 0) { Start-Sleep -Seconds ([int]$wait) }
  $b = [Text.Encoding]::ASCII.GetBytes('SCREENSHOT')
  $udp.Send($b, $b.Length, '127.0.0.1', 55355) | Out-Null
  "shot at $t s"
}
$udp.Close()
if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force }
'run done'
