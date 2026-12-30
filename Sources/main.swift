import AppKit
import CoreGraphics
import Darwin
import Foundation
import IOKit
import SwiftUI
import UniformTypeIdentifiers

// MARK: - Localization

enum AppLanguage: String, CaseIterable, Identifiable {
    case en = "en"
    case zh = "zh"
    case ja = "ja"
    case ko = "ko"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .en: return "English"
        case .zh: return "简体中文"
        case .ja: return "日本語"
        case .ko: return "한국어"
        }
    }
}

struct L10n {
    let language: AppLanguage

    // Top bar & tooltips
    var appTitle: String {
        switch language {
        case .en: return "System Monitor"
        case .zh: return "系统监控"
        case .ja: return "システムモニター"
        case .ko: return "시스템 모니터"
        }
    }

    func updateTooltip(version: String) -> String {
        switch language {
        case .en: return "Update to latest (v\(version))"
        case .zh: return "一键更新到最新版 (v\(version))"
        case .ja: return "最新版に更新 (v\(version))"
        case .ko: return "최신 버전으로 업데이트 (v\(version))"
        }
    }

    var transparencyTooltip: String {
        switch language {
        case .en: return "Adjust glass transparency"
        case .zh: return "调节玻璃透明度"
        case .ja: return "ガラス透明度を調整"
        case .ko: return "유리 투명도 조절"
        }
    }

    var scaleTooltip: String {
        switch language {
        case .en: return "Adjust UI scale (100%–300%)"
        case .zh: return "调节组件缩放比例 (100%–300%)"
        case .ja: return "表示倍率を調整 (100%–300%)"
        case .ko: return "크기 배율 조절 (100%–300%)"
        }
    }

    var scaleLabel: String {
        switch language {
        case .en: return "Scale"
        case .zh: return "缩放"
        case .ja: return "倍率"
        case .ko: return "배율"
        }
    }

    var sliderTooltip: String {
        switch language {
        case .en: return "0% opaque → 100% transparent"
        case .zh: return "0% 不透明 → 100% 全透明"
        case .ja: return "0% 不透明 → 100% 透明"
        case .ko: return "0% 불투명 → 100% 투명"
        }
    }

    var transparencyLabel: String {
        switch language {
        case .en: return "Glass"
        case .zh: return "透明度"
        case .ja: return "透明度"
        case .ko: return "투명도"
        }
    }

    var doneButton: String {
        switch language {
        case .en: return "Done"
        case .zh: return "完成"
        case .ja: return "完了"
        case .ko: return "완료"
        }
    }

    // CPU & GPU
    func cpuSubtext(userPct: Double, sysPct: Double) -> String {
        switch language {
        case .en: return String(format: "User %.0f%% · Sys %.0f%%", userPct, sysPct)
        case .zh: return String(format: "用户 %.0f%% · 系统 %.0f%%", userPct, sysPct)
        case .ja: return String(format: "ユーザ %.0f%% · システム %.0f%%", userPct, sysPct)
        case .ko: return String(format: "사용자 %.0f%% · 시스템 %.0f%%", userPct, sysPct)
        }
    }

    var cpuCollapseTooltip: String {
        switch language {
        case .en: return "Click to collapse per-core details"
        case .zh: return "点击收起核心详情"
        case .ja: return "クリックしてコア詳細を折りたたむ"
        case .ko: return "클릭하여 코어 세부 정보 접기"
        }
    }

    var cpuExpandTooltip: String {
        switch language {
        case .en: return "Click to expand per-core details"
        case .zh: return "点击展开每个核心细节"
        case .ja: return "クリックしてコア詳細を展開"
        case .ko: return "클릭하여 코어 세부 정보 펼치기"
        }
    }

    func clusterCores(count: Int) -> String {
        switch language {
        case .en: return "· \(count) cores"
        case .zh: return "· \(count)核"
        case .ja: return "· \(count)コア"
        case .ko: return "· \(count)코어"
        }
    }

    func clusterAvg(pct: Double) -> String {
        switch language {
        case .en: return String(format: "Avg %.0f%%", pct)
        case .zh: return String(format: "均 %.0f%%", pct)
        case .ja: return String(format: "平均 %.0f%%", pct)
        case .ko: return String(format: "평균 %.0f%%", pct)
        }
    }

    func gpuSubtextWithMem(renderPct: Double, mem: String) -> String {
        switch language {
        case .en: return String(format: "Render %.0f%% · Mem %@", renderPct, mem)
        case .zh: return String(format: "渲染 %.0f%% · 显存 %@", renderPct, mem)
        case .ja: return String(format: "描画 %.0f%% · メモリ %@", renderPct, mem)
        case .ko: return String(format: "렌더 %.0f%% · 메모리 %@", renderPct, mem)
        }
    }

    func gpuSubtextWithTiler(renderPct: Double, tilerPct: Double) -> String {
        switch language {
        case .en: return String(format: "Render %.0f%% · Tiler %.0f%%", renderPct, tilerPct)
        case .zh: return String(format: "渲染 %.0f%% · 切片 %.0f%%", renderPct, tilerPct)
        case .ja: return String(format: "描画 %.0f%% · タイラー %.0f%%", renderPct, tilerPct)
        case .ko: return String(format: "렌더 %.0f%% · 타일러 %.0f%%", renderPct, tilerPct)
        }
    }

    var unavailable: String {
        switch language {
        case .en: return "Unavailable"
        case .zh: return "暂不可用"
        case .ja: return "利用不可"
        case .ko: return "사용 불가"
        }
    }

    // Sensors & Disk
    func sensorLabel(id: String, fallback: String) -> String {
        if id == "battery" {
            switch language {
            case .en: return "Batt"
            case .zh: return "电池"
            case .ja: return "バッテリー"
            case .ko: return "배터리"
            }
        }
        return fallback
    }

    var diskTitle: String {
        switch language {
        case .en: return "Disk"
        case .zh: return "硬盘"
        case .ja: return "ディスク"
        case .ko: return "디스크"
        }
    }

    func diskSummary(used: String, free: String) -> String {
        switch language {
        case .en: return "Used \(used) · Free \(free)"
        case .zh: return "已用 \(used) · 可用 \(free)"
        case .ja: return "使用 \(used) · 空き \(free)"
        case .ko: return "사용 \(used) · 여유 \(free)"
        }
    }

    // RAM & Pressure
    var memoryTitle: String {
        switch language {
        case .en: return "Memory"
        case .zh: return "内存"
        case .ja: return "メモリ"
        case .ko: return "메모리"
        }
    }

    func pressureLabel(_ level: MemoryPressureLevel) -> String {
        switch (language, level) {
        case (.en, .normal): return "Normal"
        case (.en, .warning): return "Warning"
        case (.en, .critical): return "Critical"
        case (.zh, .normal): return "正常"
        case (.zh, .warning): return "警告"
        case (.zh, .critical): return "危急"
        case (.ja, .normal): return "正常"
        case (.ja, .warning): return "警告"
        case (.ja, .critical): return "深刻"
        case (.ko, .normal): return "정상"
        case (.ko, .warning): return "경고"
        case (.ko, .critical): return "위험"
        }
    }

    var ramApp: String {
        switch language {
        case .en: return "App"
        case .zh: return "应用"
        case .ja: return "アプリ"
        case .ko: return "앱"
        }
    }

    var ramWired: String {
        switch language {
        case .en: return "Wired"
        case .zh: return "联动"
        case .ja: return "確保済み"
        case .ko: return "고정됨"
        }
    }

    var ramCompressed: String {
        switch language {
        case .en: return "Compressed"
        case .zh: return "压缩"
        case .ja: return "圧縮"
        case .ko: return "압축됨"
        }
    }

    var ramCached: String {
        switch language {
        case .en: return "Cached"
        case .zh: return "缓存"
        case .ja: return "キャッシュ"
        case .ko: return "캐시"
        }
    }

    var ramFree: String {
        switch language {
        case .en: return "Free"
        case .zh: return "可用"
        case .ja: return "空き"
        case .ko: return "여유"
        }
    }

    var ramSwap: String {
        switch language {
        case .en: return "Swap"
        case .zh: return "交换"
        case .ja: return "スワップ"
        case .ko: return "스왑"
        }
    }

    // Ranking
    var rankingTitle: String {
        switch language {
        case .en: return "Top Memory"
        case .zh: return "占用排行"
        case .ja: return "メモリ上位"
        case .ko: return "메모리 상위"
        }
    }

    var byAppTag: String {
        switch language {
        case .en: return "By App"
        case .zh: return "按应用"
        case .ja: return "アプリ別"
        case .ko: return "앱별"
        }
    }

    var byProcessTag: String {
        switch language {
        case .en: return "By Process"
        case .zh: return "按进程"
        case .ja: return "プロセス別"
        case .ko: return "프로세스별"
        }
    }

    // Update banner
    func updateStatusText(_ state: UpdateState) -> String {
        switch state {
        case .idle:
            return ""
        case .checking:
            switch language {
            case .en: return "Checking for updates…"
            case .zh: return "正在检查更新…"
            case .ja: return "アップデートを確認中…"
            case .ko: return "업데이트 확인 중…"
            }
        case .downloading(let sha):
            switch language {
            case .en: return "Downloading source (\(sha))…"
            case .zh: return "正在下载源码 (\(sha))…"
            case .ja: return "ソースをダウンロード中 (\(sha))…"
            case .ko: return "소스 다운로드 중 (\(sha))…"
            }
        case .building(let sha):
            switch language {
            case .en: return "Building & signing (\(sha))…"
            case .zh: return "正在编译签名 (\(sha))…"
            case .ja: return "ビルド・署名中 (\(sha))…"
            case .ko: return "빌드 및 서명 중 (\(sha))…"
            }
        case .restarting:
            switch language {
            case .en: return "Update complete, restarting…"
            case .zh: return "更新完成，正在重启…"
            case .ja: return "更新完了、再起動中…"
            case .ko: return "업데이트 완료, 재시작 중…"
            }
        case .upToDate(let version, let sha):
            switch language {
            case .en: return "Up to date v\(version) (\(sha))"
            case .zh: return "已是最新 v\(version) (\(sha))"
            case .ja: return "最新です v\(version) (\(sha))"
            case .ko: return "최신 버전 v\(version) (\(sha))"
            }
        case .failed(let msg):
            return msg
        }
    }

    var reinstallButton: String {
        switch language {
        case .en: return "Reinstall"
        case .zh: return "重装"
        case .ja: return "再導入"
        case .ko: return "재설치"
        }
    }

    // Menu items
    var menuLanguage: String {
        switch language {
        case .en: return "Language"
        case .zh: return "语言 (Language)"
        case .ja: return "言語 (Language)"
        case .ko: return "언어 (Language)"
        }
    }

    func menuCPUToggle(expanded: Bool) -> String {
        switch language {
        case .en: return expanded ? "Collapse CPU Core Details" : "Expand CPU Core Details"
        case .zh: return expanded ? "收起 CPU 核心详情" : "展开 CPU 核心详情"
        case .ja: return expanded ? "CPU コア詳細を折りたたむ" : "CPU コア詳細を展開"
        case .ko: return expanded ? "CPU 코어 세부 정보 접기" : "CPU 코어 세부 정보 펼치기"
        }
    }

    func menuToggleLabel(enabled: Bool, text: String) -> String {
        enabled ? "✓ \(text)" : text
    }

    var menuShowTemperatures: String {
        switch language {
        case .en: return "Temperature Sensors"
        case .zh: return "显示温度传感"
        case .ja: return "温度センサーを表示"
        case .ko: return "온도 센서 표시"
        }
    }

    var menuShowDisk: String {
        switch language {
        case .en: return "Disk Space"
        case .zh: return "显示硬盘空间"
        case .ja: return "ディスク容量を表示"
        case .ko: return "디스크 공간 표시"
        }
    }

    var menuGlassTransparency: String {
        switch language {
        case .en: return "Glass Transparency"
        case .zh: return "玻璃透明度"
        case .ja: return "ガラス透明度"
        case .ko: return "유리 투명도"
        }
    }

    func glassPresetLabel(value: Double) -> String {
        let pct = Int((value * 100).rounded())
        switch (language, pct) {
        case (.en, 0): return "Opaque 0%"
        case (.en, 30): return "Frosted 30%"
        case (.en, 65): return "Clear 65%"
        case (.en, 85): return "Ultra Clear 85%"
        case (.en, 100): return "Transparent 100%"
        case (.zh, 0): return "不透明 0%"
        case (.zh, 30): return "磨砂 30%"
        case (.zh, 65): return "清透 65%"
        case (.zh, 85): return "极透 85%"
        case (.zh, 100): return "全透明 100%"
        case (.ja, 0): return "不透明 0%"
        case (.ja, 30): return "フロスト 30%"
        case (.ja, 65): return "クリア 65%"
        case (.ja, 85): return "高透過 85%"
        case (.ja, 100): return "完全透明 100%"
        case (.ko, 0): return "불투명 0%"
        case (.ko, 30): return "반투명 30%"
        case (.ko, 65): return "클리어 65%"
        case (.ko, 85): return "초투명 85%"
        case (.ko, 100): return "완전 투명 100%"
        default: return "\(pct)%"
        }
    }

    func menuSliderToggle(visible: Bool) -> String {
        switch language {
        case .en: return visible ? "Hide Transparency Slider" : "Adjust Transparency Slider…"
        case .zh: return visible ? "隐藏透明度滑块" : "调节玻璃透明度滑块…"
        case .ja: return visible ? "透明度スライダーを隠す" : "透明度スライダーを調整…"
        case .ko: return visible ? "투명도 슬라이더 숨기기" : "투명도 슬라이더 조절…"
        }
    }

    var menuScale: String {
        switch language {
        case .en: return "Scale"
        case .zh: return "缩放比例"
        case .ja: return "表示倍率"
        case .ko: return "크기 배율"
        }
    }

    func menuScaleSliderToggle(visible: Bool) -> String {
        switch language {
        case .en: return visible ? "Hide Scale Slider" : "Adjust Scale Slider…"
        case .zh: return visible ? "隐藏缩放滑块" : "调节缩放滑块…"
        case .ja: return visible ? "倍率スライダーを隠す" : "倍率スライダーを調整…"
        case .ko: return visible ? "배율 슬라이더 숨기기" : "배율 슬라이더 조절…"
        }
    }

    func menuGrouping(byApp: Bool) -> String {
        switch language {
        case .en: return byApp ? "✓ Group by App / Switch to Per Process" : "Group by App / ✓ Per Process"
        case .zh: return byApp ? "✓ 按应用合并（当前） / 切换为按进程" : "按应用合并 / ✓ 按进程显示（当前）"
        case .ja: return byApp ? "✓ アプリ別（現在） / プロセス別に切替" : "アプリ別 / ✓ プロセス別（現在）"
        case .ko: return byApp ? "✓ 앱별 병합 (현재) / 프로세스별로 전환" : "앱별 병합 / ✓ 프로세스별 (현재)"
        }
    }

    var menuTopCount: String {
        switch language {
        case .en: return "Top Items"
        case .zh: return "显示数量"
        case .ja: return "表示件数"
        case .ko: return "표시 개수"
        }
    }

    func menuTopCountOption(n: Int) -> String {
        switch language {
        case .en: return "Top \(n)"
        case .zh: return "前 \(n) 项"
        case .ja: return "上位 \(n) 件"
        case .ko: return "상위 \(n)개"
        }
    }

    var menuRefreshInterval: String {
        switch language {
        case .en: return "Refresh Interval"
        case .zh: return "刷新间隔"
        case .ja: return "更新間隔"
        case .ko: return "새로고침 간격"
        }
    }

    func menuSeconds(sec: Int) -> String {
        switch language {
        case .en: return "\(sec)s"
        case .zh: return "\(sec) 秒"
        case .ja: return "\(sec) 秒"
        case .ko: return "\(sec)초"
        }
    }

    var menuWindowLevel: String {
        switch language {
        case .en: return "Window Level"
        case .zh: return "窗口层级"
        case .ja: return "ウィンドウ階層"
        case .ko: return "창 계층"
        }
    }

    var menuCurrentDesktop: String {
        switch language {
        case .en: return "Current Desktop (No Flash)"
        case .zh: return "固定在当前桌面（防切屏闪烁）"
        case .ja: return "現在のデスクトップに固定（点滅防止）"
        case .ko: return "현재 데스크탑에 고정 (깜박임 방지)"
        }
    }

    var menuAllDesktops: String {
        switch language {
        case .en: return "All Desktops"
        case .zh: return "跨所有桌面显示"
        case .ja: return "すべてのデスクトップに表示"
        case .ko: return "모든 데스크탑에 표시"
        }
    }

    var menuAlwaysOnTop: String {
        switch language {
        case .en: return "Always on Top"
        case .zh: return "置顶悬浮"
        case .ja: return "常に最前面"
        case .ko: return "항상 위에 표시"
        }
    }

    var menuLockPosition: String {
        switch language {
        case .en: return "Lock Position"
        case .zh: return "锁定位置（防误拖）"
        case .ja: return "位置をロック"
        case .ko: return "위치 잠금"
        }
    }

    var menuLaunchAtLogin: String {
        switch language {
        case .en: return "Launch at Login"
        case .zh: return "开机自动启动"
        case .ja: return "ログイン時に起動"
        case .ko: return "로그인 시 자동 실행"
        }
    }

    func menuUpdateToLatest(version: String) -> String {
        switch language {
        case .en: return "Update to Latest (v\(version))"
        case .zh: return "一键更新到最新版 (v\(version))"
        case .ja: return "最新版に更新 (v\(version))"
        case .ko: return "최신 버전으로 업데이트 (v\(version))"
        }
    }

    var menuOpenActivityMonitor: String {
        switch language {
        case .en: return "Open Activity Monitor"
        case .zh: return "打开活动监视器"
        case .ja: return "アクティビティモニタを開く"
        case .ko: return "활성 상태 보기 열기"
        }
    }

    var menuRefreshNow: String {
        switch language {
        case .en: return "Refresh Now"
        case .zh: return "立即刷新"
        case .ja: return "今すぐ更新"
        case .ko: return "지금 새로고침"
        }
    }

    var menuQuit: String {
        switch language {
        case .en: return "Quit RAMWidget"
        case .zh: return "退出 RAMWidget"
        case .ja: return "RAMWidget を終了"
        case .ko: return "RAMWidget 종료"
        }
    }
}

// MARK: - Models

enum MemoryPressureLevel: Int {
    case normal = 1
    case warning = 2
    case critical = 4

    var label: String {
        switch self {
        case .normal: return "正常"
        case .warning: return "警告"
        case .critical: return "危急"
        }
    }

