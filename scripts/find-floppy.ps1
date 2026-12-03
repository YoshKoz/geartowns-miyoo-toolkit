param([string]$Title = 'Wizardry V', [int]$Rows = 40)
$q = 'https://archive.org/advancedsearch.php?q=' + [uri]::EscapeDataString('title:(' + $Title + ') AND mediatype:(software OR data)') + '&fl[]=identifier&fl[]=title&fl[]=item_size&fl[]=downloads&rows=' + $Rows + '&output=json'
$r = Invoke-RestMethod $q -TimeoutSec 60
$r.response.docs | Select-Object identifier,title,item_size | Format-Table -AutoSize | Out-String -Width 200
