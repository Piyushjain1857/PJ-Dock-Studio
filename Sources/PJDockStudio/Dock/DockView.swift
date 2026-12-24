import SwiftUI

struct DockView: View {
    @Bindable var appState: AppState
    @Environment(\.colorScheme) private var systemColorScheme

    private var effectiveColorScheme: ColorScheme {
        appState.settings.appearanceMode.preferredColorScheme ?? systemColorScheme
    }

    private var isDark: Bool {
        effectiveColorScheme == .dark
    }

    private var theme: StudioTheme {
        appState.themeManager.activeTheme
    }

    var body: some View {
        let resolved = appState.dockItems
        let settings = appState.settings
        let radius = settings.cornerRadius

        ZStack(alignment: .bottom) {
            HStack(spacing: settings.itemSpacing) {
                ForEach(resolved.primary) { app in
                    itemView(for: app)
                }

                if !resolved.primary.isEmpty && !resolved.runningExtras.isEmpty {
                    Rectangle()
                        .fill(Color.white.opacity(isDark ? 0.20 : 0.42))
                        .frame(width: DockLayoutMetrics.dividerWidth, height: max(22, settings.iconSize * 0.62))
                        .padding(.vertical, 4)
                }

                ForEach(resolved.runningExtras) { app in
                    itemView(for: app)
                }

                if resolved.isEmpty {
                    ProgressView()
                        .controlSize(.small)
                        .frame(width: 44, height: settings.iconSize)
                }
            }
            .padding(.horizontal, DockLayoutMetrics.horizontalDockPadding)
            .padding(.top, DockLayoutMetrics.verticalDockPadding)
            .padding(.bottom, DockLayoutMetrics.verticalDockPadding - 2)
            .background {
                ZStack {
                    VisualEffectView(
                        material: .hudWindow,
                        blendingMode: .behindWindow,
                        state: .active
                    )
                    .opacity(settings.dockOpacity)

                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(
                            (isDark ? theme.darkSurfaceTint.color : theme.lightSurfaceTint.color)
                                .opacity(settings.dockOpacity)
                        )
                }
                .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(
                            (isDark ? theme.darkBorderColor.color : theme.lightBorderColor.color)
                                .opacity(max(0.35, settings.dockOpacity)),
                            lineWidth: 1
                        )
                }
                .shadow(color: .black.opacity(isDark ? 0.36 : 0.16), radius: 16, y: 6)
            }
            .padding(.top, DockLayoutMetrics.panelTopInset)
            .padding(.bottom, DockLayoutMetrics.panelBottomInset)
            .padding(.horizontal, DockLayoutMetrics.panelHorizontalInset)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .background(Color.clear)
        .preferredColorScheme(appState.settings.appearanceMode.preferredColorScheme)
        .animation(DockAnimation.layoutSpring, value: resolved.totalCount)
        .animation(DockAnimation.layoutSpring, value: settings.iconSize)
        .animation(DockAnimation.layoutSpring, value: settings.itemSpacing)
    }

    private func itemView(for app: AppInfo) -> some View {
        DockItemView(
            app: app,
            iconSize: appState.settings.iconSize,
            isRunning: appState.catalog.isRunning(app),
            isFrontmost: appState.catalog.isFrontmost(app),
            showRunningIndicator: appState.settings.showRunningIndicators,
            showTooltip: appState.settings.showTooltips,
            accentColor: theme.accentColor.color,
            indicatorColor: theme.indicatorColor.color,
            isDarkAppearance: isDark,
            onLaunch: { appState.launchApp(app) },
            onRevealInFinder: { appState.launcher.revealInFinder(app) },
            onQuit: { appState.launcher.quit(app) }
        )
    }
}
