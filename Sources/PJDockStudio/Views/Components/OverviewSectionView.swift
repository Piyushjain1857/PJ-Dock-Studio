import SwiftUI

struct OverviewSectionView: View {
    @Bindable var appState: AppState
    let onNavigate: (NavigationSection) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            DockPreviewCard(appState: appState)

            HStack(spacing: 12) {
                StatusMetricCard(
                    title: "Active Theme",
                    value: appState.activeTheme.name,
                    detail: "\(appState.settings.appearanceMode.title) appearance",
                    symbol: "paintpalette.fill",
                    tint: .indigo
                )
                StatusMetricCard(
                    title: "Discovered Apps",
                    value: appState.catalog.isScanning && appState.catalog.apps.isEmpty ? "…" : "\(appState.catalog.apps.count)",
                    detail: "\(appState.runningAppCount) running now",
                    symbol: "square.stack.3d.up.fill",
                    tint: .blue
                )
                StatusMetricCard(
                    title: "Active Widgets",
                    value: "0",
                    detail: "Planned for Phase 4",
                    symbol: "rectangle.3.group.fill",
                    tint: .teal
                )
                StatusMetricCard(
                    title: "Dock Engine",
                    value: appState.settings.showDock ? "Active" : "Hidden",
                    detail: "\(appState.dockItems.totalCount) icons displayed",
                    symbol: appState.settings.showDock ? "checkmark.circle.fill" : "pause.circle.fill",
                    tint: appState.settings.showDock ? .green : .orange
                )
            }

            HStack(alignment: .top, spacing: 16) {
                quickSettingsCard
                configurationSummaryCard
            }
        }
    }

    private var quickSettingsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Quick Settings", systemImage: "bolt.horizontal.circle")
                    .font(.system(size: 13.5, weight: .semibold))
                Spacer()
                Button("Open Dock Controls") {
                    onNavigate(.dock)
                }
                .buttonStyle(.link)
                .font(.system(size: 12))
            }

            Toggle("Show floating Dock", isOn: $appState.settings.showDock)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Icon size")
                    Spacer()
                    Text("\(Int(appState.settings.iconSize)) px")
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                .font(.system(size: 12.5))

                Slider(
                    value: $appState.settings.iconSize,
                    in: AppSettings.iconSizeRange,
                    step: 2
                )
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Glass opacity")
                    Spacer()
                    Text("\(Int(round(appState.settings.dockOpacity * 100)))%")
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                .font(.system(size: 12.5))

                Slider(
                    value: $appState.settings.dockOpacity,
                    in: AppSettings.dockOpacityRange,
                    step: 0.02
                )
            }

            HStack(spacing: 10) {
                Button("Re-center Dock") {
                    appState.dockEngine.recenter()
                }
                Button("Reset Defaults") {
                    appState.resetToDefaults()
                }
            }
            .padding(.top, 2)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    private var configurationSummaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Current Configuration", systemImage: "doc.text.magnifyingglass")
                    .font(.system(size: 13.5, weight: .semibold))
                Spacer()
                Button("Browse Apps") {
                    onNavigate(.applications)
                }
                .buttonStyle(.link)
                .font(.system(size: 12))
            }

            summaryRow("Icon Dimensions", value: "\(Int(appState.settings.iconSize)) px · \(Int(appState.settings.itemSpacing)) px spacing")
            summaryRow("Corner Radius", value: "\(Int(appState.settings.cornerRadius)) px")
            summaryRow("Max Dock Items", value: "\(appState.settings.maxDockItems) apps")
            summaryRow("Running Indicators", value: appState.settings.showRunningIndicators ? "Enabled" : "Disabled")
            summaryRow("Hover Labels", value: appState.settings.showTooltips ? "Enabled" : "Disabled")
            summaryRow("Local Storage", value: appState.lastPersistenceError == nil ? "Synced JSON" : "Write Error")
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    private func summaryRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 12.5))
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.system(size: 12.5, weight: .medium))
                .monospacedDigit()
        }
    }
}
