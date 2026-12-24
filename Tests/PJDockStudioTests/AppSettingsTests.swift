import Foundation
import Testing
@testable import PJDockStudio

@Suite("AppSettings Tests")
struct AppSettingsTests {
    @Test("Clamping bounds and non-finite safety")
    func clampingBoundsAndNonFiniteSafety() {
        let outOfBounds = AppSettings(
            iconSize: 200,
            itemSpacing: -5,
            dockOpacity: 2.0,
            cornerRadius: 0,
            maxDockItems: 99,
            activeThemeID: "   "
        )

        #expect(outOfBounds.iconSize == AppSettings.iconSizeRange.upperBound)
        #expect(outOfBounds.itemSpacing == AppSettings.itemSpacingRange.lowerBound)
        #expect(outOfBounds.dockOpacity == AppSettings.dockOpacityRange.upperBound)
        #expect(outOfBounds.cornerRadius == AppSettings.cornerRadiusRange.lowerBound)
        #expect(outOfBounds.maxDockItems == AppSettings.maxDockItemsRange.upperBound)
        #expect(outOfBounds.activeThemeID == "midnight-glass")

        let nanSettings = AppSettings(iconSize: .nan, dockOpacity: .infinity)
        #expect(nanSettings.iconSize == AppSettings.iconSizeRange.lowerBound)
        #expect(nanSettings.dockOpacity == AppSettings.dockOpacityRange.lowerBound)
    }

    @Test("Partial JSON decoding falls back to defaults and clamps")
    func partialJSONDecoding() throws {
        let json = #"{"showDock":false,"iconSize":999,"appearanceMode":"light"}"#
        let data = try #require(json.data(using: .utf8))
        let decoded = try JSONDecoder().decode(AppSettings.self, from: data)

        #expect(!decoded.showDock)
        #expect(decoded.iconSize == AppSettings.iconSizeRange.upperBound)
        #expect(decoded.appearanceMode == .light)
        #expect(decoded.itemSpacing == AppSettings.defaults.itemSpacing)
        #expect(decoded.activeThemeID == "midnight-glass")
    }

    @Test("Recent apps deduplicate and cap history")
    func recentAppsDeduplicatesAndCaps() {
        var settings = AppSettings.defaults
        for idx in 1...15 {
            settings.recordRecentApp("com.example.app\(idx)")
        }
        #expect(settings.recentAppIDs.count == AppSettings.maxRecentApps)
        #expect(settings.recentAppIDs.first == "com.example.app15")

        settings.recordRecentApp("com.example.app10")
        #expect(settings.recentAppIDs.first == "com.example.app10")
        #expect(settings.recentAppIDs.filter { $0 == "com.example.app10" }.count == 1)
    }
}
