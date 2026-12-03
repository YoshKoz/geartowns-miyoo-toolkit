param([string]$Query, [int]$Rows = 30)
$url = 'https://archive.org/advancedsearch.php?q=' + [uri]::EscapeDataString($Query) + '&fl[]=identifier&fl[]=title&fl[]=item_size&rows=' + $Rows + '&output=json'
$r = Invoke-RestMethod $url -TimeoutSec 60
"total: " + $r.response.numFound
$r.response.docs | Select-Object identifier,title,item_size | Format-Table -AutoSize | Out-String -Width 220
