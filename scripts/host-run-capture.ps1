param([string]$Core, [string]$Content, [string]$Log, [string]$Tag = "cap", [string]$At = "45,80,115")
. "C:\Development\Miyoo\scripts\win-capture-lib.ps1"
$points = $At.Split(",") | ForEach-Object { [int]$_ }
$p = Start-Process -PassThru 'C:\Tools\RetroArch-Win64\retroarch.exe' -ArgumentList '-L', ('"' + $Core + '"'), ('"' + $Content + '"'), '--verbose', '--log-file', ('"' + $Log + '"')
$start = Get-Date
foreach ($t in $points) {
  $wait = $t - ((Get-Date) - $start).TotalSeconds
  if ($wait -gt 0) { Start-Sleep -Seconds ([int]$wait) }
  $out = "C:\Development\Miyoo\logs\" + $Tag + "-" + $t + "s.png"
  Capture-Window -Out $out | Out-Null
  "captured $out"
}
if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force }
'run done'
