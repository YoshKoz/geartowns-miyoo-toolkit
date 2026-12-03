param([string]$Core, [string]$Content, [string]$Log)
$p = Start-Process -FilePath 'C:\Tools\RetroArch-Win64\retroarch.exe' -WorkingDirectory 'C:\Tools\RetroArch-Win64' -PassThru -ArgumentList '-L', ('"' + $Core + '"'), ('"' + $Content + '"'), '--verbose', '--log-file', ('"' + $Log + '"')
"pid $($p.Id)"
Start-Sleep -Seconds 3
if ($p.HasExited) { "exited with $($p.ExitCode)" } else { "running" }
