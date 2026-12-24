import AppKit
import Observation
import SwiftUI

struct DockResolvedItems: Equatable {
    let primary: [AppInfo]
    let runningExtras: [AppInfo]

    var isEmpty: Bool { primary.isEmpty && runningExtras.isEmpty }
    var totalCount: Int { primary.count + runningExtras.count }
}

struct DockLayoutMetrics: Equatable, Sendable {
    static let horizontalDockPadding: Double = 16
    static let verticalDockPadding: Double = 12
    static let indicatorFootprint: Double = 12
    static let dividerWidth: Double = 1
    static let panelHorizontalInset: Double = 24
    static let panelTopInset: Double = 42
    static let panelBottomInset: Double = 24

    let dockBarSize: CGSize
    let panelSize: CGSize

    init(
        primaryCount: Int,
        runningExtraCount: Int,
        iconSize: Double,
        itemSpacing: Double
    ) {
        let clampedIcon = AppSettings.iconSizeRange.lowerBound <= iconSize
            ? min(iconSize, AppSettings.iconSizeRange.upperBound)
            : AppSettings.iconSizeRange.lowerBound
        let clampedSpacing = min(max(itemSpacing, AppSettings.itemSpacingRange.lowerBound), AppSettings.itemSpacingRange.upperBound)

        let effectiveCount = max(1, primaryCount + runningExtraCount)
        let itemsWidth = Double(effectiveCount) * clampedIcon + Double(max(0, effectiveCount - 1)) * clampedSpacing
        let hasDivider = primaryCount > 0 && runningExtraCount > 0
        let dividerSpan = hasDivider ? (Self.dividerWidth + clampedSpacing) : 0

        let barWidth = max(140, itemsWidth + dividerSpan + Self.horizontalDockPadding * 2)
        let barHeight = clampedIcon + Self.verticalDockPadding * 2 + Self.indicatorFootprint

        self.dockBarSize = CGSize(width: ceil(barWidth), height: ceil(barHeight))
        self.panelSize = CGSize(
            width: ceil(barWidth + Self.panelHorizontalInset * 2),
            height: ceil(barHeight + Self.panelTopInset + Self.panelBottomInset)
        )
    }

    func panelFrame(in visibleFrame: CGRect, bottomMargin: Double = 10) -> CGRect {
        let maxUsableWidth = max(200, visibleFrame.width - 16)
        let targetWidth = min(panelSize.width, maxUsableWidth + Self.panelHorizontalInset * 2)
        let x = round(visibleFrame.midX - targetWidth / 2)
        let y = round(visibleFrame.minY + bottomMargin - Self.panelBottomInset)
        return CGRect(x: x, y: y, width: targetWidth, height: panelSize.height)
    }
}

enum DockItemResolver {
    static let defaultCuratedBundleIDs: [String] = [
        "com.apple.finder",
        "com.apple.Safari",
        "com.apple.MobileSMS",
        "com.apple.mail",
        "com.apple.Notes",
        "com.apple.iCal",
        "com.apple.Terminal",
        "com.apple.systempreferences",
        "com.apple.AppStore",
        "com.apple.Preview",
        "com.apple.ActivityMonitor",
        "com.apple.calculator"
    ]

