# METH — Sakura Edition (`by methish`)

An all-in-one, hardware-aware **Windows 10/11 gaming optimizer, network tuner, hardware verifier, and system cleaner** written in pure PowerShell 5.1+ with **zero external dependencies**.

Features a **Sakura Pink (`#FFB7C5`) fastfetch-style dashboard** with live ping/jitter, Cloudflare ISP download speed test, hardware bottleneck checks, automated safety backups, and a one-command `-Revert` mode.

```text
  ███╗   ███╗███████╗████████╗██╗  ██╗   User@Host : user@PC (Desktop)
  ████╗ ████║██╔════╝╚══██╔══╝██║  ██║   OS        : Windows 11 Pro (Build 26300)
  ██╔████╔██║█████╗     ██║   ███████║   Board     : Gigabyte B650 GAMING X AX (BIOS FB4)
  ██║╚██╔╝██║██╔══╝     ██║   ██╔══██║   CPU       : AMD Ryzen 5 7500F (6C/12T)
  ██║ ╚═╝ ██║███████╗   ██║   ██║  ██║   GPU       : NVIDIA GeForce RTX 5060
  ╚═╝     ╚═╝╚══════╝   ╚═╝   ╚═╝  ╚═╝   Display   : 1920x1080 @ 200Hz (Max: 200Hz)
          ✿ sakura edition ✿             Memory    : 15.6 GB (2x8GB @ 6000 MT/s)
             by  methish                 Disk C:   : Samsung SSD 990 PRO 1TB [SSD]
                                         Network   : Ethernet | 1 Gbps | MTU 1492 | DNS 1.1.1.1
                                         Ping      : 1.1.1.1: 34.2 ms (jitter 1 ms) | Router: 1 ms
                                         ISP Speed : 142.3 Mbps (Cloudflare Live Stream)
```

---

## Quick Start (One-Line PowerShell Command)

No `.cmd` launcher or manual cloning required. Open **PowerShell / Terminal as Administrator** (`Win + X`) and paste the command you want:

> Replace `MethX0/meth-optimizer` with your actual GitHub username and repository name.

### Interactive Mode (Recommended)
Shows the Sakura fastfetch dashboard, runs the hardware audit & mini-benchmark, applies all safe optimizations & cleanup, and prompts you for 6 optional high-impact choices:
```powershell
$p="$env:TEMP\MethOptimizer.ps1"; Invoke-WebRequest "https://raw.githubusercontent.com/MethX0/meth-optimizer/main/MethOptimizer.ps1" -OutFile $p -UseBasicParsing; powershell -NoProfile -ExecutionPolicy Bypass -File $p
```

### Safe Automatic Mode (`-AutoSafe`)
Applies all safe system, network, GPU/CPU, and cleanup optimizations automatically without interactive prompts (and switches router DNS to the fastest measured public DNS if faster):
```powershell
$p="$env:TEMP\MethOptimizer.ps1"; Invoke-WebRequest "https://raw.githubusercontent.com/MethX0/meth-optimizer/main/MethOptimizer.ps1" -OutFile $p -UseBasicParsing; powershell -NoProfile -ExecutionPolicy Bypass -File $p -AutoSafe
```

### Benchmark & Hardware Audit Only (`-BenchOnly`)
Read-only mode. Displays the Sakura fastfetch summary, live ping, ISP download speed, hardware checks, and CPU/RAM/Disk mini-benchmark **without modifying any setting**:
```powershell
$p="$env:TEMP\MethOptimizer.ps1"; Invoke-WebRequest "https://raw.githubusercontent.com/MethX0/meth-optimizer/main/MethOptimizer.ps1" -OutFile $p -UseBasicParsing; powershell -NoProfile -ExecutionPolicy Bypass -File $p -BenchOnly
```

### Revert Changes (`-Revert`)
Restores the main power, kernel, network, visual, Defender, service, and VBS/HVCI settings back to Windows defaults:
```powershell
$p="$env:TEMP\MethOptimizer.ps1"; if (-not (Test-Path $p)) { Invoke-WebRequest "https://raw.githubusercontent.com/MethX0/meth-optimizer/main/MethOptimizer.ps1" -OutFile $p -UseBasicParsing }; powershell -NoProfile -ExecutionPolicy Bypass -File $p -Revert
```

*(Why download to `$env:TEMP` instead of `irm | iex`? PowerShell 5.1 can mis-decode UTF-8 box-drawing characters or choke on UTF-8 BOM when piping directly into `iex`, and running from a file enables clean UAC auto-elevation.)*

---

## Command Flags Summary

| Flag | Elevation Required | Modifies System | Description |
| --- | :---: | :---: | --- |
| *(none)* | Yes (UAC) | Yes | Full run: dashboard + hardware audit + safe tweaks + cleanup + 6 interactive prompts + post-run check. |
| `-AutoSafe` | Yes (UAC) | Yes | Full safe optimization + cleanup + auto DNS (if router DNS is slower) with zero prompts. |
| `-BenchOnly` | No | **No** | Read-only fastfetch dashboard, live ping/speed test, hardware audit, and quick benchmark. |
| `-Revert` | Yes (UAC) | Yes | Restores modified registry keys, TCP/IP & NIC properties, services, Defender scan settings, and VBS/HVCI. |

