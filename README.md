<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./assets/yuki-sakura-dark.svg" />
  <source media="(prefers-color-scheme: light)" srcset="./assets/yuki-sakura-light.svg" />
  <img alt="桜 YUKI" src="./assets/yuki-sakura-dark.svg" width="340" />
</picture>

<h3>All-in-One Windows Gaming Optimizer, Network Tuner<br>& System Cleaner</h3>

<p>
  <img alt="Version" src="https://img.shields.io/badge/Version-v1.0-FF85A2?style=flat-square&labelColor=231f28" />
  <img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-5.1%2B-FFB7C5?style=flat-square&labelColor=231f28" />
  <img alt="Dependencies" src="https://img.shields.io/badge/Dependencies-Zero-FFD6E0?style=flat-square&labelColor=231f28" />
  <img alt="Reversible" src="https://img.shields.io/badge/Reversible-Yes-8CE0B5?style=flat-square&labelColor=231f28" />
  <br>
  <img alt="OS" src="https://img.shields.io/badge/OS-Windows%2010%20%7C%2011%20x64-3a3342?style=flat-square&labelColor=231f28" />
  <img alt="CPU" src="https://img.shields.io/badge/CPU-AMD%20%7C%20Intel-3a3342?style=flat-square&labelColor=231f28" />
  <img alt="GPU" src="https://img.shields.io/badge/GPU-NVIDIA%20%7C%20Radeon-3a3342?style=flat-square&labelColor=231f28" />
  <img alt="License" src="https://img.shields.io/badge/License-MIT-FFB7C5?style=flat-square&labelColor=231f28" />
  <img alt="Author" src="https://img.shields.io/badge/By-methish-FF85A2?style=flat-square&labelColor=231f28" />
</p>

<p>
  <sub>
    <a href="#quick-start">Quick Start</a> ·
    <a href="#modes">Modes</a> ·
    <a href="#documentation">What It Does</a> ·
    <a href="#compatibility">Compatibility</a> ·
    <a href="#safety">Safety</a> ·
    <a href="https://github.com/MethX0/yuki/blob/main/MethOptimizer.ps1">Source</a>
  </sub>
</p>

</div>

---

### Quick Start

Open **PowerShell as Administrator** (`Win + X`) and paste — no `.cmd` or manual downloads needed:

```powershell
$p="$env:TEMP\MethOptimizer.ps1"; Invoke-WebRequest "https://raw.githubusercontent.com/MethX0/yuki/main/MethOptimizer.ps1" -OutFile $p -UseBasicParsing; powershell -NoProfile -ExecutionPolicy Bypass -File $p
```

---

### Modes

| Mode | Admin | Changes PC | Purpose |
| :--- | :---: | :---: | :--- |
| **Default** | Yes | Yes | Full run · fastfetch · HW audit · safe tweaks · cleanup · 6 prompts |
| **`-AutoSafe`** | Yes | Yes | Automated safe tweaks, DNS (if faster) & cleanup — zero prompts |
| **`-BenchOnly`** | No | **No** | Read-only fastfetch, live ping, ISP speed test & HW audit |
| **`-Revert`** | Yes | Yes | Restores modified settings & services back to Windows defaults |

<details>
<summary><b>Copy-paste commands for <code>-AutoSafe</code>, <code>-BenchOnly</code> & <code>-Revert</code></b></summary>
<br>

**Safe automatic (`-AutoSafe`):**
```powershell
$p="$env:TEMP\MethOptimizer.ps1"; Invoke-WebRequest "https://raw.githubusercontent.com/MethX0/yuki/main/MethOptimizer.ps1" -OutFile $p -UseBasicParsing; powershell -NoProfile -ExecutionPolicy Bypass -File $p -AutoSafe
```

**Read-only benchmark & audit (`-BenchOnly`):**
```powershell
$p="$env:TEMP\MethOptimizer.ps1"; Invoke-WebRequest "https://raw.githubusercontent.com/MethX0/yuki/main/MethOptimizer.ps1" -OutFile $p -UseBasicParsing; powershell -NoProfile -ExecutionPolicy Bypass -File $p -BenchOnly
```

**Revert changes (`-Revert`):**
```powershell
$p="$env:TEMP\MethOptimizer.ps1"; if (-not (Test-Path $p)) { Invoke-WebRequest "https://raw.githubusercontent.com/MethX0/yuki/main/MethOptimizer.ps1" -OutFile $p -UseBasicParsing }; powershell -NoProfile -ExecutionPolicy Bypass -File $p -Revert
```

</details>

---

### Documentation

<details>
<summary><b>Everything <code>MethOptimizer.ps1</code> does (click to expand)</b></summary>
<br>

- **0 · Sakura Dashboard & Hardware Audit** — Fastfetch-style summary with live ping/jitter (`1.1.1.1` & router), Cloudflare ISP speed test, and checks for:
  - Single-channel RAM / missing XMP or EXPO
  - Monitor refresh rate below native maximum
  - NVIDIA PCIe link width & GPU temperature (`nvidia-smi`)
  - SSD TRIM status & low free space (`< 15%`)
  - Kernel timer resolution (`NtQueryTimerResolution`) & VBS/HVCI status
  - Ethernet negotiated at `100 Mbps`
  - Quick CPU / RAM / `C:` I/O mini-benchmark
