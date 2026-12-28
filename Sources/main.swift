import AppKit
import CoreGraphics
import Darwin
import Foundation
import SwiftUI
import UniformTypeIdentifiers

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

    static func formatTotal(_ bytes: UInt64) -> String {
        let gb = Double(bytes) / 1_073_741_824.0
        if abs(gb - gb.rounded()) < 0.05 {
            return String(format: "%.0f GB", gb.rounded())
        }
        return String(format: "%.1f GB", gb)
    }
}

// MARK: - Kernel Sampler

final class RAMSampler {
    private let hostPort = mach_host_self()
    private let totalBytes: UInt64
    private let pageSize: UInt64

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

    func sample(groupByApp: Bool, topCount: Int) -> RAMSnapshot {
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

// MARK: - ViewModel

final class RAMMonitorViewModel: ObservableObject {
    private enum PrefKey {
        static let groupByApp = "groupByApp"
        static let topCount = "topCount"
        static let refreshInterval = "refreshInterval"
        static let alwaysOnTop = "alwaysOnTop"
        static let positionLocked = "positionLocked"
        static let windowX = "windowX"
        static let windowY = "windowY"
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
    @Published var positionLocked: Bool {
        didSet {
            guard !isPreview else { return }
            defaults.set(positionLocked, forKey: PrefKey.positionLocked)
            onWindowConfigChanged?()
        }
    }
    @Published var launchAtLogin: Bool

    var onWindowConfigChanged: (() -> Void)?
    var onLayoutConfigChanged: (() -> Void)?

    let isPreview: Bool
    private let defaults = UserDefaults.standard
    private let sampler: RAMSampler?
    private let queue = DispatchQueue(label: "io.github.chemwzd.ram-widget.sampler", qos: .utility)
    private var timer: Timer?
    private var iconCache: [String: NSImage] = [:]
    private let genericIcon: NSImage = {
        let icon = NSWorkspace.shared.icon(for: .applicationBundle)
        icon.size = NSSize(width: 16, height: 16)
        return icon
    }()

    init(previewSnapshot: RAMSnapshot? = nil, previewIcons: [String: NSImage] = [:]) {
        if let previewSnapshot = previewSnapshot {
            self.isPreview = true
            self.sampler = nil
            self.groupByApp = true
            self.topCount = previewSnapshot.topItems.count
            self.refreshInterval = 3.0
            self.alwaysOnTop = false
            self.positionLocked = false
            self.launchAtLogin = true
            self.snapshot = previewSnapshot
            self.iconCache = previewIcons
            return
        }

        self.isPreview = false
        self.sampler = RAMSampler()
        self.launchAtLogin = LaunchAgentManager.isEnabled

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
        self.positionLocked = defaults.bool(forKey: PrefKey.positionLocked)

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
        img.size = NSSize(width: 16, height: 16)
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

    func refreshNow() {
        guard let sampler = sampler else { return }
        let group = groupByApp
        let top = topCount
        queue.async { [weak self] in
            guard let self = self else { return }
            let snap = sampler.sample(groupByApp: group, topCount: top)
            DispatchQueue.main.async { [weak self] in
                self?.snapshot = snap
            }
        }
    }

    var estimatedHeight: CGFloat {
        // Header + stacked bar + 3-row grid + divider + section header + topCount rows + padding
        return 178 + CGFloat(topCount) * 23 + 12
    }
}

// MARK: - SwiftUI Views

struct RAMWidgetView: View {
    @ObservedObject var viewModel: RAMMonitorViewModel

    private var snap: RAMSnapshot { viewModel.snapshot }
    private var usedPct: Double {
        guard snap.totalBytes > 0 else { return 0 }
        return min(1.0, Double(snap.usedBytes) / Double(snap.totalBytes))
    }
    private var maxItemBytes: UInt64 {
        max(1, snap.topItems.first?.bytes ?? 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            headerView
            stackedBarView
            detailGridView

            Rectangle()
                .fill(Color.primary.opacity(0.10))
                .frame(height: 0.75)

            rankingHeaderView
            rankingListView
        }
        .padding(14)
        .frame(width: 310, alignment: .topLeading)
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(0.16), lineWidth: 1)
                .allowsHitTesting(false)
        )
        .contextMenu {
            widgetMenuContent
        }
    }

    private var headerView: some View {
        HStack(spacing: 6) {
            Image(systemName: "memorychip")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)

            Text("内存")
                .font(.system(size: 13, weight: .semibold))

            HStack(spacing: 4) {
                Circle()
                    .fill(snap.pressure.color)
                    .frame(width: 6, height: 6)
                Text(snap.pressure.label)
                    .font(.system(size: 10, weight: .medium))
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Capsule().fill(snap.pressure.color.opacity(0.16)))

            Spacer(minLength: 4)

            Text("\(MemoryFormatter.format(snap.usedBytes)) / \(MemoryFormatter.formatTotal(snap.totalBytes))")
                .font(.system(size: 11, weight: .medium).monospacedDigit())
                .foregroundStyle(.secondary)

            Text(String(format: "%.0f%%", usedPct * 100))
                .font(.system(size: 12, weight: .semibold).monospacedDigit())
                .frame(minWidth: 30, alignment: .trailing)

            if viewModel.isPreview {
                Image(systemName: "ellipsis.circle")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .fixedSize()
            } else {
                Menu {
                    widgetMenuContent
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
            }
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
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(Color.primary.opacity(0.12))

                HStack(spacing: 0) {
                    Rectangle().fill(Color.blue.opacity(0.9)).frame(width: appW)
                    Rectangle().fill(Color.orange.opacity(0.9)).frame(width: wiredW)
                    Rectangle().fill(Color.purple.opacity(0.9)).frame(width: compW)
                }
                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            }
        }
        .frame(height: 8)
    }

    private var detailGridView: some View {
        VStack(spacing: 5) {
            HStack(spacing: 12) {
                metricCell(color: .blue, label: "应用", value: MemoryFormatter.format(snap.appBytes))
                metricCell(color: .orange, label: "联动", value: MemoryFormatter.format(snap.wiredBytes))
            }
            HStack(spacing: 12) {
                metricCell(color: .purple, label: "压缩", value: MemoryFormatter.format(snap.compressedBytes))
                metricCell(color: .cyan, label: "缓存", value: MemoryFormatter.format(snap.cachedBytes))
            }
            HStack(spacing: 12) {
                metricCell(color: .green, label: "可用", value: MemoryFormatter.format(snap.freeBytes))
                metricCell(color: .pink, label: "交换", value: MemoryFormatter.format(snap.swapUsedBytes))
            }
        }
    }

    private func metricCell(color: Color, label: String, value: String) -> some View {
        HStack(spacing: 5) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Spacer(minLength: 4)
            Text(value)
                .font(.system(size: 11, weight: .medium).monospacedDigit())
        }
        .frame(maxWidth: .infinity)
    }

