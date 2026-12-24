import AppKit
import Foundation
import Testing
@testable import PJDockStudio

@Suite("AppCatalog Tests")
struct AppCatalogTests {
    private func createSyntheticApp(
        at root: URL,
        folderName: String,
        bundleID: String?,
        displayName: String?,
        bundleName: String? = nil,
        version: String? = nil,
        category: String? = nil
    ) throws -> URL {
        let appURL = root.appendingPathComponent("\(folderName).app", isDirectory: true)
        let contentsURL = appURL.appendingPathComponent("Contents", isDirectory: true)
        try FileManager.default.createDirectory(at: contentsURL, withIntermediateDirectories: true)

        var plist: [String: Any] = [:]
        if let bundleID { plist["CFBundleIdentifier"] = bundleID }
        if let displayName { plist["CFBundleDisplayName"] = displayName }
        if let bundleName { plist["CFBundleName"] = bundleName }
        if let version { plist["CFBundleShortVersionString"] = version }
        if let category { plist["LSApplicationCategoryType"] = category }

        let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
        try data.write(to: contentsURL.appendingPathComponent("Info.plist"))
        return appURL
    }

    @Test("Discovers metadata, deduplicates by priority, and skips nested helpers")
    func discoverRecordsMetadataAndDeduplication() throws {
        let base = FileManager.default.temporaryDirectory
            .appendingPathComponent("PJDockCatalog-\(UUID().uuidString)", isDirectory: true)
        let userApps = base.appendingPathComponent("Applications", isDirectory: true)
        let systemApps = base.appendingPathComponent("SystemApplications", isDirectory: true)
        try FileManager.default.createDirectory(at: userApps, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: systemApps, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: base) }

        let primaryApp = try createSyntheticApp(
            at: userApps,
            folderName: "CodeStudio",
            bundleID: "com.example.codestudio",
            displayName: "Code Studio",
            version: "2.1.0",
            category: "public.app-category.developer-tools"
        )
        _ = try createSyntheticApp(
            at: systemApps,
            folderName: "CodeStudioDup",
            bundleID: "com.example.codestudio",
            displayName: "Code Studio System"
        )

        // Nested helper inside .app bundle should NOT be discovered.
        let helpersDir = primaryApp.appendingPathComponent("Contents/Helpers", isDirectory: true)
        try FileManager.default.createDirectory(at: helpersDir, withIntermediateDirectories: true)
        _ = try createSyntheticApp(
            at: helpersDir,
            folderName: "HelperAgent",
            bundleID: "com.example.helper",
            displayName: "Helper Agent"
        )

        _ = try createSyntheticApp(
            at: systemApps,
            folderName: "FallbackName",
            bundleID: "com.example.fallback",
            displayName: nil,
            bundleName: "Fallback Bundle"
        )

        let records = try AppCatalog.discoverRecords(
            in: [
                (userApps, .applications),
                (systemApps, .systemApplications)
            ],
            includeCoreServicesFinder: false
        )

        #expect(records.count == 2)
        #expect(records.map(\.name) == ["Code Studio", "Fallback Bundle"])
        #expect(records.first?.version == "2.1.0")
        #expect(records.first?.category == "Developer Tools")
        #expect(records.first?.sourceLocation == .applications)
    }

    @Test("Formats application category UTIs cleanly")
    func categoryFormatter() {
        #expect(AppCategoryFormatter.displayName(for: "public.app-category.productivity") == "Productivity")
        #expect(AppCategoryFormatter.displayName(for: "public.app-category.developer-tools") == "Developer Tools")
        #expect(AppCategoryFormatter.displayName(for: nil) == nil)
    }

    @MainActor
    @Test("AppCatalog filters by query, running apps, and recent IDs")
    func catalogFiltering() throws {
        let base = FileManager.default.temporaryDirectory
            .appendingPathComponent("PJDockFilter-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: base) }

        let alphaURL = try createSyntheticApp(
            at: base,
            folderName: "AlphaEditor",
            bundleID: "com.example.alpha",
            displayName: "Alpha Editor",
            category: "public.app-category.developer-tools"
        )
        let betaURL = try createSyntheticApp(
            at: base,
            folderName: "BetaNotes",
            bundleID: "com.example.beta",
            displayName: "Beta Notes",
            category: "public.app-category.productivity"
        )

        let records = try AppCatalog.discoverRecords(in: [(base, .applications)], includeCoreServicesFinder: false)
        #expect(records.count == 2)
        #expect(records[0].url.standardizedFileURL == alphaURL.standardizedFileURL)
        #expect(records[1].url.standardizedFileURL == betaURL.standardizedFileURL)

        let catalog = AppCatalog(autoStart: false)
        #expect(catalog.filteredApps(recentIDs: []).isEmpty)
        catalog.searchText = "alpha"
        #expect(catalog.filteredApps(recentIDs: ["com.example.alpha"]).isEmpty)
    }
}
