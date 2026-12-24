import Foundation
import SwiftUI

enum StudioAppearanceMode: String, Codable, CaseIterable, Sendable, Identifiable {
    case system
    case dark
    case light

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "System"
        case .dark: return "Dark"
        case .light: return "Light"
        }
    }

    var preferredColorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .dark: return .dark
        case .light: return .light
        }
    }
}

struct AppSettings: Codable, Equatable, Sendable {
    static let iconSizeRange: ClosedRange<Double> = 36...72
    static let itemSpacingRange: ClosedRange<Double> = 4...22
    static let dockOpacityRange: ClosedRange<Double> = 0.45...1.0
    static let cornerRadiusRange: ClosedRange<Double> = 12...38
    static let maxDockItemsRange: ClosedRange<Int> = 4...18
    static let maxRecentApps = 12

    var schemaVersion: Int
    var showDock: Bool
    var iconSize: Double
    var itemSpacing: Double
    var dockOpacity: Double
    var cornerRadius: Double
    var maxDockItems: Int
    var showRunningIndicators: Bool
    var showTooltips: Bool
    var includeRunningAppsInDock: Bool
    var activeThemeID: String
    var appearanceMode: StudioAppearanceMode
    var recentAppIDs: [String]

    static let defaults = AppSettings(
        schemaVersion: 1,
        showDock: true,
        iconSize: 48.0,
        itemSpacing: 10.0,
        dockOpacity: 0.88,
        cornerRadius: 24.0,
        maxDockItems: 12,
        showRunningIndicators: true,
        showTooltips: true,
        includeRunningAppsInDock: true,
        activeThemeID: "midnight-glass",
        appearanceMode: .dark,
        recentAppIDs: []
    )

    init(
        schemaVersion: Int = 1,
        showDock: Bool = true,
        iconSize: Double = 48.0,
        itemSpacing: Double = 10.0,
        dockOpacity: Double = 0.88,
        cornerRadius: Double = 24.0,
        maxDockItems: Int = 12,
        showRunningIndicators: Bool = true,
        showTooltips: Bool = true,
        includeRunningAppsInDock: Bool = true,
        activeThemeID: String = "midnight-glass",
        appearanceMode: StudioAppearanceMode = .dark,
        recentAppIDs: [String] = []
    ) {
        self.schemaVersion = schemaVersion
        self.showDock = showDock
        self.iconSize = iconSize
        self.itemSpacing = itemSpacing
        self.dockOpacity = dockOpacity
        self.cornerRadius = cornerRadius
        self.maxDockItems = maxDockItems
        self.showRunningIndicators = showRunningIndicators
        self.showTooltips = showTooltips
        self.includeRunningAppsInDock = includeRunningAppsInDock
        self.activeThemeID = activeThemeID
        self.appearanceMode = appearanceMode
        self.recentAppIDs = recentAppIDs
        self = clamped()
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let base = AppSettings.defaults
        self.schemaVersion = try container.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? base.schemaVersion
        self.showDock = try container.decodeIfPresent(Bool.self, forKey: .showDock) ?? base.showDock
        self.iconSize = try container.decodeIfPresent(Double.self, forKey: .iconSize) ?? base.iconSize
        self.itemSpacing = try container.decodeIfPresent(Double.self, forKey: .itemSpacing) ?? base.itemSpacing
        self.dockOpacity = try container.decodeIfPresent(Double.self, forKey: .dockOpacity) ?? base.dockOpacity
        self.cornerRadius = try container.decodeIfPresent(Double.self, forKey: .cornerRadius) ?? base.cornerRadius
        self.maxDockItems = try container.decodeIfPresent(Int.self, forKey: .maxDockItems) ?? base.maxDockItems
        self.showRunningIndicators = try container.decodeIfPresent(Bool.self, forKey: .showRunningIndicators) ?? base.showRunningIndicators
        self.showTooltips = try container.decodeIfPresent(Bool.self, forKey: .showTooltips) ?? base.showTooltips
        self.includeRunningAppsInDock = try container.decodeIfPresent(Bool.self, forKey: .includeRunningAppsInDock) ?? base.includeRunningAppsInDock
        self.activeThemeID = try container.decodeIfPresent(String.self, forKey: .activeThemeID) ?? base.activeThemeID
        self.appearanceMode = try container.decodeIfPresent(StudioAppearanceMode.self, forKey: .appearanceMode) ?? base.appearanceMode
        self.recentAppIDs = try container.decodeIfPresent([String].self, forKey: .recentAppIDs) ?? base.recentAppIDs
        self = clamped()
    }

    func clamped() -> AppSettings {
        var copy = self
        copy.iconSize = Self.clamp(iconSize, to: Self.iconSizeRange)
        copy.itemSpacing = Self.clamp(itemSpacing, to: Self.itemSpacingRange)
        copy.dockOpacity = Self.clamp(dockOpacity, to: Self.dockOpacityRange)
        copy.cornerRadius = Self.clamp(cornerRadius, to: Self.cornerRadiusRange)
        copy.maxDockItems = min(max(maxDockItems, Self.maxDockItemsRange.lowerBound), Self.maxDockItemsRange.upperBound)
        if copy.activeThemeID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            copy.activeThemeID = Self.defaults.activeThemeID
        }
        if copy.recentAppIDs.count > Self.maxRecentApps {
            copy.recentAppIDs = Array(copy.recentAppIDs.prefix(Self.maxRecentApps))
        }
        return copy
    }

    mutating func recordRecentApp(_ bundleID: String) {
        recentAppIDs.removeAll { $0 == bundleID }
        recentAppIDs.insert(bundleID, at: 0)
        if recentAppIDs.count > Self.maxRecentApps {
            recentAppIDs = Array(recentAppIDs.prefix(Self.maxRecentApps))
        }
    }

    private static func clamp(_ value: Double, to range: ClosedRange<Double>) -> Double {
        guard value.isFinite else { return range.lowerBound }
        return min(max(value, range.lowerBound), range.upperBound)
    }
}
