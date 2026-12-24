import SwiftUI

struct DashboardView: View {
    @Bindable var appState: AppState
    @Environment(\.openWindow) private var openWindow
    @ViewState private var selectedSection: NavigationSection = .overview

    var body: some View {
        HStack(spacing: 0) {
            SidebarView(
                selection: $selectedSection,
                discoveredAppCount: appState.catalog.apps.count,
                isDockVisible: appState.settings.showDock
            )

            Divider().opacity(0.45)

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    sectionHeader
                    SettingsView(
                        section: selectedSection,
                        appState: appState,
                        onNavigate: { selectedSection = $0 }
                    )
                }
                .padding(.horizontal, 30)
                .padding(.vertical, 28)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Color(nsColor: .windowBackgroundColor))
        }
        .onAppear {
            appState.openDashboardHandler = {
                openWindow(id: "dashboard")
            }
        }
    }

    private var sectionHeader: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(selectedSection.title)
                .font(.system(size: 28, weight: .bold, design: .rounded))
            Text(selectedSection.subtitle)
                .font(.system(size: 13.5))
                .foregroundStyle(.secondary)
        }
    }
}