    var color: Color {
        switch self {
        case .normal: return .green
        case .warning: return .orange
        case .critical: return .red
        }
    }
}

struct ProcessMemoryItem: Identifiable, Equatable {
    let id: String
    let name: String
    let bytes: UInt64
    let processCount: Int
    let iconPath: String?
}

struct CPUCoreUsage: Identifiable, Equatable {
    let id: Int
    let clusterIndex: Int
    let usage: Double
    let user: Double
    let system: Double
}

struct CPUClusterInfo: Equatable {
    let name: String
    let coreCount: Int
}

struct CPUSnapshot: Equatable {
    let totalUsage: Double
    let userUsage: Double
    let systemUsage: Double
    let clusters: [CPUClusterInfo]
    let cores: [CPUCoreUsage]

    static let empty = CPUSnapshot(
        totalUsage: 0,
        userUsage: 0,
        systemUsage: 0,
        clusters: [],
        cores: []
    )

    static let preview: CPUSnapshot = {
        let clusters = [
            CPUClusterInfo(name: "Performance", coreCount: 6),
            CPUClusterInfo(name: "Efficiency", coreCount: 6),
        ]
        let pUsages: [(Double, Double)] = [
            (0.42, 0.14), (0.31, 0.10), (0.28, 0.08),
            (0.56, 0.18), (0.22, 0.07), (0.19, 0.06),
        ]
        let eUsages: [(Double, Double)] = [
            (0.14, 0.06), (0.11, 0.04), (0.09, 0.05),
            (0.17, 0.05), (0.08, 0.03), (0.06, 0.03),
        ]
        var cores: [CPUCoreUsage] = []
        for (idx, pair) in pUsages.enumerated() {
            cores.append(CPUCoreUsage(id: idx, clusterIndex: 0, usage: min(1.0, pair.0 + pair.1), user: pair.0, system: pair.1))
        }
        for (idx, pair) in eUsages.enumerated() {
            cores.append(CPUCoreUsage(id: pUsages.count + idx, clusterIndex: 1, usage: min(1.0, pair.0 + pair.1), user: pair.0, system: pair.1))
        }
        let userAvg = cores.map(\.user).reduce(0, +) / Double(cores.count)
        let sysAvg = cores.map(\.system).reduce(0, +) / Double(cores.count)
        return CPUSnapshot(
            totalUsage: min(1.0, userAvg + sysAvg),
            userUsage: userAvg,
            systemUsage: sysAvg,
            clusters: clusters,
            cores: cores
        )
    }()
}

struct GPUSnapshot: Equatable {
    let name: String
    let deviceUtilization: Double
    let rendererUtilization: Double
    let tilerUtilization: Double
    let inUseMemoryBytes: UInt64
    let available: Bool

    static let empty = GPUSnapshot(
        name: "GPU",
        deviceUtilization: 0,
        rendererUtilization: 0,
        tilerUtilization: 0,
        inUseMemoryBytes: 0,
        available: false
    )

    static let preview = GPUSnapshot(
        name: "Apple Silicon GPU",
        deviceUtilization: 0.18,
        rendererUtilization: 0.14,
        tilerUtilization: 0.06,
        inUseMemoryBytes: UInt64(1.25 * 1_073_741_824.0),
        available: true
    )
}

struct SensorReading: Identifiable, Equatable {
    let id: String
    let label: String
    let celsius: Double
    let peakCelsius: Double

    static let preview: [SensorReading] = [
        SensorReading(id: "cpu", label: "CPU", celsius: 42.3, peakCelsius: 48.1),
        SensorReading(id: "gpu", label: "GPU", celsius: 39.0, peakCelsius: 41.2),
        SensorReading(id: "ssd", label: "SSD", celsius: 31.4, peakCelsius: 33.0),
        SensorReading(id: "battery", label: "电池", celsius: 26.2, peakCelsius: 26.5),
    ]
}

struct DiskSnapshot: Equatable {
    let totalBytes: UInt64
    let usedBytes: UInt64
    let freeBytes: UInt64
    let available: Bool

    var usedRatio: Double {
        guard totalBytes > 0 else { return 0 }
        return min(1.0, max(0.0, Double(usedBytes) / Double(totalBytes)))
    }

    static let empty = DiskSnapshot(totalBytes: 0, usedBytes: 0, freeBytes: 0, available: false)
    static let preview = DiskSnapshot(
        totalBytes: 1_000_000_000_000,
        usedBytes: 642_000_000_000,
        freeBytes: 358_000_000_000,
        available: true
    )
}

struct RAMSnapshot {
    let totalBytes: UInt64
    let appBytes: UInt64
    let wiredBytes: UInt64
    let compressedBytes: UInt64
    let cachedBytes: UInt64
    let usedBytes: UInt64
    let freeBytes: UInt64
    let swapUsedBytes: UInt64
    let swapTotalBytes: UInt64
    let pressure: MemoryPressureLevel
    let topItems: [ProcessMemoryItem]
    let cpu: CPUSnapshot
    let gpu: GPUSnapshot
    let temperatures: [SensorReading]
    let disk: DiskSnapshot
    let updatedAt: Date

    static let empty = RAMSnapshot(
        totalBytes: 1,
        appBytes: 0,
        wiredBytes: 0,
        compressedBytes: 0,
        cachedBytes: 0,
        usedBytes: 0,
        freeBytes: 0,
        swapUsedBytes: 0,
        swapTotalBytes: 0,
        pressure: .normal,
        topItems: [],
        cpu: .empty,
        gpu: .empty,
        temperatures: [],
        disk: .empty,
        updatedAt: Date()
    )

    static let preview: RAMSnapshot = {
        let gib: UInt64 = 1_073_741_824
        let mib: UInt64 = 1_048_576
        let total = 32 * gib
        let app = UInt64(11.2 * Double(gib))
        let wired = UInt64(3.4 * Double(gib))
        let compressed = UInt64(4.0 * Double(gib))
        let used = app + wired + compressed
        let free = total - used
        let cached = UInt64(7.8 * Double(gib))
        let swapUsed = UInt64(0.5 * Double(gib))
        let swapTotal = 2 * gib

        let items: [ProcessMemoryItem] = [
            ProcessMemoryItem(id: "demo:safari", name: "Safari", bytes: UInt64(3.82 * Double(gib)), processCount: 6, iconPath: "demo:safari"),
            ProcessMemoryItem(id: "demo:xcode", name: "Xcode", bytes: UInt64(3.45 * Double(gib)), processCount: 4, iconPath: "demo:xcode"),
            ProcessMemoryItem(id: "demo:chrome", name: "Google Chrome", bytes: UInt64(2.94 * Double(gib)), processCount: 12, iconPath: "demo:chrome"),
            ProcessMemoryItem(id: "demo:vscode", name: "Visual Studio Code", bytes: UInt64(1.86 * Double(gib)), processCount: 7, iconPath: "demo:vscode"),
            ProcessMemoryItem(id: "demo:docker", name: "Docker", bytes: UInt64(1.42 * Double(gib)), processCount: 5, iconPath: "demo:docker"),
            ProcessMemoryItem(id: "demo:slack", name: "Slack", bytes: 864 * mib, processCount: 3, iconPath: "demo:slack"),
            ProcessMemoryItem(id: "demo:spotify", name: "Spotify", bytes: 412 * mib, processCount: 2, iconPath: "demo:spotify"),
            ProcessMemoryItem(id: "demo:terminal", name: "Terminal", bytes: 168 * mib, processCount: 1, iconPath: "demo:terminal"),
        ]

        return RAMSnapshot(
            totalBytes: total,
            appBytes: app,
            wiredBytes: wired,
            compressedBytes: compressed,
            cachedBytes: cached,
            usedBytes: used,
            freeBytes: free,
            swapUsedBytes: swapUsed,
            swapTotalBytes: swapTotal,
            pressure: .normal,
            topItems: items,
            cpu: .preview,
            gpu: .preview,
            temperatures: SensorReading.preview,
            disk: .preview,
            updatedAt: Date()
        )
    }()
}

// MARK: - Formatting

enum MemoryFormatter {
    static func format(_ bytes: UInt64) -> String {
        let gb = Double(bytes) / 1_073_741_824.0
        if gb >= 10.0 {
            return String(format: "%.1f GB", gb)
        } else if gb >= 1.0 {
            return String(format: "%.2f GB", gb)
        } else {
            let mb = Double(bytes) / 1_048_576.0
            if mb >= 100.0 {
                return String(format: "%.0f MB", mb)
            } else if mb >= 1.0 {
                return String(format: "%.1f MB", mb)
            } else {
                let kb = Double(bytes) / 1024.0
                return String(format: "%.0f KB", kb)
            }
        }
    }

    static func formatCompactGB(_ bytes: UInt64) -> String {
        let gb = Double(bytes) / 1_073_741_824.0
        if gb >= 1.0 {
            return String(format: "%.1f GB", gb)
        }
        let mb = Double(bytes) / 1_048_576.0
        return String(format: "%.0f MB", mb)
    }

    static func formatTotal(_ bytes: UInt64) -> String {
        let gb = Double(bytes) / 1_073_741_824.0
        if abs(gb - gb.rounded()) < 0.05 {
            return String(format: "%.0f GB", gb.rounded())
        }
        return String(format: "%.1f GB", gb)
    }

    /// Formats disk capacity using macOS Finder / Disk Utility decimal units (1 GB = 10^9 bytes).
    static func formatDisk(_ bytes: UInt64) -> String {
        if bytes >= 1_000_000_000_000 {
            return String(format: "%.2f TB", Double(bytes) / 1_000_000_000_000.0)
        }
        let gb = Double(bytes) / 1_000_000_000.0
        if gb >= 100.0 {
            return String(format: "%.0f GB", gb)
        } else if gb >= 1.0 {
            return String(format: "%.1f GB", gb)
        } else {
            return String(format: "%.0f MB", Double(bytes) / 1_000_000.0)
        }
    }
}

enum ThermalStyle {
    static func color(for celsius: Double) -> Color {
        if celsius >= 75.0 { return .red }
        if celsius >= 55.0 { return .orange }
        return .green
    }
}

enum LoadStyle {
    static func color(for usage: Double) -> Color {
        if usage >= 0.80 { return .red }
        if usage >= 0.55 { return .orange }
        if usage >= 0.30 { return .cyan }
        return .blue
    }
}

// MARK: - CPU Sampler

final class CPUSampler {
    private struct CoreTicks {
        let user: UInt32
        let system: UInt32
        let idle: UInt32
        let nice: UInt32
    }

    private let hostPort = mach_host_self()
    private let clusters: [CPUClusterInfo]
    private var previousTicks: [CoreTicks] = []

    init() {
        self.clusters = CPUSampler.detectClusters()
    }

    private static func sysctlString(_ name: String) -> String? {
        var size: Int = 0
        guard sysctlbyname(name, nil, &size, nil, 0) == 0, size > 1 else { return nil }
        var buf = [CChar](repeating: 0, count: size)
        guard sysctlbyname(name, &buf, &size, nil, 0) == 0 else { return nil }
        buf[buf.count - 1] = 0
        let s = String(cString: buf).trimmingCharacters(in: .whitespacesAndNewlines)
        return s.isEmpty ? nil : s
    }

    private static func sysctlInt(_ name: String) -> Int? {
        var value: Int32 = 0
        var size = MemoryLayout<Int32>.size
        guard sysctlbyname(name, &value, &size, nil, 0) == 0, value > 0 else { return nil }
        return Int(value)
    }

    private static func detectClusters() -> [CPUClusterInfo] {
        var result: [CPUClusterInfo] = []
        for idx in 0..<4 {
            guard let count = sysctlInt("hw.perflevel\(idx).logicalcpu"), count > 0 else {
                break
            }
            let name = sysctlString("hw.perflevel\(idx).name") ?? "Cluster \(idx + 1)"
            result.append(CPUClusterInfo(name: name, coreCount: count))
        }
        if !result.isEmpty {
            return result
        }
        let ncpu = sysctlInt("hw.activecpu") ?? sysctlInt("hw.ncpu") ?? ProcessInfo.processInfo.processorCount
        return [CPUClusterInfo(name: "CPU", coreCount: max(1, ncpu))]
    }

    private func readRawTicks() -> [CoreTicks]? {
        var numCPUs: natural_t = 0
        var cpuInfo: processor_info_array_t?
        var numCPUInfo: mach_msg_type_number_t = 0

        let rc = host_processor_info(hostPort, PROCESSOR_CPU_LOAD_INFO, &numCPUs, &cpuInfo, &numCPUInfo)
        guard rc == KERN_SUCCESS, let info = cpuInfo else {
            return nil
        }
        defer {
            let byteCount = vm_size_t(numCPUInfo) * vm_size_t(MemoryLayout<integer_t>.stride)
            vm_deallocate(mach_task_self_, vm_address_t(bitPattern: info), byteCount)
        }

        let coreCount = Int(numCPUs)
        let stateStride = Int(CPU_STATE_MAX)
        guard coreCount > 0, Int(numCPUInfo) >= coreCount * stateStride else {
            return nil
        }

        var ticks: [CoreTicks] = []
        ticks.reserveCapacity(coreCount)
        for i in 0..<coreCount {
            let base = i * stateStride
            let user = UInt32(bitPattern: info[base + Int(CPU_STATE_USER)])
            let system = UInt32(bitPattern: info[base + Int(CPU_STATE_SYSTEM)])
            let idle = UInt32(bitPattern: info[base + Int(CPU_STATE_IDLE)])
            let nice = UInt32(bitPattern: info[base + Int(CPU_STATE_NICE)])
            ticks.append(CoreTicks(user: user, system: system, idle: idle, nice: nice))
        }
        return ticks
    }

    private func clusterIndex(forCore coreIndex: Int) -> Int {
        var offset = 0
        for (idx, cluster) in clusters.enumerated() {
            if coreIndex < offset + cluster.coreCount {
                return idx
            }
            offset += cluster.coreCount
        }
        return max(0, clusters.count - 1)
    }

    private func adjustedClusters(forCoreCount coreCount: Int) -> [CPUClusterInfo] {
        let sum = clusters.reduce(0) { $0 + $1.coreCount }
        if sum == coreCount && !clusters.isEmpty {
            return clusters
        }
        if coreCount > 0 {
            return [CPUClusterInfo(name: "CPU", coreCount: coreCount)]
        }
        return clusters
    }

    func sample() -> CPUSnapshot {
        guard var current = readRawTicks() else {
            return .empty
        }

        if previousTicks.count != current.count {
            previousTicks = current
            // Brief baseline interval on the background sampler queue so the first frame shows real usage
            usleep(120_000)
            if let next = readRawTicks(), next.count == current.count {
                current = next
            }
        }

        var totalUser: Double = 0
        var totalSys: Double = 0
        var totalAll: Double = 0
        var cores: [CPUCoreUsage] = []
        cores.reserveCapacity(current.count)

        let effectiveClusters = adjustedClusters(forCoreCount: current.count)
        let useDefaultMapping = effectiveClusters.count == clusters.count && effectiveClusters.first?.name == clusters.first?.name

        for i in 0..<current.count {
            let prev = previousTicks[i]
            let curr = current[i]

            let dUser = Double(curr.user &- prev.user)
            let dNice = Double(curr.nice &- prev.nice)
            let dSys = Double(curr.system &- prev.system)
            let dIdle = Double(curr.idle &- prev.idle)
            let dUserTotal = dUser + dNice
            let dTotal = dUserTotal + dSys + dIdle

            let uRatio = dTotal > 0 ? min(1.0, max(0.0, dUserTotal / dTotal)) : 0
            let sRatio = dTotal > 0 ? min(1.0, max(0.0, dSys / dTotal)) : 0
            let usedRatio = min(1.0, max(0.0, uRatio + sRatio))

            totalUser += dUserTotal
            totalSys += dSys
            totalAll += dTotal

            let cIdx = useDefaultMapping ? clusterIndex(forCore: i) : 0
            cores.append(CPUCoreUsage(id: i, clusterIndex: cIdx, usage: usedRatio, user: uRatio, system: sRatio))
        }

        previousTicks = current

        let overallUser = totalAll > 0 ? min(1.0, max(0.0, totalUser / totalAll)) : 0
        let overallSys = totalAll > 0 ? min(1.0, max(0.0, totalSys / totalAll)) : 0
        let overallTotal = min(1.0, max(0.0, overallUser + overallSys))

        return CPUSnapshot(
            totalUsage: overallTotal,
            userUsage: overallUser,
            systemUsage: overallSys,
            clusters: effectiveClusters,
            cores: cores
        )
    }
}

// MARK: - GPU Sampler

