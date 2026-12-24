import SwiftUI

@main
struct PJDockStudioApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup("PJ Dock Studio") {
            DashboardView()
                .frame(minWidth: 820, minHeight: 560)
        }
        .defaultSize(width: 1040, height: 700)
        .windowResizability(.contentSize)
    }
}
