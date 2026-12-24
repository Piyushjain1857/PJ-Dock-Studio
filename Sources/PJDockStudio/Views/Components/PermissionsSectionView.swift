import ApplicationServices
import CoreGraphics
import SwiftUI

struct PermissionsSectionView: View {
    @ViewState private var accessibilityGranted = AXIsProcessTrusted()
    @ViewState private var screenRecordingGranted = CGPreflightScreenCaptureAccess()

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Phase 1 requires zero elevated permissions. macOS privacy permissions will only be requested later when optional Window Intelligence features are activated.")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
                Button {
                    refreshStatus()
                } label: {
                    Label("Refresh Status", systemImage: "arrow.clockwise")
                }
            }

            permissionCard(
                title: "Application Discovery",
                status: "Standard Read Access",
                isGranted: true,
                detail: "Reads bundle metadata and icons from /Applications, /System/Applications, ~/Applications, and CoreServices Finder locally on device."
            )

            permissionCard(
                title: "Accessibility",
                status: accessibilityGranted ? "Granted" : "Not Requested (Phase 4)",
                isGranted: accessibilityGranted,
                detail: "Used in Phase 4 Window Intelligence to focus, minimize, and restore windows only when explicitly authorized by the user."
            )

            permissionCard(
                title: "Screen Recording",
                status: screenRecordingGranted ? "Granted" : "Not Requested (Phase 4)",
                isGranted: screenRecordingGranted,
                detail: "Used in Phase 4 Window Intelligence with ScreenCaptureKit for live window previews. Never captured silently or uploaded."
            )
        }
        .onAppear {
            refreshStatus()
        }
    }

    private func refreshStatus() {
        accessibilityGranted = AXIsProcessTrusted()
        screenRecordingGranted = CGPreflightScreenCaptureAccess()
    }

    private func permissionCard(
        title: String,
        status: String,
        isGranted: Bool,
        detail: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                Spacer()
                Text(status)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(isGranted ? .green : .secondary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3)
                    .background(
                        (isGranted ? Color.green : Color.secondary).opacity(0.12),
                        in: Capsule()
                    )
            }

            Text(detail)
                .font(.system(size: 12.5))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }
}
