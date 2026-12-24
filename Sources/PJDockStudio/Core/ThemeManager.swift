import Observation
import SwiftUI

struct ThemeColor: Codable, Equatable, Sendable {
    var red: Double
    var green: Double
    var blue: Double
    var alpha: Double

    init(red: Double, green: Double, blue: Double, alpha: Double = 1.0) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    var color: Color {
        Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}

struct StudioTheme: Identifiable, Codable, Equatable, Sendable {
    let id: String
    let name: String
    let tagline: String
    let darkSurfaceTint: ThemeColor
    let lightSurfaceTint: ThemeColor
    let darkBorderColor: ThemeColor
    let lightBorderColor: ThemeColor
    let accentColor: ThemeColor
    let indicatorColor: ThemeColor

    static let midnightGlass = StudioTheme(
        id: "midnight-glass",
        name: "Midnight Glass",
        tagline: "Deep translucent obsidian glass with crisp atmospheric edge highlights.",
        darkSurfaceTint: ThemeColor(red: 0.08, green: 0.11, blue: 0.18, alpha: 0.42),
        lightSurfaceTint: ThemeColor(red: 0.94, green: 0.96, blue: 1.00, alpha: 0.56),
        darkBorderColor: ThemeColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.22),
        lightBorderColor: ThemeColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.65),
        accentColor: ThemeColor(red: 0.36, green: 0.62, blue: 1.0, alpha: 1.0),
        indicatorColor: ThemeColor(red: 0.72, green: 0.85, blue: 1.0, alpha: 0.95)
    )
}

@MainActor
@Observable
final class ThemeManager {
    private(set) var activeTheme: StudioTheme

    let builtInThemes: [StudioTheme] = [
        .midnightGlass
    ]

    init(activeThemeID: String = StudioTheme.midnightGlass.id) {
        self.activeTheme = StudioTheme.midnightGlass
        selectTheme(id: activeThemeID)
    }

    func selectTheme(id: String) {
        activeTheme = builtInThemes.first(where: { $0.id == id }) ?? .midnightGlass
    }
}
