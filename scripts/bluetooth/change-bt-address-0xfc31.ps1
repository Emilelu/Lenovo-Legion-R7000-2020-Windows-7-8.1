#Requires -Version 5.1
<#
.SYNOPSIS
  用 Intel 蓝牙私有 HCI 命令 0xFC31 改 Windows 蓝牙适配器的 public address。
.DESCRIPTION
  针对本机 Intel(R) Wireless Bluetooth(R) (USB\VID_8087&PID_0029, AX200 蓝牙)。
  通过 Windows 的 IOCTL_BTH_HCI_VENDOR_COMMAND (0x00410050) 下发
  BTH_VENDOR_SPECIFIC_COMMAND{HciHeader.OpCode=0xFC31, TotalParameterLength=6, Data=地址(倒序)}。
  注意：改地址会作废这台电脑上【所有】已配对设备（设备端按旧主机地址存 link key）。
  只有接受全部重新配对才用。
.EXAMPLE
  先看：  powershell -File .\change-bt-address-0xfc31.ps1 -NewAddress BA:9A:2A:55:E6:7C
  执行：  powershell -File .\change-bt-address-0xfc31.ps1 -NewAddress BA:9A:2A:55:E6:7C -Apply
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][ValidatePattern('^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$')][string]$NewAddress,
    [switch]$Apply
)

$ErrorActionPreference = 'Stop'
$logFile = Join-Path $PSScriptRoot 'bt-address-change-log.txt'

function Write-Log([string]$m) {
    $line = "[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m
    Add-Content -LiteralPath $logFile -Value $line -Encoding UTF8
    Write-Host $line
}

$cs = @'
using System;
using System.Runtime.InteropServices;

