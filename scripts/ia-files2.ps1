param([string]$Id)
$m = Invoke-RestMethod ("https://archive.org/metadata/" + $Id) -TimeoutSec 120
$m.files | Where-Object { $_.name -match "\.(rar|zip|7z|d88|d77|img)$" } | Select-Object name,@{n="MB";e={[math]::Round([int64]$_.size/1MB,1)}} | Format-Table -AutoSize | Out-String -Width 200
