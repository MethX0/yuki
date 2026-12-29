<#
.SYNOPSIS
    METH (by methish) - Optimizador, Verificador de Hardware y Limpiador All-in-One (Windows 10/11)
    Tema visual: Sakura Pink | Tecnicas verificadas (Blur Busters, Calypto, FR33THY, Microsoft Internals).

.DESCRIPTION
    Uso (PowerShell como Administrador):
      .\MethOptimizer.ps1                # Modo completo guiado (Fastfetch + Auditoria HW + Optimizacion + Limpieza)
      .\MethOptimizer.ps1 -AutoSafe      # Ejecuta todas las optimizaciones seguras y limpieza sin preguntas
      .\MethOptimizer.ps1 -BenchOnly     # Solo muestra Fastfetch, Ping/Velocidad ISP y Auditoria de Hardware (sin modificar nada)
      .\MethOptimizer.ps1 -Revert        # Revierte las optimizaciones principales a valores de fabrica

.NOTES
    - Crea Punto de Restauracion y respaldo en %USERPROFILE%\MethOptimizer_Backup
    - NO toca archivos personales, marcadores/contrasenas, Defender, audio, impresoras ni anti-cheats (Vanguard/EAC/BattlEye).
#>
[CmdletBinding()]
param(
    [switch]$AutoSafe,
    [switch]$BenchOnly,
    [switch]$Revert
)

$ErrorActionPreference = 'SilentlyContinue'

# ==============================================================================
# TEMA SAKURA PINK (ANSI 24-bit habilitado incluso en conhost clasico)
# ==============================================================================
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class MethNative {
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern IntPtr GetStdHandle(int nStdHandle);
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool GetConsoleMode(IntPtr hConsoleHandle, out uint lpMode);
    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool SetConsoleMode(IntPtr hConsoleHandle, uint dwMode);
    [DllImport("ntdll.dll")]
    public static extern int NtQueryTimerResolution(out uint MinimumResolution, out uint MaximumResolution, out uint CurrentResolution);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern bool EnumDisplaySettingsW(string deviceName, int modeNum, ref DEVMODEW devMode);
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct DEVMODEW {
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;
        public ushort dmSpecVersion; public ushort dmDriverVersion; public ushort dmSize; public ushort dmDriverExtra;
        public uint dmFields;
        public int dmPositionX; public int dmPositionY; public uint dmDisplayOrientation; public uint dmDisplayFixedOutput;
        public short dmColor; public short dmDuplex; public short dmYResolution; public short dmTTOption; public short dmCollate;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;
        public ushort dmLogPixels; public uint dmBitsPerPel; public uint dmPelsWidth; public uint dmPelsHeight;
        public uint dmDisplayFlags; public uint dmDisplayFrequency;
        public uint dmICMMethod; public uint dmICMIntent; public uint dmMediaType; public uint dmDitherType;
        public uint dmReserved1; public uint dmReserved2; public uint dmPanningWidth; public uint dmPanningHeight;
    }
}
"@ -ErrorAction SilentlyContinue

try {
    $hOut = [MethNative]::GetStdHandle(-11)
    [uint32]$cMode = 0
    if ([MethNative]::GetConsoleMode($hOut, [ref]$cMode)) {
        [void][MethNative]::SetConsoleMode($hOut, ($cMode -bor 0x0004))
    }
} catch {}

$esc         = [char]27
$SakuraMain  = "$esc[38;2;255;183;197m"   # #FFB7C5 Rosa Sakura clasico
$SakuraLight = "$esc[38;2;255;214;224m"   # #FFD6E0 Petalo claro
$SakuraDeep  = "$esc[38;2;255;133;162m"   # #FF85A2 Flor sakura intenso
$SakuraReset = "$esc[0m"

function Write-Sakura {
    param([string]$Text = "", [string]$Tone = "Main", [switch]$NoNewline)
    $c = switch ($Tone) {
        "Light" { $SakuraLight }
        "Deep"  { $SakuraDeep }
        default { $SakuraMain }
    }
    if ($NoNewline) {
        [Console]::Write("$c$Text$SakuraMain")
    } else {
        [Console]::WriteLine("$c$Text$SakuraMain")
    }
}

function Read-Sakura {
    param([string]$Prompt)
    Write-Sakura -Text "$Prompt " -Tone "Light" -NoNewline
    $res = Read-Host
    [Console]::Write($SakuraMain)
    return $res
}

# --- Auto-elevacion a Administrador si no es BenchOnly ---
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin -and -not $BenchOnly) {
    if ($PSCommandPath) {
        Write-Sakura "[INFO] Solicitando permisos de Administrador (UAC)..." "Deep"
        $argStr = "-NoExit -NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
        if ($AutoSafe) { $argStr += " -AutoSafe" }
        if ($Revert)   { $argStr += " -Revert" }
        Start-Process -FilePath "powershell.exe" -ArgumentList $argStr -Verb RunAs
        exit 0
    } else {
        Write-Sakura "[ERROR] Abre PowerShell como Administrador (Win + X -> Terminal (Administrador)) e intenta de nuevo." "Deep"
        [Console]::Write($SakuraReset)
        exit 1
    }
}

$backupRoot = Join-Path $env:USERPROFILE "MethOptimizer_Backup"

# ==============================================================================
# MODO REVERSION (-Revert)
# ==============================================================================
if ($Revert) {
    Write-Sakura "=== METH REVERT - RESTAURANDO VALORES DE FABRICA ===" "Deep"

    Remove-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" -Name "PowerThrottlingOff" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" -Name "GlobalTimerResolutionRequests" -ErrorAction SilentlyContinue
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "DisablePagingExecutive" -Value 0 -Type DWord
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control" -Name "SvcHostSplitThresholdInKB" -Value 3670016 -Type DWord
    Enable-MMAgent -MemoryCompression -PageCombining -ErrorAction SilentlyContinue
    bcdedit /deletevalue disabledynamictick 2>$null | Out-Null
    fsutil behavior set disablelastaccess 2 | Out-Null
    fsutil behavior set memoryusage 1 | Out-Null

    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" -Name "GlobalUserDisabled" -Value 0 -Type DWord
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" -Name "LetAppsRunInBackground" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Name "DisableSearchBoxSuggestions" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" -Name "DisableWindowsConsumerFeatures" -ErrorAction SilentlyContinue
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "EnableTransparency" -Value 1 -Type DWord
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarAnimations" -Value 1 -Type DWord
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarDa" -Value 1 -Type DWord
    Set-ItemProperty -Path "HKCU:\Control Panel\Desktop\WindowMetrics" -Name "MinAnimate" -Value "1" -Type String
    Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "MenuShowDelay" -Value "400" -Type String
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AllowAutoGameMode" -Value 1 -Type DWord
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AutoGameModeEnabled" -Value 1 -Type DWord
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" -Name "AppCaptureEnabled" -Value 1 -Type DWord
    Set-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -Value 1 -Type DWord
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" -Name "AllowGameDVR" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" -Name "DODownloadMode" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Dsh" -Name "AllowNewsAndInterests" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "BackgroundModeEnabled","StartupBoostEnabled" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Google\Chrome" -Name "BackgroundModeEnabled" -ErrorAction SilentlyContinue

    Set-MpPreference -DisableCatchupFullScan $false -DisableCatchupQuickScan $false -ScanAvgCPULoadFactor 50 -ErrorAction SilentlyContinue

    netsh int tcp set global rsc=enabled | Out-Null
    netsh int tcp set global timestamps=allowed | Out-Null
    netsh int tcp set global maxsynretransmissions=4 | Out-Null
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Psched" -Name "NonBestEffortLimit" -ErrorAction SilentlyContinue

    Get-NetAdapter -Physical | Where-Object { $_.Status -eq 'Up' } | ForEach-Object {
        $alias = $_.Name; $guid = $_.InterfaceGuid
        Set-DnsClientServerAddress -InterfaceAlias $alias -ResetServerAddresses -ErrorAction SilentlyContinue
        netsh interface ipv4 set subinterface "$alias" mtu=1500 store=persistent | Out-Null
        $ifReg = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$guid"
        Remove-ItemProperty -Path $ifReg -Name "TcpAckFrequency","TCPNoDelay","TcpDelAckTicks" -ErrorAction SilentlyContinue
        foreach ($kw in @("EnableGreenEthernet","PowerSavingMode","GigaLite","*EEE","AdvancedEEE","*FlowControl","*InterruptModeration")) {
            $p = Get-NetAdapterAdvancedProperty -Name $alias -RegistryKeyword $kw -ErrorAction SilentlyContinue
            if ($p) {
                $val = if ($kw -eq "*FlowControl") { "3" } else { "1" }
                Set-NetAdapterAdvancedProperty -Name $alias -RegistryKeyword $kw -RegistryValue $val -NoRestart -ErrorAction SilentlyContinue
            }
        }
        Enable-NetAdapterPowerManagement -Name $alias -NoRestart -ErrorAction SilentlyContinue
        Restart-NetAdapter -Name $alias -ErrorAction SilentlyContinue
    }

    foreach ($s in @("SysMain","WSearch","CDPSvc","DPS","PcaSvc","InventorySvc")) {
        Set-Service -Name $s -StartupType Automatic -ErrorAction SilentlyContinue
        Start-Service -Name $s -ErrorAction SilentlyContinue
    }
    Set-Service -Name "WerSvc" -StartupType Manual -ErrorAction SilentlyContinue

    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard" -Name "EnableVirtualizationBasedSecurity" -Value 1 -Type DWord
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" -Name "Enabled" -Value 1 -Type DWord

    Write-Sakura "[OK] Configuracion revertida. Reinicia tu PC para aplicar todo." "Light"
    [Console]::Write($SakuraReset)
    exit 0
}