final class GPUSampler {
    func sample() -> GPUSnapshot {
        var iterator: io_iterator_t = 0
        let matching = IOServiceMatching("IOAccelerator")
        let rc = IOServiceGetMatchingServices(kIOMainPortDefault, matching, &iterator)
        guard rc == KERN_SUCCESS, iterator != 0 else {
            return .empty
        }
        defer { IOObjectRelease(iterator) }

        var best: GPUSnapshot?
        var service = IOIteratorNext(iterator)
        while service != 0 {
            defer {
                IOObjectRelease(service)
                service = IOIteratorNext(iterator)
            }

            var unmanagedProps: Unmanaged<CFMutableDictionary>?
            guard IORegistryEntryCreateCFProperties(service, &unmanagedProps, kCFAllocatorDefault, 0) == KERN_SUCCESS,
                  let dict = unmanagedProps?.takeRetainedValue() as? [String: Any] else {
                continue
            }

            guard let stats = dict["PerformanceStatistics"] as? [String: Any] else {
                continue
            }

            let model = (dict["model"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "GPU"

            func numberValue(_ key: String) -> Double {
                if let n = stats[key] as? NSNumber {
                    return n.doubleValue
                }
                return 0
            }

            let devicePct = numberValue("Device Utilization %")
            let rendererPct = numberValue("Renderer Utilization %")
            let tilerPct = numberValue("Tiler Utilization %")
            let inUseMem = UInt64(max(0, numberValue("In use system memory")))
            let allocMem = UInt64(max(0, numberValue("Alloc system memory")))
            let memBytes = inUseMem > 0 ? inUseMem : allocMem

            let candidate = GPUSnapshot(
                name: model.isEmpty ? "GPU" : model,
                deviceUtilization: min(1.0, max(0.0, devicePct / 100.0)),
                rendererUtilization: min(1.0, max(0.0, rendererPct / 100.0)),
                tilerUtilization: min(1.0, max(0.0, tilerPct / 100.0)),
                inUseMemoryBytes: memBytes,
                available: true
            )

            if let existing = best {
                if candidate.deviceUtilization > existing.deviceUtilization ||
                    (candidate.deviceUtilization == existing.deviceUtilization && candidate.inUseMemoryBytes > existing.inUseMemoryBytes) {
                    best = candidate
                }
            } else {
                best = candidate
            }
        }

        return best ?? .empty
    }
}

// MARK: - Temperature Sampler (AppleSMC + IOHID Fallback)

@_silgen_name("IOHIDEventSystemClientCreate")
private func _IOHIDEventSystemClientCreate(_ allocator: CFAllocator?) -> Unmanaged<CFTypeRef>?

@_silgen_name("IOHIDEventSystemClientSetMatching")
private func _IOHIDEventSystemClientSetMatching(_ client: CFTypeRef, _ match: CFDictionary)

@_silgen_name("IOHIDEventSystemClientCopyServices")
private func _IOHIDEventSystemClientCopyServices(_ client: CFTypeRef) -> Unmanaged<CFArray>?

@_silgen_name("IOHIDServiceClientCopyProperty")
private func _IOHIDServiceClientCopyProperty(_ service: CFTypeRef, _ key: CFString) -> Unmanaged<CFTypeRef>?

@_silgen_name("IOHIDServiceClientCopyEvent")
private func _IOHIDServiceClientCopyEvent(_ service: CFTypeRef, _ type: Int64, _ options: Int32, _ timeout: Int64) -> Unmanaged<CFTypeRef>?

@_silgen_name("IOHIDEventGetFloatValue")
private func _IOHIDEventGetFloatValue(_ event: CFTypeRef, _ field: Int32) -> Double

final class TemperatureSampler {
    private struct SMCKeyData_vers_t {
        var major: UInt8 = 0
        var minor: UInt8 = 0
        var build: UInt8 = 0
        var reserved: UInt8 = 0
        var release: UInt16 = 0
    }

    private struct SMCKeyData_pLimitData_t {
        var version: UInt16 = 0
        var length: UInt16 = 0
        var cpuPLimit: UInt32 = 0
        var gpuPLimit: UInt32 = 0
        var memPLimit: UInt32 = 0
    }

    private struct SMCKeyData_keyInfo_t {
        var dataSize: UInt32 = 0
        var dataType: UInt32 = 0
        var dataAttributes: UInt8 = 0
    }

    private struct SMCKeyData_t {
        var key: UInt32 = 0
        var vers = SMCKeyData_vers_t()
        var pLimitData = SMCKeyData_pLimitData_t()
        var keyInfo = SMCKeyData_keyInfo_t()
        var padding: UInt16 = 0
        var result: UInt8 = 0
        var status: UInt8 = 0
        var data8: UInt8 = 0
        var data32: UInt32 = 0
        var bytes: (
            UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8,
            UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8,
            UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8,
            UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8
        ) = (
            0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0,
            0, 0, 0, 0, 0, 0, 0, 0
        )
    }

    private struct CachedSMCKey {
        let code: UInt32
        let dataType: UInt32
        let dataSize: UInt32
    }

    private static let kSMCGetKeyInfo: UInt8 = 9
    private static let kSMCReadKey: UInt8 = 5
    private static let kSMCGetKeyFromIndex: UInt8 = 8
    private static let kSMCHandleYPCEvent: UInt32 = 2
    private static let kTypeFLT: UInt32 = 0x666C_7420 // "flt "
    private static let kTypeSP78: UInt32 = 0x7370_3738 // "sp78"
    private static let kTypeUI32: UInt32 = 0x7569_3332 // "ui32"
    private static let kIOHIDEventTypeTemperature: Int64 = 15
    private static let kIOHIDEventFieldTemperatureLevel: Int32 = 15 << 16

    private var smcConn: io_connect_t = 0
    private var cpuKeys: [CachedSMCKey] = []
    private var gpuKeys: [CachedSMCKey] = []
    private var socKeys: [CachedSMCKey] = []
    private var ssdKeys: [CachedSMCKey] = []
    private var batteryKeys: [CachedSMCKey] = []

    private var hidClient: CFTypeRef?

    init() {
        setupSMC()
        setupHIDFallback()
    }

    deinit {
        if smcConn != 0 {
            IOServiceClose(smcConn)
            smcConn = 0
        }
    }

    private static func fourCC(_ s: String) -> UInt32 {
        var v: UInt32 = 0
        for b in s.utf8.prefix(4) {
            v = (v << 8) | UInt32(b)
        }
        return v
    }

    private static func fromFourCC(_ v: UInt32) -> String {
        let bytes: [UInt8] = [
            UInt8((v >> 24) & 0xFF),
            UInt8((v >> 16) & 0xFF),
            UInt8((v >> 8) & 0xFF),
            UInt8(v & 0xFF),
        ]
        return String(bytes: bytes, encoding: .ascii) ?? "????"
    }

    private func smcCall(_ input: SMCKeyData_t) -> (kern_return_t, SMCKeyData_t) {
        var inp = input
        var out = SMCKeyData_t()
        var outSize = MemoryLayout<SMCKeyData_t>.stride
        let rc = IOConnectCallStructMethod(
            smcConn,
            Self.kSMCHandleYPCEvent,
            &inp,
            MemoryLayout<SMCKeyData_t>.stride,
            &out,
            &outSize
        )
        return (rc, out)
    }

    private func readSMCKeyInfo(code: UInt32) -> CachedSMCKey? {
        var req = SMCKeyData_t()
        req.key = code
        req.data8 = Self.kSMCGetKeyInfo
        let (rc, info) = smcCall(req)
        guard rc == KERN_SUCCESS, info.result == 0 else { return nil }
        return CachedSMCKey(code: code, dataType: info.keyInfo.dataType, dataSize: info.keyInfo.dataSize)
    }

    private func readSMCTemperature(_ key: CachedSMCKey) -> Double? {
        var req = SMCKeyData_t()
        req.key = key.code
        req.keyInfo.dataSize = key.dataSize
        req.data8 = Self.kSMCReadKey
        let (rc, val) = smcCall(req)
        guard rc == KERN_SUCCESS, val.result == 0 else { return nil }

        let temp: Double
        if key.dataType == Self.kTypeFLT && key.dataSize == 4 {
            let f: Float = withUnsafeBytes(of: val.bytes) { raw in
                raw.loadUnaligned(as: Float.self)
            }
            temp = Double(f)
        } else if key.dataType == Self.kTypeSP78 && key.dataSize == 2 {
            let (b0, b1) = withUnsafeBytes(of: val.bytes) { raw in
                (raw[0], raw[1])
            }
            let signedRaw = Int16(bitPattern: (UInt16(b0) << 8) | UInt16(b1))
            temp = Double(signedRaw) / 256.0
        } else {
            return nil
        }

        guard temp.isFinite, temp > 5.0, temp < 120.0 else { return nil }
        return temp
    }

    private func readSMCKeyCount() -> Int {
        guard let keyInfo = readSMCKeyInfo(code: Self.fourCC("#KEY")),
              keyInfo.dataType == Self.kTypeUI32,
              keyInfo.dataSize == 4 else {
            return 0
        }
        var req = SMCKeyData_t()
        req.key = keyInfo.code
        req.keyInfo.dataSize = keyInfo.dataSize
        req.data8 = Self.kSMCReadKey
        let (rc, val) = smcCall(req)
        guard rc == KERN_SUCCESS, val.result == 0 else { return 0 }
        return withUnsafeBytes(of: val.bytes) { raw in
            let v = (UInt32(raw[0]) << 24) | (UInt32(raw[1]) << 16) | (UInt32(raw[2]) << 8) | UInt32(raw[3])
            return Int(v)
        }
    }

    private func setupSMC() {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSMC"))
        guard service != 0 else { return }
        defer { IOObjectRelease(service) }

        var conn: io_connect_t = 0
        guard IOServiceOpen(service, mach_task_self_, 0, &conn) == KERN_SUCCESS, conn != 0 else {
            return
        }
        self.smcConn = conn

        let keyCount = readSMCKeyCount()
        guard keyCount > 0 else { return }

        let excludedKeys: Set<String> = ["TCHP", "TCMb"]
        for idx in 0..<keyCount {
            var req = SMCKeyData_t()
            req.data8 = Self.kSMCGetKeyFromIndex
            req.data32 = UInt32(idx)
            let (rc, out) = smcCall(req)
            guard rc == KERN_SUCCESS, out.result == 0 else { continue }

            let name = Self.fromFourCC(out.key)
            guard name.hasPrefix("T"), !excludedKeys.contains(name) else { continue }

            guard let info = readSMCKeyInfo(code: out.key),
                  info.dataType == Self.kTypeFLT || info.dataType == Self.kTypeSP78,
                  readSMCTemperature(info) != nil else {
                continue
            }

            let prefix = String(name.prefix(2))
            switch prefix {
            case "Tp", "Te", "Tc", "TC":
                cpuKeys.append(info)
            case "Tg", "TG":
                gpuKeys.append(info)
            case "Ts", "TJ", "TP":
                socKeys.append(info)
            case "TH", "TN":
                ssdKeys.append(info)
            case "TB":
                batteryKeys.append(info)
            default:
                break
            }
        }
    }

    private func setupHIDFallback() {
        guard let client = _IOHIDEventSystemClientCreate(kCFAllocatorDefault)?.takeRetainedValue() else {
            return
        }
        let match: [String: Any] = ["PrimaryUsagePage": 0xFF00, "PrimaryUsage": 5]
        _IOHIDEventSystemClientSetMatching(client, match as CFDictionary)
        self.hidClient = client
    }

    private func aggregate(_ values: [Double]) -> (avg: Double, max: Double)? {
        guard !values.isEmpty else { return nil }
        let sum = values.reduce(0, +)
        let peak = values.max() ?? 0
        return (sum / Double(values.count), peak)
    }

    private func sampleHIDBuckets() -> (soc: [Double], ssd: [Double], battery: [Double]) {
        guard let client = hidClient,
              let services = _IOHIDEventSystemClientCopyServices(client)?.takeRetainedValue() as? [AnyObject] else {
            return ([], [], [])
        }
        var socVals: [Double] = []
        var ssdVals: [Double] = []
        var batVals: [Double] = []

        for service in services {
            let name = (_IOHIDServiceClientCopyProperty(service, "Product" as CFString)?.takeRetainedValue() as? String) ?? ""
            let lower = name.lowercased()
            if lower.contains("tcal") || lower.contains("tdev") {
                continue
            }
            guard let event = _IOHIDServiceClientCopyEvent(service, Self.kIOHIDEventTypeTemperature, 0, 0)?.takeRetainedValue() else {
                continue
            }
            let val = _IOHIDEventGetFloatValue(event, Self.kIOHIDEventFieldTemperatureLevel)
            guard val.isFinite, val > 5.0, val < 120.0 else { continue }

            if lower.contains("tdie") {
                socVals.append(val)
            } else if lower.contains("nand") {
                ssdVals.append(val)
            } else if lower.contains("battery") {
                batVals.append(val)
            }
        }
        return (socVals, ssdVals, batVals)
    }

    func sample() -> [SensorReading] {
        var cpuStat: (avg: Double, max: Double)?
        var gpuStat: (avg: Double, max: Double)?
        var socStat: (avg: Double, max: Double)?
        var ssdStat: (avg: Double, max: Double)?
        var batStat: (avg: Double, max: Double)?

        if smcConn != 0 {
            cpuStat = aggregate(cpuKeys.compactMap { readSMCTemperature($0) })
            gpuStat = aggregate(gpuKeys.compactMap { readSMCTemperature($0) })
            socStat = aggregate(socKeys.compactMap { readSMCTemperature($0) })
            ssdStat = aggregate(ssdKeys.compactMap { readSMCTemperature($0) })
            batStat = aggregate(batteryKeys.compactMap { readSMCTemperature($0) })
        }

        if cpuStat == nil || socStat == nil || ssdStat == nil || batStat == nil {
            let hid = sampleHIDBuckets()
            if socStat == nil { socStat = aggregate(hid.soc) }
            if ssdStat == nil { ssdStat = aggregate(hid.ssd) }
            if batStat == nil { batStat = aggregate(hid.battery) }
        }

        var readings: [SensorReading] = []
        if let cpu = cpuStat {
            readings.append(SensorReading(id: "cpu", label: "CPU", celsius: cpu.avg, peakCelsius: cpu.max))
        } else if let soc = socStat {
            readings.append(SensorReading(id: "soc", label: "SoC", celsius: soc.avg, peakCelsius: soc.max))
        }

        if let gpu = gpuStat {
            readings.append(SensorReading(id: "gpu", label: "GPU", celsius: gpu.avg, peakCelsius: gpu.max))
        }

        if let ssd = ssdStat {
            readings.append(SensorReading(id: "ssd", label: "SSD", celsius: ssd.avg, peakCelsius: ssd.max))
        }

        if let bat = batStat {
            readings.append(SensorReading(id: "battery", label: "电池", celsius: bat.avg, peakCelsius: bat.max))
        } else if cpuStat != nil, let soc = socStat {
            readings.append(SensorReading(id: "soc", label: "SoC", celsius: soc.avg, peakCelsius: soc.max))
        }

        return Array(readings.prefix(4))
    }
}

// MARK: - Disk Space Sampler (Read-Only Volume Metadata, Cached)

final class DiskSampler {
    private let rootURL = URL(fileURLWithPath: "/")
    private let refreshInterval: TimeInterval = 15.0
    private var cached: DiskSnapshot = .empty
    private var lastSampledAt: Date = .distantPast

    func sample(force: Bool = false) -> DiskSnapshot {
        let now = Date()
        if !force && cached.available && now.timeIntervalSince(lastSampledAt) < refreshInterval {
            return cached
        }

        let keys: Set<URLResourceKey> = [
            .volumeTotalCapacityKey,
            .volumeAvailableCapacityForImportantUsageKey,
            .volumeAvailableCapacityKey,
        ]
        guard let values = try? rootURL.resourceValues(forKeys: keys),
              let totalInt = values.volumeTotalCapacity,
              totalInt > 0 else {
            return cached
        }

        let totalBytes = UInt64(totalInt)
        let freeBytes: UInt64
        if let important = values.volumeAvailableCapacityForImportantUsage, important >= 0 {
            freeBytes = min(totalBytes, UInt64(important))
        } else if let avail = values.volumeAvailableCapacity, avail >= 0 {
            freeBytes = min(totalBytes, UInt64(avail))
        } else {
            return cached
        }

        let usedBytes = totalBytes > freeBytes ? totalBytes - freeBytes : 0
        let snap = DiskSnapshot(totalBytes: totalBytes, usedBytes: usedBytes, freeBytes: freeBytes, available: true)
        cached = snap
        lastSampledAt = now
        return snap
    }
}

// MARK: - RAM & System Sampler

final class RAMSampler {
    private let hostPort = mach_host_self()
    private let totalBytes: UInt64
    private let pageSize: UInt64
    private let cpuSampler = CPUSampler()
    private let gpuSampler = GPUSampler()
    private let tempSampler = TemperatureSampler()
    private let diskSampler = DiskSampler()

    init() {
        var mem: UInt64 = 0
        var len = MemoryLayout<UInt64>.size
        var mib: [Int32] = [CTL_HW, HW_MEMSIZE]
        if sysctl(&mib, 2, &mem, &len, nil, 0) != 0 {
            mem = 0
        }
        self.totalBytes = mem > 0 ? mem : 1

        var ps: vm_size_t = 0
        if host_page_size(hostPort, &ps) != KERN_SUCCESS {
            ps = 0
        }
        self.pageSize = ps > 0 ? UInt64(ps) : 16384
    }

    func sample(groupByApp: Bool, topCount: Int, includeTemperatures: Bool, includeDisk: Bool, forceDiskRefresh: Bool = false) -> RAMSnapshot {
        var vm = vm_statistics64_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64_data_t>.stride / MemoryLayout<integer_t>.stride)
        let kerr: kern_return_t = withUnsafeMutablePointer(to: &vm) { ptr in
            ptr.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { intPtr in
                host_statistics64(hostPort, HOST_VM_INFO64, intPtr, &count)
            }
        }

        let appBytes: UInt64
        let wiredBytes: UInt64
        let compressedBytes: UInt64
        let cachedBytes: UInt64
        let usedBytes: UInt64
        let freeBytes: UInt64

        if kerr == KERN_SUCCESS {
            let internalPages = Int64(vm.internal_page_count)
            let purgeablePages = Int64(vm.purgeable_count)
            appBytes = UInt64(max(0, internalPages - purgeablePages)).multipliedReportingOverflow(by: pageSize).partialValue
            wiredBytes = UInt64(vm.wire_count).multipliedReportingOverflow(by: pageSize).partialValue
            compressedBytes = UInt64(vm.compressor_page_count).multipliedReportingOverflow(by: pageSize).partialValue
            let cachedPages = UInt64(vm.external_page_count).addingReportingOverflow(UInt64(vm.purgeable_count)).partialValue
            cachedBytes = cachedPages.multipliedReportingOverflow(by: pageSize).partialValue
            let appAndWired = appBytes.addingReportingOverflow(wiredBytes).partialValue
            usedBytes = min(totalBytes, appAndWired.addingReportingOverflow(compressedBytes).partialValue)
            freeBytes = totalBytes > usedBytes ? totalBytes - usedBytes : 0
        } else {
            appBytes = 0
            wiredBytes = 0
            compressedBytes = 0
            cachedBytes = 0
            usedBytes = 0
            freeBytes = totalBytes
        }

        var swap = xsw_usage()
        var swapSize = MemoryLayout<xsw_usage>.size
        let swapOK = sysctlbyname("vm.swapusage", &swap, &swapSize, nil, 0) == 0
        let swapUsed = swapOK ? swap.xsu_used : 0
        let swapTotal = swapOK ? swap.xsu_total : 0

        var pressureRaw: Int32 = 1
        var pressureSize = MemoryLayout<Int32>.size
        if sysctlbyname("kern.memorystatus_vm_pressure_level", &pressureRaw, &pressureSize, nil, 0) != 0 {
            pressureRaw = 1
        }
        let pressure = MemoryPressureLevel(rawValue: Int(pressureRaw)) ?? .normal

        let topItems = sampleTopProcesses(groupByApp: groupByApp, topCount: topCount)
        let cpuSnap = cpuSampler.sample()
        let gpuSnap = gpuSampler.sample()
        let temps = includeTemperatures ? tempSampler.sample() : []
        let diskSnap = includeDisk ? diskSampler.sample(force: forceDiskRefresh) : .empty

        return RAMSnapshot(
            totalBytes: totalBytes,
            appBytes: appBytes,
            wiredBytes: wiredBytes,
            compressedBytes: compressedBytes,
            cachedBytes: cachedBytes,
            usedBytes: usedBytes,
            freeBytes: freeBytes,
            swapUsedBytes: swapUsed,
            swapTotalBytes: swapTotal,
            pressure: pressure,
            topItems: topItems,
            cpu: cpuSnap,
            gpu: gpuSnap,
            temperatures: temps,
            disk: diskSnap,
            updatedAt: Date()
        )
    }

    private struct GroupAcc {
        var name: String
        var bytes: UInt64
        var count: Int
        var iconPath: String?
    }

    private func sampleTopProcesses(groupByApp: Bool, topCount: Int) -> [ProcessMemoryItem] {
        let estimated = proc_listallpids(nil, 0)
        guard estimated > 0 else { return [] }

        var pids = [pid_t](repeating: 0, count: Int(estimated) + 64)
        let bufferSize = Int32(pids.count * MemoryLayout<pid_t>.stride)
        let actualCount = proc_listallpids(&pids, bufferSize)
        guard actualCount > 0 else { return [] }
        let count = min(Int(actualCount), pids.count)

        var groups: [String: GroupAcc] = [:]
        groups.reserveCapacity(count)

        var pathBuf = [CChar](repeating: 0, count: 4096)
        var nameBuf = [CChar](repeating: 0, count: 256)
        let fm = FileManager.default

        for i in 0..<count {
            let pid = pids[i]
            if pid <= 0 { continue }

            var rusage = rusage_info_v4()
            let rc = withUnsafeMutablePointer(to: &rusage) { ptr in
                ptr.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) {
                    proc_pid_rusage(pid, RUSAGE_INFO_V4, $0)
                }
            }
            if rc != 0 { continue }
            let footprint = rusage.ri_phys_footprint
            if footprint == 0 { continue }

            pathBuf[0] = 0
            let pathLen = proc_pidpath(pid, &pathBuf, UInt32(pathBuf.count))
            let execPath: String? = pathLen > 0 ? {
                let end = min(Int(pathLen), pathBuf.count - 1)
                pathBuf[end] = 0
                return String(cString: pathBuf)
            }() : nil

            let outerAppPath: String? = execPath.flatMap { extractOutermostAppBundle(from: $0) }

            let key: String
            let displayName: String
            let iconPath: String?

            if groupByApp {
                if let appPath = outerAppPath {
                    key = "app:\(appPath)"
                    var name = fm.displayName(atPath: appPath)
                    if name.hasSuffix(".app") {
                        name = String(name.dropLast(4))
                    }
                    displayName = name
                    iconPath = appPath
                } else {
                    let procName = resolveProcessName(pid: pid, execPath: execPath, nameBuf: &nameBuf)
                    key = "proc:\(procName)"
                    displayName = procName
                    iconPath = nil
                }
            } else {
                let procName = resolveProcessName(pid: pid, execPath: execPath, nameBuf: &nameBuf)
                key = "pid:\(pid)"
                displayName = procName
                iconPath = outerAppPath
            }

            if var existing = groups[key] {
                let (sum, overflow) = existing.bytes.addingReportingOverflow(footprint)
                existing.bytes = overflow ? UInt64.max : sum
                existing.count += 1
                groups[key] = existing
            } else {
                groups[key] = GroupAcc(name: displayName, bytes: footprint, count: 1, iconPath: iconPath)
            }
        }

        let sorted = groups.sorted { lhs, rhs in
            if lhs.value.bytes != rhs.value.bytes {
                return lhs.value.bytes > rhs.value.bytes
            }
            return lhs.value.name.localizedCaseInsensitiveCompare(rhs.value.name) == .orderedAscending
        }

        return sorted.prefix(max(1, topCount)).map { entry in
            ProcessMemoryItem(
                id: entry.key,
                name: entry.value.name,
                bytes: entry.value.bytes,
                processCount: entry.value.count,
                iconPath: entry.value.iconPath
            )
        }
    }

