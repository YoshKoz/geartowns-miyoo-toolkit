param([string]$Path)
Add-Type -AssemblyName System.Drawing
$img = [System.Drawing.Bitmap]::FromFile($Path)
"size: $($img.Width)x$($img.Height)"
$colors = @{}
for ($y = 0; $y -lt $img.Height; $y += 8) { for ($x = 0; $x -lt $img.Width; $x += 8) { $c = $img.GetPixel($x,$y).Name; $colors[$c] = 1 + $colors[$c] } }
"distinct(sampled): $($colors.Count)"
$colors.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 5 Name,Value | Format-Table -AutoSize | Out-String
$img.Dispose()
