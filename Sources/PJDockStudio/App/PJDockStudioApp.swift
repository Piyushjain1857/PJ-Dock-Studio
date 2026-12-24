import AppKit
import SwiftUI

@main
struct PJDockStudioApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @Bindable private var appState = AppState.shared

    var body: some Scene {
        Window("PJ Dock Studio", id: "dashboard") {
            DashboardView(appState: appState)
                .frame(minWidth: 900, minHeight: 620)
                .preferredColorScheme(appState.settings.appearanceMode.preferredColorScheme)
        }
        .defaultSize(width: 1080, height: 720)
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .appSettings) {
                Button("Show Settings Dashboard") {
                    appDelegate.openDashboard()
                }
                .keyboardShortcut(",", modifiers: .command)
            }
            CommandMenu("Dock") {
                Button(appState.settings.showDock ? "Hide Floating Dock" : "Show Floating Dock") {
                    appState.settings.showDock.toggle()
                }
                .keyboardShortcut("d", modifiers: [.command, .shift])

                Button("Re-center Floating Dock") {
                    appState.dockEngine.recenter()
                }

                Divider()

                Button("Refresh Installed Applications") {
                    appState.refreshApplications()
                }
                .keyboardShortcut("r", modifiers: .command)
            }
        }
    }
}
