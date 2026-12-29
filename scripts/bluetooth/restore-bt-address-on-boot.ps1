# Restore the Windows Bluetooth public address after every boot.
# The Intel 0xFC31 address is non-persistent: firmware reload resets it to B8:9A:2A:55:E6:7C.
# This wrapper re-applies BA:9A:2A:55:E6:7C (calls change-bt-address-0xfc31.ps1 -Apply, which also
# does the WMI Disable/Enable step so BthPort re-reads the controller).
#
# 2026-12-28 19:56 first-boot failure: the old wrapper did
#   & $script ... -Apply *>> bt-address-change-log.txt
# while the script's own Write-Log also does Add-Content on that same file.
# Windows PowerShell 5.1 opens the redirect target exclusively -> the script died at its first
# Write-Log with "The process cannot access the file ... being used by another process" (exit 1).
# Do NOT redirect into bt-address-change-log.txt here. The script writes its own log.
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$script = Join-Path $here 'change-bt-address-0xfc31.ps1'
try {
    & $script -NewAddress 'BA:9A:2A:55:E6:7C' -Apply
    exit 0
} catch {
    Add-Content -LiteralPath (Join-Path $here 'bt-address-restore-boot-error.log') -Value ("{0} {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $_.Exception.Message) -Encoding UTF8
    exit 1
}