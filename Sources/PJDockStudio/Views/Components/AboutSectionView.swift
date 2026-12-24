import AppKit
import SwiftUI

struct AboutSectionView: View {
    @Bindable var appState: AppState

    private var memoryGB: String {
        let bytes = ProcessInfo.processInfo.physicalMemory
        let gb = Double(bytes) / 1_073_741_824.0
        return String(format: "%.0f GB", gb)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color.accentColor.opacity(0.16))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .strokeBorder(Color.accentColor.opacity(0.32), lineWidth: 1)
                            )
                        Image(systemName: "dock.rectangle")
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundStyle(Color.accentColor)
                    }
                    .frame(width: 56, height: 56)

                    VStack(alignment: .leading, spacing: 3) {
                        Text("PJ Dock Studio")
                            .font(.system(size: 20, weight: .bold))
                        Text("Version 0.1.0 · Phase 1 Foundation · By PJ Studio")
                            .font(.system(size: 12.5))
                            .foregroundStyle(.secondary)
                    }
                }

                Text("A free, privacy-first, native macOS Dock and productivity environment built with Swift 6, SwiftUI, and AppKit. Zero subscriptions, zero telemetry, and zero system file modifications.")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
            )

            VStack(alignment: .leading, spacing: 12) {
                Text("Environment & Local Storage")
                    .font(.system(size: 13.5, weight: .semibold))

                infoRow("macOS Version", value: ProcessInfo.processInfo.operatingSystemVersionString)
                infoRow("Unified Memory", value: memoryGB)
                infoRow("Active Settings File", value: appState.persistence.settingsFileURL.path)

                Button("Reveal Settings Folder in Finder") {
                    revealSettingsFolder()
                }
                .padding(.top, 4)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
            )
        }
    }

    private func infoRow(_ label: String, value: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(label)
                .font(.system(size: 12.5))
                .foregroundStyle(.secondary)
                .frame(width: 140, alignment: .leading)
            Text(value)
                .font(.system(size: 12.5, design: .monospaced))
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func revealSettingsFolder() {
        let directory = appState.persistence.storageDirectoryURL
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        if FileManager.default.fileExists(atPath: appState.persistence.settingsFileURL.path) {
            NSWorkspace.shared.activateFileViewerSelecting([appState.persistence.settingsFileURL])
        } else {
            NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: directory.path)
        }
    }
}
