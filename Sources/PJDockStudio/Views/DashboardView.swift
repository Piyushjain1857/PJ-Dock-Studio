import SwiftUI

struct DashboardView: View {
    @AppStorage("dockIconSize") private var iconSize = 48.0
    @AppStorage("showDock") private var showDock = true
    @State private var selectedSection = "Overview"

    private let sections = ["Overview", "Appearance", "Applications", "About"]

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    if selectedSection == "Overview" { overview }
                    else if selectedSection == "Appearance" { appearance }
                    else if selectedSection == "Applications" { applications }
                    else { about }
                }
                .padding(32)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .preferredColorScheme(.dark)
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "dock.rectangle")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.blue)
                VStack(alignment: .leading, spacing: 2) {
                    Text("PJ Dock Studio").font(.headline)
                    Text("DESKTOP EXPERIENCE").font(.system(size: 9, weight: .bold)).foregroundStyle(.secondary)
                }
            }
            .padding(.bottom, 28)

            ForEach(sections, id: \.self) { section in
                Button {
                    selectedSection = section
                } label: {
                    Label(section, systemImage: icon(for: section))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 9)
                        .padding(.horizontal, 10)
                        .background(selectedSection == section ? Color.accentColor.opacity(0.18) : .clear, in: RoundedRectangle(cornerRadius: 8))
                        .foregroundStyle(selectedSection == section ? .primary : .secondary)
                }
                .buttonStyle(.plain)
            }
            Spacer()
            Text("PHASE 1 · FOUNDATION")
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(.tertiary)
        }
        .padding(20)
        .frame(width: 220)
        .background(Color(nsColor: .underPageBackgroundColor))
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(selectedSection).font(.system(size: 30, weight: .bold, design: .rounded))
            Text("Your Mac. Your workspace. Your rules.").foregroundStyle(.secondary)
        }
    }

    private var overview: some View {
        VStack(alignment: .leading, spacing: 18) {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 20)
                    .fill(LinearGradient(colors: [Color(red: 0.12, green: 0.20, blue: 0.38), Color(red: 0.20, green: 0.28, blue: 0.48)], startPoint: .topLeading, endPoint: .bottomTrailing))
                VStack(alignment: .leading, spacing: 8) {
                    Text("WELCOME TO PJ DOCK STUDIO")
                        .font(.system(size: 10, weight: .bold)).tracking(1.5).foregroundStyle(.white.opacity(0.7))
                    Text("A better Dock\nstarts here.")
                        .font(.system(size: 32, weight: .bold, design: .rounded)).foregroundStyle(.white)
                    Text("Phase 1 is live: your first floating Dock is running.")
                        .foregroundStyle(.white.opacity(0.75))
                }
                .padding(26)
            }
            .frame(height: 190)

            HStack(spacing: 12) {
                statusCard(title: "Dock engine", value: "Running", symbol: "checkmark.circle.fill", color: .green)
                statusCard(title: "App discovery", value: "Enabled", symbol: "app.badge.checkmark", color: .blue)
                statusCard(title: "Build phase", value: "01 / 05", symbol: "hammer.fill", color: .orange)
            }

            GroupBox("Quick settings") {
                VStack(alignment: .leading, spacing: 14) {
                    Toggle("Show floating Dock", isOn: $showDock)
                        .onChange(of: showDock) { _, visible in
                            if visible { DockPanelController.shared.show() }
                            else { DockPanelController.shared.hide() }
                        }
                    HStack {
                        Text("Icon size")
                        Slider(value: $iconSize, in: 36...64, step: 2)
                        Text("\(Int(iconSize)) px").monospacedDigit().foregroundStyle(.secondary).frame(width: 55)
                    }
                }
                .padding(.vertical, 6)
            }
        }
    }

    private var appearance: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Customize the first Dock build.").foregroundStyle(.secondary)
            GroupBox("Dock dimensions") {
                VStack(alignment: .leading, spacing: 14) {
                    HStack { Text("Icon size"); Spacer(); Text("\(Int(iconSize)) px").foregroundStyle(.secondary) }
                    Slider(value: $iconSize, in: 36...64, step: 2)
                    Text("The live Dock updates as you move the slider.").font(.caption).foregroundStyle(.secondary)
                }.padding(.vertical, 6)
            }
            GroupBox("Coming next") {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Theme presets", systemImage: "paintpalette")
                    Label("Dock position and spacing", systemImage: "arrow.left.and.right")
                    Label("Magnification and hover animation", systemImage: "sparkles")
                }.frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 6)
            }
        }
    }

    private var applications: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("The first build discovers apps in /Applications, /System/Applications and ~/Applications.")
                .foregroundStyle(.secondary)
            Label("Click an icon in the floating Dock to launch that application.", systemImage: "cursorarrow.click")
            Label("Pinned apps, drag-and-drop and running-app indicators arrive in Phase 2.", systemImage: "pin")
        }
    }

    private var about: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("PJ Dock Studio").font(.title2.bold())
            Text("A free, native macOS desktop customization project by PJ Studio.")
            Text("Built with SwiftUI, AppKit and native macOS frameworks.").foregroundStyle(.secondary)
            Text("Version 0.1.0 · Phase 1 Foundation").font(.caption).foregroundStyle(.secondary)
        }
    }

    private func statusCard(title: String, value: String, symbol: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: symbol).foregroundStyle(color).font(.title3)
            Text(value).font(.title3.bold())
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
    }

    private func icon(for section: String) -> String {
        switch section {
        case "Overview": return "square.grid.2x2"
        case "Appearance": return "paintbrush"
        case "Applications": return "app.dashed"
        default: return "info.circle"
        }
    }
}
