# Collect signed driver info
$out = Join-Path $env:USERPROFILE "driver-info.csv"
Get-WmiObject Win32_PnPSignedDriver |
  Select-Object DeviceName, DeviceID, DriverVersion, DriverProviderName, DriverDate, InfName, Signer |
  Sort-Object DeviceName |
  Export-Csv -Path $out -NoTypeInformation -Encoding UTF8
Write-Host "Saved: $out"
