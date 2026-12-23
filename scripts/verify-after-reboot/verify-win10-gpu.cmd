@echo off
rem verify-win10-gpu.cmd - Windows 10 LTSB 2016 (1607) verification script (no PowerShell needed)
rem Run: C:\NVIDIA\verify-win10-gpu.cmd
setlocal EnableExtensions EnableDelayedExpansion
set "OUT=%USERPROFILE%\verify-win10-gpu.txt"
if not defined USERPROFILE set "OUT=C:\Users\Administrator\verify-win10-gpu.txt"
echo === time %DATE% %TIME% > "%OUT%"

echo --- Win32_VideoController >> "%OUT%"
wmic path win32_VideoController get Name,DriverVersion,Status,PNPDeviceID /format:list >> "%OUT%" 2>&1

echo --- PnP entity 10DE >> "%OUT%"
wmic path Win32_PnPEntity where "PNPDeviceID like 'PCI\\VEN_10DE%%'" get Name,ConfigManagerErrorCode,Status,PNPDeviceID /format:list >> "%OUT%" 2>&1

echo --- display class key 0000 >> "%OUT%"
reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0000" >> "%OUT%" 2>&1

echo --- Services\nvlddmkm >> "%OUT%"
reg query "HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm" >> "%OUT%" 2>&1
reg query "HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm\Enum" >> "%OUT%" 2>&1

echo --- Control\Video >> "%OUT%"
for /f "tokens=*" %%k in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Video" 2^>nul') do (
  echo %%k >> "%OUT%"
  reg query "%%k\Video" /v Service >> "%OUT%" 2>&1
)

echo --- GraphicsDrivers\Configuration >> "%OUT%"
reg query "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Configuration" >> "%OUT%" 2>&1

echo --- testsigning >> "%OUT%"
bcdedit /enum "{current}" 2>&1 | findstr /i "testsigning" >> "%OUT%"

echo --- Kernel-PnP 219 (last 30) >> "%OUT%"
wevtutil qe System /q:"*[System[Provider[@Name='Microsoft-Windows-Kernel-PnP'] and (EventID=219)]]" /f:text /c:30 /rd:true >> "%OUT%" 2>&1

echo --- Kernel-PnP events mentioning nvlddmkm (last 300 scanned) >> "%OUT%"
wevtutil qe System /q:"*[System[Provider[@Name='Microsoft-Windows-Kernel-PnP']]]" /f:text /c:300 /rd:true 2^>nul | findstr /i "nvlddmkm" >> "%OUT%"

echo --- nvlddmkm provider events (last 15) >> "%OUT%"
wevtutil qe System /q:"*[System[Provider[@Name='nvlddmkm']]]" /f:text /c:15 /rd:true >> "%OUT%" 2>&1

echo --- CodeIntegrity 3004/3033/3085 (last 10) >> "%OUT%"
wevtutil qe Microsoft-Windows-CodeIntegrity/Operational /q:"*[System[(EventID=3004 or EventID=3033 or EventID=3085)]]" /f:text /c:10 /rd:true >> "%OUT%" 2>&1

echo --- NvProfileUpdaterPlugin log (whole) >> "%OUT%"
type "C:\ProgramData\NVIDIA Corporation\NvProfileUpdaterPlugin\NvProfileUpdaterPlugin_1.log" >> "%OUT%" 2>&1

echo --- NVIDIA Control Panel files >> "%OUT%"
dir "C:\NVIDIA\ControlPanel\nvcplui.exe" >> "%OUT%" 2>&1
dir "C:\Users\Public\Desktop\NVIDIA Control Panel.lnk" >> "%OUT%" 2>&1

echo --- nvlddmkm files >> "%OUT%"
dir "C:\Windows\System32\drivers\nvlddmkm.sys" >> "%OUT%" 2>&1
dir "C:\Windows\System32\DriverStore\FileRepository\nvlti.inf_amd64_f19e518817d43ac1\nvlddmkm.sys" >> "%OUT%" 2>&1

echo === done >> "%OUT%"
