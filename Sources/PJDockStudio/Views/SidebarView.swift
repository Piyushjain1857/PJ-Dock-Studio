import SwiftUI

enum NavigationGroup: String, CaseIterable {
    case core = "Core"
    case roadmap = "Modules"
    case system = "System"
}

enum NavigationSection: String, CaseIterable, Identifiable {
    case overview
    case dock
    case applications
    case appearance
    case widgets
    case windowIntelligence
    case smartLauncher
    case workspaces
    case themeStudio
    case automation
    case permissions
    case about

    var id: String { rawValue }

    var title: String {
        switch self {
        case .overview: return "Overview"
        case .dock: return "Dock"
        case .applications: return "Applications"
        case .appearance: return "Appearance"
        case .widgets: return "Widgets"
        case .windowIntelligence: return "Window Intelligence"
        case .smartLauncher: return "Smart Launcher"
        case .workspaces: return "Workspaces"
        case .themeStudio: return "Theme Studio"
        case .automation: return "Automation"
        case .permissions: return "Permissions"
        case .about: return "About PJ Dock Studio"
        }
    }

    var subtitle: String {
        switch self {
        case .overview: return "Live Dock status, active configuration, and quick controls."
        case .dock: return "Manage floating panel visibility, item density, and Apple Dock coexistence."
        case .applications: return "Browse, search, and launch installed macOS applications."
        case .appearance: return "Tune dimensions, Liquid Glass translucency, and color appearance in real time."
        case .widgets: return "Modular desktop telemetry and utility widgets."
        case .windowIntelligence: return "Live window inspection, previews, and switching."
        case .smartLauncher: return "Keyboard-first command palette and application launcher."
        case .workspaces: return "Role-based application sets, Dock layouts, and profiles."
        case .themeStudio: return "Built-in themes, custom JSON palettes, and theme previews."
        case .automation: return "Rule-based profile switching and workflow triggers."
        case .permissions: return "Transparent view of macOS privacy status and local storage."
        case .about: return "Version details, local-first philosophy, and system environment."
        }
    }

    var systemImage: String {
        switch self {
        case .overview: return "square.grid.2x2"
        case .dock: return "dock.rectangle"
        case .applications: return "square.stack.3d.up"
        case .appearance: return "slider.horizontal.3"
        case .widgets: return "rectangle.3.group"
        case .windowIntelligence: return "macwindow.on.rectangle"
        case .smartLauncher: return "command.square"
        case .workspaces: return "rectangles.group"
        case .themeStudio: return "paintpalette"
        case .automation: return "bolt.badge.clock"
        case .permissions: return "hand.raised"
        case .about: return "info.circle"
        }
    }

    var group: NavigationGroup {
        switch self {
        case .overview, .dock, .applications, .appearance:
            return .core
        case .widgets, .windowIntelligence, .smartLauncher, .workspaces, .themeStudio, .automation:
            return .roadmap
        case .permissions, .about:
            return .system
        }
    }

    var plannedPhaseTag: String? {
        switch self {
        case .themeStudio: return "P3"
        case .widgets, .windowIntelligence, .workspaces: return "P4"
        case .smartLauncher, .automation: return "P5"
        default: return nil
        }
    }

    static func sections(in group: NavigationGroup) -> [NavigationSection] {
        allCases.filter { $0.group == group }
    }
}

struct SidebarView: View {
    @Binding var selection: NavigationSection
    let discoveredAppCount: Int
    let isDockVisible: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            brandHeader
                .padding(.horizontal, 16)
                .padding(.top, 22)
                .padding(.bottom, 18)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(NavigationGroup.allCases, id: \.self) { group in
                        VStack(alignment: .leading, spacing: 3) {
                            Text(group.rawValue.uppercased())
                                .font(.system(size: 10, weight: .semibold))
                                .tracking(0.8)
                                .foregroundStyle(.tertiary)
                                .padding(.horizontal, 10)
                                .padding(.bottom, 4)

                            ForEach(NavigationSection.sections(in: group)) { section in
                                sidebarRow(for: section)
                            }
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 16)
            }

            Divider().opacity(0.45)

            footerStatus
                .padding(14)
        }
        .frame(width: 244)
        .background {
            VisualEffectView(
                material: .sidebar,
                blendingMode: .behindWindow,
                state: .followsWindowActiveState
            )
        }
    }

    private var brandHeader: some View {
        HStack(spacing: 11) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.accentColor.opacity(0.16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(Color.accentColor.opacity(0.32), lineWidth: 1)
                    )
                Image(systemName: "dock.rectangle")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Color.accentColor)
            }
            .frame(width: 34, height: 34)

            VStack(alignment: .leading, spacing: 1) {
                Text("PJ Dock Studio")
                    .font(.system(size: 14, weight: .semibold))
                Text("Native macOS · Free")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func sidebarRow(for section: NavigationSection) -> some View {
        let isSelected = selection == section
        return Button {
            selection = section
        } label: {
            HStack(spacing: 9) {
                Image(systemName: section.systemImage)
                    .font(.system(size: 13, weight: .medium))
                    .frame(width: 18)
                    .foregroundStyle(isSelected ? Color.accentColor : .secondary)

                Text(section.title)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                    .lineLimit(1)

                Spacer(minLength: 4)

                if section == .applications && discoveredAppCount > 0 {
                    Text("\(discoveredAppCount)")
                        .font(.system(size: 10.5, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.primary.opacity(0.07), in: Capsule())
                } else if let phaseTag = section.plannedPhaseTag {
                    Text(phaseTag)
                        .font(.system(size: 9.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(.tertiary)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1.5)
                        .background(Color.primary.opacity(0.05), in: Capsule())
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(isSelected ? Color.accentColor.opacity(0.16) : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(isSelected ? .primary : .secondary)
    }

    private var footerStatus: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(isDockVisible ? Color.green : Color.secondary.opacity(0.5))
                .frame(width: 7, height: 7)
            Text(isDockVisible ? "Floating Dock Active" : "Floating Dock Hidden")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
            Spacer()
            Text("v0.1")
                .font(.system(size: 10.5, design: .monospaced))
                .foregroundStyle(.tertiary)
        }
    }
}
