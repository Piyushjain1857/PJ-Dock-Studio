import Testing
@testable import PJDockStudio

@Suite("ThemeManager Tests")
@MainActor
struct ThemeManagerTests {
    @Test("Defaults to Midnight Glass and falls back safely")
    func defaultsToMidnightGlass() {
        let manager = ThemeManager(activeThemeID: "non-existent-theme")
        #expect(manager.activeTheme == .midnightGlass)
        #expect(manager.activeTheme.name == "Midnight Glass")
    }
}
