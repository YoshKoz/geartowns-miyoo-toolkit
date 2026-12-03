param([string]$Command = "GAME_FOCUS_TOGGLE", [int]$Port = 55355)
$u = New-Object System.Net.Sockets.UdpClient
$b = [Text.Encoding]::ASCII.GetBytes($Command)
$u.Send($b, $b.Length, "127.0.0.1", $Port) | Out-Null
$u.Close()
"sent $Command"
