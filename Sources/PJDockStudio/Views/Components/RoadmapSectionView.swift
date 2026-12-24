import SwiftUI

struct RoadmapSectionView: View {
    let section: NavigationSection

    private struct RoadmapSpec {
        let phase: String
        let summary: String
        let capabilities: [String]
        let frameworks: [String]
    }

    private var spec: RoadmapSpec {
        switch section {
        case .themeStudio:
            return RoadmapSpec(
                phase: "Phase 3 · Appearance Studio",
                summary: "Expand beyond Midnight Glass into a complete JSON-backed theme engine with Arctic, Neon, Studio, and custom user themes.",
                capabilities: [
                    "Built-in theme gallery (Midnight Glass, Arctic, Neon, Studio)",
                    "Live theme swatch previews and duplication",
                    "Custom palette editor and JSON theme import/export",
                    "Theme reset and profile assignment"
                ],
                frameworks: ["SwiftUI", "AppKit", "Codable JSON"]
            )
        case .widgets:
            return RoadmapSpec(
                phase: "Phase 4 · Productivity",
                summary: "Modular desktop and Dock utility widgets driven by native macOS telemetry with low idle overhead.",
                capabilities: [
                    "Digital clock, calendar date, battery, CPU, memory, and network monitors",
                    "Native media playback widget integration",
                    "Opt-in weather module with explicit user-configured provider"
                ],
                frameworks: ["IOKit / ProcessInfo", "SwiftUI", "AppKit"]
            )
        case .windowIntelligence:
            return RoadmapSpec(
                phase: "Phase 4 · Productivity",
                summary: "Inspect running application windows, preview open surfaces, and switch or restore windows with explicit user consent.",
                capabilities: [
                    "Live window thumbnail previews using ScreenCaptureKit",
                    "Multi-window application detection and title display",
                    "Authorized window switching, minimize, and restore via Accessibility"
                ],
                frameworks: ["ScreenCaptureKit", "Accessibility (AXUIElement)", "NSWorkspace"]
            )
        case .workspaces:
            return RoadmapSpec(
                phase: "Phase 4 · Productivity",
                summary: "Save curated application groups, Dock configurations, and themes as instant switchable workspaces.",
                capabilities: [
                    "Create, rename, duplicate, and delete workspaces (Coding, Study, Creative)",
                    "Associate selected apps, app groups, and Dock appearance per workspace",
                    "One-click workspace activation"
                ],
                frameworks: ["SwiftData / Codable", "NSWorkspace", "AppKit"]
            )
        case .smartLauncher:
            return RoadmapSpec(
                phase: "Phase 5 · Intelligence",
                summary: "Global keyboard-first launcher for instant app search, calculator evaluation, safe command execution, and optional user-supplied AI.",
                capabilities: [
                    "Configurable global shortcut and rapid fuzzy search",
                    "Built-in calculator, recent apps, and safe command registry",
                    "Optional BYO-key AI provider abstraction without mandatory accounts"
                ],
                frameworks: ["Carbon / Global Hotkeys", "CoreServices", "URLSession"]
            )
        case .automation:
            return RoadmapSpec(
                phase: "Phase 5 · Intelligence",
                summary: "Transparent, user-controlled rules for switching Dock profiles, launching app groups, and triggering workspaces.",
                capabilities: [
                    "Trigger saved workspaces and application groups",
                    "Configurable keyboard shortcuts and transparent rule inspector",
                    "Planned hooks for external displays and schedule triggers"
                ],
                frameworks: ["AppKit", "NSWorkspace", "Foundation"]
            )
        default:
            return RoadmapSpec(
                phase: "Planned",
                summary: section.subtitle,
                capabilities: [],
                frameworks: ["SwiftUI", "AppKit"]
            )
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 12) {
                Image(systemName: section.systemImage)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.accentColor)
                    .frame(width: 44, height: 44)
                    .background(Color.accentColor.opacity(0.14), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text(spec.phase)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.accentColor)
                    Text(section.title)
                        .font(.system(size: 18, weight: .semibold))
                }
                Spacer()
                Text("Not Yet Active")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.primary.opacity(0.06), in: Capsule())
            }

            Text(spec.summary)
                .font(.system(size: 13.5))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Divider().opacity(0.45)

            VStack(alignment: .leading, spacing: 10) {
                Text("Planned Capabilities")
                    .font(.system(size: 13, weight: .semibold))

                ForEach(spec.capabilities, id: \.self) { item in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "circle.dashed")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.accentColor)
                            .padding(.top, 2)
                        Text(item)
                            .font(.system(size: 13))
                            .foregroundStyle(.primary)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Target Apple Frameworks")
                    .font(.system(size: 13, weight: .semibold))
                HStack(spacing: 8) {
                    ForEach(spec.frameworks, id: \.self) { framework in
                        Text(framework)
                            .font(.system(size: 11.5, weight: .medium))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.primary.opacity(0.06), in: Capsule())
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }
}
