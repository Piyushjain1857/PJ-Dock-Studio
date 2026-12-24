import SwiftUI

struct DockBarView: View {
    @StateObject private var catalog = AppCatalog()
    @AppStorage("dockIconSize") private var iconSize = 48.0

    private let accent = Color(red: 0.48, green: 0.62, blue: 1.0)

    var body: some View {
        HStack(spacing: 12) {
            ForEach(Array(catalog.apps.prefix(9))) { app in
                Button {
                    catalog.launch(app)
                } label: {
                    Image(nsImage: app.icon)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: iconSize, height: iconSize)
                        .help(app.name)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Launch \(app.name)")
            }
            if catalog.apps.isEmpty {
                ProgressView().controlSize(.small)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(Capsule().strokeBorder(.white.opacity(0.22), lineWidth: 1))
        }
        .shadow(color: .black.opacity(0.18), radius: 22, y: 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.clear)
    }
}
