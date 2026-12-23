# verify-win10-gpu.ps1 - Windows 10 LTSB 2016 (1607) 重启后验收：NVIDIA 556.12 回移植是否接管显示
# 用法（管理员）： powershell -ExecutionPolicy Bypass -File verify-win10-gpu.ps1
$out = Join-Path $env:USERPROFILE 'verify-win10-gpu.txt'
if (Test-Path $out) { Remove-Item $out -Force }
function W([string]$s) { $s | Out-File -FilePath $out -Append -Encoding UTF8; Write-Host $s }
W ('=== time ' + (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))

W '--- Win32_VideoController'
try {
  Get-WmiObject Win32_VideoController | ForEach-Object { W ('  ' + $_.Name + ' | drv ' + $_.DriverVersion + ' | status ' + $_.Status + ' | ' + $_.PNPDeviceID) }
} catch { W ('  ERR ' + $_.Exception.Message) }

W '--- display class key 0000'
$ck = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0000'
try {
  $v = Get-ItemProperty -Path $ck -ErrorAction Stop
  W ('  InfPath=' + $v.InfPath + ' | DriverDesc=' + $v.DriverDesc)
  W ('  HardwareInformation.AdapterString=' + $v.'HardwareInformation.AdapterString' + ' | MemorySize=' + $v.'HardwareInformation.MemorySize')
} catch { W '  MISSING class key 0000' }

W '--- Services\nvlddmkm'
$svc = 'HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm'
try {
  $s = Get-ItemProperty -Path $svc -ErrorAction Stop
  W ('  Start=' + $s.Start + ' | ImagePath=' + $s.ImagePath)
  if (Test-Path ($svc + '\Enum')) {
    W '  Enum subkey EXISTS'
    $names = (Get-Item ($svc + '\Enum')).GetValueNames()
    W ('  Enum values: ' + ($names -join ','))
    foreach ($n in $names) { if ($n -ne 'Count' -and $n -ne 'NextInstance') { W ('  Enum[' + $n + '] = ' + (Get-ItemProperty ($svc + '\Enum')).$n) } }
  } else { W '  Enum subkey MISSING' }
} catch { W '  service MISSING' }

W '--- Control\Video service entries'
try {
  Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\Video' -ErrorAction Stop | ForEach-Object {
    $sup = Join-Path $_.PSPath 'Video'
    $sv = $null
    if (Test-Path $sup) { $sv = (Get-ItemProperty $sup -ErrorAction SilentlyContinue).Service }
    W ('  ' + $_.PSChildName + ' service=' + $sv)
  }
} catch { W '  ERR ' + $_.Exception.Message }

W '--- GraphicsDrivers\Configuration keys (10DE / 1414)'
try {
  Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Configuration' -ErrorAction Stop | ForEach-Object {
    if ($_.PSChildName -match '10DE|1414') { W ('  ' + $_.PSChildName) }
  }
} catch { W '  ERR ' + $_.Exception.Message }

W '--- bcdedit testsigning'
try { (bcdedit /enum '{current}' 2>&1) | Where-Object { $_ -match 'testsigning|nointegrity' } | ForEach-Object { W ('  ' + $_.ToString().Trim()) } } catch { W '  ERR' }

W '--- Kernel-PnP events matching nvlddmkm (last 30)'
try {
  $ev = Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-Kernel-PnP'} -MaxEvents 500 -ErrorAction Stop | Where-Object { $_.Message -match 'nvlddmkm' }
  if ($ev) { $ev | Select-Object -First 30 | ForEach-Object { W ('  ' + $_.TimeCreated.ToString('MM-dd HH:mm:ss') + ' ' + $_.Id + ' ' + (($_.Message -replace "`r`n",' '))) } } else { W '  (none)' }
} catch { W '  (none) ' + $_.Exception.Message }

W '--- Kernel-PnP 219 all (last 10)'
try {
  $ev = Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-Kernel-PnP'; Id=219} -MaxEvents 10 -ErrorAction Stop
  if ($ev) { $ev | ForEach-Object { W ('  ' + $_.TimeCreated.ToString('MM-dd HH:mm:ss') + ' ' + (($_.Message -replace "`r`n",' '))) } } else { W '  (none)' }
} catch { W '  (none)' }

W '--- nvlddmkm provider events (last 15)'
try {
  $ev = Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='nvlddmkm'} -MaxEvents 15 -ErrorAction Stop
  if ($ev) { $ev | ForEach-Object { W ('  ' + $_.TimeCreated.ToString('MM-dd HH:mm:ss') + ' ' + $_.Id + ' ' + (($_.Message -replace "`r`n",' '))) } } else { W '  (none)' }
} catch { W '  (none)' }

W '--- CodeIntegrity 3004/3033/3085 (last 10)'
try {
  $ev = Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-CodeIntegrity/Operational'; Id=3004,3033,3085} -MaxEvents 10 -ErrorAction Stop
  if ($ev) { $ev | ForEach-Object { W ('  ' + $_.TimeCreated.ToString('MM-dd HH:mm:ss') + ' ' + $_.Id + ' ' + (($_.Message -replace "`r`n",' '))) } } else { W '  (none)' }
} catch { W '  (log missing or none)' }

W '--- NvProfileUpdaterPlugin log tail (NvAPI_Initialize result)'
$lg = Join-Path $env:ProgramData 'NVIDIA Corporation\NvProfileUpdaterPlugin\NvProfileUpdaterPlugin_1.log'
if (Test-Path $lg) { Get-Content -Path $lg -Tail 14 | ForEach-Object { W ('  ' + $_) } } else { W '  log missing' }

W '--- NVIDIA Control Panel'
W ('  C:\\NVIDIA\\ControlPanel\\nvcplui.exe = ' + (Test-Path 'C:\NVIDIA\ControlPanel\nvcplui.exe'))
W ('  C:\\NVIDIA\\NVIDIAControlPanel.appx = ' + (Test-Path 'C:\NVIDIA\NVIDIAControlPanel.appx'))
try {
  $appx = Get-AppxPackage -Name '*NVIDIA*' -ErrorAction SilentlyContinue
  if ($appx) { $appx | ForEach-Object { W ('  Appx: ' + $_.Name + ' ' + $_.Version) } } else { W '  Appx: (not installed)' }
} catch { W '  Appx query failed' }

W ('=== saved to ' + $out)
