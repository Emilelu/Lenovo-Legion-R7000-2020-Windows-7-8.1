# Collect PnP hardware IDs / error codes on Windows 7/8.1/10
$out = Join-Path $env:USERPROFILE "hardware-ids.csv"
Get-WmiObject Win32_PnPEntity |
  Where-Object { $_.PNPDeviceID -match '^(PCI|USB|HDAUDIO|ACPI)\\' } |
  Select-Object Name, PNPDeviceID, Status, ConfigManagerErrorCode, Service, Manufacturer |
  Sort-Object PNPDeviceID |
  Export-Csv -Path $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved: $out"