    private var rankingHeaderView: some View {
        HStack(spacing: 6) {
            Text("占用排行")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
            Text(viewModel.groupByApp ? "按应用" : "按进程")
                .font(.system(size: 9.5, weight: .medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 5)
                .padding(.vertical, 1)
                .background(Capsule().fill(Color.primary.opacity(0.08)))
            Spacer()
            if viewModel.positionLocked {
                Image(systemName: "lock.fill")
                    .font(.system(size: 9.5))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var rankingListView: some View {
        VStack(spacing: 5) {
            ForEach(snap.topItems) { item in
                HStack(spacing: 6) {
                    Image(nsImage: viewModel.icon(for: item))
                        .resizable()
                        .interpolation(.high)
                        .frame(width: 15, height: 15)

                    HStack(spacing: 4) {
                        Text(item.name)
                            .font(.system(size: 11))
                            .lineLimit(1)
                            .truncationMode(.tail)

                        if viewModel.groupByApp && item.processCount > 1 {
                            Text("×\(item.processCount)")
                                .font(.system(size: 9, weight: .medium).monospacedDigit())
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 3.5)
                                .padding(.vertical, 0.5)
                                .background(Capsule().fill(Color.primary.opacity(0.08)))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    GeometryReader { geo in
                        let ratio = min(1.0, Double(item.bytes) / Double(maxItemBytes))
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.primary.opacity(0.10))
                            Capsule()
                                .fill(Color.blue.opacity(0.75))
                                .frame(width: max(2, geo.size.width * CGFloat(ratio)))
                        }
                    }
                    .frame(width: 46, height: 3.5)

                    Text(MemoryFormatter.format(item.bytes))
                        .font(.system(size: 11, weight: .medium).monospacedDigit())
                        .frame(width: 56, alignment: .trailing)
                }
                .frame(height: 18)
            }
        }
    }

    @ViewBuilder
    private var widgetMenuContent: some View {
        Button {
            viewModel.groupByApp.toggle()
        } label: {
            Text(viewModel.groupByApp ? "✓ 按应用合并（当前） / 切换为按进程" : "按应用合并 / ✓ 按进程显示（当前）")
        }

        Menu("显示数量") {
            ForEach([5, 8, 12], id: \.self) { n in
                Button {
                    viewModel.topCount = n
                } label: {
                    Text(viewModel.topCount == n ? "✓ 前 \(n) 项" : "前 \(n) 项")
                }
            }
        }

        Menu("刷新间隔") {
            ForEach([2.0, 3.0, 5.0, 10.0], id: \.self) { sec in
                Button {
                    viewModel.refreshInterval = sec
                } label: {
                    Text(viewModel.refreshInterval == sec ? "✓ \(Int(sec)) 秒" : "\(Int(sec)) 秒")
                }
            }
        }

        Menu("窗口层级") {
            Button {
                viewModel.alwaysOnTop = false
            } label: {
                Text(!viewModel.alwaysOnTop ? "✓ 固定桌面层" : "固定桌面层")
            }
            Button {
                viewModel.alwaysOnTop = true
            } label: {
                Text(viewModel.alwaysOnTop ? "✓ 置顶悬浮" : "置顶悬浮")
            }
        }

        Divider()

        Button {
            viewModel.positionLocked.toggle()
        } label: {
            Text(viewModel.positionLocked ? "✓ 锁定位置（防误拖）" : "锁定位置（防误拖）")
        }

        Button {
            viewModel.toggleLaunchAtLogin()
        } label: {
            Text(viewModel.launchAtLogin ? "✓ 开机自动启动" : "开机自动启动")
        }

        Divider()

        Button("打开活动监视器") {
            viewModel.openActivityMonitor()
        }

        Button("立即刷新") {
            viewModel.refreshNow()
        }

        Divider()

        Button("退出 RAMWidget") {
            NSApp.terminate(nil)
        }
    }
}

// MARK: - Preview Renderer

enum PreviewRenderer {
    private static func makeDemoIcon(symbol: String, startColor: NSColor, endColor: NSColor) -> NSImage {
        let size = NSSize(width: 32, height: 32)
        let image = NSImage(size: size)
        image.lockFocus()

        let rect = NSRect(origin: .zero, size: size)
        let path = NSBezierPath(roundedRect: rect, xRadius: 8, yRadius: 8)
        if let gradient = NSGradient(starting: startColor, ending: endColor) {
            gradient.draw(in: path, angle: -45)
        } else {
            startColor.setFill()
            path.fill()
        }

        let config = NSImage.SymbolConfiguration(pointSize: 16, weight: .semibold)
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
        image.size = NSSize(width: 16, height: 16)
        return image
    }

    @MainActor
    static func render(to outputPath: String) -> Bool {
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

        let previewVM = RAMMonitorViewModel(previewSnapshot: .preview, previewIcons: icons)

        let canvas = ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.09, green: 0.11, blue: 0.20),
                    Color(red: 0.14, green: 0.12, blue: 0.28),
                    Color(red: 0.08, green: 0.16, blue: 0.25),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .overlay(
                ZStack {
                    Circle()
                        .fill(Color(red: 0.24, green: 0.45, blue: 0.95).opacity(0.32))
                        .frame(width: 280, height: 280)
                        .blur(radius: 60)
                        .offset(x: -110, y: -120)
                    Circle()
                        .fill(Color(red: 0.58, green: 0.26, blue: 0.88).opacity(0.28))
                        .frame(width: 260, height: 260)
                        .blur(radius: 60)
                        .offset(x: 120, y: 110)
                    Circle()
                        .fill(Color(red: 0.10, green: 0.68, blue: 0.72).opacity(0.20))
                        .frame(width: 220, height: 220)
                        .blur(radius: 55)
                        .offset(x: -90, y: 140)
                }
            )

            RAMWidgetView(viewModel: previewVM)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.16, green: 0.17, blue: 0.22).opacity(0.84),
                                    Color(red: 0.12, green: 0.13, blue: 0.17).opacity(0.88),
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: Color.black.opacity(0.45), radius: 24, x: 0, y: 12)
                .environment(\.colorScheme, .dark)
        }
        .frame(width: 460, height: 470)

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

final class DesktopWidgetWindow: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var panel: DesktopWidgetWindow!
    private let viewModel = RAMMonitorViewModel()
    private let widgetWidth: CGFloat = 310

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        let initialHeight = viewModel.estimatedHeight
        let initialOrigin = resolveInitialOrigin(size: NSSize(width: widgetWidth, height: initialHeight))

