import SwiftUI

struct SettingsView: View {
    let section: NavigationSection
    @Bindable var appState: AppState
    let onNavigate: (NavigationSection) -> Void

    var body: some View {
        switch section {
        case .overview:
            OverviewSectionView(appState: appState, onNavigate: onNavigate)
        case .dock:
            DockSectionView(appState: appState)
        case .applications:
            ApplicationsSectionView(appState: appState)
        case .appearance:
            AppearanceSectionView(appState: appState)
        case .permissions:
            PermissionsSectionView()
        case .about:
            AboutSectionView(appState: appState)
        case .widgets, .windowIntelligence, .smartLauncher, .workspaces, .themeStudio, .automation:
            RoadmapSectionView(section: section)
        }
    }
}
