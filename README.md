# RAMWidget

[![macOS](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white)](https://www.swift.org/)
[![Version](https://img.shields.io/badge/version-1.4.0-brightgreen.svg)](https://github.com/Chemwzd/ram-widget)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Lightweight native macOS Liquid Glass desktop widget for live **CPU & GPU utilization** (with expandable per-core details), **core temperatures**, **Activity Monitor–accurate RAM breakdown**, and **per-app memory ranking** — built with Swift, SwiftUI, and AppKit, with zero external dependencies and zero disk scanning.

**English** | [简体中文](README_CN.md)

<p align="center">
  <img src="assets/preview.png" alt="RAMWidget Compact Preview" width="380" />
  <img src="assets/preview-expanded.png" alt="RAMWidget CPU Per-Core Expanded Preview" width="380" />
</p>

> *Note: Both preview images are rendered directly from the app's SwiftUI view using anonymized sample data (`make preview`).*

## Features

- **CPU & GPU live utilization**:
  - Side-by-side **CPU** (User / System stacked bar) and **GPU** (`Device Utilization %`, `Renderer Utilization %`, and in-use GPU memory) cards.
  - **Expandable per-core CPU details**: Click the CPU card (or toggle from the menu) to inspect every core's live load, dynamically grouped by Apple Silicon `hw.perflevel*` topology (e.g., *Super / Performance* or *Performance / Efficiency*).
- **Core temperature sensors**: Compact **CPU / GPU / SSD / Battery** (or **SoC** fallback on desktops) thermal pills with color-coded status (`<55°C` green, `55–75°C` orange, `≥75°C` red). Reads `AppleSMC` directly with `IOHIDEventSystemClient` fallback — no root required.
- **Disk space overview**: Compact **Disk** card showing utilization %, used space, and available space in macOS Finder decimal units (`GB`/`TB`), color-coded by usage (`<75%` indigo/blue, `75–90%` orange, `≥90%` red). Reads cached volume metadata every 15s with zero directory scanning.
- **Activity Monitor–accurate RAM breakdown**: Displays total, used, and percentage usage, a memory pressure badge (`正常` / `警告` / `危急`), a stacked bar chart, and six metrics: App, Wired, Compressed, Cached, Free, and Swap.
- **Per-app & per-process memory ranking**: Shows the top 5 / 8 / 12 memory consumers using actual `ri_phys_footprint`. In app-grouped mode (default), helper processes (e.g., browser or Electron helpers) are aggregated under their outermost `.app` bundle with an `×N` badge and app icon.
- **Apple Liquid Glass design & adjustable transparency**:
  - Uses native **`NSGlassEffectView`** (`.clear`) on macOS 26+ and a rounded **`maskImage`-clipped `NSVisualEffectView`** on macOS 14–15, adapting cleanly to both Light and Dark Mode.
  - Zero faint rectangular backing shadow (`hasShadow = false`) — clean floating rounded glass card over any wallpaper.
  - Smooth monotonic transparency from **`0%` (opaque) to `100%` (fully transparent)** (default `65%`) via 5 menu presets or the inline live slider (`◐` button).
- **Proportional UI & font scaling (`100%–300%`)**: Scale the entire widget layout, fonts, icons, corner radii, and spacing proportionally from **100% (default)** up to **300%** using 6 menu presets (`100%`, `125%`, `150%`, `200%`, `250%`, `300%`) or the inline live slider (`Aa` button in the top bar).
- **Multi-language UI**: Switch instantly between **English (default)**, **简体中文**, **日本語**, and **한국어** from the `Language` submenu.
- **One-click in-app update**: Click the `↻` button in the top bar (or menu → *Update to latest*) to check the latest `main` commit on GitHub, download the source tarball on demand, build & ad-hoc sign in a temporary directory, atomically swap the app bundle with rollback protection, and restart cleanly.
- **Smooth drag & lightweight footprint**: Drag anywhere on the card (automatically yielding to the opacity slider when adjusting), stays on the desktop layer across all Spaces with no Dock icon (`LSUIElement`), zero disk scanning, and zero background network access.

## Requirements

- macOS 14.0 (Sonoma) or later (native `NSGlassEffectView` Liquid Glass on macOS 26+)
- Xcode Command Line Tools (`xcode-select --install`) for building from source

## Quick Start

```bash
git clone https://github.com/Chemwzd/ram-widget.git
cd ram-widget
make install
open ~/Applications/RAMWidget.app
```

### Uninstall

```bash
make uninstall
```

## Controls & Customization

Right-click anywhere on the widget card or click the top-right `⋯` button (click `Aa` for quick scale slider, `◐` for quick transparency slider):

| Option | Values | Default |
| --- | --- | --- |
| Language | English / 简体中文 / 日本語 / 한국어 | English |
| CPU per-core details | Click CPU card / Menu toggle | Collapsed |
| Temperature sensors | Show / Hide | Shown |
| Disk space | Show / Hide | Shown |
| Glass transparency | Presets (`0%`, `30%`, `65%`, `85%`, `100%`) & live slider (`0%` opaque → `100%` transparent) | `65%` |
| Scale | Presets (`100%`, `125%`, `150%`, `200%`, `250%`, `300%`) & live slider (`100%–300%`) | `100%` |
| Grouping mode | Group by app / Per process | Group by app |
| Top items | 5 / 8 / 12 | 8 |
| Refresh interval | 2s / 3s / 5s / 10s | 3s |
| Window level | Current desktop (flicker-free) / All desktops / Always on top | Current desktop |
| Lock position | Unlocked (draggable) / Locked | Unlocked |
| Launch at login | Enabled / Disabled (`LaunchAgent`) | Disabled |
| Utilities | Check & install latest update (`↻`), Open Activity Monitor, Refresh now, Quit | — |

## How It Works

All metrics are sampled directly from read-only macOS kernel & hardware APIs on a background utility queue:

| Metric | API |
| --- | --- |
| CPU total & per-core usage | `host_processor_info` (`PROCESSOR_CPU_LOAD_INFO`) |
| CPU core cluster topology | `sysctl` (`hw.perflevel*.name`, `hw.perflevel*.logicalcpu`) |
| GPU utilization & memory | IOKit `IOAccelerator` (`PerformanceStatistics`) |
| Core temperatures | `AppleSMC` (`IOConnectCallStructMethod`) + `IOHIDEventSystemClient` fallback |
| Disk space | `URL.resourceValues` (`volumeTotalCapacity`, `volumeAvailableCapacityForImportantUsage`, 15s cache) |
| Total physical RAM | `sysctl` (`CTL_HW`, `HW_MEMSIZE`) |
| App / Wired / Compressed / Cached / Free | `host_statistics64` (`HOST_VM_INFO64`) |
| Swap usage | `sysctlbyname("vm.swapusage")` |
| Memory pressure | `sysctlbyname("kern.memorystatus_vm_pressure_level")` |
| Per-process footprint | `proc_listallpids` + `proc_pid_rusage` (`RUSAGE_INFO_V4`) |
| App bundle grouping & icon | `proc_pidpath` + `NSWorkspace.shared.icon(forFile:)` |
| Glass backdrop | `NSGlassEffectView` (macOS 26+) / `NSVisualEffectView` + `maskImage` (macOS 14–15) |

Memory formula alignment with macOS Activity Monitor:
- `App = (internal_page_count - purgeable_count) × pageSize`
- `Wired = wire_count × pageSize`
- `Compressed = compressor_page_count × pageSize`
- `Cached = (external_page_count + purgeable_count) × pageSize`
- `Used = App + Wired + Compressed`
- `Free (available) = Total - Used` (includes reclaimable cached/purgeable pages, matching macOS Activity Monitor semantics)

Note: Without root privileges, `proc_pid_rusage` only reports memory footprints for processes owned by the current user; system daemons owned by `root` are excluded from the ranking.

## Privacy & Permissions

- **On-demand network only**: RAMWidget makes zero background network requests and collects no telemetry. Network access occurs **only** when you click the `↻` Update button (querying GitHub's Git Smart HTTP `info/refs` endpoint to avoid REST API rate limits, with `api.github.com` fallback, and downloading the source tarball from `codeload.github.com`).
- **No disk scanning**: Never traverses user directories or writes cache files.
- **Local preferences only**: Stores layout, display, and opacity settings in `UserDefaults`; writes a `LaunchAgent` plist at `~/Library/LaunchAgents/io.github.chemwzd.ram-widget.plist` only when launch-at-login is toggled on.
- **Ad-hoc signed**: Built and signed locally (`codesign --sign -`). No special TCC permissions required.

## Regenerating the Preview Images

```bash
make preview
```

This builds the app and renders English (`assets/preview.png`, `assets/preview-expanded.png`) and Chinese (`assets/preview-zh.png`, `assets/preview-expanded-zh.png`) preview images with anonymized sample data. You can also pass `--lang en|zh|ja|ko` directly when invoking `--render-preview` or `--render-preview-expanded`.

## License

[MIT](LICENSE)
