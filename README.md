# RAMWidget

[![macOS](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white)](https://www.swift.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Lightweight native macOS desktop RAM widget with live memory breakdown and per-app ranking — built with Swift, SwiftUI, and AppKit, with zero external dependencies and zero disk scanning.

**English** | [简体中文](README_CN.md)

<p align="center">
  <img src="assets/preview.png" alt="RAMWidget Preview" width="460" />
</p>

> *Note: The preview image is rendered directly from the app's SwiftUI view using deterministic sample data (`--render-preview`).*

## Features

- **Activity Monitor–accurate RAM breakdown**: Displays total, used, and percentage usage, a color-coded memory pressure badge (`正常` / `警告` / `危急`), a stacked bar chart, and six detailed metrics: App, Wired, Compressed, Cached, Free, and Swap.
- **Per-app & per-process ranking**: Shows the top 5 / 8 / 12 memory consumers using actual `ri_phys_footprint`. In app-grouped mode (default), helper processes (e.g., browser or Electron helpers) are aggregated under their outermost `.app` bundle with an `×N` badge and app icon.
- **Native frosted-glass desktop card**: Uses `NSVisualEffectView` (`.hudWindow`) on the desktop layer, joins all Spaces, has no Dock icon (`LSUIElement`), and supports drag-to-reposition with persistent coordinates.
- **Lightweight & SSD-friendly**: Reads kernel memory stats exclusively via `sysctl`, `host_statistics64`, `proc_listallpids`, and `proc_pid_rusage`. Zero directory scanning, zero background disk writes.
- **Customizable at runtime**: Right-click the card or click the `⋯` menu in the header to change grouping mode, item count, refresh interval, window level, position lock, and launch-at-login (`LaunchAgent`).

## Requirements

- macOS 14.0 (Sonoma) or later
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

Right-click anywhere on the widget card or click the top-right `⋯` button:

| Option | Values | Default |
| --- | --- | --- |
| Grouping mode | Group by app / Per process | Group by app |
| Top items | 5 / 8 / 12 | 8 |
| Refresh interval | 2s / 3s / 5s / 10s | 3s |
| Window level | Desktop layer / Always on top | Desktop layer |
| Lock position | Unlocked (draggable) / Locked | Unlocked |
| Launch at login | Enabled / Disabled (`LaunchAgent`) | Disabled |
| Utilities | Open Activity Monitor, Refresh now, Quit | — |

## How It Works

RAMWidget collects memory metrics directly from macOS kernel APIs on a background utility queue:

| Metric | API |
| --- | --- |
| Total physical RAM | `sysctl` (`CTL_HW`, `HW_MEMSIZE`) |
| App / Wired / Compressed / Cached / Free | `host_statistics64` (`HOST_VM_INFO64`) |
| Swap usage | `sysctlbyname("vm.swapusage")` |
| Memory pressure | `sysctlbyname("kern.memorystatus_vm_pressure_level")` |
| Per-process footprint | `proc_listallpids` + `proc_pid_rusage` (`RUSAGE_INFO_V4`) |
| App bundle grouping & icon | `proc_pidpath` + `NSWorkspace.shared.icon(forFile:)` |

Formula alignment with macOS Activity Monitor:
- `App = (internal_page_count - purgeable_count) × pageSize`
- `Wired = wire_count × pageSize`
- `Compressed = compressor_page_count × pageSize`
- `Cached = (external_page_count + purgeable_count) × pageSize`
- `Used = App + Wired + Compressed`
- `Free (available) = Total - Used` (includes reclaimable cached/purgeable pages, matching macOS Activity Monitor semantics)

Note: Without root privileges, `proc_pid_rusage` only reports memory footprints for processes owned by the current user; system daemons owned by `root` are excluded from the ranking.

## Privacy & Permissions

- **No network access**: RAMWidget makes zero network requests and collects no telemetry.
- **No disk scanning**: Never traverses user directories or writes cache files.
- **Local preferences only**: Stores layout/display settings in `UserDefaults` and, only when toggled on, writes a `LaunchAgent` plist at `~/Library/LaunchAgents/io.github.chemwzd.ram-widget.plist`.
- **Ad-hoc signed**: Built and signed locally (`codesign --sign -`). No special TCC permissions required.

## Regenerating the Preview Image

```bash
make preview
```

This builds the app and invokes `RAMWidget --render-preview assets/preview.png` to render the widget with anonymized sample data.

## License

[MIT](LICENSE)
