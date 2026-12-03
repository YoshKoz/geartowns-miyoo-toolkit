param([string]$Id, [string]$Filter = '')
$m = Invoke-RestMethod ('https://archive.org/metadata/' + $Id) -TimeoutSec 120
$files = $m.files | ForEach-Object { $_.name }
"files: " + $files.Count
$filtered = if ($Filter) { $files | Where-Object { $_ -match $Filter } } else { $files }
$filtered | Select-Object -First 60
