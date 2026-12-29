<#
  Ensure Equalizer APO is installed on the current AirPods A2DP render endpoint.

  Root cause: Bluetooth Audio Utility (BtAudioUtil.exe) removes the AirPods A2DP
  BTHENUM node (DIF_REMOVE) when applying codec settings. Windows then re-creates the
  node and AudioEndpointBuilder generates a NEW render endpoint GUID. Equalizer APO
  (1.2.1) binds its APO chain to the endpoint GUID, so the old install becomes an
  orphan and Configurator reports the new endpoint as not installed.

  This script locates the AirPods A2DP render endpoint, writes the same FxProperties /
  Child APOs registry layout Configurator writes, and restarts the audio services so
  the endpoint reloads the APO chain without a reboot.

  NOTE: MMDevices keys only grant Administrators SetValue/ReadKey (no CreateSubKey),
  so FxProperties must be opened with RegistryRights::SetValue instead of writable=true.
#>
[CmdletBinding()]
param(
    [switch]$WhatIf,
    [switch]$NoRestart,
    [int]$WaitSeconds = 0,
    [string]$DeviceAddress = '40DA5C64C633'
)

$ErrorActionPreference = 'Stop'
$logFile = Join-Path $PSScriptRoot 'equalizerapo-airpods-restore.log'
$script:changed = $false

function Write-Log {
    param([string]$Message)
    $line = '[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message
    try { Add-Content -LiteralPath $logFile -Value $line -Encoding UTF8 } catch { }
    Write-Host $line
}

$FX_GUID     = '{d04e05a6-594b-4fb6-a80d-01af5eed7d1d}'
$EAPO_PRE    = '{EACD2258-FCAC-4FF4-B36D-419E924A6D79}'
$EAPO_POST   = '{EC1CC9CE-FAED-4822-828A-82A81A6F018F}'
$WM_LFX      = '{C9453E73-8C5C-4463-9984-AF8BAB2F5447}'
$WM_GFX      = '{13AB3EBD-137E-4903-9D89-60BE8277FD17}'
$DEFAULT_APO = '{C18E2F7E-933D-4965-B7D1-1EEF228D2AF3}'
$FX_ALT_GUID = '{d3993a3f-99c2-4402-b5ec-a92a0367664b}'
$DEV_MATCH   = $DeviceAddress
$RENDER      = 'SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render'

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Log 'ERROR: script must run elevated'
    exit 1
}

function Get-AirPodsEndpoints {
    $bk = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine, [Microsoft.Win32.RegistryView]::Registry64)
    $root = $bk.OpenSubKey($RENDER)
    $list = @()
    if ($root) {
        foreach ($g in $root.GetSubKeyNames()) {
            $ek = $root.OpenSubKey($g)
            if (-not $ek) { continue }
            $pk = $ek.OpenSubKey('Properties')
            if (-not $pk) { continue }
            $dev = [string]$pk.GetValue('{b3f8fa53-0004-438e-9003-51a46e139bfc},2')
            if (($dev -match '0000110B') -and ($dev -match $DEV_MATCH)) {
                $list += $g
            }
        }
    }
    return $list
}

$deadline = (Get-Date).AddSeconds($WaitSeconds)
do {
    $guids = @(Get-AirPodsEndpoints)
    if ($guids.Count -gt 0) { break }
    if ((Get-Date) -ge $deadline) { break }
    Start-Sleep -Seconds 1
} while ($true)

if ($guids.Count -eq 0) {
    if ($WaitSeconds -le 0) { Write-Log 'No AirPods A2DP render endpoint found.' }
    exit 0
}