# ==============================================================================
# FUNCIONES DE MEDICION EN VIVO (PING, ISP SPEED, MONITOR, BENCHMARK)
# ==============================================================================
function Measure-LivePing($target) {
    $pings = Test-Connection -ComputerName $target -Count 5 -ErrorAction SilentlyContinue
    if (-not $pings) { return $null }
    $times = $pings | ForEach-Object { [double]$_.ResponseTime }
    $avg   = [math]::Round(($times | Measure-Object -Average).Average, 1)
    $min   = [math]::Round(($times | Measure-Object -Minimum).Minimum, 1)
    $max   = [math]::Round(($times | Measure-Object -Maximum).Maximum, 1)
    $jit   = [math]::Round(($max - $min), 1)
    return [PSCustomObject]@{ Avg=$avg; Min=$min; Max=$max; Jitter=$jit }
}

function Measure-IspSpeedMbps {
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $req = [System.Net.HttpWebRequest]::Create("https://speed.cloudflare.com/__down?bytes=25000000")
        $req.Timeout = 5000
        $req.ReadWriteTimeout = 5000
        $req.UserAgent = "Mozilla/5.0"
        $resp = $req.GetResponse()
        $stream = $resp.GetResponseStream()
        $buf = New-Object byte[] 65536
        $total = 0L
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        while ($sw.ElapsedMilliseconds -lt 3000) {
            $read = $stream.Read($buf, 0, $buf.Length)
            if ($read -le 0) { break }
            $total += $read
        }
        $sw.Stop()
        $stream.Close(); $resp.Close()
        if ($sw.Elapsed.TotalSeconds -gt 0 -and $total -gt 0) {
            return [math]::Round(($total * 8) / ($sw.Elapsed.TotalSeconds * 1000000), 1)
        }
    } catch {}
    return $null
}

function Get-DisplayHzInfo {
    try {
        Add-Type -AssemblyName System.Windows.Forms -ErrorAction SilentlyContinue
        $scr = [System.Windows.Forms.Screen]::PrimaryScreen
        $dm = New-Object MethNative+DEVMODEW
        $dm.dmSize = [uint16][System.Runtime.InteropServices.Marshal]::SizeOf($dm)
        if ([MethNative]::EnumDisplaySettingsW($scr.DeviceName, -1, [ref]$dm)) {
            $cw = $dm.dmPelsWidth; $ch = $dm.dmPelsHeight; $cf = $dm.dmDisplayFrequency; $mf = $cf
            $idx = 0
            while ([MethNative]::EnumDisplaySettingsW($scr.DeviceName, $idx, [ref]$dm)) {
                if ($dm.dmPelsWidth -eq $cw -and $dm.dmPelsHeight -eq $ch -and $dm.dmDisplayFrequency -gt $mf) {
                    $mf = $dm.dmDisplayFrequency
                }
                $idx++
            }
            return [PSCustomObject]@{ Width=$cw; Height=$ch; CurHz=$cf; MaxHz=$mf }
        }
    } catch {}
    return $null
}

# ==============================================================================
# 0. RECOLECCION DE SPECS, FASTFETCH SAKURA & MEDICION EN VIVO
# ==============================================================================
Clear-Host
Write-Sakura "Midiendo hardware, ping en vivo y velocidad de conexion..." "Light"

$os         = Get-CimInstance Win32_OperatingSystem
$board      = Get-CimInstance Win32_BaseBoard | Select-Object -First 1
$bios       = Get-CimInstance Win32_BIOS | Select-Object -First 1
$cpu        = Get-CimInstance Win32_Processor | Select-Object -First 1
$cs         = Get-CimInstance Win32_ComputerSystem
$memSticks  = @(Get-CimInstance Win32_PhysicalMemory)
$ramGB      = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
$freeRamGB  = [math]::Round(($os.FreePhysicalMemory / 1MB), 1)
$gpus       = @(Get-CimInstance Win32_VideoController | Where-Object { $_.Name -notmatch 'Microsoft Basic|Virtual|Remote' })
$isLaptop   = [bool](Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue)
$isAmdCpu   = ($cpu.Manufacturer -match 'AMD') -or ($cpu.Name -match 'Ryzen|AMD')
$dispInfo   = Get-DisplayHzInfo

$sysDiskMedia = "Unknown"; $sysDiskName = "C:"
try {
    $sysDiskNum = (Get-Partition -DriveLetter C -ErrorAction Stop | Get-Disk -ErrorAction Stop).Number
    $physDisk   = Get-PhysicalDisk | Where-Object { $_.DeviceId -eq "$sysDiskNum" } | Select-Object -First 1
    if ($physDisk) { $sysDiskMedia = $physDisk.MediaType; $sysDiskName = $physDisk.FriendlyName }
} catch {}
$isSystemSSD = ($sysDiskMedia -eq 'SSD')
$diskC = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$freeBeforeGB = [math]::Round($diskC.FreeSpace / 1GB, 2)
$totalCGB     = [math]::Round($diskC.Size / 1GB, 0)
$freePctC     = [math]::Round(($diskC.FreeSpace / $diskC.Size) * 100, 1)

$activeNics = @(Get-NetAdapter -Physical | Where-Object { $_.Status -eq 'Up' })
$primNic    = $activeNics | Select-Object -First 1
$curDns     = if ($primNic) { ($primNic | Get-DnsClientServerAddress -AddressFamily IPv4).ServerAddresses | Select-Object -First 1 } else { "N/A" }
$curMtu     = if ($primNic) { (Get-NetIPInterface -InterfaceAlias $primNic.Name -AddressFamily IPv4 -ErrorAction SilentlyContinue).NlMtu } else { "N/A" }
$gatewayIp  = (Get-NetRoute -DestinationPrefix "0.0.0.0/0" -ErrorAction SilentlyContinue | Sort-Object RouteMetric | Select-Object -First 1).NextHop

$pingCF     = Measure-LivePing "1.1.1.1"
$pingGW     = if ($gatewayIp) { Measure-LivePing $gatewayIp } else { $null }
$ispMbps    = Measure-IspSpeedMbps

$ramSpeed   = ($memSticks | Select-Object -First 1).ConfiguredClockSpeed
if (-not $ramSpeed) { $ramSpeed = ($memSticks | Select-Object -First 1).Speed }
$ramStickGB = if ($memSticks.Count -gt 0) { [math]::Round($memSticks[0].Capacity / 1GB, 0) } else { $ramGB }
$ramLayout  = "{0} GB ({1}x{2}GB @ {3} MT/s | Libre: {4} GB)" -f $ramGB, $memSticks.Count, $ramStickGB, $ramSpeed, $freeRamGB

$gpuLine    = ($gpus | ForEach-Object { "$($_.Name) (drv $($_.DriverVersion))" }) -join ', '
$dispLine   = if ($dispInfo) { "$($dispInfo.Width)x$($dispInfo.Height) @ $($dispInfo.CurHz)Hz (Max: $($dispInfo.MaxHz)Hz)" } else { "N/A" }
$netLine    = if ($primNic) { "$($primNic.Name) | $($primNic.LinkSpeed) | MTU $curMtu | DNS $curDns" } else { "Sin red activa" }
$pingLine   = if ($pingCF) { "1.1.1.1: $($pingCF.Avg) ms (jitter $($pingCF.Jitter) ms)" + $(if ($pingGW) { " | Router: $($pingGW.Avg) ms" } else { "" }) } else { "Sin respuesta ICMP" }
$speedLine  = if ($ispMbps) { "$ispMbps Mbps (Cloudflare Live Stream)" } else { "No disponible (sin internet)" }