    private func extractOutermostAppBundle(from path: String) -> String? {
        guard let range = path.range(of: ".app/") else { return nil }
        let candidate = String(path[..<range.upperBound].dropLast())
        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: candidate, isDirectory: &isDir), isDir.boolValue else {
            return nil
        }
        return candidate
    }

    private func resolveProcessName(pid: pid_t, execPath: String?, nameBuf: inout [CChar]) -> String {
        for i in nameBuf.indices { nameBuf[i] = 0 }
        let len = proc_name(pid, &nameBuf, UInt32(nameBuf.count - 1))
        if len > 0 {
            let end = min(Int(len), nameBuf.count - 1)
            nameBuf[end] = 0
            let s = String(cString: nameBuf).trimmingCharacters(in: .whitespacesAndNewlines)
            if !s.isEmpty { return s }
        }
        if let execPath = execPath {
            let last = (execPath as NSString).lastPathComponent
            if !last.isEmpty { return last }
        }
        return "PID \(pid)"
    }
}

// MARK: - LaunchAgent Helper

enum LaunchAgentManager {
    static let label = "io.github.chemwzd.ram-widget"

    static var plistURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents/\(label).plist")
    }

    static var executablePath: String {
        if let bundleExec = Bundle.main.executablePath, Bundle.main.bundleURL.pathExtension == "app" {
            return bundleExec
        }
        return FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Applications/RAMWidget.app/Contents/MacOS/RAMWidget")
            .path
    }

    static var errorLogPath: String {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Logs/RAMWidget.err.log")
            .path
    }

    static var isEnabled: Bool {
        FileManager.default.fileExists(atPath: plistURL.path)
    }

    @discardableResult
    private static func runLaunchctl(_ arguments: [String]) -> Int32 {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/bin/launchctl")
        task.arguments = arguments
        task.standardOutput = Pipe()
        task.standardError = Pipe()
        do {
            try task.run()
            task.waitUntilExit()
            return task.terminationStatus
        } catch {
            return -1
        }
    }

    static func setEnabled(_ enabled: Bool) {
        let fm = FileManager.default
        let uid = getuid()
        let domain = "gui/\(uid)"
        if enabled {
            let dir = plistURL.deletingLastPathComponent()
            try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
            let plist: [String: Any] = [
                "Label": label,
                "ProgramArguments": [executablePath],
                "RunAtLoad": true,
                "KeepAlive": false,
                "StandardErrorPath": errorLogPath,
            ]
            if let data = try? PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0) {
                do {
                    try data.write(to: plistURL, options: .atomic)
                    runLaunchctl(["enable", "\(domain)/\(label)"])
                    runLaunchctl(["bootout", "\(domain)/\(label)"])
                    runLaunchctl(["bootstrap", domain, plistURL.path])
                } catch {
                    // Leave state unchanged if plist write fails
                }
            }
        } else {
            runLaunchctl(["bootout", "\(domain)/\(label)"])
            try? fm.removeItem(at: plistURL)
        }
    }
}

// MARK: - Self-Updater (On-Demand GitHub Update)

enum UpdateState: Equatable {
    case idle
    case checking
    case downloading(String)
    case building(String)
    case restarting
    case upToDate(version: String, shortSHA: String)
    case failed(String)

    var isBusy: Bool {
        switch self {
        case .checking, .downloading, .building, .restarting:
            return true
        case .idle, .upToDate, .failed:
            return false
        }
    }

    var statusText: String {
        switch self {
        case .idle: return ""
        case .checking: return "正在检查更新…"
        case .downloading(let sha): return "正在下载源码 (\(sha))…"
        case .building(let sha): return "正在编译签名 (\(sha))…"
        case .restarting: return "更新完成，正在重启…"
        case .upToDate(let version, let sha): return "已是最新 v\(version) (\(sha))"
        case .failed(let msg): return msg
        }
    }
}

final class AppUpdater {
    static let repoOwner = "Chemwzd"
    static let repoName = "ram-widget"
    static let branch = "main"

    static var currentVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.2.0"
    }

    static var currentCommit: String {
        (Bundle.main.infoDictionary?["RAMWidgetCommit"] as? String ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private let queue = DispatchQueue(label: "io.github.chemwzd.ram-widget.updater", qos: .userInitiated)

    private struct GitHubCommitResponse: Decodable {
        let sha: String
    }

    private static func isValidSHA(_ sha: String) -> Bool {
        guard sha.count == 40 else { return false }
        return sha.utf8.allSatisfy { b in
            (b >= 48 && b <= 57) || (b >= 65 && b <= 70) || (b >= 97 && b <= 102)
        }
    }

    @discardableResult
    private static func runTool(
        _ path: String,
        arguments: [String],
        currentDirectory: URL? = nil,
        environment: [String: String]? = nil
    ) -> (status: Int32, stderr: String) {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: path)
        task.arguments = arguments
        if let dir = currentDirectory {
            task.currentDirectoryURL = dir
        }
        if let env = environment {
            task.environment = env
        }
        let errPipe = Pipe()
        task.standardOutput = Pipe()
        task.standardError = errPipe
        do {
            try task.run()
            let errData = errPipe.fileHandleForReading.readDataToEndOfFile()
            task.waitUntilExit()
            let errText = String(data: errData, encoding: .utf8)?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return (task.terminationStatus, errText)
        } catch {
            return (-1, error.localizedDescription)
        }
    }

    private static func fetchDataSync(from url: URL, timeout: TimeInterval, headers: [String: String] = [:]) -> (data: Data?, status: Int, error: String?) {
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: timeout)
        for (k, v) in headers {
            request.setValue(v, forHTTPHeaderField: k)
        }
        let semaphore = DispatchSemaphore(value: 0)
        var outData: Data?
        var outStatus = 0
        var outError: String?
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                outError = error.localizedDescription
            } else if let http = response as? HTTPURLResponse {
                outStatus = http.statusCode
                outData = data
            } else {
                outError = "无效的服务器响应"
            }
            semaphore.signal()
        }
        task.resume()
        _ = semaphore.wait(timeout: .now() + timeout + 5)
        return (outData, outStatus, outError)
    }

    private func emit(_ state: UpdateState, to onState: @escaping (UpdateState) -> Void) {
        DispatchQueue.main.async {
            onState(state)
        }
    }

    private static func parseRefSHA(from pktLineData: Data, ref: String) -> String? {
        guard let text = String(data: pktLineData, encoding: .utf8) else { return nil }
        let suffix = " \(ref)"
        for rawLine in text.split(whereSeparator: { $0 == "\n" || $0 == "\r" }) {
            let line = String(rawLine)
            guard let range = line.range(of: suffix) else { continue }
            let afterRef = line[range.upperBound...]
            if !afterRef.isEmpty && !afterRef.hasPrefix("\0") && !afterRef.hasPrefix(" ") {
                continue
            }
            let prefix = String(line[..<range.lowerBound])
            guard prefix.count >= 40 else { continue }
            let sha = String(prefix.suffix(40)).lowercased()
            if isValidSHA(sha) {
                return sha
            }
        }
        return nil
    }

    private static func fetchLatestCommitSHA() -> (sha: String?, error: String?) {
        // Primary: Git Smart HTTP info/refs (not subject to api.github.com 60/hr IP rate limit)
        if let refsURL = URL(string: "https://github.com/\(repoOwner)/\(repoName).git/info/refs?service=git-upload-pack") {
            let refsRes = fetchDataSync(
                from: refsURL,
                timeout: 15,
                headers: ["User-Agent": "git/2.40"]
            )
            if refsRes.status == 200,
               let data = refsRes.data,
               let sha = parseRefSHA(from: data, ref: "refs/heads/\(branch)") {
                return (sha, nil)
            }
        }

        // Fallback: GitHub REST API
        guard let apiURL = URL(string: "https://api.github.com/repos/\(repoOwner)/\(repoName)/commits/\(branch)") else {
            return (nil, "更新地址无效")
        }
        let metaRes = fetchDataSync(
            from: apiURL,
            timeout: 15,
            headers: [
                "Accept": "application/vnd.github+json",
                "User-Agent": "RAMWidget/\(currentVersion)",
            ]
        )
        if let err = metaRes.error {
            return (nil, "检查更新失败：\(err)")
        }
        if metaRes.status == 403 {
            return (nil, "GitHub 接口限流 (HTTP 403)，请稍后重试")
        }
        guard metaRes.status == 200, let metaData = metaRes.data,
              let decoded = try? JSONDecoder().decode(GitHubCommitResponse.self, from: metaData),
              isValidSHA(decoded.sha) else {
            return (nil, "获取最新版本失败 (HTTP \(metaRes.status))")
        }
        return (decoded.sha.lowercased(), nil)
    }

    func checkAndUpdate(force: Bool, onState: @escaping (UpdateState) -> Void) {
        queue.async { [weak self] in
            guard let self = self else { return }
            self.emit(.checking, to: onState)

            let latestRes = Self.fetchLatestCommitSHA()
            guard let latestSHA = latestRes.sha else {
                self.emit(.failed(latestRes.error ?? "获取最新版本失败"), to: onState)
                return
            }
            let shortSHA = String(latestSHA.prefix(7))
            let currentSHA = Self.currentCommit.lowercased()

            if !force && !currentSHA.isEmpty && (latestSHA.hasPrefix(currentSHA) || currentSHA.hasPrefix(latestSHA)) {
                self.emit(.upToDate(version: Self.currentVersion, shortSHA: shortSHA), to: onState)
                return
            }

            let cltCheck = Self.runTool("/usr/bin/xcode-select", arguments: ["-p"])
            guard cltCheck.status == 0 else {
                self.emit(.failed("需先安装 Xcode Command Line Tools"), to: onState)
                return
            }

            self.emit(.downloading(shortSHA), to: onState)

            let fm = FileManager.default
            let tempDir = fm.temporaryDirectory.appendingPathComponent("RAMWidgetUpdate-\(UUID().uuidString)")
            do {
                try fm.createDirectory(at: tempDir, withIntermediateDirectories: true)
            } catch {
                self.emit(.failed("创建临时目录失败"), to: onState)
                return
            }
            defer {
                try? fm.removeItem(at: tempDir)
            }

            guard let tarballURL = URL(string: "https://codeload.github.com/\(Self.repoOwner)/\(Self.repoName)/tar.gz/\(latestSHA)") else {
                self.emit(.failed("下载地址无效"), to: onState)
                return
            }

            let tarRes = Self.fetchDataSync(
                from: tarballURL,
                timeout: 60,
                headers: ["User-Agent": "RAMWidget/\(Self.currentVersion)"]
            )
            if let err = tarRes.error {
                self.emit(.failed("下载失败：\(err)"), to: onState)
                return
            }
            guard tarRes.status == 200, let tarData = tarRes.data, !tarData.isEmpty else {
                self.emit(.failed("下载源码失败 (HTTP \(tarRes.status))"), to: onState)
                return
            }

            let tarPath = tempDir.appendingPathComponent("source.tar.gz")
            do {
                try tarData.write(to: tarPath, options: .atomic)
            } catch {
                self.emit(.failed("写入源码包失败"), to: onState)
                return
            }

            self.emit(.building(shortSHA), to: onState)

            let untarRes = Self.runTool("/usr/bin/tar", arguments: ["-xzf", tarPath.path, "-C", tempDir.path])
            guard untarRes.status == 0 else {
                self.emit(.failed("解压源码失败"), to: onState)
                return
            }

            let entries = (try? fm.contentsOfDirectory(at: tempDir, includingPropertiesForKeys: [.isDirectoryKey], options: .skipsHiddenFiles)) ?? []
            guard let sourceDir = entries.first(where: { url in
                fm.fileExists(atPath: url.appendingPathComponent("scripts/build.sh").path) &&
                fm.fileExists(atPath: url.appendingPathComponent("Sources/main.swift").path)
            }) else {
                self.emit(.failed("源码包结构异常"), to: onState)
                return
            }

            let buildEnv: [String: String] = [
                "PATH": "/usr/bin:/bin:/usr/sbin:/sbin",
                "HOME": NSHomeDirectory(),
                "RAMWIDGET_COMMIT": latestSHA,
            ]
            let buildRes = Self.runTool(
                "/bin/bash",
                arguments: ["scripts/build.sh"],
                currentDirectory: sourceDir,
                environment: buildEnv
            )
            guard buildRes.status == 0 else {
                self.emit(.failed("编译失败，已保留当前版本"), to: onState)
                return
            }

            let builtBundle = sourceDir.appendingPathComponent("build/RAMWidget.app")
            guard fm.fileExists(atPath: builtBundle.path),
                  Self.runTool("/usr/bin/codesign", arguments: ["--verify", "--strict", builtBundle.path]).status == 0 else {
                self.emit(.failed("编译产物校验失败"), to: onState)
                return
            }

            let targetBundle: URL
            if Bundle.main.bundleURL.pathExtension == "app" {
                targetBundle = Bundle.main.bundleURL
            } else {
                targetBundle = fm.homeDirectoryForCurrentUser.appendingPathComponent("Applications/RAMWidget.app")
            }

            let parentDir = targetBundle.deletingLastPathComponent()
            try? fm.createDirectory(at: parentDir, withIntermediateDirectories: true)

            let stagedTarget = parentDir.appendingPathComponent("\(targetBundle.lastPathComponent).new")
            let backupTarget = parentDir.appendingPathComponent("\(targetBundle.lastPathComponent).bak")
            try? fm.removeItem(at: stagedTarget)
            try? fm.removeItem(at: backupTarget)

            let copyRes = Self.runTool("/usr/bin/ditto", arguments: ["--norsrc", builtBundle.path, stagedTarget.path])
            guard copyRes.status == 0 else {
                try? fm.removeItem(at: stagedTarget)
                self.emit(.failed("复制新版本失败"), to: onState)
                return
            }

            _ = Self.runTool("/usr/bin/xattr", arguments: ["-cr", stagedTarget.path])
            let signRes = Self.runTool("/usr/bin/codesign", arguments: ["--force", "--sign", "-", stagedTarget.path])
            let verifyRes = Self.runTool("/usr/bin/codesign", arguments: ["--verify", "--strict", stagedTarget.path])
            guard signRes.status == 0, verifyRes.status == 0 else {
                try? fm.removeItem(at: stagedTarget)
                self.emit(.failed("签名校验失败，已保留当前版本"), to: onState)
                return
            }

            let hadExisting = fm.fileExists(atPath: targetBundle.path)
            do {
                if hadExisting {
                    try fm.moveItem(at: targetBundle, to: backupTarget)
                }
                try fm.moveItem(at: stagedTarget, to: targetBundle)
            } catch {
                if hadExisting && !fm.fileExists(atPath: targetBundle.path) && fm.fileExists(atPath: backupTarget.path) {
                    try? fm.moveItem(at: backupTarget, to: targetBundle)
                }
                try? fm.removeItem(at: stagedTarget)
                self.emit(.failed("替换应用失败，已回滚"), to: onState)
                return
            }
            try? fm.removeItem(at: backupTarget)

            self.emit(.restarting, to: onState)
            Thread.sleep(forTimeInterval: 0.35)

            let serviceTarget = "gui/\(getuid())/\(LaunchAgentManager.label)"
            let agentCheck = Self.runTool("/bin/launchctl", arguments: ["print", serviceTarget])
            if agentCheck.status == 0 {
                let kickRes = Self.runTool("/bin/launchctl", arguments: ["kickstart", "-k", serviceTarget])
                if kickRes.status == 0 {
                    return
                }
            }

            DispatchQueue.main.async {
                let config = NSWorkspace.OpenConfiguration()
                config.createsNewApplicationInstance = true
                NSWorkspace.shared.openApplication(at: targetBundle, configuration: config) { _, _ in
                    DispatchQueue.main.async {
                        NSApp.terminate(nil)
                    }
                }
            }
        }
    }
}

