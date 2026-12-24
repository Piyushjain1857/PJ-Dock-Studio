import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        let shouldShowDock = UserDefaults.standard.object(forKey: "showDock") as? Bool ?? true
        if shouldShowDock { DockPanelController.shared.show() }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }
}