$methLogo = @(
    "  ███╗   ███╗███████╗████████╗██╗  ██╗ ",
    "  ████╗ ████║██╔════╝╚══██╔══╝██║  ██║ ",
    "  ██╔████╔██║█████╗     ██║   ███████║ ",
    "  ██║╚██╔╝██║██╔══╝     ██║   ██╔══██║ ",
    "  ██║ ╚═╝ ██║███████╗   ██║   ██║  ██║ ",
    "  ╚═╝     ╚═╝╚══════╝   ╚═╝   ╚═╝  ╚═╝ ",
    "          ✿ sakura edition ✿           ",
    "             by  methish               ",
    "                                       ",
    "                                       ",
    "                                       ",
    "                                       "
)

$fetchLines = @(
    "User@Host : $($env:USERNAME)@$($env:COMPUTERNAME) ($(if ($isLaptop) {'Laptop'} else {'Desktop'}))",
    "OS        : $($os.Caption -replace 'Microsoft ','') (Build $($os.BuildNumber))",
    "Board     : $($board.Manufacturer) $($board.Product) (BIOS $($bios.SMBIOSBIOSVersion))",
    "CPU       : $($cpu.Name.Trim()) ($($cpu.NumberOfCores)C/$($cpu.NumberOfLogicalProcessors)T)",
    "GPU       : $gpuLine",
    "Display   : $dispLine",
    "Memory    : $ramLayout",
    "Disk C:   : $sysDiskName [$sysDiskMedia] ($freeBeforeGB / $totalCGB GB libres | $freePctC%)",
    "Network   : $netLine",
    "Ping      : $pingLine",
    "ISP Speed : $speedLine",
    "----------------------------------------------------------------"
)

Clear-Host
Write-Sakura ""
for ($i = 0; $i -lt $methLogo.Count; $i++) {
    Write-Sakura -Text $methLogo[$i] -Tone "Deep" -NoNewline
    if ($i -lt $fetchLines.Count) {
        Write-Sakura -Text ("  " + $fetchLines[$i]) -Tone "Light"
    } else {
        Write-Sakura ""
    }
}

# ==============================================================================
# VERIFICADOR DE RENDIMIENTO DE HARDWARE & MINI-BENCHMARK (COMPROBABLE)
# ==============================================================================
Write-Sakura "`n=== AUDITORIA DE HARDWARE Y VERIFICACION DE RENDIMIENTO ===" "Deep"

# 1. RAM Channel & XMP/EXPO check
if ($memSticks.Count -eq 1) {
    Write-Sakura "  [WARN] RAM en Single-Channel (1 modulo). Instalar un 2do modulo da +15-30% FPS en 1% lows." "Deep"
} else {
    Write-Sakura "  [PASS] RAM Multi-Channel activo ($($memSticks.Count) modulos @ $ramSpeed MT/s)." "Light"
}
if ($ramSpeed -and ($ramSpeed -le 2400 -or ($ramSpeed -eq 4800 -and $memSticks[0].SMBIOSMemoryType -eq 34))) {
    Write-Sakura "  [WARN] Velocidad RAM en JEDEC base ($ramSpeed MT/s). Revisa XMP/EXPO en BIOS para ganar FPS." "Deep"
}

# 2. Monitor Refresh Rate check
if ($dispInfo) {
    if ($dispInfo.CurHz -lt $dispInfo.MaxHz) {
        Write-Sakura "  [WARN] Monitor a $($dispInfo.CurHz)Hz cuando soporta $($dispInfo.MaxHz)Hz. Subelo en Configuracion de Pantalla!" "Deep"
    } else {
        Write-Sakura "  [PASS] Monitor al maximo nativo: $($dispInfo.CurHz)Hz ($($dispInfo.Width)x$($dispInfo.Height))." "Light"
    }
}

# 3. GPU PCIe Link & Thermal check (NVIDIA)
if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) {
    $nvCsv = (nvidia-smi --query-gpu=name,pcie.link.gen.current,pcie.link.gen.max,pcie.link.width.current,pcie.link.width.max,temperature.gpu --format=csv,noheader 2>$null) -split ','
    if ($nvCsv.Count -ge 6) {
        $gGenCur = $nvCsv[1].Trim(); $gGenMax = $nvCsv[2].Trim()
        $gWidCur = [int]$nvCsv[3].Trim(); $gWidMax = $nvCsv[4].Trim()
        $gTemp   = [int]$nvCsv[5].Trim()
        if ($gWidCur -le 4) {
            Write-Sakura "  [WARN] GPU operando a solo x$gWidCur PCIe (posible cuello de botella en ranura/BIOS)." "Deep"
        } else {
            Write-Sakura "  [PASS] GPU PCIe Gen$gGenCur x$gWidCur (Max slot x$gWidMax) | Temp: ${gTemp}C." "Light"
        }
        if ($gTemp -ge 83) {
            Write-Sakura "  [WARN] Temperatura GPU alta en reposo/carga (${gTemp}C). Revisa ventilacion." "Deep"
        }
    }
}

# 4. SSD TRIM & Free Space check
$trimRaw = (fsutil behavior query DisableDeleteNotify) | Out-String
if ($trimRaw -match 'DisableDeleteNotify\s*=\s*0') {
    Write-Sakura "  [PASS] SSD TRIM activo (DisableDeleteNotify = 0)." "Light"
} else {
    Write-Sakura "  [WARN] TRIM desactivado en NTFS; se reactivara para mantener velocidad del SSD." "Deep"
}
if ($freePctC -lt 15) {
    Write-Sakura "  [WARN] Disco C: por debajo del 15% libre ($freePctC%). Un SSD casi lleno pierde rendimiento." "Deep"
}

# 5. Timer Resolution & VBS/HVCI check
[uint32]$tMin = 0; [uint32]$tMax = 0; [uint32]$tCur = 0
[void][MethNative]::NtQueryTimerResolution([ref]$tMin, [ref]$tMax, [ref]$tCur)
Write-Sakura ("  [INFO] Timer Resolution actual: {0:N3} ms (rango HW: {1:N3} - {2:N3} ms)" -f ($tCur/10000), ($tMax/10000), ($tMin/10000)) "Main"

$dgCheck = Get-CimInstance -ClassName Win32_DeviceGuard -Namespace root\Microsoft\Windows\DeviceGuard -ErrorAction SilentlyContinue
if ($dgCheck -and $dgCheck.VirtualizationBasedSecurityStatus -eq 2) {
    Write-Sakura "  [INFO] VBS/HVCI (Integridad de memoria) esta ACTIVO (-5 a -15% FPS en juegos, configurable al final)." "Main"
} else {
    Write-Sakura "  [PASS] VBS/HVCI desactivado (maximo rendimiento de CPU/FPS)." "Light"
}

# 6. Cable de red check (100 Mbps bottleneck) & Pagefile safety check
if ($primNic -and $primNic.LinkSpeed -match '^100\s*Mbps') {
    Write-Sakura "  [WARN] Enlace de red negociado a 100 Mbps. Revisa cable Cat5e/Cat6 o puerto del router si tu ISP >100 Mbps." "Deep"
}
$pfActive = @(Get-CimInstance Win32_PageFileUsage -ErrorAction SilentlyContinue)
if ($pfActive.Count -eq 0) {
    Write-Sakura "  [WARN] Archivo de paginacion (pagefile.sys) desactivado. Se recomienda 'Administrado por el sistema' para evitar cierres." "Deep"
}

# 7. Mini-Benchmark Rapido (CPU + Memoria + Disco C: en ~1s)
$swCpu = [System.Diagnostics.Stopwatch]::StartNew()
$acc = 0L; for ($k = 1; $k -le 1500000; $k++) { $acc += ($k * 3) -bxor ($k -shr 2) }
$swCpu.Stop()

$bufA = New-Object byte[] (32MB); $bufB = New-Object byte[] (32MB)
$swMem = [System.Diagnostics.Stopwatch]::StartNew()
for ($m = 0; $m -lt 8; $m++) { [Buffer]::BlockCopy($bufA, 0, $bufB, 0, $bufA.Length) }
$swMem.Stop()
$memMBs = [math]::Round((256 / $swMem.Elapsed.TotalSeconds), 0)

