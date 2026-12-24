import SwiftUI

struct DockSectionView: View {
    @Bindable var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            DockPreviewCard(appState: appState)

            settingsCard(title: "Floating Panel Behavior", symbol: "dock.rectangle") {
                Toggle("Show floating Dock", isOn: $appState.settings.showDock)
                Toggle("Include currently running apps in Dock", isOn: $appState.settings.includeRunningAppsInDock)
                Toggle("Show running application indicator dots", isOn: $appState.settings.showRunningIndicators)
                Toggle("Show app name badge on hover", isOn: $appState.settings.showTooltips)

                Divider().opacity(0.4)

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Maximum Dock items")
                            .font(.system(size: 13))
                        Text("Caps total curated and running icons displayed on the floating Dock.")
                            .font(.system(size: 11.5))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Stepper(
                        "\(appState.settings.maxDockItems)",
                        value: $appState.settings.maxDockItems,
                        in: AppSettings.maxDockItemsRange
                    )
                    .monospacedDigit()
                }

                HStack(spacing: 10) {
                    Button("Re-center Floating Dock") {
                        appState.dockEngine.recenter()
                    }
                    .disabled(!appState.settings.showDock)
                }
            }

            settingsCard(title: "Apple System Dock Coexistence", symbol: "checkmark.shield") {
                Text("PJ Dock Studio renders an independent AppKit floating panel (`NSPanel`) above standard windows without touching protected macOS system files, disabling System Integrity Protection, or relying on private APIs.")
                    .font(.system(size: 12.5))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Apple's built-in Dock remains untouched and immediately recoverable via System Settings → Desktop & Dock.")
                    .font(.system(size: 12.5))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func settingsCard<Content: View>(
        title: String,
        symbol: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: symbol)
                .font(.system(size: 13.5, weight: .semibold))
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }
}