- **1 · Safety Backup** — Saves registry exports and a services snapshot to `%USERPROFILE%\MethOptimizer_Backup` and tries to create a System Restore Point.
- **2 · Power, CPU & USB HID** — `Meth Ultimate` plan on desktops (AC-only on laptops), Core Parking `100%`, `PERFEPP=0%`, Boost `Aggressive`, P-core preference on hybrid Intel CPUs, `Interrupt Steering=3`, `5%` min state on AMD Ryzen (PBO), USB Selective Suspend / USB 3 LPM / PCIe ASPM off, USB HID mouse/keyboard power saving off, NVMe idle timeout `60s`.
- **3 · Kernel, GPU & Memory** — MSI Mode High Priority (`3`) for GPU, Ethernet & USB 3.x; AMD Radeon `ULPS` off; NVIDIA telemetry tasks (`NvTmMon`/`NvTmRep`) off; `GlobalTimerResolutionRequests=1`; `disabledynamictick=yes` (never forces HPET); MMCSS `Games` (`Priority=6`, `GPU Priority=8`); `Win32PrioritySeparation=38`; `HAGS=2` + Independent Flip (`SwapEffectUpgradeEnable=1`); `SvcHostSplitThresholdInKB` consolidation; adaptive `MemoryCompression` + `PageCombining` off; `LargeSystemCache=0`, `ClearPageFileAtShutdown=0`, adaptive `DisablePagingExecutive`; `TRIM=0`, `disablelastaccess=1`, `disable8dot3=1`, `memoryusage=2`.
- **4 · Windows Responsiveness** — Game Mode ON, GameDVR OFF, `MenuShowDelay=0`, enforced background app suspension (`LetAppsRunInBackground=2`), search web suggestions OFF (`DisableSearchBoxSuggestions=1`), `DisableWindowsConsumerFeatures=1`, Widgets/transparency/animations OFF, Edge/Chrome background & startup boost OFF, Storage Sense ON, ads/suggestions OFF.
- **5 · Network, Ping & ISP Speed** — Delivery Optimization P2P OFF (`DODownloadMode=0`), keeps `AutoTuning=normal` & `CUBIC` (full ISP speed), `RSC` OFF, `QoS` `0%`, `Teredo`/`ISATAP`/`6to4` OFF, dynamic Path MTU discovery, Nagle OFF, `RSS` ON, NIC power-saving & jitter features OFF.
- **6 · Services & Telemetry** — Keeps Defender 100% active while disabling catch-up scans during gameplay (`ScanAvgCPULoadFactor=25`); removes orphaned `Run` entries; disables telemetry tasks/autologgers; tunes background services (`SysMain` disabled & `WSearch` manual **only when `C:` is SSD/NVMe**).
- **7 · Safe Cleaner** — Cleans `%TEMP%`, `Windows\Temp`, `SoftwareDistribution\Download`, `Logs`, `Panther`, `WER`, `CrashDumps`, `LiveKernelReports`, `$SysReset`, `$Windows.~WS`, Delivery Optimization cache, closed launcher caches (**Steam, Epic, Battle.net, Riot `.log`, Discord**), and closed browser HTTP/JS caches (**Edge, Chrome, Brave, Opera, Firefox**).
- **8 · Interactive Prompts** — Live DNS benchmark (`1.1.1.1` / `8.8.8.8` / `9.9.9.9`), mouse acceleration OFF, optional VBS/HVCI toggle (with VALORANT Vanguard warning), optional Desktop hibernation OFF, `DISM` cleanup + Recycle Bin, and numbered startup app manager.

</details>

<details id="compatibility">
<summary><b>Compatibility & Requirements</b></summary>
<br>

| Component | Support |
| :--- | :--- |
| **OS** | Windows 10 (19041+ recommended) & Windows 11 (x64) |
| **Form Factor** | Desktops & Laptops (battery-safe AC-only tuning on laptops) |
| **CPU** | AMD Ryzen (PBO-aware) & Intel Core (hybrid P/E-core aware) |
| **GPU** | NVIDIA (GeForce + `nvidia-smi` check) & AMD Radeon (ULPS off) |
| **Storage** | NVMe/SATA SSD & HDD (only disables `SysMain`/`WSearch` on SSD) |
| **Network** | Ethernet (Realtek/Intel/etc.) & Wi-Fi (auto-MTU & live DNS bench) |
| **Shell** | Built-in Windows PowerShell 5.1+ · Zero external dependencies |

</details>

<details id="safety">
<summary><b>What it never touches</b></summary>
<br>

- Personal files (`Documents`, `Pictures`, `Videos`, `Downloads`, `Desktop`)
- Browser passwords, cookies, history, extensions, or bookmarks
- GPU shader caches, `Prefetch`, or `Pagefile`
- Anti-cheats (`Riot Vanguard`, `EasyAntiCheat`, `BattlEye`)
- Microsoft Defender real-time protection, Firewall, audio drivers, Wi-Fi/Bluetooth, or Print Spooler

</details>

<details>
<summary><b>Why download to <code>$env:TEMP</code> instead of <code>irm | iex</code>?</b></summary>
<br>

PowerShell 5.1 can mis-decode UTF-8 box-drawing characters or choke on UTF-8 BOM when piping directly to `iex`. Running from a temp file ensures the Sakura ASCII logo renders cleanly and enables automatic UAC elevation.

</details>

---

<div align="center">
  <sub>MIT License · Made by <b>methish</b></sub>
</div>
