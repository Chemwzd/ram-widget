# RAMWidget

[![macOS](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white)](https://www.swift.org/)
[![Version](https://img.shields.io/badge/version-1.4.0-brightgreen.svg)](https://github.com/Chemwzd/ram-widget)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

轻量级原生 macOS 液态玻璃桌面监控小组件，实时显示 **CPU / GPU 使用率**（支持展开每颗核心负载）、**核心温度传感**、与「活动监视器」口径一致的 **RAM 分项明细** 与 **按应用聚合的占用排行**。基于 Swift / SwiftUI / AppKit 构建，零第三方依赖，零扫盘。

[English](README.md) | **简体中文**

<p align="center">
  <img src="assets/preview-zh.png" alt="RAMWidget 折叠态预览" width="380" />
  <img src="assets/preview-expanded-zh.png" alt="RAMWidget CPU 核心展开态预览" width="380" />
</p>

> *说明：两张预览图均由应用自身的 SwiftUI 视图使用脱敏示例数据直接渲染生成（`make preview`）。*

## 功能特性

- **CPU / GPU 实时使用率与核心详情展开**：
  - 并排展示 **CPU**（用户 / 系统堆叠条）与 **GPU**（设备占用率、渲染占比及显存使用量）玻璃卡片。
  - **点击 CPU 卡片展开每颗核心细节**：按 Apple Silicon `hw.perflevel*` 拓扑自动分组（例如 *Super / Performance* 或 *Performance / Efficiency*），显示单核实时负载与色彩进度条。
- **核心温度传感模块**：紧凑的 **CPU / GPU / SSD / 电池**（台式机型自动回退显示 **SoC**）温度胶囊条，按温度自动变色（`<55°C` 绿、`55–75°C` 橙、`≥75°C` 红）。直读 `AppleSMC` 并以 `IOHIDEventSystemClient` 兜底，无需 root 权限。
- **硬盘空间占用率**：新增紧凑 **硬盘** 卡片，按 macOS 访达十进制口径（`GB`/`TB`）显示占用百分比、已用与可用余额，按占用率自动变色（`<75%` 靛蓝、`75–90%` 橙、`≥90%` 红）。只读卷元数据并 15 秒缓存刷新，零扫盘。
- **与「活动监视器」口径一致的内存明细**：显示总容量、已用容量及占比、内存压力徽章（正常 / 警告 / 危急）、堆叠进度条，以及应用 / 联动 / 压缩 / 缓存 / 可用 / 交换六项细目。
- **按应用 / 按进程占用排行**：支持显示前 5 / 8 / 12 项，采用内核真实的 `ri_phys_footprint`。默认按最外层 `.app` 应用包聚合辅助进程（如浏览器或 Electron 子进程），显示应用图标与 `×N` 进程数徽章。
- **苹果 Liquid Glass 玻璃风格与透明度调节**：
  - macOS 26+ 使用原生 **`NSGlassEffectView`**（`.clear`）；macOS 14–15 使用带 `maskImage` 圆角遮罩的 **`NSVisualEffectView`**，同时适配浅色与深色模式。
  - 关闭矩形窗口阴影（`hasShadow = false`），彻底消除卡片底层隐约的透明方框。
  - 支持 **`0%`（完全不透明）到 `100%`（完全透明）** 的丝滑无跳变过渡调节（默认 `65%`）：提供 5 档菜单预设与右上角 **`◐`** 实时滑块条。
- **UI 与字体等比例缩放（`100%–300%`）**：支持将整体布局、字号、图标、圆角和间距从 **100%（默认）** 等比例放大至 **300%**，可通过右键菜单 6 档预设（`100%`、`125%`、`150%`、`200%`、`250%`、`300%`）或顶部栏 **`Aa`** 实时滑块调节。
- **多语言支持**：内置 **English（默认）/ 简体中文 / 日本語 / 한국어**，可在菜单 **语言 (Language)** 中即时切换并记住偏好。
- **一键在线更新**：点击顶部栏 `↻` 按钮（或菜单 → **一键更新到最新版**），按需检查 GitHub `main` 分支最新提交、下载源码包、在临时目录编译并签名，使用带回滚保护的原子替换方式更新并自动重启。
- **流畅拖拽与低开销**：按住卡片任意位置即可拖动（自动放行滑块控件），贴合桌面层并跨所有桌面空间显示，不占用 Dock 图标（`LSUIElement`），不扫盘、无后台联网。

## 环境要求

- macOS 14.0（Sonoma）及更高版本（macOS 26+ 启用原生 `NSGlassEffectView` 液态玻璃效果）
- Xcode Command Line Tools（`xcode-select --install`）

## 快速开始

```bash
git clone https://github.com/Chemwzd/ram-widget.git
cd ram-widget
make install
open ~/Applications/RAMWidget.app
```

### 卸载

```bash
make uninstall
```

## 交互与配置

右键卡片任意位置或点击右上角 `⋯` 图标即可打开菜单（点击 `Aa` 快速开关缩放滑块，点击 `◐` 快速开关透明度滑块）：

| 选项 | 可选值 | 默认值 |
| --- | --- | --- |
| 语言 (Language) | English / 简体中文 / 日本語 / 한국어 | English |
| CPU 核心详情 | 点击 CPU 卡片 / 菜单切换 | 折叠 |
| 温度传感 | 显示 / 隐藏 | 显示 |
| 硬盘空间 | 显示 / 隐藏 | 显示 |
| 玻璃透明度 | 5 档预设（`0%`、`30%`、`65%`、`85%`、`100%`）与实时滑块（`0%` 不透明 → `100%` 全透明） | `65%` |
| 缩放比例 | 6 档预设（`100%`、`125%`、`150%`、`200%`、`250%`、`300%`）与实时滑块（`100%–300%`） | `100%` |
| 聚合模式 | 按应用合并 / 按进程显示 | 按应用合并 |
| 显示数量 | 前 5 / 8 / 12 项 | 前 8 项 |
| 刷新间隔 | 2 秒 / 3 秒 / 5 秒 / 10 秒 | 3 秒 |
| 窗口层级 | 固定在当前桌面（防切屏闪烁）/ 跨所有桌面显示 / 置顶悬浮 | 当前桌面 |
| 锁定位置 | 解锁（可拖动）/ 锁定（防误拖） | 解锁 |
| 开机自动启动 | 开启 / 关闭（`LaunchAgent`） | 关闭 |
| 快捷操作 | 一键更新到最新版（`↻`）、打开活动监视器、立即刷新、退出 | — |

## 实现原理

所有数据均在后台 `utility` 队列通过 macOS 内核与硬件只读接口采集：

| 指标 | 系统接口 |
| --- | --- |
| CPU 总使用率与单核负载 | `host_processor_info`（`PROCESSOR_CPU_LOAD_INFO`） |
| CPU 核心群组拓扑 | `sysctl`（`hw.perflevel*.name`、`hw.perflevel*.logicalcpu`） |
| GPU 使用率与显存 | IOKit `IOAccelerator`（`PerformanceStatistics`） |
| 核心温度 | `AppleSMC`（`IOConnectCallStructMethod`）+ `IOHIDEventSystemClient` 回退 |
| 硬盘空间 | `URL.resourceValues`（`volumeTotalCapacity`、`volumeAvailableCapacityForImportantUsage`，15 秒缓存） |
| 物理内存总量 | `sysctl`（`CTL_HW`、`HW_MEMSIZE`） |
| 应用 / 联动 / 压缩 / 缓存 / 可用 | `host_statistics64`（`HOST_VM_INFO64`） |
| 交换内存 | `sysctlbyname("vm.swapusage")` |
| 内存压力等级 | `sysctlbyname("kern.memorystatus_vm_pressure_level")` |
| 进程物理内存足迹 | `proc_listallpids` + `proc_pid_rusage`（`RUSAGE_INFO_V4`） |
| 应用包聚合与图标 | `proc_pidpath` + `NSWorkspace.shared.icon(forFile:)` |
| 玻璃背景层 | `NSGlassEffectView`（macOS 26+）/ `NSVisualEffectView` + `maskImage`（macOS 14–15） |

内存计算公式（与系统「活动监视器」一致）：
- `应用 = (internal_page_count - purgeable_count) × pageSize`
- `联动 = wire_count × pageSize`
- `压缩 = compressor_page_count × pageSize`
- `缓存 = (external_page_count + purgeable_count) × pageSize`
- `已用 = 应用 + 联动 + 压缩`
- `可用 = 总量 - 已用`（包含可回收的文件缓存与可清除内存，与系统「活动监视器」语义一致）

说明：在非 root 权限下，`proc_pid_rusage` 仅能读取当前用户所属进程的内存足迹，`root` 权限的系统守护进程不会出现在排行中。

## 隐私与权限

- **仅按需联网**：平时不发起任何后台网络请求，不含任何遥测统计；仅在你手动点击 `↻` 更新按钮时请求 Git Smart HTTP `info/refs`（避免 `api.github.com` 每小时 60 次匿名限流）与 `codeload.github.com` 获取源码并本地编译。
- **不扫盘**：不遍历用户目录，不写入缓存文件。
- **仅本地偏好设置**：布局、显示与透明度配置保存在 `UserDefaults`；仅在手动开启开机自启时写入 `~/Library/LaunchAgents/io.github.chemwzd.ram-widget.plist`。
- **本地 Ad-hoc 签名**：无需开发者证书，无需额外隐私授权（TCC）。

## 重新生成预览图

```bash
make preview
```

该命令会构建应用并使用脱敏示例数据生成英文（`assets/preview.png`、`assets/preview-expanded.png`）与中文（`assets/preview-zh.png`、`assets/preview-expanded-zh.png`）预览图；也可直接传入 `--lang en|zh|ja|ko` 生成任意支持语言的预览图。

## 许可证

[MIT](LICENSE)
