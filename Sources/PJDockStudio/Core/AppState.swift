import Foundation
import Observation

@MainActor
@Observable
final class AppState {
    static let shared = AppState()

    var settings: AppSettings {
        didSet {
            let normalized = settings.clamped()
            if normalized != settings {
                settings = normalized
                return
            }
            themeManager.selectTheme(id: settings.activeThemeID)
            persistCurrentSettings()
            dockEngine.syncVisibilityAndLayout()
        }
    }

    let persistence: PersistenceManager
    let themeManager: ThemeManager
    let catalog: AppCatalog
    let launcher: AppLauncher
    let dockEngine: DockEngine

    private(set) var lastPersistenceError: String?
    var openDashboardHandler: (() -> Void)?

    var dockItems: DockResolvedItems {
        DockItemResolver.resolve(
            catalogApps: catalog.apps,
            runningBundleIDs: catalog.runningBundleIDs,
            settings: settings
        )
    }

    var activeTheme: StudioTheme {
        themeManager.activeTheme
    }

    var runningAppCount: Int {
        catalog.runningBundleIDs.count
    }

    init(
        persistence: PersistenceManager = PersistenceManager(),
        autoStartCatalog: Bool = true,
        attachDockEngine: Bool = true
    ) {
        self.persistence = persistence
        let loaded = persistence.loadSettings()
        self.settings = loaded
        self.themeManager = ThemeManager(activeThemeID: loaded.activeThemeID)
        self.catalog = AppCatalog(autoStart: autoStartCatalog)
        self.launcher = AppLauncher()
        self.dockEngine = DockEngine()

        self.launcher.onAppLaunched = { [weak self] app in
            self?.recordRecentLaunch(bundleID: app.bundleIdentifier)
        }
        self.catalog.onChange = { [weak self] in
            self?.dockEngine.syncVisibilityAndLayout()
        }

        if attachDockEngine {
            self.dockEngine.attach(to: self)
        }
    }

    func start() {
        dockEngine.attach(to: self)
    }

    func launchApp(_ app: AppInfo) {
        launcher.launch(app)
    }

    func refreshApplications() {
        catalog.refresh()
        Task { @MainActor [weak self] in
            // Re-sync Dock layout once initial scan completes.
            try? await Task.sleep(for: .milliseconds(350))
            self?.dockEngine.syncVisibilityAndLayout()
        }
    }

    func resetToDefaults() {
        let recent = settings.recentAppIDs
        var defaults = AppSettings.defaults
        defaults.recentAppIDs = recent
        settings = defaults
    }

    private func recordRecentLaunch(bundleID: String) {
        var updated = settings
        updated.recordRecentApp(bundleID)
        settings = updated
    }

    private func persistCurrentSettings() {
        do {
            try persistence.saveSettings(settings)
            lastPersistenceError = nil
        } catch {
            lastPersistenceError = error.localizedDescription
        }
    }
}