$bk = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine, [Microsoft.Win32.RegistryView]::Registry64)
foreach ($guid in $guids) {
    $epPath = "$RENDER\$guid"
    $ek = $bk.OpenSubKey($epPath)
    if (-not $ek) { continue }
    $fx = $ek.OpenSubKey('FxProperties')
    $curPre = ''; $curPost = ''; $curAlt7 = ''
    if ($fx) {
        $curPre = [string]$fx.GetValue("$FX_GUID,5")
        $curPost = [string]$fx.GetValue("$FX_GUID,7")
        $v = $fx.GetValue("$FX_ALT_GUID,7")
        if ($v -is [string[]]) { $curAlt7 = ($v -join ',') } else { $curAlt7 = [string]$v }
    }
    $state = [string]$ek.GetValue('DeviceState')

    $childPath = "SOFTWARE\EqualizerAPO\Child APOs\$guid"
    $ck = $bk.OpenSubKey($childPath)
    $childOk = $false
    if ($ck) {
        $childOk = ([string]$ck.GetValue("$FX_GUID,5") -eq $WM_LFX) -and
                   ([string]$ck.GetValue("$FX_GUID,6") -eq $WM_GFX) -and
                   ([string]$ck.GetValue('PreMixChild') -eq $WM_LFX) -and
                   ([string]$ck.GetValue('Version') -eq '2')
        $ck.Close()
    }

    $need = ($curPre -ne $EAPO_PRE) -or ($curPost -ne $EAPO_POST) -or (-not $childOk) -or ($curAlt7 -notmatch 'C18E2F7E')
    if (-not $need) {
        if ($WhatIf) { Write-Log "Equalizer APO already installed on endpoint $guid (state=$state)" }
        $fx.Close(); $ek.Close()
        continue
    }

    Write-Log "Endpoint $guid (state=$state) missing/partial Equalizer APO: pre=$curPre post=$curPost alt7=$curAlt7 child=$childOk -> installing"
    if ($WhatIf) { if ($fx) { $fx.Close() }; $ek.Close(); continue }

    $fxw = $bk.OpenSubKey("$epPath\FxProperties", [Microsoft.Win32.RegistryKeyPermissionCheck]::ReadWriteSubTree, [System.Security.AccessControl.RegistryRights]::SetValue)
    if (-not $fxw) { Write-Log "ERROR: cannot open FxProperties for writing on $guid"; $ek.Close(); continue }
    $fxw.SetValue("$FX_GUID,5", $EAPO_PRE, [Microsoft.Win32.RegistryValueKind]::String)
    $fxw.SetValue("$FX_GUID,7", $EAPO_POST, [Microsoft.Win32.RegistryValueKind]::String)
    $fxw.SetValue("$FX_ALT_GUID,7", [string[]]@($DEFAULT_APO), [Microsoft.Win32.RegistryValueKind]::MultiString)
    $fxw.Close()
    if ($fx) { $fx.Close() }
    $ek.Close()

    $ck = $bk.CreateSubKey($childPath)
    $ck.SetValue("$FX_GUID,1", '!VALUE', [Microsoft.Win32.RegistryValueKind]::String)
    $ck.SetValue("$FX_GUID,2", '!VALUE', [Microsoft.Win32.RegistryValueKind]::String)
    $ck.SetValue("$FX_GUID,5", $WM_LFX, [Microsoft.Win32.RegistryValueKind]::String)
    $ck.SetValue("$FX_GUID,6", $WM_GFX, [Microsoft.Win32.RegistryValueKind]::String)
    $ck.SetValue("$FX_GUID,7", '!VALUE', [Microsoft.Win32.RegistryValueKind]::String)
    $ck.SetValue('PreMixChild', $WM_LFX, [Microsoft.Win32.RegistryValueKind]::String)
    $ck.SetValue('PostMixChild', '', [Microsoft.Win32.RegistryValueKind]::String)
    $ck.SetValue('AllowSilentBufferModification', 'false', [Microsoft.Win32.RegistryValueKind]::String)
    $ck.SetValue('Version', '2', [Microsoft.Win32.RegistryValueKind]::String)
    $ck.Close()
    $script:changed = $true
    Write-Log "Installed Equalizer APO registry bindings on endpoint $guid"
}

if ($script:changed -and -not $NoRestart -and -not $WhatIf) {
    Write-Log 'Restarting audio services to load Equalizer APO on the endpoint'
    try {
        Stop-Service -Name Audiosrv -Force -ErrorAction SilentlyContinue
        Stop-Service -Name AudioEndpointBuilder -Force -ErrorAction SilentlyContinue
        Start-Sleep -Milliseconds 800
        Start-Service -Name AudioEndpointBuilder
        Start-Sleep -Milliseconds 500
        Start-Service -Name Audiosrv
        Start-Sleep -Seconds 2
    } catch {
        Write-Log ('ERROR restarting audio services: ' + $_.Exception.Message)
        exit 1
    }
    foreach ($guid in $guids) {
        $ek = $bk.OpenSubKey("$RENDER\$guid")
        $st = ''
        if ($ek) { $st = [string]$ek.GetValue('DeviceState') }
        $fx = $null; if ($ek) { $fx = $ek.OpenSubKey('FxProperties') }
        $v5 = ''; $v7 = ''
        if ($fx) { $v5 = [string]$fx.GetValue("$FX_GUID,5"); $v7 = [string]$fx.GetValue("$FX_GUID,7") }
        if ($v5 -ne $EAPO_PRE -or $v7 -ne $EAPO_POST) {
            Write-Log "ERROR: after audio service restart endpoint $guid has pre='$v5' post='$v7' (state=$st)"
            exit 1
        }
        Write-Log "Verified endpoint $guid state=$st pre=$v5 post=$v7"
    }
    $svc = Get-Service Audiosrv, AudioEndpointBuilder | ForEach-Object { $_.Name + '=' + $_.Status }
    Write-Log ('audio services: ' + ($svc -join ' '))
}
Write-Log 'Done'
exit 0