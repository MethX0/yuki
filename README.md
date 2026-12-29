<div align="center">

```text
  ███╗   ███╗███████╗████████╗██╗  ██╗
  ████╗ ████║██╔════╝╚══██╔══╝██║  ██║
  ██╔████╔██║█████╗     ██║   ███████║
  ██║╚██╔╝██║██╔══╝     ██║   ██╔══██║
  ██║ ╚═╝ ██║███████╗   ██║   ██║  ██║
  ╚═╝     ╚═╝╚══════╝   ╚═╝   ╚═╝  ╚═╝
          ✿ sakura edition ✿
             by  methish
```

**All-in-one Windows 10/11 gaming optimizer, network tuner, hardware verifier & cleaner.**  
<sub>Pure PowerShell 5.1+ · Zero dependencies · Hardware-aware · Fully reversible</sub>

![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-FFB7C5?style=flat-square&labelColor=1f1b24)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-FF85A2?style=flat-square&labelColor=1f1b24)
![Dependencies](https://img.shields.io/badge/Dependencies-None-FFD6E0?style=flat-square&labelColor=1f1b24)
![Reversible](https://img.shields.io/badge/Reversible--Revert-FFB7C5?style=flat-square&labelColor=1f1b24)

</div>

---

### Quick Start

Open **PowerShell as Administrator** (`Win + X`) and paste:

```powershell
$p="$env:TEMP\MethOptimizer.ps1"; Invoke-WebRequest "https://raw.githubusercontent.com/MethX0/meth-optimizer/main/MethOptimizer.ps1" -OutFile $p -UseBasicParsing; powershell -NoProfile -ExecutionPolicy Bypass -File $p
```

| Mode | Description | Command |
| :--- | :--- | :--- |
| **Default** | Full interactive run + backup | `... -File $p` |
| **`-AutoSafe`** | Safe tweaks & cleanup, no prompts | `... -File $p -AutoSafe` |
| **`-BenchOnly`** | Read-only fastfetch, ping & HW audit | `... -File $p -BenchOnly` |
| **`-Revert`** | Restore Windows defaults | `... -File $p -Revert` |

<details>
<summary><b>One-liners for <code>-AutoSafe</code>, <code>-BenchOnly</code> & <code>-Revert</code></b></summary>
<br>

**Safe automatic mode (no prompts):**
```powershell
$p="$env:TEMP\MethOptimizer.ps1"; Invoke-WebRequest "https://raw.githubusercontent.com/MethX0/meth-optimizer/main/MethOptimizer.ps1" -OutFile $p -UseBasicParsing; powershell -NoProfile -ExecutionPolicy Bypass -File $p -AutoSafe
```

**Read-only benchmark & hardware check (changes nothing):**
```powershell
$p="$env:TEMP\MethOptimizer.ps1"; Invoke-WebRequest "https://raw.githubusercontent.com/MethX0/meth-optimizer/main/MethOptimizer.ps1" -OutFile $p -UseBasicParsing; powershell -NoProfile -ExecutionPolicy Bypass -File $p -BenchOnly
```

**Revert changes:**
```powershell
$p="$env:TEMP\MethOptimizer.ps1"; if (-not (Test-Path $p)) { Invoke-WebRequest "https://raw.githubusercontent.com/MethX0/meth-optimizer/main/MethOptimizer.ps1" -OutFile $p -UseBasicParsing }; powershell -NoProfile -ExecutionPolicy Bypass -File $p -Revert
```

</details>

---

### Preview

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

### Documentation

<details>
<summary><b>✿ What this script does (full breakdown)</b></summary>
<br>

- **0 · Dashboard & Hardware Audit** — Sakura Pink (`#FFB7C5`) fastfetch summary with live ping/jitter, Cloudflare download speed test, and automated checks for:
  - Single-channel RAM / missing XMP or EXPO
  - Monitor running below max native refresh rate
  - NVIDIA PCIe link width & GPU temperature (`nvidia-smi`)
  - SSD TRIM status & low free space (`< 15%`)
  - Kernel timer resolution (`NtQueryTimerResolution`) & VBS/HVCI status
  - Ethernet capped at `100 Mbps`
  - Quick CPU / RAM / `C:` I/O mini-benchmark
- **1 · Automatic Backup** — Exports modified registry keys and service states to `%USERPROFILE%\MethOptimizer_Backup` and tries to create a System Restore Point.
- **2 · Power, CPU & USB HID** — `Meth Ultimate` plan on desktops (AC-only on laptops to protect battery), Core Parking `100%`, `PERFEPP=0%`, Boost `Aggressive`, P-core preference on hybrid Intel CPUs, `Interrupt Steering=3`, `5%` min state on AMD Ryzen for PBO, USB Selective Suspend / USB 3 LPM / PCIe ASPM off, USB HID mouse/keyboard power saving off, NVMe idle timeout `60s`.
- **3 · Kernel, GPU & Memory** — MSI Mode High Priority (`3`) for GPU, Ethernet & USB 3.x; AMD Radeon `ULPS` off; NVIDIA telemetry tasks (`NvTmMon`/`NvTmRep`) off; `GlobalTimerResolutionRequests=1`; `disabledynamictick=yes` (never forces HPET); MMCSS `Games` (`Priority=6`, `GPU Priority=8`); `Win32PrioritySeparation=38`; `HAGS=2` + Independent Flip (`SwapEffectUpgradeEnable=1`); `DisablePagingExecutive=1` (`>= 12 GB` RAM); `TRIM=0`, `disablelastaccess=1`, `disable8dot3=1`, `memoryusage=2`.
- **4 · Windows & Responsiveness** — Game Mode ON, GameDVR OFF, `MenuShowDelay=0`, background apps/Widgets/transparency/animations OFF, Edge/Chrome background & startup boost OFF, Storage Sense ON, ads/suggestions OFF.
- **5 · Network, Ping & ISP Speed** — Delivery Optimization P2P OFF (`DODownloadMode=0`), keeps `AutoTuning=normal` & `CUBIC` (full ISP speed), `RSC` OFF, `QoS` `0%`, `Teredo`/`ISATAP`/`6to4` OFF, dynamic Path MTU discovery, Nagle OFF, `RSS` ON, NIC power saving & jitter features OFF.
- **6 · Services & Telemetry** — Keeps Defender 100% active while disabling catch-up scans during gameplay (`ScanAvgCPULoadFactor=25`); removes orphaned `Run` entries; disables telemetry tasks/autologgers; tunes background services (`SysMain` disabled & `WSearch` manual **only on SSD/NVMe**).
- **7 · Safe Cleaner** — Cleans `%TEMP%`, `Windows\Temp`, `SoftwareDistribution\Download`, `Logs`, `Panther`, `WER`, `CrashDumps`, `LiveKernelReports`, `$SysReset`, `$Windows.~WS`, Delivery Optimization cache, closed launcher caches (**Steam, Epic, Battle.net, Riot `.log`, Discord**), and closed browser HTTP/JS caches (**Edge, Chrome, Brave, Opera, Firefox**).
- **8 · Interactive Prompts** — Live warmed-up DNS benchmark (`1.1.1.1` / `8.8.8.8` / `9.9.9.9`), mouse acceleration OFF, optional VBS/HVCI toggle (with VALORANT Vanguard warning), optional Desktop hibernation OFF, `DISM` cleanup + Recycle Bin, and numbered startup app manager.

</details>

<details>
<summary><b>✿ What it never touches</b></summary>
<br>

- Personal files (`Documents`, `Pictures`, `Videos`, `Downloads`, `Desktop`)
- Browser passwords, cookies, history, extensions, or bookmarks
- GPU shader caches, `Prefetch`, or `Pagefile`
- Anti-cheats (`Riot Vanguard`, `EasyAntiCheat`, `BattlEye`)
- Microsoft Defender real-time protection, Firewall, audio drivers, Wi-Fi/Bluetooth, or Print Spooler

</details>

<details>
<summary><b>✿ Why download to <code>$env:TEMP</code> instead of <code>irm | iex</code>?</b></summary>
<br>

PowerShell 5.1 can mis-decode UTF-8 box-drawing characters or choke on UTF-8 BOM when piping directly to `iex`. Running from a temp file ensures the Sakura ASCII logo renders cleanly and enables automatic UAC elevation.

</details>

---

<div align="center"><sub>MIT License · Made by <b>methish</b></sub></div>
