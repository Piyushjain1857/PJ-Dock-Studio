import SwiftUI

struct DockPreviewCard: View {
    @Bindable var appState: AppState
    @Environment(\.colorScheme) private var systemColorScheme

    private var isDark: Bool {
        (appState.settings.appearanceMode.preferredColorScheme ?? systemColorScheme) == .dark
    }

    var body: some View {
        let resolved = appState.dockItems
        let settings = appState.settings
        let theme = appState.activeTheme
        let previewScale = 0.72
        let previewIconSize = settings.iconSize * previewScale
        let previewSpacing = settings.itemSpacing * previewScale
        let previewRadius = settings.cornerRadius * previewScale

        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Live Dock Preview", systemImage: "macwindow")
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                Text(settings.showDock ? "Showing on Screen" : "Hidden on Screen")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(settings.showDock ? .green : .secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(
                        (settings.showDock ? Color.green : Color.secondary).opacity(0.12),
                        in: Capsule()
                    )
            }

            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        isDark
                            ? Color(red: 0.08, green: 0.10, blue: 0.15)
                            : Color(red: 0.86, green: 0.90, blue: 0.96)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
                    )

                VStack {
                    Spacer()
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: previewSpacing) {
                            ForEach(resolved.primary) { app in
                                previewIcon(for: app, size: previewIconSize, theme: theme)
                            }
                            if !resolved.primary.isEmpty && !resolved.runningExtras.isEmpty {
                                Rectangle()
                                    .fill(Color.white.opacity(isDark ? 0.22 : 0.45))
                                    .frame(width: 1, height: max(18, previewIconSize * 0.6))
                            }
                            ForEach(resolved.runningExtras) { app in
                                previewIcon(for: app, size: previewIconSize, theme: theme)
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                    }
                    .background {
                        RoundedRectangle(cornerRadius: previewRadius, style: .continuous)
                            .fill(
                                (isDark ? theme.darkSurfaceTint.color : theme.lightSurfaceTint.color)
                                    .opacity(settings.dockOpacity)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: previewRadius, style: .continuous)
                                    .strokeBorder(
                                        (isDark ? theme.darkBorderColor.color : theme.lightBorderColor.color)
                                            .opacity(max(0.35, settings.dockOpacity)),
                                        lineWidth: 1
                                    )
                            )
                    }
                    .shadow(color: .black.opacity(isDark ? 0.35 : 0.14), radius: 12, y: 4)
                    .padding(.horizontal, 18)
                    .padding(.bottom, 14)
                }
            }
            .frame(height: 118)
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    private func previewIcon(for app: AppInfo, size: Double, theme: StudioTheme) -> some View {
        let isRunning = appState.catalog.isRunning(app)
        return Button {
            appState.launchApp(app)
        } label: {
            VStack(spacing: 3) {
                Image(nsImage: app.icon)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
                    .frame(width: size, height: size)
                if appState.settings.showRunningIndicators && isRunning {
                    Circle()
                        .fill(theme.indicatorColor.color)
                        .frame(width: 4, height: 4)
                } else {
                    Color.clear.frame(width: 4, height: 4)
                }
            }
        }
        .buttonStyle(.plain)
        .help("Click to launch \(app.name)")
    }
}