---

## What It Does (Step by Step)

### 0. Live Hardware Dashboard & Audit
- **System Info (`fastfetch`-style):** Host, OS/Build, Motherboard/BIOS, CPU, GPU/Driver, Display resolution & refresh rate (`EnumDisplaySettingsW`), RAM speed & channel count, `C:` drive model/media/free space, active NIC link speed, MTU (`NlMtu`), DNS, live ping + jitter (`1.1.1.1` & router), and a 3-second Cloudflare download speed test.
- **Automated Bottleneck Checks:**
  - Single-channel RAM / base JEDEC speeds (missing XMP/EXPO)
  - Monitor running below its maximum native refresh rate
  - NVIDIA PCIe link width/gen & GPU temperature (`nvidia-smi`)
  - NTFS SSD TRIM status (`DisableDeleteNotify`) & low free disk space (`< 15%`)
  - Current kernel timer resolution (`NtQueryTimerResolution`) & VBS/HVCI status
  - Ethernet negotiated at `100 Mbps` (cable/port warning)
- **Quick Mini-Benchmark:** CPU integer loop, 256 MB RAM block copy throughput, and 32 MB `C:` write+read I/O test.

### 1. Automatic Safety Backup
- Exports modified registry hives (`MultimediaSystemProfile`, `Kernel`, `MemoryManagement`, `DeviceGuard`, `TcpipParameters`, `Mouse`) and a CSV snapshot of all Windows services to `%USERPROFILE%\MethOptimizer_Backup\backup_<timestamp>`.
- Attempts to create a Windows System Restore Point (`Pre-MethOptimizer`).

### 2. Power Plan, CPU & Peripherals (Hardware-Aware)
- **Desktop vs. Laptop detection:** Creates/activates a `Meth Ultimate` power plan on desktops (and disables `PowerThrottling`). On laptops, optimizes **AC (plugged-in) values only** to protect battery life.
- **CPU Scheduling & Boost:** Disables core parking (`CPMINCORES`/`CPMINCORES1 = 100%`), sets `PERFEPP = 0%`, `PERFBOOSTMODE = Aggressive (2)`, `PERFBOOSTPOL = 100%`, prefers P-cores on hybrid Intel CPUs (`SCHEDPOLICY = 2`, `SHORTSCHEDPOLICY = 2`), and sets `Interrupt Steering Mode = 3`. On AMD Ryzen, keeps minimum processor state at `5%` for optimal Precision Boost / PBO behavior.
- **USB & NVMe Latency:** Disables USB Selective Suspend, USB 3 Link Power Management, Hub Suspend Timeout, PCIe ASPM, and per-device USB HID power saving (`EnhancedPowerManagementEnabled`, `AllowIdleIrpInD3`, `SelectiveSuspendEnabled`) on mice, keyboards, and HID devices. Raises NVMe idle timeouts to `60,000 ms`.

### 3. Kernel, GPU, MSI Mode & Memory
- **MSI Mode (`DevicePriority = 3`):** Enables Message Signaled Interrupts with High Priority on dedicated GPUs, wired Ethernet NICs, and USB 3.x / xHCI controllers.
- **AMD Radeon ULPS Off:** Disables `EnableUlps` when present to avoid clock drops and micro-stutter.
- **NVIDIA Telemetry Tasks:** Disables `NvTmMon*` / `NvTmRep*` tasks without touching NVIDIA Control Panel.
- **Kernel & Timer:** Sets `GlobalTimerResolutionRequests = 1`, `bcdedit /set disabledynamictick yes`, and deletes forced HPET (`useplatformclock`) if present.
- **MMCSS & Priority:** `SystemResponsiveness = 10`, `NetworkThrottlingIndex = 0xFFFFFFFF`, `Games` profile (`Priority = 6`, `GPU Priority = 8`, `Scheduling Category = High`, `SFIO Priority = High`), and `Win32PrioritySeparation = 38` (`0x26`).
- **Graphics Latency:** Enables Hardware-Accelerated GPU Scheduling (`HwSchMode = 2` on Win10 2004+/Win11) and Windowed Game Optimizations / Independent Flip (`SwapEffectUpgradeEnable = 1`).
- **Memory & NTFS:** Sets `DisablePagingExecutive = 1` (only on systems with `>= 12 GB` RAM), disables Page Combining, enables NTFS TRIM (`DisableDeleteNotify = 0`), sets `disablelastaccess = 1`, `disable8dot3 = 1`, and `memoryusage = 2` (`>= 8 GB` RAM).