// MARK: - ViewModel

final class RAMMonitorViewModel: ObservableObject {
    private enum PrefKey {
        static let language = "language"
        static let groupByApp = "groupByApp"
        static let topCount = "topCount"
        static let refreshInterval = "refreshInterval"
        static let alwaysOnTop = "alwaysOnTop"
        static let joinAllDesktopSpaces = "joinAllDesktopSpaces"
        static let positionLocked = "positionLocked"
        static let cpuExpanded = "cpuExpanded"
        static let showTemperatures = "showTemperatures"
        static let showDisk = "showDisk"
        static let glassTransparency = "glassTransparency"
        static let uiScale = "uiScale"
        static let windowX = "windowX"
        static let windowY = "windowY"
    }

    static let glassTransparencyRange: ClosedRange<Double> = 0.0...1.0
    static let glassPresetValues: [Double] = [0.00, 0.30, 0.65, 0.85, 1.00]
    static let uiScaleRange: ClosedRange<Double> = 1.0...3.0
    static let uiScalePresetValues: [Double] = [1.00, 1.25, 1.50, 2.00, 2.50, 3.00]

    var l10n: L10n { L10n(language: language) }

    @Published var language: AppLanguage {
        didSet {
            guard !isPreview else { return }
            defaults.set(language.rawValue, forKey: PrefKey.language)
        }
    }
    @Published var snapshot: RAMSnapshot = .empty
    @Published var groupByApp: Bool {
        didSet {
            guard !isPreview else { return }
            defaults.set(groupByApp, forKey: PrefKey.groupByApp)
            refreshNow()
        }
    }
    @Published var topCount: Int {
        didSet {
            guard !isPreview else { return }
            defaults.set(topCount, forKey: PrefKey.topCount)
            onLayoutConfigChanged?()
            refreshNow()
        }
    }
    @Published var refreshInterval: Double {
        didSet {
            guard !isPreview else { return }
            defaults.set(refreshInterval, forKey: PrefKey.refreshInterval)
            restartTimer()
        }
    }
    @Published var alwaysOnTop: Bool {
        didSet {
            guard !isPreview else { return }
            defaults.set(alwaysOnTop, forKey: PrefKey.alwaysOnTop)
            onWindowConfigChanged?()
        }
    }
    @Published var joinAllDesktopSpaces: Bool {
        didSet {
            guard !isPreview else { return }
            defaults.set(joinAllDesktopSpaces, forKey: PrefKey.joinAllDesktopSpaces)
            onWindowConfigChanged?()
        }
    }
    @Published var positionLocked: Bool {
        didSet {
            guard !isPreview else { return }
            defaults.set(positionLocked, forKey: PrefKey.positionLocked)
            onWindowConfigChanged?()
        }
    }
    @Published var cpuExpanded: Bool {
        didSet {
            guard !isPreview else { return }
            defaults.set(cpuExpanded, forKey: PrefKey.cpuExpanded)
            onLayoutConfigChanged?()
        }
    }
    @Published var showTemperatures: Bool {
        didSet {
            guard !isPreview else { return }
            defaults.set(showTemperatures, forKey: PrefKey.showTemperatures)
            onLayoutConfigChanged?()
            refreshNow()
        }
    }
    @Published var showDisk: Bool {
        didSet {
            guard !isPreview else { return }
            defaults.set(showDisk, forKey: PrefKey.showDisk)
            onLayoutConfigChanged?()
            refreshNow(forceDisk: true)
        }
    }
    @Published var glassTransparency: Double {
        didSet {
            let clamped = min(Self.glassTransparencyRange.upperBound, max(Self.glassTransparencyRange.lowerBound, glassTransparency))
            if clamped != glassTransparency {
                glassTransparency = clamped
                return
            }
            guard !isPreview else { return }
            defaults.set(glassTransparency, forKey: PrefKey.glassTransparency)
            onAppearanceConfigChanged?()
        }
    }
    @Published var uiScale: Double {
        didSet {
            let clamped = min(Self.uiScaleRange.upperBound, max(Self.uiScaleRange.lowerBound, uiScale))
            if clamped != uiScale {
                uiScale = clamped
                return
            }
            guard !isPreview else { return }
            defaults.set(uiScale, forKey: PrefKey.uiScale)
            onScaleChanged?()
        }
    }
    @Published var showGlassSlider: Bool = false {
        didSet {
            if showGlassSlider && showScaleSlider {
                showScaleSlider = false
            }
            guard !isPreview else { return }
            onLayoutConfigChanged?()
        }
    }
    @Published var showScaleSlider: Bool = false {
        didSet {
            if showScaleSlider && showGlassSlider {
                showGlassSlider = false
            }
            guard !isPreview else { return }
            onLayoutConfigChanged?()
        }
    }
    @Published var updateState: UpdateState = .idle {
        didSet {
            guard !isPreview else { return }
            onLayoutConfigChanged?()
        }
    }
    @Published var launchAtLogin: Bool

    var onWindowConfigChanged: (() -> Void)?
    var onLayoutConfigChanged: (() -> Void)?
    var onAppearanceConfigChanged: (() -> Void)?
    var onScaleChanged: (() -> Void)?

    let isPreview: Bool
    private let defaults = UserDefaults.standard
    private let sampler: RAMSampler?
    private let updater = AppUpdater()
    private var dismissUpdateWorkItem: DispatchWorkItem?
    private let queue = DispatchQueue(label: "io.github.chemwzd.ram-widget.sampler", qos: .utility)
    private var timer: Timer?
    private var iconCache: [String: NSImage] = [:]
    private let genericIcon: NSImage = {
        let icon = NSWorkspace.shared.icon(for: .applicationBundle)
        icon.size = NSSize(width: 64, height: 64)
        return icon
    }()

    init(
        previewSnapshot: RAMSnapshot? = nil,
        previewIcons: [String: NSImage] = [:],
        previewCPUExpanded: Bool = false,
        previewGlassTransparency: Double = 0.65,
        previewLanguage: AppLanguage = .en,
        previewUIScale: Double = 1.0
    ) {
        if let previewSnapshot = previewSnapshot {
            self.isPreview = true
            self.sampler = nil
            self.language = previewLanguage
            self.groupByApp = true
            self.topCount = previewSnapshot.topItems.count
            self.refreshInterval = 3.0
            self.alwaysOnTop = false
            self.joinAllDesktopSpaces = false
            self.positionLocked = false
            self.cpuExpanded = previewCPUExpanded
            self.showTemperatures = !previewSnapshot.temperatures.isEmpty
            self.showDisk = previewSnapshot.disk.available
            self.glassTransparency = previewGlassTransparency
            self.uiScale = min(Self.uiScaleRange.upperBound, max(Self.uiScaleRange.lowerBound, previewUIScale))
            self.showGlassSlider = false
            self.showScaleSlider = false
            self.launchAtLogin = true
            self.snapshot = previewSnapshot
            self.iconCache = previewIcons
            return
        }

        self.isPreview = false
        self.sampler = RAMSampler()
        self.launchAtLogin = LaunchAgentManager.isEnabled

        if let savedLang = defaults.string(forKey: PrefKey.language),
           let parsed = AppLanguage(rawValue: savedLang) {
            self.language = parsed
        } else {
            self.language = .en
        }

        if defaults.object(forKey: PrefKey.groupByApp) != nil {
            self.groupByApp = defaults.bool(forKey: PrefKey.groupByApp)
        } else {
            self.groupByApp = true
        }
        let savedTop = defaults.integer(forKey: PrefKey.topCount)
        self.topCount = [5, 8, 12].contains(savedTop) ? savedTop : 8

        let savedInterval = defaults.double(forKey: PrefKey.refreshInterval)
        self.refreshInterval = [2.0, 3.0, 5.0, 10.0].contains(savedInterval) ? savedInterval : 3.0

        self.alwaysOnTop = defaults.bool(forKey: PrefKey.alwaysOnTop)
        self.joinAllDesktopSpaces = defaults.bool(forKey: PrefKey.joinAllDesktopSpaces)
        self.positionLocked = defaults.bool(forKey: PrefKey.positionLocked)
        self.cpuExpanded = defaults.bool(forKey: PrefKey.cpuExpanded)

        if defaults.object(forKey: PrefKey.showTemperatures) != nil {
            self.showTemperatures = defaults.bool(forKey: PrefKey.showTemperatures)
        } else {
            self.showTemperatures = true
        }

        if defaults.object(forKey: PrefKey.showDisk) != nil {
            self.showDisk = defaults.bool(forKey: PrefKey.showDisk)
        } else {
            self.showDisk = true
        }

        if defaults.object(forKey: PrefKey.glassTransparency) != nil {
            let savedTransparency = defaults.double(forKey: PrefKey.glassTransparency)
            self.glassTransparency = min(Self.glassTransparencyRange.upperBound, max(Self.glassTransparencyRange.lowerBound, savedTransparency))
        } else {
            self.glassTransparency = 0.65
        }

        if defaults.object(forKey: PrefKey.uiScale) != nil {
            let savedScale = defaults.double(forKey: PrefKey.uiScale)
            self.uiScale = min(Self.uiScaleRange.upperBound, max(Self.uiScaleRange.lowerBound, savedScale))
        } else {
            self.uiScale = 1.0
        }

        refreshNow()
        restartTimer()
    }

    deinit {
        timer?.invalidate()
    }

    func savedWindowOrigin() -> NSPoint? {
        guard defaults.object(forKey: PrefKey.windowX) != nil,
              defaults.object(forKey: PrefKey.windowY) != nil else {
            return nil
        }
        return NSPoint(
            x: defaults.double(forKey: PrefKey.windowX),
            y: defaults.double(forKey: PrefKey.windowY)
        )
    }

    func saveWindowOrigin(_ origin: NSPoint) {
        defaults.set(Double(origin.x), forKey: PrefKey.windowX)
        defaults.set(Double(origin.y), forKey: PrefKey.windowY)
    }

    func icon(for item: ProcessMemoryItem) -> NSImage {
        guard let path = item.iconPath else {
            return genericIcon
        }
        if let cached = iconCache[path] {
            return cached
        }
        let img = NSWorkspace.shared.icon(forFile: path)
        img.size = NSSize(width: 64, height: 64)
        if iconCache.count > 64 {
            let activePaths = Set(snapshot.topItems.compactMap(\.iconPath))
            iconCache = iconCache.filter { activePaths.contains($0.key) }
        }
        iconCache[path] = img
        return img
    }

    func toggleLaunchAtLogin() {
        guard !isPreview else { return }
        let next = !launchAtLogin
        LaunchAgentManager.setEnabled(next)
        launchAtLogin = LaunchAgentManager.isEnabled
    }

    func openActivityMonitor() {
        guard !isPreview else { return }
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        task.arguments = ["-b", "com.apple.ActivityMonitor"]
        try? task.run()
    }

    func triggerUpdate(force: Bool = false) {
        guard !isPreview, !updateState.isBusy else { return }
        dismissUpdateWorkItem?.cancel()
        dismissUpdateWorkItem = nil
        updater.checkAndUpdate(force: force) { [weak self] state in
            guard let self = self else { return }
            withAnimation(.easeInOut(duration: 0.18)) {
                self.updateState = state
            }
            if case .upToDate = state {
                let work = DispatchWorkItem { [weak self] in
                    guard let self = self else { return }
                    if case .upToDate = self.updateState {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            self.updateState = .idle
                        }
                    }
                }
                self.dismissUpdateWorkItem = work
                DispatchQueue.main.asyncAfter(deadline: .now() + 5.0, execute: work)
            }
        }
    }

    func dismissUpdateBanner() {
        dismissUpdateWorkItem?.cancel()
        dismissUpdateWorkItem = nil
        withAnimation(.easeInOut(duration: 0.18)) {
            updateState = .idle
        }
    }

    func restartTimer() {
        timer?.invalidate()
        guard !isPreview else { return }
        let newTimer = Timer(timeInterval: refreshInterval, repeats: true) { [weak self] _ in
            self?.refreshNow()
        }
        newTimer.tolerance = 0.25
        RunLoop.main.add(newTimer, forMode: .common)
        timer = newTimer
    }

    func refreshNow(forceDisk: Bool = false) {
        guard let sampler = sampler else { return }
        let group = groupByApp
        let top = topCount
        let includeTemps = showTemperatures
        let includeDisk = showDisk
        queue.async { [weak self] in
            guard let self = self else { return }
            let snap = sampler.sample(
                groupByApp: group,
                topCount: top,
                includeTemperatures: includeTemps,
                includeDisk: includeDisk,
                forceDiskRefresh: forceDisk
            )
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                let prevTempEmpty = self.snapshot.temperatures.isEmpty
                let prevDiskAvailable = self.snapshot.disk.available
                let prevTopCount = self.snapshot.topItems.count
                let prevCoreCount = self.snapshot.cpu.cores.count
                self.snapshot = snap
                if prevTempEmpty != snap.temperatures.isEmpty ||
                    prevDiskAvailable != snap.disk.available ||
                    prevTopCount != snap.topItems.count ||
                    prevCoreCount != snap.cpu.cores.count {
                    self.onLayoutConfigChanged?()
                }
            }
        }
    }

    var estimatedHeight: CGFloat {
        var h: CGFloat = 290 + CGFloat(topCount) * 23
        if showTemperatures && !snapshot.temperatures.isEmpty {
            h += 42
        }
        if showDisk && snapshot.disk.available {
            h += 52
        }
        if showGlassSlider {
            h += 38
        }
        if showScaleSlider {
            h += 38
        }
        if updateState != .idle {
            h += 34
        }
        if cpuExpanded {
            let clusters = snapshot.cpu.clusters
            if !clusters.isEmpty {
                for cluster in clusters {
                    let rows = Int(ceil(Double(cluster.coreCount) / 5.0))
                    h += 24 + CGFloat(rows) * 32
                }
                h += 18
            }
        }
        return ceil(h * CGFloat(uiScale))
    }
}

// MARK: - SwiftUI Views

struct RAMWidgetView: View {
    @ObservedObject var viewModel: RAMMonitorViewModel
    @Environment(\.colorScheme) private var colorScheme

    static let baseWidgetWidth: CGFloat = 324
    static let baseCornerRadius: CGFloat = 22

    private var s: CGFloat {
        CGFloat(min(RAMMonitorViewModel.uiScaleRange.upperBound, max(RAMMonitorViewModel.uiScaleRange.lowerBound, viewModel.uiScale)))
    }
    private func sc(_ value: CGFloat) -> CGFloat {
        value * s
    }
    private var scaledWidth: CGFloat {
        ceil(Self.baseWidgetWidth * s)
    }
    private var scaledCornerRadius: CGFloat {
        Self.baseCornerRadius * s
    }
    private var adaptiveControlSize: ControlSize {
        if s >= 2.1 { return .large }
        if s >= 1.45 { return .regular }
        if s >= 1.15 { return .small }
        return .mini
    }

    private var l10n: L10n { viewModel.l10n }
    private var snap: RAMSnapshot { viewModel.snapshot }
    private var transparency: Double {
        min(1.0, max(0.0, viewModel.glassTransparency))
    }
    private var density: Double {
        1.0 - transparency
    }
    private var veilOpacity: Double {
        // Strictly monotonic: 0.96 (opaque at 0%) -> 0.53 (30%) -> 0.17 (65%) -> 0.04 (85%) -> 0.00 (100%)
        0.96 * pow(density, 1.65)
    }
    private var sheenOpacity: Double {
        let base = colorScheme == .dark ? 0.14 : 0.42
        let curve = sin(transparency * .pi) * 0.85 + density * 0.15
        return max(0.0, base * curve)
    }
    private var rimStrength: Double {
        // Crisp Liquid Glass refraction rim across 0%-90%, dissolving gently to 0 at 100%
        max(0.0, 1.0 - pow(transparency, 4.0))
    }
    private var subCardScale: Double {
        max(0.18, 1.0 - transparency * 0.72)
    }
    private var usedPct: Double {
        guard snap.totalBytes > 0 else { return 0 }
        return min(1.0, Double(snap.usedBytes) / Double(snap.totalBytes))
    }
    private var maxItemBytes: UInt64 {
        max(1, snap.topItems.first?.bytes ?? 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: sc(9)) {
            topBarView

            if viewModel.updateState != .idle {
                updateBannerView
            }

            if viewModel.showScaleSlider {
                scaleSliderBarView
            }

            if viewModel.showGlassSlider {
                glassSliderBarView
            }

            computeCardsRow

            if viewModel.cpuExpanded && !snap.cpu.cores.isEmpty {
                cpuPerCorePanel
            }

            if viewModel.showTemperatures && !snap.temperatures.isEmpty {
                temperatureRowView
            }

            if viewModel.showDisk && snap.disk.available {
                diskSummaryCard
            }

            glassDivider

            ramHeaderView
            stackedBarView
            detailGridView

            glassDivider

            rankingHeaderView
            rankingListView
        }
        .padding(sc(13))
        .frame(width: scaledWidth, alignment: .topLeading)
        .background(cardGlassSurface)
        .overlay(cardGlassRim)
        .contextMenu {
            widgetMenuContent
        }
    }

