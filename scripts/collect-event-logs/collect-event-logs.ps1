# Collect System event log (last 300) and relevant providers
$dir = Join-Path $env:USERPROFILE "eventlogs"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
wevtutil qe System /f:text /c:300 > (Join-Path $dir "System-last300.txt")
wevtutil qe System /q:"*[System[Provider[@Name='nvlddmkm']]]" /f:text /c:50 > (Join-Path $dir "nvlddmkm.txt")
wevtutil qe System /q:"*[System[Provider[@Name='Display']]]" /f:text /c:50 > (Join-Path $dir "Display.txt")
Write-Host "Saved to $dir"
