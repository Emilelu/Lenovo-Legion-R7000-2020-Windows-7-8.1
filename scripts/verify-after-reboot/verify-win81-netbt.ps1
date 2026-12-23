# verify-win81-netbt.ps1 - Windows 8.1 x64 重启后验收：Wi-Fi (Netwtw10) 与蓝牙 (ibtusb) 是否加载
# 用法（管理员）： powershell -ExecutionPolicy Bypass -File verify-win81-netbt.ps1
$out = Join-Path $env:USERPROFILE 'verify-win81.txt'
if (Test-Path $out) { Remove-Item $out -Force }
function W([string]$s) { $s | Out-File -FilePath $out -Append -Encoding UTF8; Write-Host $s }
W ('=== time ' + (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))

W '--- driver files'
foreach ($f in @('ndis.sys','wdiwifi.sys','Wdf01000.sys','WdfLdr.sys','WppRecorder.sys','SleepStudyHelper.sys','Netwtw10.sys','ibtusb.sys')) {
  $p = Join-Path $env:WINDIR ('System32\drivers\' + $f)
  if (Test-Path $p) { W ('  ' + $f + '  ' + (Get-Item $p).VersionInfo.FileVersion + '  ' + (Get-Item $p).Length) } else { W ('  ' + $f + '  MISSING') }
}

W '--- PnP devices (Wi-Fi / Bluetooth)'
try {
  Get-WmiObject Win32_PnPEntity | Where-Object { $_.PNPDeviceID -match 'VEN_8086&DEV_2723|VID_8087&PID_0029' } | ForEach-Object {
    W ('  ' + $_.Name + ' | status=' + $_.Status + ' | err=' + $_.ConfigManagerErrorCode + ' | ' + $_.PNPDeviceID)
  }
} catch { W ('  ERR ' + $_.Exception.Message) }

W '--- signed driver provider (Netwtw10 / ibtusb / wdiwifi)'
try {
  Get-WmiObject Win32_PnPSignedDriver | Where-Object { $_.DeviceName -match 'Bluetooth|Wireless|Wi-Fi|AX200|WiMAX' -or $_.InfName -match 'netwtw|ibtusb|wdiwifi' } | ForEach-Object {
    W ('  ' + $_.DeviceName + ' | ' + $_.DriverVersion + ' | ' + $_.DriverProviderName + ' | ' + $_.InfName)
  }
} catch { W ('  ERR ' + $_.Exception.Message) }

W '--- services'
foreach ($n in @('wdiwifi','Wdf01000','ibtusb','BTHUSB','Netwtw10')) {
  $sv = Get-Service -Name $n -ErrorAction SilentlyContinue
  if ($sv) { W ('  ' + $n + ' status=' + $sv.Status) } else { W ('  ' + $n + ' (no service)') }
  $rd = 'HKLM:\SYSTEM\CurrentControlSet\Services\' + $n
  if (Test-Path $rd) { try { $v = Get-ItemProperty -Path $rd; W ('      ImagePath=' + $v.ImagePath + ' Start=' + $v.Start) } catch {} }
}

W '--- netsh wlan show drivers'
try { (netsh wlan show drivers 2>&1) | ForEach-Object { W ('  ' + $_.ToString()) } } catch { W '  netsh failed' }

W '--- System log (last 300) entries for Wdf01000 / ibtusb / Netwtw10 / wdiwifi / Kernel-PnP'
try {
  Get-WinEvent -FilterHashtable @{LogName='System'; StartTime=(Get-Date).AddDays(-1)} -MaxEvents 400 -ErrorAction Stop | Where-Object { $_.ProviderName -match 'Wdf01000|ibtusb|Netwtw10|wdiwifi|Kernel-PnP|Wdf' } | Select-Object -First 40 | ForEach-Object {
    W ('  ' + $_.TimeCreated.ToString('MM-dd HH:mm:ss') + ' ' + $_.ProviderName + ' ' + $_.Id + ' ' + (($_.Message -replace "`r`n",' ')))
  }
} catch { W ('  ERR ' + $_.Exception.Message) }

W '--- GPU (E-W81-OPT snapshot)'
try { $ig=Get-WmiObject Win32_PnPEntity | Where-Object {$_.PNPDeviceID -match 'VEN_1002&DEV_1636'}; W ('  iGPU VEN_1002:1636 present=' + [bool]$ig) } catch {}
try {
  Get-WmiObject Win32_VideoController | ForEach-Object { W ('  ' + $_.Name + ' | status=' + $_.Status + ' | err=' + $_.ConfigManagerErrorCode + ' | driver=' + $_.DriverVersion + ' | ' + $_.PNPDeviceID) }
} catch { W ('  ERR ' + $_.Exception.Message) }
try { $v = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0000' -ErrorAction Stop; W ('  class0000: InfSection=' + $v.InfSection + ' EnableMsHybrid=' + $v.EnableMsHybrid + ' DriverVersion=' + $v.DriverVersion + ' AdapterString=' + $v.'HardwareInformation.AdapterString') } catch { W ('  ERR class0000 ' + $_.Exception.Message) }
try { $np=Join-Path $env:WINDIR 'System32\drivers\nvlddmkm.sys'; if(Test-Path $np){ $nh=(Get-FileHash -Algorithm SHA256 -LiteralPath $np).Hash; $ns=Get-AuthenticodeSignature -FilePath $np; W ('  nvlddmkm.sys ' + (Get-Item $np).VersionInfo.FileVersion + ' ' + (Get-Item $np).Length + ' sha256=' + $nh + ' sig=' + $ns.Status + ' signer=' + $ns.SignerCertificate.Subject) } else { W '  nvlddmkm.sys MISSING' } } catch { W ('  ERR nvlddmkm ' + $_.Exception.Message) }
foreach($n in @('nvlddmkm','nvpciflt')) { $sv=Get-Service -Name $n -ErrorAction SilentlyContinue; if($sv){ W ('  svc '+$n+' status='+$sv.Status) } else { W ('  svc '+$n+' (no service)') } }
try { $v=Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Enum\PCI\VEN_1022&DEV_1633&SUBSYS_382B17AA&REV_00\3&2411e6fe&0&09' -ErrorAction Stop; W ('  bridge UpperFilters=' + ($v.UpperFilters -join ',')) } catch { W ('  ERR bridge ' + $_.Exception.Message) }
try { Add-Type -AssemblyName System.Windows.Forms -ErrorAction SilentlyContinue; $scr=[System.Windows.Forms.Screen]::AllScreens; W ('  screens=' + $scr.Count); $scr | ForEach-Object { W ('    ' + $_.DeviceName + ' ' + $_.Bounds.Width + 'x' + $_.Bounds.Height + ' primary=' + $_.Primary) } } catch { W ('  screen enum ERR ' + $_.Exception.Message) }
try { Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Configuration' -ErrorAction SilentlyContinue | Select-Object -First 10 | ForEach-Object { W ('    cfg ' + $_.PSChildName) } } catch {}

W ('=== saved to ' + $out)
