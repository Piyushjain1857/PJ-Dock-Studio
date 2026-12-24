import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var statusItem: NSStatusItem?
    private var toggleDockMenuItem: NSMenuItem?

    func applicationWillFinishLaunching(_ notification: Notification) {
        // Ensure unbundled `swift run` launches behave as a standard macOS GUI app.
        NSApp.setActivationPolicy(.regular)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        AppState.shared.start()
        configureStatusItem()
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            openDashboard()
        }
        return true
    }

    @objc func openDashboard() {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        if let dashboardWindow = NSApp.windows.first(where: { $0.title == "PJ Dock Studio" || $0.identifier?.rawValue == "dashboard" }) {
            dashboardWindow.makeKeyAndOrderFront(nil)
        } else {
            AppState.shared.openDashboardHandler?()
        }
    }

    @objc private func toggleFloatingDock() {
        AppState.shared.settings.showDock.toggle()
    }

    @objc private func recenterDock() {
        AppState.shared.dockEngine.recenter()
    }

    @objc private func quitApplication() {
        NSApp.terminate(nil)
    }

    func menuWillOpen(_ menu: NSMenu) {
        let isShown = AppState.shared.settings.showDock
        toggleDockMenuItem?.title = isShown ? "Hide Floating Dock" : "Show Floating Dock"
    }

    private func configureStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = item.button {
            let image = NSImage(systemSymbolName: "dock.rectangle", accessibilityDescription: "PJ Dock Studio")
            image?.isTemplate = true
            button.image = image
            button.toolTip = "PJ Dock Studio"
        }

        let menu = NSMenu()
        menu.delegate = self

        let openItem = NSMenuItem(title: "Open PJ Dock Studio", action: #selector(openDashboard), keyEquivalent: "")
        openItem.target = self
        menu.addItem(openItem)

        let toggleItem = NSMenuItem(title: "Hide Floating Dock", action: #selector(toggleFloatingDock), keyEquivalent: "")
        toggleItem.target = self
        self.toggleDockMenuItem = toggleItem
        menu.addItem(toggleItem)

        let recenterItem = NSMenuItem(title: "Re-center Floating Dock", action: #selector(recenterDock), keyEquivalent: "")
        recenterItem.target = self
        menu.addItem(recenterItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "Quit PJ Dock Studio", action: #selector(quitApplication), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        item.menu = menu
        self.statusItem = item
    }
}
