param([string]$Path, [int]$W = 100)
Add-Type -AssemblyName System.Drawing
$img = [System.Drawing.Bitmap]::FromFile($Path)
$h = [int]($img.Height * $W / $img.Width / 2)
$chars = " .:-=+*#%@"
for ($y = 0; $y -lt $h; $y++) {
  $line = ""
  for ($x = 0; $x -lt $W; $x++) {
    $px = $img.GetPixel([int]($x * $img.Width / $W), [int]($y * $img.Height / $h))
    $lum = ($px.R + $px.G + $px.B) / 3 / 255
    $line += $chars[[int]([math]::Min(9, $lum * 9))]
  }
  $line
}
$img.Dispose()
