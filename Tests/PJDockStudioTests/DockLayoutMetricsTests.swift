import AppKit
import Testing
@testable import PJDockStudio

@Suite("DockLayoutMetrics and Resolver Tests")
struct DockLayoutMetricsTests {
    @Test("Layout metrics scale with items and divider")
    func layoutMetricsScalesWithItemsAndDivider() {
        let noDivider = DockLayoutMetrics(primaryCount: 5, runningExtraCount: 0, iconSize: 48, itemSpacing: 10)
        let withDivider = DockLayoutMetrics(primaryCount: 3, runningExtraCount: 2, iconSize: 48, itemSpacing: 10)

        #expect(noDivider.dockBarSize.height == withDivider.dockBarSize.height)
        let widthDelta = Double(withDivider.dockBarSize.width - noDivider.dockBarSize.width)
        #expect(widthDelta == DockLayoutMetrics.dividerWidth + 10)

        let frame = withDivider.panelFrame(in: CGRect(x: 0, y: 0, width: 1440, height: 900))
        #expect(abs(frame.midX - 720) <= 1.0)
        #expect(abs(frame.minY - (10 - DockLayoutMetrics.panelBottomInset)) <= 0.5)
    }

    @MainActor
    @Test("DockItemResolver prioritizes curated apps and appends running extras")
    func dockItemResolverPrioritizesCuratedAndRunning() {
        let icon = NSImage(size: NSSize(width: 32, height: 32))
        let finder = AppInfo(id: "com.apple.finder", name: "Finder", url: URL(fileURLWithPath: "/System/Library/CoreServices/Finder.app"), icon: icon)
        let safari = AppInfo(id: "com.apple.Safari", name: "Safari", url: URL(fileURLWithPath: "/Applications/Safari.app"), icon: icon)
        let customRunning = AppInfo(id: "com.example.editor", name: "Editor", url: URL(fileURLWithPath: "/Applications/Editor.app"), icon: icon)
        let customIdle = AppInfo(id: "com.example.idle", name: "Idle", url: URL(fileURLWithPath: "/Applications/Idle.app"), icon: icon)

        var settings = AppSettings.defaults
        settings.maxDockItems = 4
        settings.includeRunningAppsInDock = true

        let resolved = DockItemResolver.resolve(
            catalogApps: [customIdle, customRunning, finder, safari],
            runningBundleIDs: ["com.apple.finder", "com.example.editor"],
            settings: settings,
            selfBundleID: "com.pjstudio.dock"
        )

        #expect(resolved.primary.map(\.id) == ["com.apple.finder", "com.apple.Safari", "com.example.idle"])
        #expect(resolved.runningExtras.map(\.id) == ["com.example.editor"])
    }
}
