import AppKit
import Foundation
import Observation

enum AppCatalogFilter: String, CaseIterable, Identifiable, Sendable {
    case all = "All"
    case running = "Running"
    case recent = "Recent"

    var id: String { rawValue }
}

@MainActor
@Observable
final class AppCatalog {
    private(set) var apps: [AppInfo] = []
    private(set) var isScanning = false
    private(set) var lastUpdated: Date?
    private(set) var runningBundleIDs: Set<String> = []
    private(set) var frontmostBundleID: String?

    var searchText = ""
    var activeFilter: AppCatalogFilter = .all
    var onChange: (() -> Void)?

    private let taskBag = TaskBag()

    init(autoStart: Bool = true) {
        updateRunningApplications()
        if autoStart {
            observeWorkspaceNotifications()
            refresh()
        }
    }

    deinit {
        taskBag.cancelAll()
    }

    func app(for bundleID: String) -> AppInfo? {
        apps.first { $0.id == bundleID || $0.bundleIdentifier == bundleID }
    }

    func isRunning(_ app: AppInfo) -> Bool {
        runningBundleIDs.contains(app.bundleIdentifier)
    }

    func isFrontmost(_ app: AppInfo) -> Bool {
        frontmostBundleID == app.bundleIdentifier
    }

    func filteredApps(recentIDs: [String]) -> [AppInfo] {
        let base: [AppInfo]
        switch activeFilter {
        case .all:
            base = apps
        case .running:
            base = apps.filter { runningBundleIDs.contains($0.bundleIdentifier) }
        case .recent:
            let recentLookup = Dictionary(apps.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            base = recentIDs.compactMap { recentLookup[$0] }
        }

        let trimmedQuery = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else { return base }
        return base.filter { app in
            app.name.localizedCaseInsensitiveContains(trimmedQuery) ||
            app.bundleIdentifier.localizedCaseInsensitiveContains(trimmedQuery) ||
            (app.category?.localizedCaseInsensitiveContains(trimmedQuery) ?? false)
        }
    }

    func refresh() {
        isScanning = true

        let roots = Self.defaultSearchRoots()
        let task = Task { [weak self] in
            let records = await Task.detached(priority: .userInitiated) {
                (try? Self.discoverRecords(in: roots, includeCoreServicesFinder: true)) ?? []
            }.value

            guard let self, !Task.isCancelled else { return }

            let loadedApps = records.map { record -> AppInfo in
                let icon = NSWorkspace.shared.icon(forFile: record.url.path)
                return AppInfo(record: record, icon: icon)
            }

            self.apps = loadedApps
            self.isScanning = false
            self.lastUpdated = Date()
            self.updateRunningApplications()
            self.onChange?()
        }
        taskBag.store(task, forKey: "catalog-scan")
    }

    func updateRunningApplications() {
        let running = NSWorkspace.shared.runningApplications
        var ids = Set<String>()
        for app in running {
            guard app.activationPolicy == .regular || app.bundleIdentifier == "com.apple.finder" else {
                continue
            }
            if let bundleID = app.bundleIdentifier {
                ids.insert(bundleID)
            }
        }
        runningBundleIDs = ids
        frontmostBundleID = NSWorkspace.shared.frontmostApplication?.bundleIdentifier
        onChange?()
    }

    private func observeWorkspaceNotifications() {
        let center = NSWorkspace.shared.notificationCenter
        let names: [Notification.Name] = [
            NSWorkspace.didLaunchApplicationNotification,
            NSWorkspace.didTerminateApplicationNotification,
            NSWorkspace.didActivateApplicationNotification
        ]

        for name in names {
            let task = Task { [weak self] in
                for await _ in center.notifications(named: name) {
                    guard !Task.isCancelled else { break }
                    self?.updateRunningApplications()
                }
            }
            taskBag.store(task, forKey: "workspace-\(name.rawValue)")
        }
    }

    nonisolated static func defaultSearchRoots() -> [(URL, AppSourceLocation)] {
        let home = FileManager.default.homeDirectoryForCurrentUser
        return [
            (URL(fileURLWithPath: "/Applications", isDirectory: true), .applications),
            (URL(fileURLWithPath: "/Applications/Utilities", isDirectory: true), .utilities),
            (home.appendingPathComponent("Applications", isDirectory: true), .userApplications),
            (URL(fileURLWithPath: "/System/Applications", isDirectory: true), .systemApplications),
            (URL(fileURLWithPath: "/System/Applications/Utilities", isDirectory: true), .utilities)
        ]
    }

    nonisolated static func discoverRecords(
        in roots: [(URL, AppSourceLocation)],
        includeCoreServicesFinder: Bool = false
    ) throws -> [DiscoveredAppRecord] {
        let fileManager = FileManager.default
        var discoveredByID: [String: DiscoveredAppRecord] = [:]

        for (rootURL, source) in roots {
            try Task.checkCancellation()
            scanDirectory(rootURL, source: source, depthRemaining: 1, fileManager: fileManager, into: &discoveredByID)
        }

        if includeCoreServicesFinder {
            let finderURL = URL(fileURLWithPath: "/System/Library/CoreServices/Finder.app", isDirectory: true)
            if fileManager.fileExists(atPath: finderURL.path),
               let finderRecord = readAppRecord(at: finderURL, source: .coreServices) {
                if discoveredByID[finderRecord.id] == nil {
                    discoveredByID[finderRecord.id] = finderRecord
                }
            }
        }

        return discoveredByID.values.sorted {
            $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
    }

    nonisolated private static func scanDirectory(
        _ directory: URL,
        source: AppSourceLocation,
        depthRemaining: Int,
        fileManager: FileManager,
        into discoveredByID: inout [String: DiscoveredAppRecord]
    ) {
        guard let entries = try? fileManager.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: [.isDirectoryKey, .isPackageKey],
            options: [.skipsHiddenFiles]
        ) else { return }

        for url in entries {
            if Task.isCancelled { return }
            if url.pathExtension.lowercased() == "app" {
                guard let record = readAppRecord(at: url, source: source) else { continue }
                if let existing = discoveredByID[record.id], existing.sourceLocation.priority <= record.sourceLocation.priority {
                    continue
                }
                discoveredByID[record.id] = record
                continue
            }

            if depthRemaining > 0,
               let values = try? url.resourceValues(forKeys: [.isDirectoryKey, .isPackageKey]),
               values.isDirectory == true,
               values.isPackage != true {
                let childSource: AppSourceLocation = url.lastPathComponent == "Utilities" ? .utilities : source
                scanDirectory(
                    url,
                    source: childSource,
                    depthRemaining: depthRemaining - 1,
                    fileManager: fileManager,
                    into: &discoveredByID
                )
            }
        }
    }

    nonisolated static func readAppRecord(at appURL: URL, source: AppSourceLocation) -> DiscoveredAppRecord? {
        let infoPlistURL = appURL.appendingPathComponent("Contents/Info.plist", isDirectory: false)
        var plist: [String: Any]?
        if let data = try? Data(contentsOf: infoPlistURL),
           let parsed = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any] {
            plist = parsed
        }

        let bundleID = (plist?["CFBundleIdentifier"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedID = (bundleID?.isEmpty == false ? bundleID! : appURL.standardizedFileURL.path)

        let rawDisplayName = (plist?["CFBundleDisplayName"] as? String)
            ?? (plist?["CFBundleName"] as? String)
        let fallbackName = appURL.deletingPathExtension().lastPathComponent
        let displayName = (rawDisplayName?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false)
            ? rawDisplayName!
            : fallbackName

        let version = plist?["CFBundleShortVersionString"] as? String
        let category = AppCategoryFormatter.displayName(for: plist?["LSApplicationCategoryType"] as? String)

        return DiscoveredAppRecord(
            id: resolvedID,
            bundleIdentifier: resolvedID,
            name: displayName,
            version: version,
            category: category,
            url: appURL,
            sourceLocation: source
        )
    }
}
