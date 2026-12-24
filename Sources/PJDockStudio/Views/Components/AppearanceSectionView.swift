import SwiftUI

struct AppearanceSectionView: View {
    @Bindable var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            DockPreviewCard(appState: appState)

            HStack(alignment: .top, spacing: 16) {
                dimensionsCard
                themeAndModeCard
            }
        }
    }

    private var dimensionsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Dimensions & Glass", systemImage: "slider.horizontal.3")
                .font(.system(size: 13.5, weight: .semibold))

            sliderRow(
                title: "Icon Size",
                valueLabel: "\(Int(appState.settings.iconSize)) px",
                value: $appState.settings.iconSize,
                range: AppSettings.iconSizeRange,
                step: 2
            )

            sliderRow(
                title: "Icon Spacing",
                valueLabel: "\(Int(appState.settings.itemSpacing)) px",
                value: $appState.settings.itemSpacing,
                range: AppSettings.itemSpacingRange,
                step: 1
            )

            sliderRow(
                title: "Glass Opacity",
                valueLabel: "\(Int(round(appState.settings.dockOpacity * 100)))%",
                value: $appState.settings.dockOpacity,
                range: AppSettings.dockOpacityRange,
                step: 0.02
            )

            sliderRow(
                title: "Corner Radius",
                valueLabel: "\(Int(appState.settings.cornerRadius)) px",
                value: $appState.settings.cornerRadius,
                range: AppSettings.cornerRadiusRange,
                step: 1
            )

            Text("Every adjustment updates the floating Dock panel and saves locally.")
                .font(.system(size: 11.5))
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    private var themeAndModeCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Theme & Color Mode", systemImage: "paintpalette")
                .font(.system(size: 13.5, weight: .semibold))

            VStack(alignment: .leading, spacing: 6) {
                Text("Interface Mode")
                    .font(.system(size: 12.5, weight: .medium))

                Picker("Interface Mode", selection: $appState.settings.appearanceMode) {
                    ForEach(StudioAppearanceMode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
            }

            Divider().opacity(0.45)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(appState.activeTheme.name)
                        .font(.system(size: 13.5, weight: .semibold))
                    Spacer()
                    Text("Active")
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(Color.accentColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.accentColor.opacity(0.14), in: Capsule())
                }

                Text(appState.activeTheme.tagline)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 8) {
                    swatch(appState.activeTheme.darkSurfaceTint.color, label: "Dark Tint")
                    swatch(appState.activeTheme.lightSurfaceTint.color, label: "Light Tint")
                    swatch(appState.activeTheme.accentColor.color, label: "Accent")
                }
                .padding(.top, 4)
            }

            Spacer(minLength: 0)

            Button("Reset Appearance Defaults") {
                appState.resetToDefaults()
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    private func sliderRow(
        title: String,
        valueLabel: String,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        step: Double
    ) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(title)
                    .font(.system(size: 12.5, weight: .medium))
                Spacer()
                Text(valueLabel)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
            Slider(value: value, in: range, step: step)
        }
    }

    private func swatch(_ color: Color, label: String) -> some View {
        VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(color)
                .frame(width: 34, height: 22)
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.18), lineWidth: 0.75)
                )
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
        }
    }
}