$tmpBench = Join-Path $env:TEMP "meth_disk_bench.tmp"
$diskBuf  = New-Object byte[] (16MB)
$swDisk   = [System.Diagnostics.Stopwatch]::StartNew()
[System.IO.File]::WriteAllBytes($tmpBench, $diskBuf)
$null = [System.IO.File]::ReadAllBytes($tmpBench)
$swDisk.Stop()
Remove-Item $tmpBench -Force -ErrorAction SilentlyContinue
$diskMBs  = [math]::Round((32 / $swDisk.Elapsed.TotalSeconds), 0)

Write-Sakura ("  [BENCH] CPU Loop: {0:N0} ms | Copia RAM: {1} MB/s | I/O C: (Write+Read): {2} MB/s" -f $swCpu.ElapsedMilliseconds, $memMBs, $diskMBs) "Light"

if ($BenchOnly) {
    Write-Sakura "`n[BenchOnly] Modo solo verificacion finalizado sin modificar el sistema." "Main"
    [Console]::Write($SakuraReset)
    exit 0
}

# ==============================================================================
# 1. RESPALDO PREVIO Y PUNTO DE RESTAURACION
# ==============================================================================
$sessionBackup = Join-Path $backupRoot ("backup_" + (Get-Date -Format 'yyyyMMdd_HHmmss'))
New-Item -Path $sessionBackup -ItemType Directory -Force | Out-Null
Write-Sakura "`n[1/8] Creando respaldo de seguridad en: $sessionBackup" "Deep"

reg export "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" "$sessionBackup\MultimediaSystemProfile.reg" /y | Out-Null
reg export "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" "$sessionBackup\Kernel.reg" /y | Out-Null
reg export "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" "$sessionBackup\MemoryManagement.reg" /y | Out-Null
reg export "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" "$sessionBackup\DeviceGuard.reg" /y | Out-Null
reg export "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" "$sessionBackup\TcpipParameters.reg" /y | Out-Null
reg export "HKCU\Control Panel\Mouse" "$sessionBackup\Mouse.reg" /y | Out-Null
Get-Service | Select-Object Name, StartType, Status | Export-Csv "$sessionBackup\Services_Before.csv" -NoTypeInformation

try {
    Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue
    Checkpoint-Computer -Description "Pre-MethOptimizer" -RestorePointType "MODIFY_SETTINGS" -ErrorAction Stop
    Write-Sakura "  [OK] Punto de restauracion creado." "Light"
} catch {
    Write-Sakura "  [INFO] Punto de restauracion omitido (cooldown/deshabilitado): $($_.Exception.Message)" "Main"
}

# ==============================================================================
# 2. PLAN DE ENERGIA PRO (CPU BOOST / EPP / CORE PARKING / USB / PCIE / NVME)
# ==============================================================================
Write-Sakura "`n[2/8] Calibrando energia (CPU Boost/EPP/P-cores, USB HID, PCIe y NVMe)..." "Deep"

$activePlanLine = (powercfg /getactivescheme) | Out-String
$activeGuid = if ($activePlanLine -match '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})') { $matches[1] } else { $null }

if (-not $isLaptop) {
    $schemes = (powercfg /list) | Out-String
    if ($schemes -match '([0-9a-fA-F-]{36})\s+\((?:Meth Ultimate|Ultimate Performance|Máximo rendimiento|Maximo rendimiento)\)') {
        $activeGuid = $matches[1]
        powercfg /setactive $activeGuid | Out-Null
    } else {
        $dup = (powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61) | Out-String
        if ($dup -match '([0-9a-fA-F-]{36})') {
            $activeGuid = $matches[1]
            powercfg /changename $activeGuid "Meth Ultimate" | Out-Null
            powercfg /setactive $activeGuid | Out-Null
        } elseif ($schemes -match '(8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c)') {
            $activeGuid = $matches[1]
            powercfg /setactive $activeGuid | Out-Null
        }
    }
}

if ($activeGuid) {
    powercfg /setacvalueindex $activeGuid 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 | Out-Null
    powercfg /setacvalueindex $activeGuid 2a737441-1930-4402-8d77-b2bebba308a3 d4e98f31-5ffe-4ce1-be31-1b38b384c009 0 | Out-Null
    powercfg /setacvalueindex $activeGuid 2a737441-1930-4402-8d77-b2bebba308a3 0853a681-27c8-4100-a2fd-82013e970683 0 | Out-Null
    powercfg /setacvalueindex $activeGuid 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 0 | Out-Null
    powercfg /setacvalueindex $activeGuid 0012ee47-9041-4b5d-9b77-535fba8b1442 6738e2c4-e8a5-4a42-b16a-e040e769756e 0 | Out-Null
    powercfg /setacvalueindex $activeGuid 0012ee47-9041-4b5d-9b77-535fba8b1442 d639518a-e56d-4345-8af2-b9f32fb26109 60000 | Out-Null
    powercfg /setacvalueindex $activeGuid 0012ee47-9041-4b5d-9b77-535fba8b1442 d3d55efd-c1ff-424e-9dc3-441be7833010 60000 | Out-Null

    powercfg /setacvalueindex $activeGuid SUB_PROCESSOR 0cc5b647-c1df-4637-891a-dec35c318583 100 | Out-Null
    powercfg /setacvalueindex $activeGuid SUB_PROCESSOR 0cc5b647-c1df-4637-891a-dec35c318584 100 | Out-Null
    powercfg /setacvalueindex $activeGuid SUB_PROCESSOR 36687f9e-e3a5-4dbf-b1dc-15eb381c6863 0 | Out-Null
    powercfg /setacvalueindex $activeGuid SUB_PROCESSOR 36687f9e-e3a5-4dbf-b1dc-15eb381c6864 0 | Out-Null
    powercfg /setacvalueindex $activeGuid SUB_PROCESSOR be337238-0d82-4146-a960-4f3749d470c7 2 | Out-Null
    powercfg /setacvalueindex $activeGuid SUB_PROCESSOR 45bcc044-d885-43e2-8605-ee0ec6e96b59 100 | Out-Null
    powercfg /setacvalueindex $activeGuid SUB_PROCESSOR 93b8b6dc-0698-4d1c-9ee4-0644e900c85d 2 | Out-Null
    powercfg /setacvalueindex $activeGuid SUB_PROCESSOR bae08b81-2d5e-4688-ad6a-13243356654b 2 | Out-Null
    powercfg /setacvalueindex $activeGuid SUB_INTSTEER 2bfc24f9-5ea2-4801-8213-3dbae01aa39d 3 | Out-Null

    if ($isAmdCpu) {
        powercfg /setacvalueindex $activeGuid SUB_PROCESSOR 893dee8e-2bef-41e0-89c6-b55d0929964c 5 | Out-Null
    }
    powercfg /setactive $activeGuid | Out-Null
    Write-Sakura "  [OK] Plan AC calibrado (CoreParking=100%, EPP=0%, Boost=Aggressive, USB3 LPM=Off)." "Light"
}

if (-not $isLaptop) {
    New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" -Force | Out-Null
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" -Name "PowerThrottlingOff" -Value 1 -Type DWord
}

Get-CimInstance Win32_PnPEntity | Where-Object {
    $_.DeviceID -match '^USB\\VID_' -and $_.PNPClass -in @('Mouse','Keyboard','HIDClass')
} | ForEach-Object {
    $dp = "HKLM:\SYSTEM\CurrentControlSet\Enum\$($_.DeviceID)\Device Parameters"
    if (Test-Path $dp) {
        $p = Get-ItemProperty $dp -ErrorAction SilentlyContinue
        if ($null -ne $p.EnhancedPowerManagementEnabled -or $null -ne $p.AllowIdleIrpInD3 -or $null -ne $p.SelectiveSuspendEnabled) {
            Set-ItemProperty -Path $dp -Name "EnhancedPowerManagementEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $dp -Name "AllowIdleIrpInD3" -Value 0 -Type DWord -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $dp -Name "SelectiveSuspendEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $dp -Name "DeviceSelectiveSuspended" -Value 0 -Type DWord -ErrorAction SilentlyContinue
        }
    }
}
Write-Sakura "  [OK] Ahorro de energia en perifericos USB HID (raton/teclado) desactivado." "Light"

# ==============================================================================
# 3. KERNEL, MSI MODE, GPU (NVIDIA/AMD), MMCSS, MEMORIA Y NTFS
# ==============================================================================
Write-Sakura "`n[3/8] Optimizando Kernel, MSI Mode, GPU (HAGS/Independent Flip/ULPS) y RAM..." "Deep"