    private var cardGlassSurface: some View {
        ZStack {
            if colorScheme == .dark {
                RoundedRectangle(cornerRadius: scaledCornerRadius, style: .continuous)
                    .fill(Color(red: 0.11, green: 0.12, blue: 0.15).opacity(veilOpacity))
            } else {
                RoundedRectangle(cornerRadius: scaledCornerRadius, style: .continuous)
                    .fill(Color(nsColor: .windowBackgroundColor).opacity(veilOpacity))
                RoundedRectangle(cornerRadius: scaledCornerRadius, style: .continuous)
                    .fill(Color.white.opacity(veilOpacity * 0.45))
            }

            RoundedRectangle(cornerRadius: scaledCornerRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(sheenOpacity),
                            Color.white.opacity(sheenOpacity * 0.18),
                            Color.clear,
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }

    private var cardGlassRim: some View {
        let colors: [Color] = colorScheme == .dark
            ? [
                Color.white.opacity(0.42 * rimStrength),
                Color.white.opacity(0.14 * rimStrength),
                Color.white.opacity(0.05 * rimStrength),
                Color.white.opacity(0.24 * rimStrength),
            ]
            : [
                Color.white.opacity(0.75 * rimStrength),
                Color.white.opacity(0.25 * rimStrength),
                Color.black.opacity(0.06 * rimStrength),
                Color.white.opacity(0.45 * rimStrength),
            ]
        return RoundedRectangle(cornerRadius: scaledCornerRadius, style: .continuous)
            .stroke(
                LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                lineWidth: max(1.0, 1.0 * s)
            )
            .allowsHitTesting(false)
    }

    private var glassDivider: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.11))
            .frame(height: max(0.6, 0.6 * s))
    }

    private var topBarView: some View {
        HStack(spacing: sc(6)) {
            Image(systemName: "waveform.path.ecg")
                .font(.system(size: sc(11.5), weight: .semibold))
                .foregroundStyle(.secondary)

            Text(l10n.appTitle)
                .font(.system(size: sc(12), weight: .semibold))

            if viewModel.positionLocked {
                Image(systemName: "lock.fill")
                    .font(.system(size: sc(9)))
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: sc(4))

            if !viewModel.isPreview {
                if viewModel.updateState.isBusy {
                    ProgressView()
                        .controlSize(.mini)
                        .scaleEffect(0.65 * s)
                        .frame(width: sc(18), height: sc(18))
                } else {
                    Button {
                        viewModel.triggerUpdate(force: false)
                    } label: {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: sc(11), weight: .medium))
                            .foregroundStyle(.secondary)
                            .frame(width: sc(18), height: sc(18))
                    }
                    .buttonStyle(.plain)
                    .help(l10n.updateTooltip(version: AppUpdater.currentVersion))
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        viewModel.showScaleSlider.toggle()
                    }
                } label: {
                    Image(systemName: "textformat.size")
                        .font(.system(size: sc(11), weight: .medium))
                        .foregroundStyle(viewModel.showScaleSlider ? Color.primary : Color.secondary)
                        .frame(width: sc(20), height: sc(18))
                }
                .buttonStyle(.plain)
                .help(l10n.scaleTooltip)

                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        viewModel.showGlassSlider.toggle()
                    }
                } label: {
                    Image(systemName: "circle.lefthalf.filled")
                        .font(.system(size: sc(11.5), weight: .medium))
                        .foregroundStyle(viewModel.showGlassSlider ? Color.primary : Color.secondary)
                        .frame(width: sc(20), height: sc(18))
                }
                .buttonStyle(.plain)
                .help(l10n.transparencyTooltip)

                Menu {
                    widgetMenuContent
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: sc(12), weight: .medium))
                        .foregroundStyle(.secondary)
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
            } else {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: sc(11), weight: .medium))
                    .foregroundStyle(.secondary)
                Image(systemName: "textformat.size")
                    .font(.system(size: sc(11), weight: .medium))
                    .foregroundStyle(.secondary)
                Image(systemName: "circle.lefthalf.filled")
                    .font(.system(size: sc(11.5), weight: .medium))
                    .foregroundStyle(.secondary)
                Image(systemName: "ellipsis.circle")
                    .font(.system(size: sc(12), weight: .medium))
                    .foregroundStyle(.secondary)
                    .fixedSize()
            }
        }
    }

    private var updateBannerView: some View {
        HStack(spacing: sc(6)) {
            switch viewModel.updateState {
            case .checking, .downloading, .building, .restarting:
                ProgressView()
                    .controlSize(.mini)
                    .scaleEffect(0.7 * s)
                    .frame(width: sc(12), height: sc(12))
                Text(l10n.updateStatusText(viewModel.updateState))
                    .font(.system(size: sc(10), weight: .medium))
                    .lineLimit(1)
                Spacer(minLength: sc(2))

            case .upToDate:
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: sc(10.5)))
                    .foregroundStyle(.green)
                Text(l10n.updateStatusText(viewModel.updateState))
                    .font(.system(size: sc(10), weight: .medium))
                    .lineLimit(1)
                Spacer(minLength: sc(2))
                Button(l10n.reinstallButton) {
                    viewModel.triggerUpdate(force: true)
                }
                .font(.system(size: sc(9.5), weight: .medium))
                .buttonStyle(.plain)
                .padding(.horizontal, sc(5.5))
                .padding(.vertical, sc(1.5))
                .background(Capsule().fill(Color.primary.opacity(0.10)))
                Button {
                    viewModel.dismissUpdateBanner()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: sc(8.5), weight: .bold))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)

            case .failed(let msg):
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: sc(10.5)))
                    .foregroundStyle(.orange)
                Text(msg)
                    .font(.system(size: sc(9.5), weight: .medium))
                    .lineLimit(2)
                Spacer(minLength: sc(2))
                Button {
                    viewModel.dismissUpdateBanner()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: sc(8.5), weight: .bold))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)

            case .idle:
                EmptyView()
            }
        }
        .padding(.horizontal, sc(9))
        .padding(.vertical, sc(5))
        .background(innerRoundedBackground(cornerRadius: sc(10), highlighted: false))
    }

    private var scaleSliderBarView: some View {
        // Keep controls fixed-size and left-aligned so dragging never shifts the bar under the cursor
        HStack(spacing: 6) {
            Text(l10n.scaleLabel)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.secondary)

            Button {
                let stepped = ((viewModel.uiScale * 20).rounded() / 20) - 0.25
                viewModel.uiScale = max(RAMMonitorViewModel.uiScaleRange.lowerBound, stepped)
            } label: {
                Image(systemName: "minus")
                    .font(.system(size: 9, weight: .bold))
                    .frame(width: 16, height: 16)
                    .background(Circle().fill(Color.primary.opacity(0.10)))
            }
            .buttonStyle(.plain)
            .disabled(viewModel.uiScale <= RAMMonitorViewModel.uiScaleRange.lowerBound + 0.001)

            Slider(value: $viewModel.uiScale, in: RAMMonitorViewModel.uiScaleRange, step: 0.05)
                .controlSize(.mini)
                .frame(width: 96)
                .help(l10n.scaleTooltip)

            Button {
                let stepped = ((viewModel.uiScale * 20).rounded() / 20) + 0.25
                viewModel.uiScale = min(RAMMonitorViewModel.uiScaleRange.upperBound, stepped)
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 9, weight: .bold))
                    .frame(width: 16, height: 16)
                    .background(Circle().fill(Color.primary.opacity(0.10)))
            }
            .buttonStyle(.plain)
            .disabled(viewModel.uiScale >= RAMMonitorViewModel.uiScaleRange.upperBound - 0.001)

            Text("\(Int((viewModel.uiScale * 100).rounded()))%")
                .font(.system(size: 10, weight: .semibold).monospacedDigit())
                .frame(width: 36, alignment: .trailing)

            if viewModel.uiScale > 1.01 {
                Button("100%") {
                    viewModel.uiScale = 1.0
                }
                .font(.system(size: 9.5, weight: .medium).monospacedDigit())
                .buttonStyle(.plain)
                .padding(.horizontal, 5)
                .padding(.vertical, 2)
                .background(Capsule().fill(Color.primary.opacity(0.09)))
            }

            Button(l10n.doneButton) {
                withAnimation(.easeInOut(duration: 0.18)) {
                    viewModel.showScaleSlider = false
                }
            }
            .font(.system(size: 10, weight: .medium))
            .buttonStyle(.plain)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Capsule().fill(Color.primary.opacity(0.11)))
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(innerRoundedBackground(cornerRadius: 10, highlighted: false))
        .frame(maxWidth: .infinity, alignment: .leading)
        .help(l10n.scaleTooltip)
    }

    private var glassSliderBarView: some View {
        HStack(spacing: sc(7)) {
            Text(l10n.transparencyLabel)
                .font(.system(size: sc(10), weight: .medium))
                .foregroundStyle(.secondary)

            Slider(value: $viewModel.glassTransparency, in: RAMMonitorViewModel.glassTransparencyRange)
                .controlSize(adaptiveControlSize)
                .help(l10n.sliderTooltip)

            Text("\(Int((viewModel.glassTransparency * 100).rounded()))%")
                .font(.system(size: sc(10), weight: .semibold).monospacedDigit())
                .frame(width: sc(34), alignment: .trailing)

            Button(l10n.doneButton) {
                withAnimation(.easeInOut(duration: 0.18)) {
                    viewModel.showGlassSlider = false
                }
            }
            .font(.system(size: sc(10), weight: .medium))
            .buttonStyle(.plain)
            .padding(.horizontal, sc(6))
            .padding(.vertical, sc(2))
            .background(Capsule().fill(Color.primary.opacity(0.11)))
        }
        .padding(.horizontal, sc(9))
        .padding(.vertical, sc(5))
        .background(innerRoundedBackground(cornerRadius: sc(10), highlighted: false))
        .help(l10n.sliderTooltip)
    }

    private var computeCardsRow: some View {
        HStack(spacing: sc(8)) {
            cpuSummaryCard
            gpuSummaryCard
        }
    }

    private var cpuSummaryCard: some View {
        Button {
            if !viewModel.isPreview {
                withAnimation(.easeInOut(duration: 0.2)) {
                    viewModel.cpuExpanded.toggle()
                }
            }
        } label: {
            VStack(alignment: .leading, spacing: sc(5)) {
                HStack(spacing: sc(4)) {
                    Image(systemName: "cpu")
                        .font(.system(size: sc(10.5), weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text("CPU")
                        .font(.system(size: sc(11), weight: .semibold))
                    Image(systemName: viewModel.cpuExpanded ? "chevron.down" : "chevron.right")
                        .font(.system(size: sc(8.5), weight: .bold))
                        .foregroundStyle(.secondary)
                    Spacer(minLength: sc(2))
                    Text(String(format: "%.0f%%", snap.cpu.totalUsage * 100))
                        .font(.system(size: sc(12), weight: .bold).monospacedDigit())
                }

                GeometryReader { geo in
                    let w = geo.size.width
                    let uW = max(0, CGFloat(snap.cpu.userUsage) * w)
                    let sW = max(0, CGFloat(snap.cpu.systemUsage) * w)
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: sc(3), style: .continuous)
                            .fill(Color.primary.opacity(0.11))
                        HStack(spacing: 0) {
                            Rectangle().fill(Color.blue.opacity(0.92)).frame(width: uW)
                            Rectangle().fill(Color.orange.opacity(0.92)).frame(width: sW)
                        }
                        .clipShape(RoundedRectangle(cornerRadius: sc(3), style: .continuous))
                    }
                }
                .frame(height: sc(5))

                Text(l10n.cpuSubtext(userPct: snap.cpu.userUsage * 100, sysPct: snap.cpu.systemUsage * 100))
                    .font(.system(size: sc(9.5)).monospacedDigit())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
            }
            .padding(.horizontal, sc(9))
            .padding(.vertical, sc(7))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(innerCardBackground(highlighted: viewModel.cpuExpanded))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(viewModel.cpuExpanded ? l10n.cpuCollapseTooltip : l10n.cpuExpandTooltip)
    }

    private var gpuSummaryCard: some View {
        VStack(alignment: .leading, spacing: sc(5)) {
            HStack(spacing: sc(4)) {
                Image(systemName: "cube.transparent")
                    .font(.system(size: sc(10.5), weight: .semibold))
                    .foregroundStyle(.secondary)
                Text("GPU")
                    .font(.system(size: sc(11), weight: .semibold))
                Spacer(minLength: sc(2))
                Text(snap.gpu.available ? String(format: "%.0f%%", snap.gpu.deviceUtilization * 100) : "—")
                    .font(.system(size: sc(12), weight: .bold).monospacedDigit())
            }

            GeometryReader { geo in
                let w = geo.size.width
                let ratio = snap.gpu.available ? snap.gpu.deviceUtilization : 0
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: sc(3), style: .continuous)
                        .fill(Color.primary.opacity(0.11))
                    RoundedRectangle(cornerRadius: sc(3), style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.teal.opacity(0.9), Color.cyan.opacity(0.9)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(0, CGFloat(ratio) * w))
                }
            }
            .frame(height: sc(5))

            if snap.gpu.available {
                if snap.gpu.inUseMemoryBytes > 0 {
                    Text(l10n.gpuSubtextWithMem(renderPct: snap.gpu.rendererUtilization * 100, mem: MemoryFormatter.formatCompactGB(snap.gpu.inUseMemoryBytes)))
                        .font(.system(size: sc(9.5)).monospacedDigit())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                } else {
                    Text(l10n.gpuSubtextWithTiler(renderPct: snap.gpu.rendererUtilization * 100, tilerPct: snap.gpu.tilerUtilization * 100))
                        .font(.system(size: sc(9.5)).monospacedDigit())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                }
            } else {
                Text(l10n.unavailable)
                    .font(.system(size: sc(9.5)))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, sc(9))
        .padding(.vertical, sc(7))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(innerCardBackground(highlighted: false))
    }

    private func innerCardBackground(highlighted: Bool) -> some View {
        innerRoundedBackground(cornerRadius: sc(12), highlighted: highlighted)
    }

    private func innerRoundedBackground(cornerRadius: CGFloat, highlighted: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return ZStack {
            if colorScheme == .dark {
                shape.fill(Color.white.opacity((highlighted ? 0.13 : 0.075) * subCardScale))
                shape.stroke(Color.white.opacity((highlighted ? 0.26 : 0.14) * subCardScale), lineWidth: max(0.6, 0.6 * s))
            } else {
                shape.fill(Color.white.opacity((highlighted ? 0.48 : 0.34) * subCardScale))
                shape.stroke(Color.white.opacity(0.65 * subCardScale), lineWidth: max(0.6, 0.6 * s))
                shape.stroke(Color.black.opacity(0.06 * subCardScale), lineWidth: max(0.5, 0.5 * s))
            }
        }
    }

    private var cpuPerCorePanel: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: sc(5)), count: 5)
        return VStack(alignment: .leading, spacing: sc(7)) {
            ForEach(Array(snap.cpu.clusters.enumerated()), id: \.offset) { clusterIdx, cluster in
                let clusterCores = snap.cpu.cores.filter { $0.clusterIndex == clusterIdx }
                let avg = clusterCores.isEmpty ? 0 : (clusterCores.map(\.usage).reduce(0, +) / Double(clusterCores.count))

                VStack(alignment: .leading, spacing: sc(4)) {
                    HStack(spacing: sc(5)) {
                        Text(cluster.name)
                            .font(.system(size: sc(10), weight: .semibold))
                        Text(l10n.clusterCores(count: clusterCores.count))
                            .font(.system(size: sc(9.5)))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(l10n.clusterAvg(pct: avg * 100))
                            .font(.system(size: sc(9.5), weight: .medium).monospacedDigit())
                            .foregroundStyle(.secondary)
                    }

                    LazyVGrid(columns: columns, spacing: sc(4)) {
                        ForEach(clusterCores) { core in
                            let tone = LoadStyle.color(for: core.usage)
                            VStack(alignment: .leading, spacing: sc(2.5)) {
                                HStack(spacing: sc(1)) {
                                    Text("C\(core.id + 1)")
                                        .font(.system(size: sc(8.5), weight: .medium).monospacedDigit())
                                        .foregroundStyle(.secondary)
                                    Spacer(minLength: 0)
                                    Text(String(format: "%.0f%%", core.usage * 100))
                                        .font(.system(size: sc(8.5), weight: .semibold).monospacedDigit())
                                }

                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        Capsule().fill(Color.primary.opacity(0.11))
                                        Capsule()
                                            .fill(tone.opacity(0.9))
                                            .frame(width: max(sc(2), geo.size.width * CGFloat(core.usage)))
                                    }
                                }
                                .frame(height: sc(3))
                            }
                            .padding(.horizontal, sc(4.5))
                            .padding(.vertical, sc(3.5))
                            .background(
                                RoundedRectangle(cornerRadius: sc(6), style: .continuous)
                                    .fill(Color.white.opacity((colorScheme == .dark ? 0.055 : 0.28) * subCardScale))
                            )
                        }
                    }
                }
            }
        }
        .padding(sc(8))
        .background(innerRoundedBackground(cornerRadius: sc(12), highlighted: false))
    }

    private var temperatureRowView: some View {
        HStack(spacing: sc(6)) {
            ForEach(snap.temperatures) { sensor in
                let tone = ThermalStyle.color(for: sensor.celsius)
                HStack(spacing: sc(4)) {
                    Circle()
                        .fill(tone)
                        .frame(width: sc(5), height: sc(5))
                    VStack(alignment: .leading, spacing: sc(0.5)) {
                        Text(l10n.sensorLabel(id: sensor.id, fallback: sensor.label))
                            .font(.system(size: sc(8.5), weight: .medium))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        Text(String(format: "%.0f°C", sensor.celsius))
                            .font(.system(size: sc(10.5), weight: .semibold).monospacedDigit())
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, sc(6.5))
                .padding(.vertical, sc(4.5))
                .frame(maxWidth: .infinity)
                .background(innerRoundedBackground(cornerRadius: sc(9), highlighted: false))
            }
        }
    }

    private var diskSummaryCard: some View {
        let ratio = snap.disk.usedRatio
        let barColor: Color = ratio >= 0.90 ? .red : (ratio >= 0.75 ? .orange : .indigo)
        return VStack(alignment: .leading, spacing: sc(5)) {
            HStack(spacing: sc(5)) {
                Image(systemName: "internaldrive")
                    .font(.system(size: sc(10.5), weight: .semibold))
                    .foregroundStyle(.secondary)
                Text(l10n.diskTitle)
                    .font(.system(size: sc(11), weight: .semibold))
                Spacer(minLength: sc(4))
                Text(l10n.diskSummary(used: MemoryFormatter.formatDisk(snap.disk.usedBytes), free: MemoryFormatter.formatDisk(snap.disk.freeBytes)))
                    .font(.system(size: sc(9.5)).monospacedDigit())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)
                Text(String(format: "%.0f%%", ratio * 100))
                    .font(.system(size: sc(11.5), weight: .bold).monospacedDigit())
                    .frame(minWidth: sc(28), alignment: .trailing)
            }

            GeometryReader { geo in
                let w = geo.size.width
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: sc(3), style: .continuous)
                        .fill(Color.primary.opacity(0.11))
                    RoundedRectangle(cornerRadius: sc(3), style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [barColor.opacity(0.88), (ratio >= 0.75 ? barColor : Color.blue).opacity(0.92)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(0, CGFloat(ratio) * w))
                }
            }
            .frame(height: sc(5))
        }
        .padding(.horizontal, sc(9))
        .padding(.vertical, sc(7))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(innerCardBackground(highlighted: false))
    }

    private var ramHeaderView: some View {
        HStack(spacing: sc(6)) {
            Image(systemName: "memorychip")
                .font(.system(size: sc(12), weight: .semibold))
                .foregroundStyle(.secondary)

            Text(l10n.memoryTitle)
                .font(.system(size: sc(12.5), weight: .semibold))

            HStack(spacing: sc(4)) {
                Circle()
                    .fill(snap.pressure.color)
                    .frame(width: sc(5.5), height: sc(5.5))
                Text(l10n.pressureLabel(snap.pressure))
                    .font(.system(size: sc(9.5), weight: .medium))
            }
            .padding(.horizontal, sc(5.5))
            .padding(.vertical, sc(1.5))
            .background(Capsule().fill(snap.pressure.color.opacity(0.18)))

            Spacer(minLength: sc(4))

            Text("\(MemoryFormatter.format(snap.usedBytes)) / \(MemoryFormatter.formatTotal(snap.totalBytes))")
                .font(.system(size: sc(10.5), weight: .medium).monospacedDigit())
                .foregroundStyle(.secondary)

            Text(String(format: "%.0f%%", usedPct * 100))
                .font(.system(size: sc(11.5), weight: .semibold).monospacedDigit())
                .frame(minWidth: sc(28), alignment: .trailing)
        }
    }

    private var stackedBarView: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let total = Double(max(1, snap.totalBytes))
            let appW = max(0, CGFloat(Double(snap.appBytes) / total) * w)
            let wiredW = max(0, CGFloat(Double(snap.wiredBytes) / total) * w)
            let compW = max(0, CGFloat(Double(snap.compressedBytes) / total) * w)

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: sc(4), style: .continuous)
                    .fill(Color.primary.opacity(0.11))

                HStack(spacing: 0) {
                    Rectangle().fill(Color.blue.opacity(0.92)).frame(width: appW)
                    Rectangle().fill(Color.orange.opacity(0.92)).frame(width: wiredW)
                    Rectangle().fill(Color.purple.opacity(0.92)).frame(width: compW)
                }
                .clipShape(RoundedRectangle(cornerRadius: sc(4), style: .continuous))
            }
        }
        .frame(height: sc(7.5))
    }

    private var detailGridView: some View {
        VStack(spacing: sc(4.5)) {
            HStack(spacing: sc(12)) {
                metricCell(color: .blue, label: l10n.ramApp, value: MemoryFormatter.format(snap.appBytes))
                metricCell(color: .orange, label: l10n.ramWired, value: MemoryFormatter.format(snap.wiredBytes))
            }
            HStack(spacing: sc(12)) {
                metricCell(color: .purple, label: l10n.ramCompressed, value: MemoryFormatter.format(snap.compressedBytes))
                metricCell(color: .cyan, label: l10n.ramCached, value: MemoryFormatter.format(snap.cachedBytes))
            }
            HStack(spacing: sc(12)) {
                metricCell(color: .green, label: l10n.ramFree, value: MemoryFormatter.format(snap.freeBytes))
                metricCell(color: .pink, label: l10n.ramSwap, value: MemoryFormatter.format(snap.swapUsedBytes))
            }
        }
    }

    private func metricCell(color: Color, label: String, value: String) -> some View {
        HStack(spacing: sc(5)) {
            Circle()
                .fill(color)
                .frame(width: sc(5.5), height: sc(5.5))
            Text(label)
                .font(.system(size: sc(10.5)))
                .foregroundStyle(.secondary)
            Spacer(minLength: sc(4))
            Text(value)
                .font(.system(size: sc(10.5), weight: .medium).monospacedDigit())
        }
        .frame(maxWidth: .infinity)
    }

    private var rankingHeaderView: some View {
        HStack(spacing: sc(6)) {
            Text(l10n.rankingTitle)
                .font(.system(size: sc(10.5), weight: .semibold))
                .foregroundStyle(.secondary)
            Text(viewModel.groupByApp ? l10n.byAppTag : l10n.byProcessTag)
                .font(.system(size: sc(9), weight: .medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, sc(5))
                .padding(.vertical, sc(1))
                .background(Capsule().fill(Color.primary.opacity(0.09)))
            Spacer()
        }
    }

    private var rankingListView: some View {
        VStack(spacing: sc(4.5)) {
            ForEach(Array(snap.topItems.prefix(viewModel.topCount))) { item in
                HStack(spacing: sc(6)) {
                    Image(nsImage: viewModel.icon(for: item))
                        .resizable()
                        .interpolation(.high)
                        .frame(width: sc(15), height: sc(15))

                    HStack(spacing: sc(4)) {
                        Text(item.name)
                            .font(.system(size: sc(10.5)))
                            .lineLimit(1)
                            .truncationMode(.tail)

                        if viewModel.groupByApp && item.processCount > 1 {
                            Text("×\(item.processCount)")
                                .font(.system(size: sc(8.5), weight: .medium).monospacedDigit())
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, sc(3.5))
                                .padding(.vertical, sc(0.5))
                                .background(Capsule().fill(Color.primary.opacity(0.09)))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    GeometryReader { geo in
                        let ratio = min(1.0, Double(item.bytes) / Double(maxItemBytes))
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.primary.opacity(0.11))
                            Capsule()
                                .fill(Color.blue.opacity(0.78))
                                .frame(width: max(sc(2), geo.size.width * CGFloat(ratio)))
                        }
                    }
                    .frame(width: sc(46), height: sc(3.5))

                    Text(MemoryFormatter.format(item.bytes))
                        .font(.system(size: sc(10.5), weight: .medium).monospacedDigit())
                        .frame(width: sc(56), alignment: .trailing)
                }
                .frame(height: sc(18))
            }
        }
    }

    @ViewBuilder
    private var widgetMenuContent: some View {
        Menu(l10n.menuLanguage) {
            ForEach(AppLanguage.allCases) { lang in
                Button {
                    viewModel.language = lang
                } label: {
                    Text(l10n.menuToggleLabel(enabled: viewModel.language == lang, text: lang.displayName))
                }
            }
        }

        Divider()

        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                viewModel.cpuExpanded.toggle()
            }
        } label: {
            Text(l10n.menuCPUToggle(expanded: viewModel.cpuExpanded))
        }

        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                viewModel.showTemperatures.toggle()
            }
        } label: {
            Text(l10n.menuToggleLabel(enabled: viewModel.showTemperatures, text: l10n.menuShowTemperatures))
        }

        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                viewModel.showDisk.toggle()
            }
        } label: {
            Text(l10n.menuToggleLabel(enabled: viewModel.showDisk, text: l10n.menuShowDisk))
        }

        Menu(l10n.menuGlassTransparency) {
            ForEach(RAMMonitorViewModel.glassPresetValues, id: \.self) { value in
                Button {
                    viewModel.glassTransparency = value
                } label: {
                    let isSelected = abs(viewModel.glassTransparency - value) < 0.03
                    Text(l10n.menuToggleLabel(enabled: isSelected, text: l10n.glassPresetLabel(value: value)))
                }
            }
            Divider()
            Button(l10n.menuSliderToggle(visible: viewModel.showGlassSlider)) {
                withAnimation(.easeInOut(duration: 0.18)) {
                    viewModel.showGlassSlider.toggle()
                }
            }
        }

        Menu(l10n.menuScale) {
            ForEach(RAMMonitorViewModel.uiScalePresetValues, id: \.self) { value in
                Button {
                    viewModel.uiScale = value
                } label: {
                    let isSelected = abs(viewModel.uiScale - value) < 0.02
                    let pct = Int((value * 100).rounded())
                    Text(l10n.menuToggleLabel(enabled: isSelected, text: "\(pct)%"))
                }
            }
            Divider()
            Button(l10n.menuScaleSliderToggle(visible: viewModel.showScaleSlider)) {
                withAnimation(.easeInOut(duration: 0.18)) {
                    viewModel.showScaleSlider.toggle()
                }
            }
        }

        Divider()

        Button {
            viewModel.groupByApp.toggle()
        } label: {
            Text(l10n.menuGrouping(byApp: viewModel.groupByApp))
        }

        Menu(l10n.menuTopCount) {
            ForEach([5, 8, 12], id: \.self) { n in
                Button {
                    viewModel.topCount = n
                } label: {
                    Text(l10n.menuToggleLabel(enabled: viewModel.topCount == n, text: l10n.menuTopCountOption(n: n)))
                }
            }
        }

        Menu(l10n.menuRefreshInterval) {
            ForEach([2.0, 3.0, 5.0, 10.0], id: \.self) { sec in
                Button {
                    viewModel.refreshInterval = sec
                } label: {
                    Text(l10n.menuToggleLabel(enabled: viewModel.refreshInterval == sec, text: l10n.menuSeconds(sec: Int(sec))))
                }
            }
        }

        Menu(l10n.menuWindowLevel) {
            Button {
                viewModel.alwaysOnTop = false
                viewModel.joinAllDesktopSpaces = false
            } label: {
                Text(l10n.menuToggleLabel(enabled: !viewModel.alwaysOnTop && !viewModel.joinAllDesktopSpaces, text: l10n.menuCurrentDesktop))
            }
            Button {
                viewModel.alwaysOnTop = false
                viewModel.joinAllDesktopSpaces = true
            } label: {
                Text(l10n.menuToggleLabel(enabled: !viewModel.alwaysOnTop && viewModel.joinAllDesktopSpaces, text: l10n.menuAllDesktops))
            }
            Button {
                viewModel.alwaysOnTop = true
            } label: {
                Text(l10n.menuToggleLabel(enabled: viewModel.alwaysOnTop, text: l10n.menuAlwaysOnTop))
            }
        }

        Divider()

        Button {
            viewModel.positionLocked.toggle()
        } label: {
            Text(l10n.menuToggleLabel(enabled: viewModel.positionLocked, text: l10n.menuLockPosition))
        }

        Button {
            viewModel.toggleLaunchAtLogin()
        } label: {
            Text(l10n.menuToggleLabel(enabled: viewModel.launchAtLogin, text: l10n.menuLaunchAtLogin))
        }

        Divider()

        Button(viewModel.updateState.isBusy ? l10n.updateStatusText(viewModel.updateState) : l10n.menuUpdateToLatest(version: AppUpdater.currentVersion)) {
            viewModel.triggerUpdate(force: false)
        }
        .disabled(viewModel.updateState.isBusy)

        Button(l10n.menuOpenActivityMonitor) {
            viewModel.openActivityMonitor()
        }

        Button(l10n.menuRefreshNow) {
            viewModel.refreshNow(forceDisk: true)
        }

        Divider()

        Button(l10n.menuQuit) {
            NSApp.terminate(nil)
        }
    }
}

