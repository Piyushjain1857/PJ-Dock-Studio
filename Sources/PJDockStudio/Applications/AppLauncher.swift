import AppKit
import Foundation
import Observation

@MainActor
@Observable
final class AppLauncher {
    var lastErrorMessage: String?
    var onAppLaunched: ((AppInfo) -> Void)?

    func launch(_ app: AppInfo) {
        lastErrorMessage = nil
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true

        NSWorkspace.shared.openApplication(at: app.url, configuration: configuration) { [weak self] _, error in
            Task { @MainActor in
                guard let self else { return }
                if let error {
                    self.lastErrorMessage = "Could not open \(app.name): \(error.localizedDescription)"
                    NSLog("PJ Dock Studio could not launch %@: %@", app.name, error.localizedDescription)
                } else {
                    self.onAppLaunched?(app)
                }
            }
        }
    }

    func revealInFinder(_ app: AppInfo) {
        NSWorkspace.shared.activateFileViewerSelecting([app.url])
    }

    func quit(_ app: AppInfo) {
        guard !app.isFinder else { return }
        let instances = NSRunningApplication.runningApplications(withBundleIdentifier: app.bundleIdentifier)
        for instance in instances {
            instance.terminate()
        }
    }
}