### 4. Windows Responsiveness & Background Bloat
- Enables **Game Mode** and disables **GameDVR** background recording (`AppCaptureEnabled = 0`, `GameDVR_Enabled = 0`, `AllowGameDVR = 0`).
- Disables background apps (`GlobalUserDisabled = 1`), transparency, taskbar/window animations, Widgets (`TaskbarDa = 0`, `AllowNewsAndInterests = 0`), and sets `MenuShowDelay = 0`.
- Disables Edge/Chrome background mode and startup boost via policy.
- Enables **Storage Sense** (auto-cleans temp files older than 14 days) and disables `ContentDeliveryManager` ads/suggestions.

### 5. Network, Low Ping & Max ISP Throughput
- **Anti-Bufferbloat:** Sets Delivery Optimization to `DODownloadMode = 0` so Windows Update doesn't upload P2P in the background while gaming.
- **TCP/IP Stack (No Bandwidth-Capping Myths):** Preserves `AutoTuningLevel = normal` and `CUBIC` congestion control to maintain full ISP download speeds while disabling `RSC` (packet coalescing jitter), `ECN`, `Timestamps`, `NonSackRttResiliency`, and lowering `MaxSynRetransmissions` to `2`.
- **QoS & Legacy Tunnels:** Sets `NonBestEffortLimit = 0`, `DefaultTTL = 64`, `MaxUserPort = 65534`, `TcpTimedWaitDelay = 30`, and disables `Teredo`, `ISATAP`, and `6to4`.
- **Dynamic Path MTU Discovery:** Probes `1.1.1.1` with the Don't Fragment (`-f`) flag to detect the true ISP MTU (keeps `1500` when supported, or sets `1492`/`1480`/etc. only when fragmentation occurs).
- **NIC Tuning:** Disables Nagle's Algorithm (`TcpAckFrequency = 1`, `TCPNoDelay = 1`, `TcpDelAckTicks = 0`), disables `RSC`, enables `RSS`, disables NIC power management, and turns off Ethernet jitter/power-saving features (`Green Ethernet`, `Power Saving Mode`, `GigaLite`, `EEE`, `Flow Control`, `Interrupt Moderation`).

### 6. Services, Telemetry & Orphaned Startup Entries
- Keeps Microsoft Defender 100% active while disabling disruptive catch-up scans during gameplay (`DisableCatchupFullScan = $true`, `DisableCatchupQuickScan = $true`, `ScanAvgCPULoadFactor = 25`).
- Removes broken `Run` registry entries whose target `.exe` no longer exists on disk.
- Disables safe telemetry scheduled tasks and `AutoLogger-Diagtrack-Listener` / `SQMLogger`.
- Adjusts safe background services (`DiagTrack`, `dmwappushservice`, `MapsBroker`, `RetailDemo`, `WerSvc`, `RemoteRegistry`, `Fax`, `whesvc`, `TrkWks`), and sets `SysMain` → Disabled / `WSearch` → Manual **only when `C:` is an SSD/NVMe**.

### 7. Universal Junk & Cache Cleaner
- Cleans `%TEMP%`, `C:\Windows\Temp`, `SoftwareDistribution\Download`, `C:\Windows\Logs`, `C:\Windows\Panther`, `WER`, `CrashDumps`, `LiveKernelReports`, `C:\$SysReset`, `C:\$Windows.~WS`, and Delivery Optimization cache.
- Cleans caches/logs for **Steam**, **Epic Games**, **Battle.net**, **Riot Games (`.log`)**, and **Discord** (only if closed).
- Cleans HTTP/JS caches only for **Edge**, **Chrome**, **Brave**, **Opera**, and **Firefox** (only if closed). Never touches passwords, bookmarks, or GPU shader caches.

### 8. Live DNS Benchmark & Interactive Prompts
1. Measures warmed-up average latency against `1.1.1.1`, `8.8.8.8`, and `9.9.9.9` vs. your current DNS, offering to apply the fastest two.
2. Disable Windows mouse acceleration (*Enhance pointer precision*).
3. Disable VBS / HVCI (*Memory Integrity*) if active — with an explicit warning about **VALORANT / Riot Vanguard** (`VAN 9003`).
4. Disable Hibernation (`C:\hiberfil.sys`) on desktops to reclaim disk space.
5. Run `DISM /Online /Cleanup-Image /StartComponentCleanup` and empty the Recycle Bin.
6. Interactive numbered manager to disable enabled `HKCU\Run` startup apps.

---

## Safety Guarantees — What It Does **NOT** Touch
- Personal files (`Documents`, `Pictures`, `Videos`, `Downloads`, `Desktop`)
- Browser passwords, cookies, history, extensions, or bookmarks
- GPU shader caches (`NVIDIA\DXCache`, game shader caches) or `Prefetch` / `Pagefile`
- Anti-cheats (`Riot Vanguard`, `EasyAntiCheat`, `BattlEye`)
- Microsoft Defender real-time protection, Windows Firewall, audio drivers, Wi-Fi/Bluetooth, or Print Spooler

---

## Requirements
- Windows 10 (19041+ recommended) or Windows 11
- Windows PowerShell 5.1+ (built into Windows)
- Administrator privileges for applying/reverting optimizations

## License
MIT — free to use, inspect, and modify.