// MARK: - Preview Renderer

enum PreviewRenderer {
    private static func makeDemoIcon(symbol: String, startColor: NSColor, endColor: NSColor) -> NSImage {
        let size = NSSize(width: 96, height: 96)
        let image = NSImage(size: size)
        image.lockFocus()

        let rect = NSRect(origin: .zero, size: size)
        let path = NSBezierPath(roundedRect: rect, xRadius: 24, yRadius: 24)
        if let gradient = NSGradient(starting: startColor, ending: endColor) {
            gradient.draw(in: path, angle: -45)
        } else {
            startColor.setFill()
            path.fill()
        }

        let config = NSImage.SymbolConfiguration(pointSize: 48, weight: .semibold)
        if let sym = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)?
            .withSymbolConfiguration(config) {
            let tinted = NSImage(size: sym.size)
            tinted.lockFocus()
            NSColor.white.set()
            let symRect = NSRect(origin: .zero, size: sym.size)
            sym.draw(in: symRect, from: .zero, operation: .sourceOver, fraction: 1.0)
            symRect.fill(using: .sourceAtop)
            tinted.unlockFocus()

            let drawRect = NSRect(
                x: (size.width - sym.size.width) / 2,
                y: (size.height - sym.size.height) / 2,
                width: sym.size.width,
                height: sym.size.height
            )
            tinted.draw(in: drawRect)
        }

        image.unlockFocus()
        image.size = NSSize(width: 64, height: 64)
        return image
    }

    @MainActor
    static func render(to outputPath: String, cpuExpanded: Bool = false, language: AppLanguage = .en, scale: Double = 1.0) -> Bool {
        let icons: [String: NSImage] = [
            "demo:safari": makeDemoIcon(symbol: "safari", startColor: NSColor(calibratedRed: 0.16, green: 0.62, blue: 0.98, alpha: 1), endColor: NSColor(calibratedRed: 0.11, green: 0.36, blue: 0.89, alpha: 1)),
            "demo:xcode": makeDemoIcon(symbol: "hammer.fill", startColor: NSColor(calibratedRed: 0.14, green: 0.56, blue: 0.99, alpha: 1), endColor: NSColor(calibratedRed: 0.09, green: 0.32, blue: 0.78, alpha: 1)),
            "demo:chrome": makeDemoIcon(symbol: "globe", startColor: NSColor(calibratedRed: 0.95, green: 0.45, blue: 0.25, alpha: 1), endColor: NSColor(calibratedRed: 0.85, green: 0.24, blue: 0.28, alpha: 1)),
            "demo:vscode": makeDemoIcon(symbol: "chevron.left.forwardslash.chevron.right", startColor: NSColor(calibratedRed: 0.08, green: 0.52, blue: 0.88, alpha: 1), endColor: NSColor(calibratedRed: 0.06, green: 0.37, blue: 0.69, alpha: 1)),
            "demo:docker": makeDemoIcon(symbol: "shippingbox.fill", startColor: NSColor(calibratedRed: 0.13, green: 0.60, blue: 0.92, alpha: 1), endColor: NSColor(calibratedRed: 0.08, green: 0.42, blue: 0.75, alpha: 1)),
            "demo:slack": makeDemoIcon(symbol: "number", startColor: NSColor(calibratedRed: 0.48, green: 0.24, blue: 0.58, alpha: 1), endColor: NSColor(calibratedRed: 0.32, green: 0.14, blue: 0.42, alpha: 1)),
            "demo:spotify": makeDemoIcon(symbol: "music.note", startColor: NSColor(calibratedRed: 0.11, green: 0.76, blue: 0.38, alpha: 1), endColor: NSColor(calibratedRed: 0.08, green: 0.58, blue: 0.28, alpha: 1)),
            "demo:terminal": makeDemoIcon(symbol: "terminal.fill", startColor: NSColor(calibratedRed: 0.26, green: 0.28, blue: 0.32, alpha: 1), endColor: NSColor(calibratedRed: 0.12, green: 0.13, blue: 0.16, alpha: 1)),
        ]

        let clampedScale = min(RAMMonitorViewModel.uiScaleRange.upperBound, max(RAMMonitorViewModel.uiScaleRange.lowerBound, scale))
        let s = CGFloat(clampedScale)
        let cornerRadius = RAMWidgetView.baseCornerRadius * s

        let previewVM = RAMMonitorViewModel(
            previewSnapshot: .preview,
            previewIcons: icons,
            previewCPUExpanded: cpuExpanded,
            previewGlassTransparency: 0.65,
            previewLanguage: language,
            previewUIScale: clampedScale
        )

        let canvasWidth: CGFloat = ceil(460 * s)
        let canvasHeight: CGFloat = ceil((cpuExpanded ? 830 : 650) * s)
        let canvas = ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.11, blue: 0.22),
                    Color(red: 0.16, green: 0.13, blue: 0.32),
                    Color(red: 0.06, green: 0.19, blue: 0.28),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .overlay(
                ZStack {
                    Circle()
                        .fill(Color(red: 0.24, green: 0.50, blue: 0.98).opacity(0.40))
                        .frame(width: 300 * s, height: 300 * s)
                        .blur(radius: 64 * s)
                        .offset(x: -115 * s, y: -180 * s)
                    Circle()
                        .fill(Color(red: 0.62, green: 0.28, blue: 0.92).opacity(0.36))
                        .frame(width: 280 * s, height: 280 * s)
                        .blur(radius: 64 * s)
                        .offset(x: 130 * s, y: 120 * s)
                    Circle()
                        .fill(Color(red: 0.08, green: 0.72, blue: 0.76).opacity(0.28))
                        .frame(width: 250 * s, height: 250 * s)
                        .blur(radius: 58 * s)
                        .offset(x: -95 * s, y: 210 * s)
                }
            )

            RAMWidgetView(viewModel: previewVM)
                .background(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.14),
                                    Color.white.opacity(0.06),
                                    Color(red: 0.08, green: 0.10, blue: 0.16).opacity(0.22),
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .environment(\.colorScheme, .dark)
        }
        .frame(width: canvasWidth, height: canvasHeight)

        let renderer = ImageRenderer(content: canvas)
        renderer.scale = 2.0
        renderer.isOpaque = true

        guard let cgImage = renderer.cgImage else {
            fputs("Error: failed to render preview image\n", stderr)
            return false
        }

        let width = cgImage.width
        let height = cgImage.height
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
              let rep = NSBitmapImageRep(
                  bitmapDataPlanes: nil,
                  pixelsWide: width,
                  pixelsHigh: height,
                  bitsPerSample: 8,
                  samplesPerPixel: 4,
                  hasAlpha: true,
                  isPlanar: false,
                  colorSpaceName: .deviceRGB,
                  bytesPerRow: 0,
                  bitsPerPixel: 0
              ),
              let ctx = CGContext(
                  data: rep.bitmapData,
                  width: width,
                  height: height,
                  bitsPerComponent: 8,
                  bytesPerRow: rep.bytesPerRow,
                  space: colorSpace,
                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              ) else {
            fputs("Error: failed to allocate bitmap context\n", stderr)
            return false
        }
        ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

        guard let pngData = rep.representation(using: .png, properties: [:]) else {
            fputs("Error: failed to encode PNG data\n", stderr)
            return false
        }

        let url = URL(fileURLWithPath: outputPath)
        let dir = url.deletingLastPathComponent()
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            try pngData.write(to: url, options: .atomic)
            return true
        } catch {
            fputs("Error: failed to write preview image: \(error.localizedDescription)\n", stderr)
            return false
        }
    }
}

// MARK: - Desktop Panel & AppDelegate

final class DraggableContainerView: NSView {
    override var mouseDownCanMoveWindow: Bool { true }
}

