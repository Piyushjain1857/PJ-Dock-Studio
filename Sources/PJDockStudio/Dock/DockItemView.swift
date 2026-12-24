import SwiftUI

struct DockItemView: View {
    let app: AppInfo
    let iconSize: Double
    let isRunning: Bool
    let isFrontmost: Bool
    let showRunningIndicator: Bool
    let showTooltip: Bool
    let accentColor: Color
    let indicatorColor: Color
    let isDarkAppearance: Bool
    let onLaunch: () -> Void
    let onRevealInFinder: () -> Void
    let onQuit: () -> Void

    @ViewState private var isHovered = false
    @ViewState private var launchBounce = false

    var body: some View {
        Button {
            triggerLaunch()
        } label: {
            VStack(spacing: 4) {
                Image(nsImage: app.icon)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
                    .frame(width: iconSize, height: iconSize)
                    .scaleEffect(launchBounce ? 0.90 : (isHovered ? 1.09 : 1.0))
                    .offset(y: launchBounce ? -8 : (isHovered ? -5 : 0))
                    .shadow(
                        color: .black.opacity(isHovered ? 0.28 : 0.14),
                        radius: isHovered ? 10 : 4,
                        y: isHovered ? 6 : 2
                    )

                runningIndicator
            }
            .frame(width: iconSize, height: iconSize + DockLayoutMetrics.indicatorFootprint)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .top) {
            if showTooltip && isHovered {
                tooltipPill
                    .offset(y: -34)
                    .transition(.opacity.combined(with: .offset(y: 4)))
                    .allowsHitTesting(false)
            }
        }
        .onHover { hovering in
            withAnimation(DockAnimation.hoverSpring) {
                isHovered = hovering
            }
        }
        .contextMenu {
            Button(isRunning ? "Activate \(app.name)" : "Open \(app.name)") {
                triggerLaunch()
            }
            Button("Show in Finder") {
                onRevealInFinder()
            }
            if isRunning && !app.isFinder {
                Divider()
                Button("Quit \(app.name)") {
                    onQuit()
                }
            }
        }
        .accessibilityLabel("Launch \(app.name)")
    }

    @ViewBuilder
    private var runningIndicator: some View {
        if showRunningIndicator && isRunning {
            Capsule()
                .fill(isFrontmost ? accentColor : indicatorColor)
                .frame(width: isFrontmost ? 12 : 5, height: 4)
                .shadow(color: (isFrontmost ? accentColor : indicatorColor).opacity(0.55), radius: 3)
        } else {
            Color.clear.frame(width: 5, height: 4)
        }
    }

    private var tooltipPill: some View {
        Text(app.name)
            .font(.system(size: 11.5, weight: .medium))
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(isDarkAppearance ? Color.white : Color.primary)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background {
                Capsule()
                    .fill(isDarkAppearance ? Color(red: 0.11, green: 0.13, blue: 0.18).opacity(0.92) : Color.white.opacity(0.92))
                    .overlay(
                        Capsule()
                            .strokeBorder(Color.white.opacity(isDarkAppearance ? 0.18 : 0.7), lineWidth: 0.75)
                    )
            }
            .shadow(color: .black.opacity(0.22), radius: 8, y: 3)
    }

    private func triggerLaunch() {
        withAnimation(DockAnimation.launchBounceSpring) {
            launchBounce = true
        }
        onLaunch()
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(180))
            withAnimation(DockAnimation.hoverSpring) {
                launchBounce = false
            }
        }
    }
}
