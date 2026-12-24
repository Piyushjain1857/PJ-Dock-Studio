import Foundation
import Testing
@testable import PJDockStudio

@Suite("PersistenceManager Tests")
struct PersistenceManagerTests {
    private func makeTempDirectory() throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("PJDockStudioTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    @Test("Save, load, and reset round-trip")
    func saveLoadAndResetRoundTrip() throws {
        let tempDir = try makeTempDirectory()
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let suiteName = "PJDockStudioTests.\(UUID().uuidString)"
        let manager = PersistenceManager(storageDirectoryURL: tempDir, legacyDefaultsSuiteName: suiteName)

        var custom = AppSettings.defaults
        custom.showDock = false
        custom.iconSize = 60
        custom.itemSpacing = 14
        custom.dockOpacity = 0.72
        custom.cornerRadius = 18
        custom.appearanceMode = .light

        try manager.saveSettings(custom)
        #expect(FileManager.default.fileExists(atPath: manager.settingsFileURL.path))

        let reloaded = manager.loadSettings()
        #expect(reloaded == custom)

        let reset = try manager.resetSettings()
        #expect(reset == AppSettings.defaults)
        #expect(manager.loadSettings() == AppSettings.defaults)
    }

    @Test("Legacy UserDefaults migration when settings.json does not exist")
    func legacyUserDefaultsMigration() throws {
        let tempDir = try makeTempDirectory()
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let suiteName = "PJDockStudioTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        defaults.set(false, forKey: PersistenceManager.LegacyDefaultsKey.showDock)
        defaults.set(58.0, forKey: PersistenceManager.LegacyDefaultsKey.dockIconSize)

        let manager = PersistenceManager(storageDirectoryURL: tempDir, legacyDefaultsSuiteName: suiteName)
        let migrated = manager.loadSettings()

        #expect(!migrated.showDock)
        #expect(migrated.iconSize == 58.0)
    }
}
