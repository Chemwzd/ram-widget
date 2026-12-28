# RAMWidget

[![macOS](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white)](https://www.swift.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

轻量级原生 macOS 桌面毛玻璃内存监控小组件，实时显示内存分项明细与按应用聚合的占用排行。基于 Swift / SwiftUI / AppKit 构建，零第三方依赖，零扫盘。

[English](README.md) | **简体中文**

<p align="center">
  <img src="assets/preview.png" alt="RAMWidget 效果预览" width="460" />
</p>

> *说明：预览图由应用自身的 SwiftUI 视图使用脱敏示例数据直接渲染生成（`--render-preview`）。*

## 功能特性

- **与「活动监视器」口径一致的内存明细**：显示总容量、已用容量及占比、内存压力徽章（正常 / 警告 / 危急）、堆叠进度条，以及应用 / 联动 / 压缩 / 缓存 / 可用 / 交换六项细目。
- **按应用 / 按进程占用排行**：支持显示前 5 / 8 / 12 项，采用内核真实的 `ri_phys_footprint`。默认按最外层 `.app` 应用包聚合辅助进程（如浏览器或 Electron 子进程），显示应用图标与 `×N` 进程数徽章。
- **原生毛玻璃桌面卡片**：使用 `NSVisualEffectView`（`.hudWindow`）贴合桌面层，跨所有桌面空间显示，不占用 Dock 图标（`LSUIElement`），支持拖动并记住位置。
- **低开销、不伤硬盘**：仅通过 `sysctl`、`host_statistics64`、`proc_listallpids` 和 `proc_pid_rusage` 读取只读内核统计，**不扫描目录、不产生后台磁盘写入**。
- **实时可配置**：右键卡片或点击右上角 `⋯` 菜单，可随时切换聚合模式、排行数量、刷新间隔、窗口层级、锁定位置与开机自动启动。

## 环境要求

- macOS 14.0（Sonoma）及更高版本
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

右键卡片任意位置或点击右上角 `⋯` 图标即可打开菜单：

| 选项 | 可选值 | 默认值 |
| --- | --- | --- |
| 聚合模式 | 按应用合并 / 按进程显示 | 按应用合并 |
| 显示数量 | 前 5 / 8 / 12 项 | 前 8 项 |
| 刷新间隔 | 2 秒 / 3 秒 / 5 秒 / 10 秒 | 3 秒 |
| 窗口层级 | 固定桌面层 / 置顶悬浮 | 固定桌面层 |
| 锁定位置 | 解锁（可拖动）/ 锁定（防误拖） | 解锁 |
| 开机自动启动 | 开启 / 关闭（`LaunchAgent`） | 关闭 |
| 快捷操作 | 打开活动监视器、立即刷新、退出 | — |

## 实现原理

所有数据均在后台 `utility` 队列通过 macOS 内核只读接口采集：

| 指标 | 系统接口 |
| --- | --- |
| 物理内存总量 | `sysctl`（`CTL_HW`、`HW_MEMSIZE`） |
| 应用 / 联动 / 压缩 / 缓存 / 可用 | `host_statistics64`（`HOST_VM_INFO64`） |
| 交换内存 | `sysctlbyname("vm.swapusage")` |
| 内存压力等级 | `sysctlbyname("kern.memorystatus_vm_pressure_level")` |
| 进程物理内存足迹 | `proc_listallpids` + `proc_pid_rusage`（`RUSAGE_INFO_V4`） |
| 应用包聚合与图标 | `proc_pidpath` + `NSWorkspace.shared.icon(forFile:)` |

计算公式（与系统「活动监视器」一致）：
- `应用 = (internal_page_count - purgeable_count) × pageSize`
- `联动 = wire_count × pageSize`
- `压缩 = compressor_page_count × pageSize`
- `缓存 = (external_page_count + purgeable_count) × pageSize`
- `已用 = 应用 + 联动 + 压缩`
- `可用 = 总量 - 已用`（包含可回收的文件缓存与可清除内存，与系统「活动监视器」语义一致）

说明：在非 root 权限下，`proc_pid_rusage` 仅能读取当前用户所属进程的内存足迹，`root` 权限的系统守护进程不会出现在排行中。

## 隐私与权限

- **无联网行为**：不发起任何网络请求，不含任何遥测统计。
- **不扫盘**：不遍历用户目录，不写入缓存文件。
- **仅本地偏好设置**：配置保存在 `UserDefaults`；仅在手动开启开机自启时写入 `~/Library/LaunchAgents/io.github.chemwzd.ram-widget.plist`。
- **本地 Ad-hoc 签名**：无需开发者证书，无需额外隐私授权（TCC）。

## 重新生成预览图

```bash
make preview
```

该命令会构建应用并调用 `RAMWidget --render-preview assets/preview.png`，使用脱敏示例数据渲染预览图。

## 许可证

[MIT](LICENSE)