        panel = DesktopWidgetWindow(
            contentRect: NSRect(origin: initialOrigin, size: NSSize(width: widgetWidth, height: initialHeight)),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.delegate = self
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        applyWindowConfig()

        let effectView = NSVisualEffectView(frame: NSRect(origin: .zero, size: NSSize(width: widgetWidth, height: initialHeight)))
        effectView.material = .hudWindow
        effectView.blendingMode = .behindWindow
        effectView.state = .active
        effectView.wantsLayer = true
        effectView.layer?.cornerRadius = 20
        effectView.layer?.masksToBounds = true
        effectView.autoresizingMask = [.width, .height]

        let hostingView = NSHostingView(rootView: RAMWidgetView(viewModel: viewModel))
        hostingView.frame = effectView.bounds
        hostingView.autoresizingMask = [.width, .height]
        effectView.addSubview(hostingView)

        panel.contentView = effectView
        panel.orderFrontRegardless()

        viewModel.onWindowConfigChanged = { [weak self] in
            self?.applyWindowConfig()
        }
        viewModel.onLayoutConfigChanged = { [weak self] in
            self?.resizeKeepingTopRightAnchor()
        }
    }

    private func applyWindowConfig() {
        let desktopLevel = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
        panel.level = viewModel.alwaysOnTop ? .floating : desktopLevel
        panel.isMovableByWindowBackground = !viewModel.positionLocked
        if viewModel.alwaysOnTop {
            panel.orderFrontRegardless()
        }
    }

    private func resizeKeepingTopRightAnchor() {
        let oldFrame = panel.frame
        let newHeight = viewModel.estimatedHeight
        let newY = oldFrame.maxY - newHeight
        let newFrame = NSRect(x: oldFrame.origin.x, y: newY, width: widgetWidth, height: newHeight)
        panel.setFrame(newFrame, display: true, animate: true)
        viewModel.saveWindowOrigin(newFrame.origin)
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
if let flagIndex = args.firstIndex(of: "--render-preview") {
    guard flagIndex + 1 < args.count else {
        fputs("Usage: RAMWidget --render-preview <output.png>\n", stderr)
        exit(2)
    }
    let outputPath = args[flagIndex + 1]
    guard Thread.isMainThread else {
        fputs("Error: --render-preview must run on the main thread\n", stderr)
        exit(1)
    }
    _ = NSApplication.shared
    let ok = MainActor.assumeIsolated {
        PreviewRenderer.render(to: outputPath)
    }
    exit(ok ? 0 : 1)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