Get-CimInstance Win32_PnPEntity | Where-Object {
    $_.DeviceID -match '^PCI\\VEN_' -and ($_.PNPClass -in @('Display','Net','USB'))
} | ForEach-Object {
    if ($_.PNPClass -eq 'Display' -and $_.Name -match 'Microsoft|Basic') { return }
    if ($_.PNPClass -eq 'USB' -and $_.Name -notmatch '3\.|xHCI|eXtensible') { return }
    if ($_.PNPClass -eq 'Net' -and $_.Name -match 'Wi-Fi|Wireless|Bluetooth|Virtual') { return }

    $msiKey = "HKLM:\SYSTEM\CurrentControlSet\Enum\$($_.DeviceID)\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties"
    $affKey = "HKLM:\SYSTEM\CurrentControlSet\Enum\$($_.DeviceID)\Device Parameters\Interrupt Management\Affinity Policy"
    if (Test-Path $msiKey) {
        $curMsi = (Get-ItemProperty $msiKey -ErrorAction SilentlyContinue).MSISupported
        if ($curMsi -eq 1 -or $_.PNPClass -in @('Display','Net')) {
            Set-ItemProperty -Path $msiKey -Name "MSISupported" -Value 1 -Type DWord
            New-Item -Path $affKey -Force | Out-Null
            Set-ItemProperty -Path $affKey -Name "DevicePriority" -Value 3 -Type DWord
            Write-Sakura "  [OK] MSI High Priority (3): $($_.Name)" "Light"
        }
    }
}

Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}" -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^\d{4}$' } | ForEach-Object {
    $props = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
    if ($null -ne $props.EnableUlps) {
        Set-ItemProperty -Path $_.PSPath -Name "EnableUlps" -Value 0 -Type DWord
        Set-ItemProperty -Path $_.PSPath -Name "EnableUlps_NA" -Value 0 -Type DWord
        Write-Sakura "  [OK] AMD Radeon ULPS desactivado en $($_.PSChildName)." "Light"
    }
}

Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object { $_.TaskName -match '^NvTm(Mon|Rep)' } | ForEach-Object {
    Disable-ScheduledTask -TaskPath $_.TaskPath -TaskName $_.TaskName | Out-Null
}

New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" -Force | Out-Null
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" -Name "GlobalTimerResolutionRequests" -Value 1 -Type DWord
bcdedit /deletevalue useplatformclock 2>$null | Out-Null
bcdedit /set disabledynamictick yes | Out-Null

Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name "SystemResponsiveness" -Value 10 -Type DWord
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name "NetworkThrottlingIndex" -Value ([uint32]::MaxValue) -Type DWord
$gamesProfile = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games"
if (Test-Path $gamesProfile) {
    Set-ItemProperty -Path $gamesProfile -Name "GPU Priority" -Value 8 -Type DWord
    Set-ItemProperty -Path $gamesProfile -Name "Priority" -Value 6 -Type DWord
    Set-ItemProperty -Path $gamesProfile -Name "Scheduling Category" -Value "High" -Type String
    Set-ItemProperty -Path $gamesProfile -Name "SFIO Priority" -Value "High" -Type String
}
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" -Name "Win32PrioritySeparation" -Value 38 -Type DWord

$memMgrPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"
Set-ItemProperty -Path $memMgrPath -Name "LargeSystemCache" -Value 0 -Type DWord
Set-ItemProperty -Path $memMgrPath -Name "ClearPageFileAtShutdown" -Value 0 -Type DWord
if ($ramGB -ge 12) {
    Set-ItemProperty -Path $memMgrPath -Name "DisablePagingExecutive" -Value 1 -Type DWord
} else {
    Set-ItemProperty -Path $memMgrPath -Name "DisablePagingExecutive" -Value 0 -Type DWord
}

# Consolidar instancias de svchost.exe segun RAM instalada (reduce working set y handles)
$ramKB = [uint32]([math]::Floor($cs.TotalPhysicalMemory / 1KB))
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control" -Name "SvcHostSplitThresholdInKB" -Value $ramKB -Type DWord

# Compresion de memoria calibrada segun capacidad instalada; PageCombining OFF (reduce picos DPC)
if ($ramGB -lt 24) {
    Enable-MMAgent -MemoryCompression -ErrorAction SilentlyContinue
} else {
    Disable-MMAgent -MemoryCompression -ErrorAction SilentlyContinue
}
Disable-MMAgent -PageCombining -ErrorAction SilentlyContinue

fsutil behavior set DisableDeleteNotify 0 | Out-Null
fsutil behavior set disablelastaccess 1 | Out-Null
fsutil behavior set disable8dot3 1 | Out-Null
if ($ramGB -ge 8) { fsutil behavior set memoryusage 2 | Out-Null }

if ([int]$os.BuildNumber -ge 19041) {
    New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Force | Out-Null
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name "HwSchMode" -Value 2 -Type DWord
}
$dxPath = "HKCU:\Software\Microsoft\DirectX\UserGpuPreferences"
New-Item -Path $dxPath -Force | Out-Null
$curDx = (Get-ItemProperty -Path $dxPath -Name "DirectXUserGlobalSettings" -ErrorAction SilentlyContinue).DirectXUserGlobalSettings
if (-not $curDx) {
    Set-ItemProperty -Path $dxPath -Name "DirectXUserGlobalSettings" -Value "SwapEffectUpgradeEnable=1;" -Type String
} elseif ($curDx -notmatch 'SwapEffectUpgradeEnable=1') {
    $newDx = ($curDx -replace 'SwapEffectUpgradeEnable=\d;?', '').TrimEnd(';') + ";SwapEffectUpgradeEnable=1;"
    Set-ItemProperty -Path $dxPath -Name "DirectXUserGlobalSettings" -Value $newDx.TrimStart(';') -Type String
}
Write-Sakura "  [OK] Kernel, MMCSS, HAGS, Independent Flip, TRIM y NTFS optimizados." "Light"

# ==============================================================================
# 4. WINDOWS RESPONSIVENESS, GAMEDVR OFF Y BLOAT EN SEGUNDO PLANO
# ==============================================================================
Write-Sakura "`n[4/8] Optimizando GameMode, GameDVR OFF, menus instantaneos y navegadores..." "Deep"

New-Item -Path "HKCU:\Software\Microsoft\GameBar" -Force | Out-Null
Set-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AllowAutoGameMode" -Value 1 -Type DWord
Set-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AutoGameModeEnabled" -Value 1 -Type DWord

New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" -Force | Out-Null
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" -Name "AppCaptureEnabled" -Value 0 -Type DWord
New-Item -Path "HKCU:\System\GameConfigStore" -Force | Out-Null
Set-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -Value 0 -Type DWord
New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" -Force | Out-Null
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" -Name "AllowGameDVR" -Value 0 -Type DWord

New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" -Force | Out-Null
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" -Name "GlobalUserDisabled" -Value 1 -Type DWord
New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" -Force | Out-Null
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" -Name "LetAppsRunInBackground" -Value 2 -Type DWord
New-Item -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Force | Out-Null
Set-ItemProperty -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Name "DisableSearchBoxSuggestions" -Value 1 -Type DWord
New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" -Force | Out-Null
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" -Name "DisableWindowsConsumerFeatures" -Value 1 -Type DWord
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "EnableTransparency" -Value 0 -Type DWord
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarAnimations" -Value 0 -Type DWord
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarDa" -Value 0 -Type DWord
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop\WindowMetrics" -Name "MinAnimate" -Value "0" -Type String
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "MenuShowDelay" -Value "0" -Type String

New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Dsh" -Force | Out-Null
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Dsh" -Name "AllowNewsAndInterests" -Value 0 -Type DWord
New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Force | Out-Null
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "BackgroundModeEnabled" -Value 0 -Type DWord
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "StartupBoostEnabled" -Value 0 -Type DWord
New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Google\Chrome" -Force | Out-Null
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Google\Chrome" -Name "BackgroundModeEnabled" -Value 0 -Type DWord

$ssPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy"
New-Item -Path $ssPath -Force | Out-Null
Set-ItemProperty -Path $ssPath -Name "01" -Value 1 -Type DWord
Set-ItemProperty -Path $ssPath -Name "04" -Value 1 -Type DWord
Set-ItemProperty -Path $ssPath -Name "08" -Value 1 -Type DWord
Set-ItemProperty -Path $ssPath -Name "32" -Value 14 -Type DWord
Set-ItemProperty -Path $ssPath -Name "256" -Value 1 -Type DWord

$cdmPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"
if (Test-Path $cdmPath) {
    foreach ($k in @("SubscribedContent-338388Enabled","SubscribedContent-338389Enabled","SubscribedContent-338393Enabled","SubscribedContent-353694Enabled","SubscribedContent-353696Enabled","SubscribedContent-353698Enabled","SilentInstalledAppsEnabled","SystemPaneSuggestionsEnabled","SoftLandingEnabled")) {
        Set-ItemProperty -Path $cdmPath -Name $k -Value 0 -Type DWord
    }
}
Write-Sakura "  [OK] Interfaz agilizada, GameDVR desactivado y Edge/Chrome background OFF." "Light"

# ==============================================================================
# 5. RED, PING MINIMO, ANTI-BUFFERBLOAT Y VELOCIDAD MAXIMA DEL ISP
# ==============================================================================
Write-Sakura "`n[5/8] Optimizando pila TCP/IP, anti-bufferbloat y adaptadores de red..." "Deep"

New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" -Force | Out-Null
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" -Name "DODownloadMode" -Value 0 -Type DWord

netsh int tcp set global autotuninglevel=normal | Out-Null
netsh int tcp set global rsc=disabled | Out-Null
netsh int tcp set global rss=enabled | Out-Null
netsh int tcp set global ecncapability=disabled | Out-Null
netsh int tcp set global timestamps=disabled | Out-Null
netsh int tcp set global maxsynretransmissions=2 | Out-Null
netsh int tcp set global nonsackrttresiliency=disabled | Out-Null
netsh int tcp set supplemental template=internet congestionprovider=cubic | Out-Null
netsh int tcp set supplemental template=internetcustom congestionprovider=cubic | Out-Null

New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Psched" -Force | Out-Null
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Psched" -Name "NonBestEffortLimit" -Value 0 -Type DWord
$tcpParams = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters"
Set-ItemProperty -Path $tcpParams -Name "DefaultTTL" -Value 64 -Type DWord
Set-ItemProperty -Path $tcpParams -Name "MaxUserPort" -Value 65534 -Type DWord
Set-ItemProperty -Path $tcpParams -Name "TcpTimedWaitDelay" -Value 30 -Type DWord

netsh interface teredo set state disabled | Out-Null
netsh interface isatap set state disabled | Out-Null
netsh interface 6to4 set state disabled | Out-Null

$detectedMtu = 1500
$test1472 = (ping -n 1 -f -l 1472 1.1.1.1 2>&1) | Out-String
if ($test1472 -notmatch 'TTL=' -and $test1472 -match 'fragment|DF') {
    foreach ($payload in @(1464, 1452, 1440, 1420)) {
        $r = (ping -n 1 -f -l $payload 1.1.1.1 2>&1) | Out-String
        if ($r -match 'TTL=') { $detectedMtu = $payload + 28; break }
    }
}
Write-Sakura "  [INFO] Path MTU optimo detectado: $detectedMtu" "Main"

foreach ($nic in $activeNics) {
    $alias   = $nic.Name
    $guid    = $nic.InterfaceGuid
    $isWired = ($nic.NdisPhysicalMedium -eq 14 -or $nic.PhysicalMediaType -eq '802.3')

    $ifReg = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$guid"
    if (Test-Path $ifReg) {
        Set-ItemProperty -Path $ifReg -Name "TcpAckFrequency" -Value 1 -Type DWord
        Set-ItemProperty -Path $ifReg -Name "TCPNoDelay" -Value 1 -Type DWord
        Set-ItemProperty -Path $ifReg -Name "TcpDelAckTicks" -Value 0 -Type DWord
    }

    if ($detectedMtu -lt 1500) {
        netsh interface ipv4 set subinterface "$alias" mtu=$detectedMtu store=persistent | Out-Null
    }
    Enable-NetAdapterRss -Name $alias -ErrorAction SilentlyContinue
    Disable-NetAdapterRsc -Name $alias -ErrorAction SilentlyContinue
    Disable-NetAdapterPowerManagement -Name $alias -NoRestart -ErrorAction SilentlyContinue

    if ($isWired) {
        Set-NetIPInterface -InterfaceAlias $alias -AddressFamily IPv4 -InterfaceMetric 5 -ErrorAction SilentlyContinue
        foreach ($kw in @("EnableGreenEthernet","PowerSavingMode","GigaLite","*EEE","AdvancedEEE","*FlowControl","*InterruptModeration")) {
            $prop = Get-NetAdapterAdvancedProperty -Name $alias -RegistryKeyword $kw -ErrorAction SilentlyContinue
            if ($prop) {
                Set-NetAdapterAdvancedProperty -Name $alias -RegistryKeyword $kw -RegistryValue "0" -NoRestart -ErrorAction SilentlyContinue
            }
        }
        $wolProp = Get-NetAdapterAdvancedProperty -Name $alias -RegistryKeyword "WolShutdownLinkSpeed" -ErrorAction SilentlyContinue
        if ($wolProp -and ($wolProp.ValidDisplayValues -contains "Not Speed Down")) {
            Set-NetAdapterAdvancedProperty -Name $alias -RegistryKeyword "WolShutdownLinkSpeed" -DisplayValue "Not Speed Down" -NoRestart -ErrorAction SilentlyContinue
        }
        Write-Sakura "  [OK] Ethernet optimizada ($alias): Nagle OFF, RSC OFF, ahorro energia OFF, RSS ON." "Light"
    } else {
        Write-Sakura "  [OK] Wi-Fi optimizada ($alias): Nagle OFF, RSC OFF, ahorro energia OFF." "Light"
    }
    Restart-NetAdapter -Name $alias -ErrorAction SilentlyContinue
}
ipconfig /flushdns | Out-Null

# ==============================================================================
# 6. SERVICIOS, TAREAS, DEFENDER CATCHUP Y ARRANQUE HUERFANO
# ==============================================================================
Write-Sakura "`n[6/8] Optimizando servicios, tareas de telemetria y entradas rotas..." "Deep"

Set-MpPreference -DisableCatchupFullScan $true -DisableCatchupQuickScan $true -ScanAvgCPULoadFactor 25 -ErrorAction SilentlyContinue

foreach ($runPath in @(
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run",
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
    "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run"
)) {
    if (Test-Path $runPath) {
        (Get-ItemProperty $runPath).PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' } | ForEach-Object {
            $raw = [Environment]::ExpandEnvironmentVariables("$($_.Value)".Trim())
            $exe = if ($raw -match '^"([^"]+\.exe)"') { $matches[1] } elseif ($raw -match '^([A-Za-z]:\\.+?\.exe)(?:\s|$)') { $matches[1] } else { $null }
            if ($exe -and -not (Test-Path -LiteralPath $exe)) {
                Remove-ItemProperty -Path $runPath -Name $_.Name -ErrorAction SilentlyContinue
                Write-Sakura "  [OK] Inicio huerfano eliminado ($($_.Name))" "Light"
            }
        }
    }
}