    static func resolve(
        catalogApps: [AppInfo],
        runningBundleIDs: Set<String>,
        settings: AppSettings,
        selfBundleID: String? = Bundle.main.bundleIdentifier
    ) -> DockResolvedItems {
        guard !catalogApps.isEmpty else {
            return DockResolvedItems(primary: [], runningExtras: [])
        }

        let eligibleApps = catalogApps.filter { app in
            guard let selfBundleID else { return true }
            return app.bundleIdentifier != selfBundleID
        }
        let byID = Dictionary(eligibleApps.map { ($0.bundleIdentifier, $0) }, uniquingKeysWith: { first, _ in first })

        let maxItems = max(1, settings.maxDockItems)
        var curatedMatches: [AppInfo] = []
        var seenIDs = Set<String>()

        for bundleID in defaultCuratedBundleIDs {
            if let app = byID[bundleID], seenIDs.insert(app.bundleIdentifier).inserted {
                curatedMatches.append(app)
            }
        }

        let runningCandidates: [AppInfo]
        if settings.includeRunningAppsInDock {
            runningCandidates = eligibleApps.filter {
                runningBundleIDs.contains($0.bundleIdentifier) && !seenIDs.contains($0.bundleIdentifier)
            }
        } else {
            runningCandidates = []
        }

        let reservedForRunning = min(runningCandidates.count, max(0, maxItems - min(curatedMatches.count, 8)))
        let primaryCapacity = max(1, maxItems - reservedForRunning)
        let targetBackfillCount = min(8, primaryCapacity)
        let runningCandidateIDs = Set(runningCandidates.map(\.bundleIdentifier))

        if curatedMatches.count < targetBackfillCount {
            for app in eligibleApps
            where !runningCandidateIDs.contains(app.bundleIdentifier) && seenIDs.insert(app.bundleIdentifier).inserted {
                curatedMatches.append(app)
                if curatedMatches.count >= targetBackfillCount {
                    break
                }
            }
        }

        let primary = Array(curatedMatches.prefix(primaryCapacity))
        let remainingCapacity = max(0, maxItems - primary.count)
        let runningExtras = Array(runningCandidates.prefix(remainingCapacity))

        return DockResolvedItems(primary: primary, runningExtras: runningExtras)
    }
}

@MainActor
@Observable
final class DockEngine {
    private(set) var isVisible = false
    private(set) var currentMetrics = DockLayoutMetrics(primaryCount: 1, runningExtraCount: 0, iconSize: 48, itemSpacing: 10)

    private var panel: DockPanel?
    private weak var boundState: AppState?
    private let taskBag = TaskBag()

    init() {
        observeScreenChanges()
    }

    deinit {
        taskBag.cancelAll()
    }

    func attach(to appState: AppState) {
        boundState = appState
        syncVisibilityAndLayout()
    }

    func syncVisibilityAndLayout() {
        guard let appState = boundState else { return }
        let items = appState.dockItems
        currentMetrics = DockLayoutMetrics(
            primaryCount: items.primary.count,
            runningExtraCount: items.runningExtras.count,
            iconSize: appState.settings.iconSize,
            itemSpacing: appState.settings.itemSpacing
        )

        if appState.settings.showDock {
            showPanel(for: appState)
        } else {
            hidePanel()
        }
    }

    func recenter() {
        guard let panel else { return }
        position(panel)
    }

    private func showPanel(for appState: AppState) {
        if panel == nil {
            let initialFrame = targetFrame(for: currentMetrics)
            let newPanel = DockPanel(contentRect: initialFrame)
            let hostingView = NSHostingView(rootView: DockView(appState: appState))
            hostingView.autoresizingMask = [.width, .height]
            newPanel.contentView = hostingView
            self.panel = newPanel
        }

        if let panel {
            position(panel)
            panel.orderFrontRegardless()
            isVisible = true
        }
    }

    private func hidePanel() {
        panel?.orderOut(nil)
        isVisible = false
    }

    private func position(_ panel: NSPanel) {
        let frame = targetFrame(for: currentMetrics)
        if panel.frame != frame {
            panel.setFrame(frame, display: true, animate: false)
        }
    }

    private func targetFrame(for metrics: DockLayoutMetrics) -> CGRect {
        let screen = NSScreen.main ?? NSScreen.screens.first
        let visibleFrame = screen?.visibleFrame ?? CGRect(x: 0, y: 0, width: 1440, height: 900)
        return metrics.panelFrame(in: visibleFrame)
    }

    private func observeScreenChanges() {
        let task = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: NSApplication.didChangeScreenParametersNotification) {
                guard !Task.isCancelled else { break }
                self?.recenter()
            }
        }
        taskBag.store(task, forKey: "screen-parameters")
    }
}
