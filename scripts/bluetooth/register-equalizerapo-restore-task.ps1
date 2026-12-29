<#
.SYNOPSIS
  Register the SYSTEM scheduled task that re-binds Equalizer APO after the AirPods A2DP endpoint is recreated.
.DESCRIPTION
  Creates/updates task 'EqualizerAPO-AirPods-AutoRestore' with an event trigger on
  Microsoft-Windows-Kernel-PnP/Configuration EventID 400 for DriverName='audioendpoint.inf'.
  The action runs restore-equalizerapo-on-airpods.ps1 -WaitSeconds 15.
  Run this script elevated.
.EXAMPLE
  .\register-equalizerapo-restore-task.ps1
.EXAMPLE
  .\register-equalizerapo-restore-task.ps1 -ScriptPath 'D:\scripts\restore-equalizerapo-on-airpods.ps1'
#>
[CmdletBinding()]
param(
    [string]$ScriptPath = (Join-Path $PSScriptRoot 'restore-equalizerapo-on-airpods.ps1'),
    [string]$TaskName = 'EqualizerAPO-AirPods-AutoRestore'
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $ScriptPath)) {
    throw "script not found: $ScriptPath"
}

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principalCheck = New-Object Security.Principal.WindowsPrincipal($identity)
if (-not $principalCheck.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'this script must run elevated'
}

$arguments = '-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File "{0}" -WaitSeconds 15' -f $ScriptPath
$action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument $arguments

$subscription = @'
<QueryList><Query Id="0" Path="Microsoft-Windows-Kernel-PnP/Configuration"><Select Path="Microsoft-Windows-Kernel-PnP/Configuration">*[System[Provider[@Name='Microsoft-Windows-Kernel-PnP'] and EventID=400]] and *[EventData[Data[@Name='DriverName']='audioendpoint.inf']]</Select></Query></QueryList>
'@
$triggerClass = Get-CimClass -ClassName MSFT_TaskEventTrigger -Namespace Root/Microsoft/Windows/TaskScheduler
$trigger = New-CimInstance -CimClass $triggerClass -Property @{ Enabled = $true; Subscription = $subscription } -ClientOnly

$principal = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Minutes 5)

$existing = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
if ($existing) {
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
}

Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Description 'Re-install Equalizer APO on the AirPods A2DP render endpoint after Bluetooth Audio Utility (BtAudioUtil) recreates the A2DP node.' | Out-Null

Get-ScheduledTask -TaskName $TaskName | Select-Object TaskName, State
Get-ScheduledTaskInfo -TaskName $TaskName | Select-Object LastRunTime, LastTaskResult