final class DraggableHostingView<Content: View>: NSHostingView<Content> {
    override var mouseDownCanMoveWindow: Bool { true }
}

@available(macOS 26.0, *)
final class DraggableGlassEffectView: NSGlassEffectView {
    override var mouseDownCanMoveWindow: Bool { true }
}

final class DesktopWidgetWindow: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    var isPositionLocked: Bool = false
    var onOriginChanged: ((NSPoint) -> Void)?

    private var dragStartMouse: NSPoint = .zero
    private var dragStartOrigin: NSPoint = .zero
    private var isDraggingWindow: Bool = false
    private var ignoreDrag: Bool = false

    private func isInteractiveDragControl(at windowPoint: NSPoint) -> Bool {
        var view = contentView?.hitTest(windowPoint)
        while let current = view {
            if current is NSSlider || current is NSScroller {
                return true
            }
            view = current.superview
        }
        return false
    }

    override func sendEvent(_ event: NSEvent) {
        switch event.type {
        case .leftMouseDown:
            isDraggingWindow = false
            ignoreDrag = isPositionLocked || isInteractiveDragControl(at: event.locationInWindow)
            dragStartMouse = NSEvent.mouseLocation
            dragStartOrigin = frame.origin
            super.sendEvent(event)

        case .leftMouseDragged:
            if !ignoreDrag && !isPositionLocked {
                let currentMouse = NSEvent.mouseLocation
                let dx = currentMouse.x - dragStartMouse.x
                let dy = currentMouse.y - dragStartMouse.y
                if isDraggingWindow || hypot(dx, dy) >= 4.0 {
                    isDraggingWindow = true
                    setFrameOrigin(NSPoint(x: dragStartOrigin.x + dx, y: dragStartOrigin.y + dy))
                    return
                }
            }
            super.sendEvent(event)

        case .leftMouseUp:
            if isDraggingWindow {
                isDraggingWindow = false
                onOriginChanged?(frame.origin)
                if let cancelEvent = NSEvent.mouseEvent(
                    with: .leftMouseUp,
                    location: NSPoint(x: -1000, y: -1000),
                    modifierFlags: event.modifierFlags,
                    timestamp: event.timestamp,
                    windowNumber: windowNumber,
                    context: nil,
                    eventNumber: event.eventNumber,
                    clickCount: 1,
                    pressure: 0
                ) {
                    super.sendEvent(cancelEvent)
                }
                return
            }
            super.sendEvent(event)

        default:
            super.sendEvent(event)
        }
    }
}

enum DesktopSpaceAnchor {
    private typealias CGSConnectionID = UInt32
    private typealias SLSMainConnectionIDFn = @convention(c) () -> CGSConnectionID
    private typealias SLSCopyManagedDisplaySpacesFn = @convention(c) (CGSConnectionID) -> Unmanaged<CFArray>?
    private typealias SLSCopySpacesForWindowsFn = @convention(c) (CGSConnectionID, UInt32, CFArray) -> Unmanaged<CFArray>?
    private typealias SLSMoveWindowsToManagedSpaceFn = @convention(c) (CGSConnectionID, CFArray, UInt64) -> Void

    private static let handle: UnsafeMutableRawPointer? = dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight", RTLD_LAZY)

    private static func symbol<T>(_ name: String, as type: T.Type) -> T? {
        guard let handle = handle, let ptr = dlsym(handle, name) else { return nil }
        return unsafeBitCast(ptr, to: type)
    }

    private static func displayUUID(for screen: NSScreen?) -> String? {
        guard let screen = screen,
              let displayID = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID,
              let uuid = CGDisplayCreateUUIDFromDisplayID(displayID)?.takeRetainedValue() else {
            return nil
        }
        return CFUUIDCreateString(nil, uuid) as String?
    }

    static func anchorWindowToDesktopSpace(windowNumber: Int, screen: NSScreen?) {
        guard windowNumber > 0,
              let mainConn = symbol("SLSMainConnectionID", as: SLSMainConnectionIDFn.self),
              let copyManaged = symbol("SLSCopyManagedDisplaySpaces", as: SLSCopyManagedDisplaySpacesFn.self),
              let copyWinSpaces = symbol("SLSCopySpacesForWindows", as: SLSCopySpacesForWindowsFn.self),
              let moveWindows = symbol("SLSMoveWindowsToManagedSpace", as: SLSMoveWindowsToManagedSpaceFn.self) else {
            return
        }

        let cid = mainConn()
        guard let displaySpaces = copyManaged(cid)?.takeRetainedValue() as? [[String: Any]],
              !displaySpaces.isEmpty else {
            return
        }

        let targetUUID = displayUUID(for: screen)
        let displayEntry = displaySpaces.first {
            guard let targetUUID = targetUUID else { return false }
            return ($0["Display Identifier"] as? String) == targetUUID
        } ?? displaySpaces.first

        guard let entry = displayEntry,
              let spaces = entry["Spaces"] as? [[String: Any]] else {
            return
        }

        let desktopSpaceIDs: [UInt64] = spaces.compactMap { dict in
            let type = (dict["type"] as? NSNumber)?.intValue ?? -1
            guard type == 0, let id = (dict["id64"] as? NSNumber)?.uint64Value else { return nil }
            return id
        }
        guard let firstDesktopID = desktopSpaceIDs.first else { return }

        let targetDesktopID: UInt64
        if let current = entry["Current Space"] as? [String: Any],
           ((current["type"] as? NSNumber)?.intValue ?? -1) == 0,
           let curID = (current["id64"] as? NSNumber)?.uint64Value {
            targetDesktopID = curID
        } else {
            targetDesktopID = firstDesktopID
        }

        let winList = [NSNumber(value: windowNumber)] as CFArray
        let assigned = (copyWinSpaces(cid, 0x7, winList)?.takeRetainedValue() as? [NSNumber])?.map(\.uint64Value) ?? []
        if assigned == [targetDesktopID] {
            return
        }
        if assigned.count == 1, let single = assigned.first, desktopSpaceIDs.contains(single) {
            return
        }

        moveWindows(cid, winList, targetDesktopID)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var panel: DesktopWidgetWindow!
    private var containerView: DraggableContainerView!
    private var glassBackdropView: NSView!
    private var hostingView: DraggableHostingView<RAMWidgetView>!
    private var spaceObserver: NSObjectProtocol?
    private let viewModel = RAMMonitorViewModel()
    private var currentScale: CGFloat {
        CGFloat(min(RAMMonitorViewModel.uiScaleRange.upperBound, max(RAMMonitorViewModel.uiScaleRange.lowerBound, viewModel.uiScale)))
    }
    private var currentWidth: CGFloat {
        ceil(RAMWidgetView.baseWidgetWidth * currentScale)
    }
    private var currentCornerRadius: CGFloat {
        RAMWidgetView.baseCornerRadius * currentScale
    }
    private var appliedCornerRadius: CGFloat = -1

    deinit {
        if let observer = spaceObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(observer)
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        let initialHeight = viewModel.estimatedHeight
        let initialWidth = currentWidth
        let initialRadius = currentCornerRadius
        let initialSize = NSSize(width: initialWidth, height: initialHeight)
        let initialOrigin = resolveInitialOrigin(size: initialSize)

        panel = DesktopWidgetWindow(
            contentRect: NSRect(origin: initialOrigin, size: initialSize),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        // Disable AppKit rectangular window shadow and panel deactivate/show animations
        panel.hasShadow = false
        panel.isFloatingPanel = false
        panel.hidesOnDeactivate = false
        panel.animationBehavior = .none
        panel.delegate = self
        panel.onOriginChanged = { [weak self] origin in
            self?.viewModel.saveWindowOrigin(origin)
        }
        applyWindowConfig()

        containerView = DraggableContainerView(frame: NSRect(origin: .zero, size: initialSize))
        containerView.wantsLayer = true
        containerView.layer?.backgroundColor = NSColor.clear.cgColor
        containerView.autoresizingMask = [.width, .height]

        if #available(macOS 26.0, *) {
            // Keep style constant (.clear) with empty contentView so transparency fades smoothly with zero jumps
            let glassView = DraggableGlassEffectView(frame: NSRect(origin: .zero, size: initialSize))
            glassView.style = .clear
            glassView.cornerRadius = initialRadius
            glassView.tintColor = nil
            glassView.autoresizingMask = [.width, .height]
            let emptyContent = DraggableContainerView(frame: glassView.bounds)
            emptyContent.wantsLayer = true
            emptyContent.layer?.backgroundColor = NSColor.clear.cgColor
            emptyContent.autoresizingMask = [.width, .height]
            glassView.contentView = emptyContent
            glassBackdropView = glassView
        } else {
            let effectView = NSVisualEffectView(frame: NSRect(origin: .zero, size: initialSize))
            effectView.material = .popover
            effectView.blendingMode = .behindWindow
            effectView.state = .active
            effectView.maskImage = makeRoundedMaskImage(cornerRadius: initialRadius)
            effectView.autoresizingMask = [.width, .height]
            glassBackdropView = effectView
        }
        appliedCornerRadius = initialRadius

        hostingView = DraggableHostingView(rootView: RAMWidgetView(viewModel: viewModel))
        hostingView.frame = containerView.bounds
        hostingView.wantsLayer = true
        hostingView.layer?.backgroundColor = NSColor.clear.cgColor
        hostingView.autoresizingMask = [.width, .height]

        containerView.addSubview(glassBackdropView)
        containerView.addSubview(hostingView)

        panel.contentView = containerView
        applyAppearanceConfig()
        resizeWindow(animated: false)
        panel.orderFrontRegardless()
        applyWindowConfig()
        anchorToDesktopSpaceIfNeeded()

        spaceObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.activeSpaceDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.anchorToDesktopSpaceIfNeeded()
        }

        viewModel.onWindowConfigChanged = { [weak self] in
            self?.applyWindowConfig()
        }
        viewModel.onAppearanceConfigChanged = { [weak self] in
            self?.applyAppearanceConfig()
        }
        viewModel.onScaleChanged = { [weak self] in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.applyGlassCornerRadius()
                self.resizeWindow(animated: false, preserveTopLeft: self.viewModel.showScaleSlider)
            }
        }
        viewModel.onLayoutConfigChanged = { [weak self] in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.resizeWindow(animated: true, preserveTopLeft: self.viewModel.showScaleSlider)
            }
        }
    }

    private func applyGlassCornerRadius() {
        let targetRadius = currentCornerRadius
        guard abs(appliedCornerRadius - targetRadius) >= 0.5 else { return }
        appliedCornerRadius = targetRadius
        if #available(macOS 26.0, *), let glassView = glassBackdropView as? NSGlassEffectView {
            glassView.cornerRadius = targetRadius
        } else if let effectView = glassBackdropView as? NSVisualEffectView {
            effectView.maskImage = makeRoundedMaskImage(cornerRadius: targetRadius)
        }
    }

    private func makeRoundedMaskImage(cornerRadius: CGFloat) -> NSImage {
        let edgeLength = cornerRadius * 2.0 + 2.0
        let size = NSSize(width: edgeLength, height: edgeLength)
        let image = NSImage(size: size, flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: cornerRadius, yRadius: cornerRadius).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(
            top: cornerRadius,
            left: cornerRadius,
            bottom: cornerRadius,
            right: cornerRadius
        )
        image.resizingMode = .stretch
        return image
    }

    private func anchorToDesktopSpaceIfNeeded() {
        guard !viewModel.alwaysOnTop, !viewModel.joinAllDesktopSpaces else { return }
        DesktopSpaceAnchor.anchorWindowToDesktopSpace(windowNumber: panel.windowNumber, screen: panel.screen)
    }

    private func applyWindowConfig() {
        let desktopLevel = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
        // Always set isFloatingPanel BEFORE level — setting isFloatingPanel = false resets level to 0!
        if viewModel.alwaysOnTop {
            panel.isFloatingPanel = true
            panel.level = .floating
            panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        } else if viewModel.joinAllDesktopSpaces {
            panel.isFloatingPanel = false
            panel.level = desktopLevel
            panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        } else {
            // Default: anchor strictly to the Desktop Space (matching native macOS Desktop Widgets).
            // WindowServer bakes single-space windows into the Space's sliding layer, eliminating the
            // detach/re-appear flash when swiping back from full-screen apps.
            panel.isFloatingPanel = false
            panel.level = desktopLevel
            panel.collectionBehavior = [.stationary, .ignoresCycle]
        }
        panel.isPositionLocked = viewModel.positionLocked
        panel.isMovable = !viewModel.positionLocked
        panel.isMovableByWindowBackground = !viewModel.positionLocked
        if viewModel.alwaysOnTop {
            panel.orderFrontRegardless()
        } else if !viewModel.joinAllDesktopSpaces && panel.isVisible {
            anchorToDesktopSpaceIfNeeded()
        }
    }

    private func applyAppearanceConfig() {
        let t = min(1.0, max(0.0, viewModel.glassTransparency))
        // Keep full native Liquid Glass backdrop from 0% to 72% while the frosted veil fades smoothly,
        // then smoothly fade out the backdrop itself from 72% to 100% with zero discrete jump.
        let backdropAlpha: Double
        if t <= 0.72 {
            backdropAlpha = 1.0
        } else {
            backdropAlpha = max(0.0, (1.0 - t) / 0.28)
        }
        glassBackdropView.alphaValue = CGFloat(backdropAlpha)
    }

    private func resizeWindow(animated: Bool, preserveTopLeft: Bool = false) {
        hostingView.invalidateIntrinsicContentSize()
        hostingView.layoutSubtreeIfNeeded()
        let scale = currentScale
        let targetWidth = currentWidth
        let fitted = ceil(hostingView.fittingSize.height)
        let minHeight = ceil(220 * scale)
        let newHeight = max(minHeight, fitted > 50 * scale ? fitted : viewModel.estimatedHeight)

        let oldFrame = panel.frame
        if abs(oldFrame.height - newHeight) >= 1.0 || abs(oldFrame.width - targetWidth) >= 1.0 {
            var newX: CGFloat
            if preserveTopLeft {
                newX = oldFrame.origin.x
            } else if let screen = panel.screen ?? NSScreen.main {
                if oldFrame.midX >= screen.visibleFrame.midX {
                    newX = oldFrame.maxX - targetWidth
                } else {
                    newX = oldFrame.origin.x
                }
            } else {
                newX = oldFrame.origin.x
            }
            var newY = oldFrame.maxY - newHeight

            if let screen = panel.screen ?? NSScreen.main {
                let vf = screen.visibleFrame
                newX = min(max(newX, vf.minX), max(vf.minX, vf.maxX - targetWidth))
                // Keep the top edge visible inside screen.visibleFrame even at 300%
                if newY + newHeight > vf.maxY {
                    newY = vf.maxY - newHeight
                } else if newHeight <= vf.height {
                    newY = max(newY, vf.minY)
                }
            }

            let newFrame = NSRect(x: newX, y: newY, width: targetWidth, height: newHeight)
            panel.setFrame(newFrame, display: true, animate: animated)
            viewModel.saveWindowOrigin(newFrame.origin)
        }
        let bounds = containerView.bounds
        glassBackdropView.frame = bounds
        hostingView.frame = bounds
        if #available(macOS 26.0, *), let glassView = glassBackdropView as? NSGlassEffectView {
            glassView.contentView?.frame = glassView.bounds
        }
    }

    private func resolveInitialOrigin(size: NSSize) -> NSPoint {
        if let saved = viewModel.savedWindowOrigin() {
            let testRect = NSRect(origin: saved, size: size)
            if let screen = NSScreen.screens.first(where: { $0.visibleFrame.intersects(testRect) }) {
                let vf = screen.visibleFrame
                let clampedX = min(max(saved.x, vf.minX), max(vf.minX, vf.maxX - size.width))
                let clampedY = min(max(saved.y, vf.minY), max(vf.minY, vf.maxY - size.height))
                return NSPoint(x: clampedX, y: clampedY)
            }
        }
        let screenFrame = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        return NSPoint(
            x: screenFrame.maxX - size.width - 24,
            y: screenFrame.maxY - size.height - 24
        )
    }

    func windowDidMove(_ notification: Notification) {
        viewModel.saveWindowOrigin(panel.frame.origin)
    }
}

// MARK: - Entry Point

let args = CommandLine.arguments
var previewLanguage: AppLanguage = .en
if let langIndex = args.firstIndex(of: "--lang"), langIndex + 1 < args.count {
    if let parsed = AppLanguage(rawValue: args[langIndex + 1].lowercased()) {
        previewLanguage = parsed
    } else {
        fputs("Warning: unknown --lang value '\(args[langIndex + 1])', defaulting to 'en'\n", stderr)
    }
}

var previewScale: Double = 1.0
if let scaleIndex = args.firstIndex(of: "--scale"), scaleIndex + 1 < args.count {
    if let parsed = Double(args[scaleIndex + 1]), parsed.isFinite {
        previewScale = min(RAMMonitorViewModel.uiScaleRange.upperBound, max(RAMMonitorViewModel.uiScaleRange.lowerBound, parsed))
    } else {
        fputs("Warning: invalid --scale value '\(args[scaleIndex + 1])', defaulting to 1.0\n", stderr)
    }
}

if let flagIndex = args.firstIndex(of: "--render-preview") {
    guard flagIndex + 1 < args.count else {
        fputs("Usage: RAMWidget [--lang en|zh|ja|ko] [--scale 1.0..3.0] --render-preview <output.png>\n", stderr)
        exit(2)
    }
    let outputPath = args[flagIndex + 1]
    guard Thread.isMainThread else {
        fputs("Error: --render-preview must run on the main thread\n", stderr)
        exit(1)
    }
    _ = NSApplication.shared
    let ok = MainActor.assumeIsolated {
        PreviewRenderer.render(to: outputPath, cpuExpanded: false, language: previewLanguage, scale: previewScale)
    }
    exit(ok ? 0 : 1)
}

if let flagIndex = args.firstIndex(of: "--render-preview-expanded") {
    guard flagIndex + 1 < args.count else {
        fputs("Usage: RAMWidget [--lang en|zh|ja|ko] [--scale 1.0..3.0] --render-preview-expanded <output.png>\n", stderr)
        exit(2)
    }
    let outputPath = args[flagIndex + 1]
    guard Thread.isMainThread else {
        fputs("Error: --render-preview-expanded must run on the main thread\n", stderr)
        exit(1)
    }
    _ = NSApplication.shared
    let ok = MainActor.assumeIsolated {
        PreviewRenderer.render(to: outputPath, cpuExpanded: true, language: previewLanguage, scale: previewScale)
    }
    exit(ok ? 0 : 1)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