public static class Bth0FC31
{
    [StructLayout(LayoutKind.Sequential)]
    public struct BLUETOOTH_FIND_RADIO_PARAMS { public uint dwSize; }

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct BLUETOOTH_RADIO_INFO
    {
        public uint dwSize;
        public ulong address;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 248)] public string szName;
        public uint ulClassofDevice;
        public ushort lmpSubversion;
        public ushort manufacturer;
    }

    [StructLayout(LayoutKind.Sequential, Pack = 1)]
    public struct TOKEN_PRIVILEGES_ONE { public uint PrivilegeCount; public long Luid; public uint Attributes; }

    [DllImport("bthprops.cpl", SetLastError = true)]
    public static extern IntPtr BluetoothFindFirstRadio(ref BLUETOOTH_FIND_RADIO_PARAMS p, out IntPtr phRadio);
    [DllImport("bthprops.cpl", SetLastError = true)]
    public static extern bool BluetoothFindRadioClose(IntPtr hFind);
    [DllImport("bthprops.cpl", SetLastError = true, CharSet = CharSet.Unicode)]
    public static extern uint BluetoothGetRadioInfo(IntPtr hRadio, ref BLUETOOTH_RADIO_INFO info);
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool CloseHandle(IntPtr h);
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool DeviceIoControl(IntPtr hDevice, uint dwIoControlCode, byte[] lpInBuffer,
        int nInBufferSize, byte[] lpOutBuffer, int nOutBufferSize, out int lpBytesReturned, IntPtr lpOverlapped);

    [DllImport("advapi32.dll", SetLastError = true)]
    public static extern bool OpenProcessToken(IntPtr h, uint access, out IntPtr token);
    [DllImport("advapi32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    public static extern bool LookupPrivilegeValue(string system, string name, out long luid);
    [DllImport("advapi32.dll", SetLastError = true)]
    public static extern bool AdjustTokenPrivileges(IntPtr token, bool disableAll, ref TOKEN_PRIVILEGES_ONE newState,
        int bufferLength, IntPtr prev, IntPtr retLen);

    public static void EnableLoadDriverPrivilege()
    {
        IntPtr tok; if (!OpenProcessToken((IntPtr)(-1), 0x0020 | 0x0008, out tok)) return;
        long luid; if (!LookupPrivilegeValue(null, "SeLoadDriverPrivilege", out luid)) return;
        var tp = new TOKEN_PRIVILEGES_ONE { PrivilegeCount = 1, Luid = luid, Attributes = 0x00000002 };
        AdjustTokenPrivileges(tok, false, ref tp, 16, IntPtr.Zero, IntPtr.Zero);
        CloseHandle(tok);
    }

    public static ulong GetAddress(out string name, out ushort mfr)
    {
        name = ""; mfr = 0;
        var p = new BLUETOOTH_FIND_RADIO_PARAMS { dwSize = (uint)Marshal.SizeOf(typeof(BLUETOOTH_FIND_RADIO_PARAMS)) };
        IntPtr hr; IntPtr h = BluetoothFindFirstRadio(ref p, out hr);
        if (h == IntPtr.Zero) throw new Exception("BluetoothFindFirstRadio failed: " + Marshal.GetLastWin32Error());
        try
        {
            var info = new BLUETOOTH_RADIO_INFO(); info.dwSize = (uint)Marshal.SizeOf(typeof(BLUETOOTH_RADIO_INFO));
            BluetoothGetRadioInfo(hr, ref info);
            name = info.szName; mfr = info.manufacturer;
            return info.address;
        }
        finally { BluetoothFindRadioClose(h); CloseHandle(hr); }
    }

    static byte[] ReverseAddr(string s)
    {
        var p = s.Split(':');
        var r = new byte[6];
        for (int i = 0; i < 6; i++) r[i] = Convert.ToByte(p[5 - i], 16);
        return r;
    }

    public static string Send0xFC31(string displayAddr)
    {
        var addr = ReverseAddr(displayAddr);
        var buf = new byte[15];
        Array.Copy(BitConverter.GetBytes((uint)0x0002), 0, buf, 0, 4);
        buf[4] = 0;
        buf[5] = 1;
        Array.Copy(BitConverter.GetBytes((ushort)0xFC31), 0, buf, 6, 2);
        buf[8] = 6;
        Array.Copy(addr, 0, buf, 9, 6);

        var p = new BLUETOOTH_FIND_RADIO_PARAMS { dwSize = (uint)Marshal.SizeOf(typeof(BLUETOOTH_FIND_RADIO_PARAMS)) };
        IntPtr hr; IntPtr h = BluetoothFindFirstRadio(ref p, out hr);
        if (h == IntPtr.Zero) return "no-radio err=" + Marshal.GetLastWin32Error();
        try
        {
            var outbuf = new byte[512]; int got = 0;
            bool ok = DeviceIoControl(hr, 0x00410050, buf, buf.Length, outbuf, outbuf.Length, out got, IntPtr.Zero);
            int err = Marshal.GetLastWin32Error();
            string ev = ok && got > 0 ? BitConverter.ToString(outbuf, 0, Math.Min(got, 32)) : "";
            return (ok ? "OK" : "FAIL") + " err=" + err + " got=" + got + " ev=" + ev;
        }
        finally { BluetoothFindRadioClose(h); CloseHandle(hr); }
    }

    public static string ReadBdAddr()
    {
        var buf = new byte[9];
        Array.Copy(BitConverter.GetBytes((uint)0x0002), 0, buf, 0, 4);
        buf[4] = 0; buf[5] = 1;
        Array.Copy(BitConverter.GetBytes((ushort)0x1009), 0, buf, 6, 2);
        buf[8] = 0;
        var p = new BLUETOOTH_FIND_RADIO_PARAMS { dwSize = (uint)Marshal.SizeOf(typeof(BLUETOOTH_FIND_RADIO_PARAMS)) };
        IntPtr hr; IntPtr h = BluetoothFindFirstRadio(ref p, out hr);
        if (h == IntPtr.Zero) return "no-radio err=" + Marshal.GetLastWin32Error();
        try
        {
            var outbuf = new byte[512]; int got = 0;
            bool ok = DeviceIoControl(hr, 0x00410050, buf, buf.Length, outbuf, outbuf.Length, out got, IntPtr.Zero);
            return "ok=" + ok + " err=" + Marshal.GetLastWin32Error() + " got=" + got + " hex=" + BitConverter.ToString(outbuf, 0, Math.Min(got, 64));
        }
        finally { BluetoothFindRadioClose(h); CloseHandle(hr); }
    }}
'@

Add-Type -TypeDefinition $cs -ErrorAction Stop

function Format-Addr([uint64]$a) {
    $s = $a.ToString('X16').Substring(4)
    return ($s -replace '(..)(?=.)', '$1:')
}

$name = ''; $mfr = 0
$orig = [Bth0FC31]::GetAddress([ref]$name, [ref]$mfr)
$origTxt = Format-Addr $orig
Write-Host "radio='$name' manufacturer=$mfr current=$origTxt"
if ($mfr -ne 2) { Write-Host "WARNING: manufacturer=$mfr (expected 2=Intel)" }

$newNorm = ($NewAddress -replace '-', ':').ToUpper()
if ($newNorm -eq $origTxt) { Write-Host 'current is already the target address; nothing to do.'; exit 0 }
$firstByte = [Convert]::ToByte($newNorm.Substring(0,2),16)
if (($firstByte -band 0x02) -eq 0) { Write-Host "WARNING: first octet of new address does not have the locally-administered bit set." }
Write-Host "planned new address: $newNorm"

if (-not $Apply) {
    Write-Host 'DRY RUN only. Add -Apply to send 0xFC31.'
    exit 0
}

Write-Log "=== BEGIN change BT address (0xFC31) ==="
Write-Log "before: $origTxt  name=$name manufacturer=$mfr"
Write-Log "target: $newNorm"

[Bth0FC31]::EnableLoadDriverPrivilege()
$r = [Bth0FC31]::Send0xFC31($newNorm)
Write-Log "send result: $r"

Start-Sleep -Milliseconds 500
$name2=''; $mfr2=0; $after=[Bth0FC31]::GetAddress([ref]$name2, [ref]$mfr2); $afterTxt=Format-Addr $after
Write-Log "after: $afterTxt"
if ($afterTxt -ne $newNorm) {
    Write-Log 'BthPort cache stale -> WMI Win32_PnPEntity Disable/Enable refresh'
    $bthDev = Get-PnpDevice -Class Bluetooth -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -like 'USB\VID_8087&PID_0029\*' } | Select-Object -First 1
    if ($bthDev) {
        $pn = Get-CimInstance Win32_PnPEntity -ErrorAction SilentlyContinue | Where-Object { $_.DeviceID -eq $bthDev.InstanceId } | Select-Object -First 1
        if ($pn) {
            $r1 = $pn | Invoke-CimMethod -MethodName Disable -ErrorAction SilentlyContinue
            Start-Sleep -Seconds 2
            $r2 = $pn | Invoke-CimMethod -MethodName Enable -ErrorAction SilentlyContinue
            Start-Sleep -Seconds 3
            $name2=''; $mfr2=0; $after=[Bth0FC31]::GetAddress([ref]$name2, [ref]$mfr2); $afterTxt=Format-Addr $after
            Write-Log "after WMI refresh: $afterTxt"
        }
    }
}
if ($afterTxt -eq $newNorm) { Write-Log 'VERIFY: address changed OK' } else { Write-Log 'VERIFY: address NOT changed'; exit 1 }
Write-Log "NOTE: address is non-persistent; re-send after reboot/Bluetooth toggle. Re-pair all devices now."
Write-Log "=== END ==="