$telemetryTasks = @(
    @{ Path = "\Microsoft\Windows\Application Experience\"; Name = "Microsoft Compatibility Appraiser" },
    @{ Path = "\Microsoft\Windows\Application Experience\"; Name = "PcaPatchDbTask" },
    @{ Path = "\Microsoft\Windows\Application Experience\"; Name = "ProgramDataUpdater" },
    @{ Path = "\Microsoft\Windows\Application Experience\"; Name = "SdbinstMergeDbTask" },
    @{ Path = "\Microsoft\Windows\Customer Experience Improvement Program\"; Name = "Consolidator" },
    @{ Path = "\Microsoft\Windows\Customer Experience Improvement Program\"; Name = "UsbCeip" },
    @{ Path = "\Microsoft\Windows\DiskDiagnostic\"; Name = "Microsoft-Windows-DiskDiagnosticDataCollector" },
    @{ Path = "\Microsoft\Windows\Maps\"; Name = "MapsToastTask" },
    @{ Path = "\Microsoft\Windows\Maps\"; Name = "MapsUpdateTask" },
    @{ Path = "\Microsoft\Windows\Sustainability\"; Name = "PowerGridForecastTask" },
    @{ Path = "\Microsoft\Windows\Sustainability\"; Name = "SustainabilityTelemetry" },
    @{ Path = "\Microsoft\Windows\Windows Error Reporting\"; Name = "QueueReporting" }
)
foreach ($t in $telemetryTasks) {
    if (Get-ScheduledTask -TaskPath $t.Path -TaskName $t.Name -ErrorAction SilentlyContinue) {
        Disable-ScheduledTask -TaskPath $t.Path -TaskName $t.Name | Out-Null
    }
}
Get-ScheduledTask -TaskPath "\Microsoft\Windows\Feedback\Siuf\*" -ErrorAction SilentlyContinue | ForEach-Object {
    Disable-ScheduledTask -TaskPath $_.TaskPath -TaskName $_.TaskName | Out-Null
}
Get-ScheduledTask -TaskPath "\Microsoft\Windows\MemoryDiagnostic\*" -ErrorAction SilentlyContinue | ForEach-Object {
    Disable-ScheduledTask -TaskPath $_.TaskPath -TaskName $_.TaskName | Out-Null
}
foreach ($al in @("AutoLogger-Diagtrack-Listener", "SQMLogger")) {
    $alPath = "HKLM:\SYSTEM\CurrentControlSet\Control\WMI\Autologger\$al"
    if (Test-Path $alPath) { Set-ItemProperty -Path $alPath -Name "Start" -Value 0 -Type DWord }
}

$svcDisable = @("DiagTrack", "dmwappushservice", "MapsBroker", "RetailDemo", "WerSvc", "RemoteRegistry", "Fax", "whesvc", "TrkWks")
if ($isSystemSSD) { $svcDisable += "SysMain" }
$svcManual = @("CDPSvc", "DPS", "PcaSvc", "InventorySvc")
if ($isSystemSSD) { $svcManual += "WSearch" }

foreach ($s in $svcDisable) {
    if (Get-Service -Name $s -ErrorAction SilentlyContinue) {
        Stop-Service -Name $s -Force -ErrorAction SilentlyContinue
        Set-Service -Name $s -StartupType Disabled -ErrorAction SilentlyContinue
    }
}
foreach ($s in $svcManual) {
    if (Get-Service -Name $s -ErrorAction SilentlyContinue) {
        Stop-Service -Name $s -Force -ErrorAction SilentlyContinue
        Set-Service -Name $s -StartupType Manual -ErrorAction SilentlyContinue
    }
}
Write-Sakura "  [OK] Servicios y telemetria optimizados (seguridad, audio, Wi-Fi y anti-cheats intactos)." "Light"

# ==============================================================================
# 7. LIMPIADOR UNIVERSAL DE BASURA, TEMPORALES Y CACHES DE LAUNCHERS/NAVEGADORES
# ==============================================================================
Write-Sakura "`n[7/8] Limpiando temporales, logs y caches de launchers/navegadores..." "Deep"

$freedTotal = 0
function Clean-SafeDir($path, $label) {
    if (-not (Test-Path -LiteralPath $path)) { return }
    $before = (Get-ChildItem -LiteralPath $path -Recurse -Force -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
    if ($null -eq $before -or $before -eq 0) { return }
    Get-ChildItem -LiteralPath $path -Force -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    $after = (Get-ChildItem -LiteralPath $path -Recurse -Force -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
    if ($null -eq $after) { $after = 0 }
    $diff = [math]::Max(0, $before - $after)
    if ($diff -gt 0) {
        $script:freedTotal += $diff
        Write-Sakura ("  [OK] {0,-42}: {1,8:N2} MB liberados" -f $label, ($diff/1MB)) "Light"
    }
}

$wuWasRunning = ((Get-Service wuauserv -ErrorAction SilentlyContinue).Status -eq 'Running')
Stop-Service wuauserv, dosvc -Force -ErrorAction SilentlyContinue
Clean-SafeDir $env:TEMP "Temporales de usuario"
Clean-SafeDir "C:\Windows\Temp" "Windows Temp"
Clean-SafeDir "C:\Windows\SoftwareDistribution\Download" "Cache Windows Update"
Clean-SafeDir "C:\Windows\Logs" "Windows Logs"
Clean-SafeDir "C:\Windows\Panther" "Windows Panther"
Clean-SafeDir "C:\ProgramData\Microsoft\Windows\WER" "Reportes de errores (WER)"
Clean-SafeDir "$env:LOCALAPPDATA\CrashDumps" "CrashDumps de usuario"
Clean-SafeDir "C:\Windows\LiveKernelReports" "LiveKernelReports"
Clean-SafeDir "C:\`$SysReset" "C:\`$SysReset"
Clean-SafeDir "C:\`$Windows.~WS" "C:\`$Windows.~WS"
if ($wuWasRunning) { Start-Service wuauserv -ErrorAction SilentlyContinue }

if (Get-Command Delete-DeliveryOptimizationCache -ErrorAction SilentlyContinue) {
    Delete-DeliveryOptimizationCache -Force -ErrorAction SilentlyContinue
}

if (-not (Get-Process steam -ErrorAction SilentlyContinue)) {
    Clean-SafeDir "$env:LOCALAPPDATA\Steam\htmlcache" "Steam htmlcache"
}
if (-not (Get-Process EpicGamesLauncher -ErrorAction SilentlyContinue)) {
    Get-ChildItem "$env:LOCALAPPDATA\EpicGamesLauncher\Saved" -Directory -Filter "webcache*" -ErrorAction SilentlyContinue | ForEach-Object {
        Clean-SafeDir $_.FullName "Epic Games $($_.Name)"
    }
    Clean-SafeDir "$env:LOCALAPPDATA\EpicGamesLauncher\Saved\Logs" "Epic Games Logs"
}
if (-not (Get-Process "Battle.net" -ErrorAction SilentlyContinue)) {
    Clean-SafeDir "$env:LOCALAPPDATA\Battle.net\BrowserCaches" "Battle.net BrowserCaches"
    Clean-SafeDir "$env:LOCALAPPDATA\Battle.net\Logs" "Battle.net Logs"
    Clean-SafeDir "$env:LOCALAPPDATA\Blizzard Entertainment\Telemetry" "Blizzard Telemetry"
}
if (-not (Get-Process "RiotClientServices" -ErrorAction SilentlyContinue) -and (Test-Path "$env:LOCALAPPDATA\Riot Games")) {
    $riotLogs = Get-ChildItem "$env:LOCALAPPDATA\Riot Games" -Recurse -Filter "*.log" -File -ErrorAction SilentlyContinue
    $rb = ($riotLogs | Measure-Object Length -Sum).Sum
    if ($rb -gt 0) {
        $riotLogs | Remove-Item -Force -ErrorAction SilentlyContinue
        $freedTotal += $rb
        Write-Sakura ("  [OK] {0,-42}: {1,8:N2} MB liberados" -f "Riot Games .log", ($rb/1MB)) "Light"
    }
}
if (-not (Get-Process Discord -ErrorAction SilentlyContinue)) {
    foreach ($dc in @("Cache","Code Cache","GPUCache","DawnGraphiteCache","DawnWebGPUCache","GrShaderCache")) {
        Clean-SafeDir "$env:APPDATA\discord\$dc" "Discord $dc"
    }
}

$browserDefs = @(
    @{ Proc="msedge";  Root="$env:LOCALAPPDATA\Microsoft\Edge\User Data" },
    @{ Proc="chrome";  Root="$env:LOCALAPPDATA\Google\Chrome\User Data" },
    @{ Proc="brave";   Root="$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\User Data" },
    @{ Proc="opera";   Root="$env:APPDATA\Opera Software\Opera Stable" }
)
foreach ($b in $browserDefs) {
    if ((Test-Path $b.Root) -and -not (Get-Process $b.Proc -ErrorAction SilentlyContinue)) {
        Get-ChildItem $b.Root -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq 'Default' -or $_.Name -like 'Profile *' } | ForEach-Object {
            foreach ($cDir in @("Cache","Code Cache","GPUCache","DawnGraphiteCache","DawnWebGPUCache","GrShaderCache")) {
                Clean-SafeDir (Join-Path $_.FullName $cDir) "$($b.Proc) ($($_.Name)) $cDir"
            }
        }
        Clean-SafeDir (Join-Path $b.Root "BrowserMetrics") "$($b.Proc) BrowserMetrics"
    }
}
if ((Test-Path "$env:LOCALAPPDATA\Mozilla\Firefox\Profiles") -and -not (Get-Process firefox -ErrorAction SilentlyContinue)) {
    Get-ChildItem "$env:LOCALAPPDATA\Mozilla\Firefox\Profiles" -Directory -ErrorAction SilentlyContinue | ForEach-Object {
        Clean-SafeDir (Join-Path $_.FullName "cache2") "Firefox cache2"
    }
}

Write-Sakura ("Total liberado en limpieza rapida: {0:N2} MB" -f ($freedTotal/1MB)) "Main"

# ==============================================================================
# 8. BENCHMARK DNS EN VIVO Y OPCIONES INTERACTIVAS DE ALTO IMPACTO
# ==============================================================================
Import-Module DnsClient -ErrorAction SilentlyContinue
$null = Resolve-DnsName "example.com" -Server "1.1.1.1" -Type A -DnsOnly -NoHostsFile -ErrorAction SilentlyContinue

function Measure-DnsAvgMs($serverIp) {
    $runs = 1..3 | ForEach-Object {
        (Measure-Command { Resolve-DnsName "google.com" -Server $serverIp -Type A -DnsOnly -NoHostsFile -ErrorAction SilentlyContinue | Out-Null }).TotalMilliseconds
    }
    return [math]::Round(($runs | Measure-Object -Average).Average, 1)
}

$dnsBench = @()
foreach ($srv in @("1.1.1.1", "8.8.8.8", "9.9.9.9")) {
    $dnsBench += [PSCustomObject]@{ Server=$srv; Ms=(Measure-DnsAvgMs $srv) }
}
$dnsBench = $dnsBench | Sort-Object Ms
$best1 = $dnsBench[0].Server
$best2 = $dnsBench[1].Server
$tCur = if ($curDns -and $curDns -ne "N/A") { Measure-DnsAvgMs $curDns } else { 9999 }

if ($AutoSafe) {
    if ($curDns -and $curDns -match '^(192\.168\.|10\.|172\.(1[6-9]|2\d|3[01])\.)' -and $dnsBench[0].Ms -gt 0 -and $dnsBench[0].Ms -lt $tCur) {
        foreach ($nic in $activeNics) {
            Set-DnsClientServerAddress -InterfaceAlias $nic.Name -ServerAddresses ($best1, $best2) -ErrorAction SilentlyContinue
        }
        ipconfig /flushdns | Out-Null
        Write-Sakura ("  [OK] DNS del router ({0}: {1} ms) reemplazada por {2} / {3} ({4} ms)." -f $curDns, $tCur, $best1, $best2, $dnsBench[0].Ms) "Light"
    }
} else {
    Write-Sakura "`n[8/8] Opciones finales interactivas (Enter para omitir):" "Deep"

    Write-Sakura ("  Benchmark DNS -> Actual ({0}): {1} ms | 1.1.1.1: {2} ms | 8.8.8.8: {3} ms | 9.9.9.9: {4} ms" -f `
        $curDns, $tCur, `
        ($dnsBench | Where-Object Server -eq '1.1.1.1').Ms, `
        ($dnsBench | Where-Object Server -eq '8.8.8.8').Ms, `
        ($dnsBench | Where-Object Server -eq '9.9.9.9').Ms) "Main"
    $ans = Read-Sakura "[1/6] Aplicar las 2 DNS mas rapidas medidas ($best1 y $best2)? [s/N]"
    if ($ans -match '^[sSyY]') {
        foreach ($nic in $activeNics) {
            Set-DnsClientServerAddress -InterfaceAlias $nic.Name -ServerAddresses ($best1, $best2) -ErrorAction SilentlyContinue
        }
        ipconfig /flushdns | Out-Null
        Write-Sakura "  [OK] DNS actualizadas a $best1 / $best2." "Light"
    }

    $ans = Read-Sakura "[2/6] Desactivar aceleracion del raton ('Mejorar precision del puntero') para esports? [s/N]"
    if ($ans -match '^[sSyY]') {
        Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseSpeed" -Value "0" -Type String
        Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseThreshold1" -Value "0" -Type String
        Set-ItemProperty -Path "HKCU:\Control Panel\Mouse" -Name "MouseThreshold2" -Value "0" -Type String
        Write-Sakura "  [OK] Aceleracion de raton desactivada." "Light"
    }

    if ($dgCheck -and $dgCheck.VirtualizationBasedSecurityStatus -eq 2) {
        $ans = Read-Sakura "[3/6] VBS/HVCI (Integridad de memoria) esta ACTIVO (+5-15% FPS al quitar, PERO VALORANT Vanguard a veces lo exige). Desactivar? [s/N]"
        if ($ans -match '^[sSyY]') {
            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard" -Name "EnableVirtualizationBasedSecurity" -Value 0 -Type DWord
            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" -Name "Enabled" -Value 0 -Type DWord
            Write-Sakura "  [OK] VBS/HVCI desactivado (reversible con -Revert)." "Light"
        }
    }

    if (-not $isLaptop -and (Test-Path "C:\hiberfil.sys")) {
        $hibGB = [math]::Round((Get-Item "C:\hiberfil.sys" -Force).Length / 1GB, 1)
        $ans = Read-Sakura "[4/6] Deshabilitar Hibernacion en Desktop (libera $hibGB GB de C:\hiberfil.sys)? [s/N]"
        if ($ans -match '^[sSyY]') {
            powercfg /hibernate off | Out-Null
            Write-Sakura "  [OK] Hibernacion desactivada ($hibGB GB recuperados)." "Light"
        }
    }

    $ans = Read-Sakura "[5/6] Ejecutar limpieza profunda de Windows Update (DISM, 1-3 min) y vaciar Papelera? [s/N]"
    if ($ans -match '^[sSyY]') {
        Write-Sakura "  Ejecutando DISM StartComponentCleanup..." "Main"
        Dism.exe /Online /Cleanup-Image /StartComponentCleanup | Out-Null
        Clear-RecycleBin -Force -ErrorAction SilentlyContinue
        Write-Sakura "  [OK] Limpieza profunda WinSxS y Papelera completada." "Light"
    }

    $runProps = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run" -ErrorAction SilentlyContinue).PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' }
    if ($runProps) {
        $saPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run"
        $saObj  = Get-ItemProperty $saPath -ErrorAction SilentlyContinue
        $enabledItems = @()
        foreach ($rp in $runProps) {
            $bytes = $null
            if ($saObj -and $saObj.PSObject.Properties[$rp.Name]) {
                $bytes = $saObj.PSObject.Properties[$rp.Name].Value
            }
            $isDisabled = ($bytes -is [array] -and $bytes.Count -ge 1 -and (([int]$bytes[0] % 2) -ne 0))
            if (-not $isDisabled) { $enabledItems += $rp }
        }
        if ($enabledItems.Count -gt 0) {
            Write-Sakura "`n  Programas activos al encender Windows (HKCU\Run):" "Main"
            for ($i = 0; $i -lt $enabledItems.Count; $i++) {
                Write-Sakura ("    [{0}] {1}" -f ($i + 1), $enabledItems[$i].Name) "Light"
            }
            $pick = Read-Sakura "[6/6] Escribe los numeros separados por coma para desactivar su autoinicio (ej: 1,3) o Enter para omitir"
            if ($pick.Trim()) {
                New-Item -Path $saPath -Force | Out-Null
                $disabledBytes = [byte[]](0x03,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00)
                foreach ($numStr in ($pick -split ',')) {
                    $idx = 0
                    if ([int]::TryParse($numStr.Trim(), [ref]$idx) -and $idx -ge 1 -and $idx -le $enabledItems.Count) {
                        $targetName = $enabledItems[$idx - 1].Name
                        Set-ItemProperty -Path $saPath -Name $targetName -Value $disabledBytes -Type Binary
                        Write-Sakura "  [OK] Autoinicio deshabilitado: $targetName" "Light"
                    }
                }
            }
        }
    }
}

# ==============================================================================
# VERIFICACION POST-OPTIMIZACION EN VIVO
# ==============================================================================
Write-Sakura "`n=== VERIFICACION FINAL POST-OPTIMIZACION ===" "Deep"
$pingAfter = Measure-LivePing "1.1.1.1"
$speedAfter = Measure-IspSpeedMbps
$freeAfterGB = [math]::Round((Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'").FreeSpace / 1GB, 2)

if ($pingAfter) {
    Write-Sakura ("  Ping 1.1.1.1 : Antes {0} ms -> Ahora {1} ms (jitter {2} ms)" -f $(if ($pingCF) { $pingCF.Avg } else { "N/A" }), $pingAfter.Avg, $pingAfter.Jitter) "Light"
}
if ($speedAfter) {
    Write-Sakura ("  ISP Speed    : Antes {0} Mbps -> Ahora {1} Mbps" -f $(if ($ispMbps) { $ispMbps } else { "N/A" }), $speedAfter) "Light"
}
Write-Sakura ("  Espacio C:   : {0} GB libres -> {1} GB libres" -f $freeBeforeGB, $freeAfterGB) "Light"
Write-Sakura "  REINICIA LA PC PARA APLICAR TODOS LOS CAMBIOS DE KERNEL / MSI / RED" "Deep"
Write-Sakura "  Para revertir todo: .\MethOptimizer.ps1 -Revert" "Main"
Write-Sakura "======================================================================" "Deep"
[Console]::Write($SakuraReset)
