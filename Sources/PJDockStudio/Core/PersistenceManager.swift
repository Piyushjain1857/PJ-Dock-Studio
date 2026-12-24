import Foundation

struct PersistenceManager: Sendable {
    enum LegacyDefaultsKey {
        static let showDock = "showDock"
        static let dockIconSize = "dockIconSize"
    }

    let storageDirectoryURL: URL
    var settingsFileURL: URL {
        storageDirectoryURL.appendingPathComponent("settings.json", isDirectory: false)
    }

    private let legacyDefaultsSuiteName: String?

    init(
        storageDirectoryURL: URL = PersistenceManager.defaultStorageDirectory(),
        legacyDefaultsSuiteName: String? = nil
    ) {
        self.storageDirectoryURL = storageDirectoryURL
        self.legacyDefaultsSuiteName = legacyDefaultsSuiteName
    }

    static func defaultStorageDirectory() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support", isDirectory: true)
        return base.appendingPathComponent("PJ Dock Studio", isDirectory: true)
    }

    func loadSettings() -> AppSettings {
        if let data = try? Data(contentsOf: settingsFileURL),
           let decoded = try? JSONDecoder().decode(AppSettings.self, from: data) {
            return decoded.clamped()
        }

        return migratedFromLegacyDefaults()
    }

    func saveSettings(_ settings: AppSettings) throws {
        let clamped = settings.clamped()
        try FileManager.default.createDirectory(
            at: storageDirectoryURL,
            withIntermediateDirectories: true
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(clamped)
        try data.write(to: settingsFileURL, options: [.atomic])
    }

    @discardableResult
    func resetSettings() throws -> AppSettings {
        let defaults = AppSettings.defaults
        try saveSettings(defaults)
        return defaults
    }

    private func migratedFromLegacyDefaults() -> AppSettings {
        let defaults = legacyDefaultsSuiteName.flatMap { UserDefaults(suiteName: $0) } ?? .standard
        var settings = AppSettings.defaults

        if defaults.object(forKey: LegacyDefaultsKey.showDock) != nil {
            settings.showDock = defaults.bool(forKey: LegacyDefaultsKey.showDock)
        }
        if defaults.object(forKey: LegacyDefaultsKey.dockIconSize) != nil {
            let legacySize = defaults.double(forKey: LegacyDefaultsKey.dockIconSize)
            if legacySize > 0 {
                settings.iconSize = legacySize
            }
        }
        return settings.clamped()
    }
}
