# verify-win7-wifi-bt.ps1 - Windows 7 SP1 x64 重启后验收：蓝牙 (ibtusb LowerFilters) 与 Wi-Fi 5GHz
# 用法（管理员）： powershell -ExecutionPolicy Bypass -File verify-win7-wifi-bt.ps1
$out = Join-Path $env:USERPROFILE 'verify-win7.txt'
if (Test-Path $out) { Remove-Item $out -Force }
function W([string]$s) { $s | Out-File -FilePath $out -Append -Encoding UTF8; Write-Host $s }
W ('=== time ' + (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))

W '--- driver files'
foreach ($f in @('ibtusb.sys','Wdf01000.sys','WdfLdr.sys','WppRecorder.sys','SleepStudyHelper.sys','Netwtw08.sys','Netwtw10.sys','ndis.sys')) {
  $p = Join-Path $env:WINDIR ('System32\drivers\' + $f)
  if (Test-Path $p) { W ('  ' + $f + '  ' + (Get-Item $p).VersionInfo.FileVersion + '  ' + (Get-Item $p).Length) } else { W ('  ' + $f + '  MISSING') }
}

W '--- Bluetooth device (USB\VID_8087&PID_0029)'
try {
  Get-WmiObject Win32_PnPEntity | Where-Object { $_.PNPDeviceID -match 'VID_8087&PID_0029' } | ForEach-Object {
    W ('  ' + $_.Name + ' | status=' + $_.Status + ' | err=' + $_.ConfigManagerErrorCode + ' | ' + $_.PNPDeviceID)
  }
} catch { W ('  ERR ' + $_.Exception.Message) }

W '--- device key LowerFilters / ConfigFlags / Service'
try { $r = (reg query 'HKLM\SYSTEM\CurrentControlSet\Enum\USB\VID_8087&PID_0029' /s 2>&1); $r | Where-Object { $_ -match 'LowerFilters|ConfigFlags|Service|HKEY' } | ForEach-Object { W ('  ' + $_.ToString()) } } catch { W '  reg query failed' }

W '--- signed driver provider'
try {
  Get-WmiObject Win32_PnPSignedDriver | Where-Object { $_.DeviceName -match 'Bluetooth|Wireless|Wi-Fi|AX200' -or $_.InfName -match 'ibtusb|netwtw|bth' } | ForEach-Object {
    W ('  ' + $_.DeviceName + ' | ' + $_.DriverVersion + ' | ' + $_.DriverProviderName + ' | ' + $_.InfName)
  }
} catch { W ('  ERR ' + $_.Exception.Message) }

W '--- services'
foreach ($n in @('ibtusb','BTHUSB','Netwtw08','Netwtw10','Wdf01000')) {
  $sv = Get-Service -Name $n -ErrorAction SilentlyContinue
  if ($sv) { W ('  ' + $n + ' status=' + $sv.Status) } else { W ('  ' + $n + ' (no service)') }
}

W '--- netsh wlan show drivers'
try { (netsh wlan show drivers 2>&1) | ForEach-Object { W ('  ' + $_.ToString()) } } catch { W '  netsh failed' }

W '--- System log (last 300) entries for Wdf01000 / ibtusb / BTHUSB / Netwtw / Kernel-PnP'
try {
  Get-WinEvent -FilterHashtable @{LogName='System'; StartTime=(Get-Date).AddDays(-1)} -MaxEvents 400 -ErrorAction Stop | Where-Object { $_.ProviderName -match 'Wdf01000|ibtusb|BTHUSB|Netwtw|Kernel-PnP' } | Select-Object -First 40 | ForEach-Object {
    W ('  ' + $_.TimeCreated.ToString('MM-dd HH:mm:ss') + ' ' + $_.ProviderName + ' ' + $_.Id + ' ' + (($_.Message -replace "`r`n",' ')))
  }
} catch { W ('  ERR ' + $_.Exception.Message) }

W '--- GPU / mode snapshot'
try { Get-WmiObject Win32_VideoController | ForEach-Object { W ('  ' + $_.Name + ' | status=' + $_.Status + ' | err=' + $_.ConfigManagerErrorCode + ' | driver=' + $_.DriverVersion + ' | ' + $_.PNPDeviceID) } } catch { W ('  ERR ' + $_.Exception.Message) }
try { $ig=Get-WmiObject Win32_PnPEntity | Where-Object {$_.PNPDeviceID -match 'VEN_1002&DEV_1636'}; W ('  iGPU VEN_1002:1636 present=' + [bool]$ig) } catch {}
try { Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}' -ErrorAction SilentlyContinue | ForEach-Object { $v=Get-ItemProperty $_.PSPath; if($v.DriverDesc -match 'NVIDIA|AMD'){ W ('  displayclass '+$_.PSChildName+': '+$v.DriverDesc+' | InfSection='+$v.InfSection+' | DriverVersion='+$v.DriverVersion+' | AdapterString='+$v.'HardwareInformation.AdapterString') } } } catch { W ('  ERR class ' + $_.Exception.Message) }
foreach($n in @('nvlddmkm','nvpciflt','amdkmdag')) { $sv=Get-Service -Name $n -ErrorAction SilentlyContinue; if($sv){ W ('  svc '+$n+' status='+$sv.Status) } else { W ('  svc '+$n+' (no service)') } }
try { Add-Type -AssemblyName System.Windows.Forms -ErrorAction SilentlyContinue; $scr=[System.Windows.Forms.Screen]::AllScreens; W ('  screens=' + $scr.Count); $scr | ForEach-Object { W ('    ' + $_.DeviceName + ' ' + $_.Bounds.Width + 'x' + $_.Bounds.Height + ' primary=' + $_.Primary) } } catch { W ('  screen enum ERR ' + $_.Exception.Message) }

W ('=== saved to ' + $out)
