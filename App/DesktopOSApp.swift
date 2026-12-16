import SwiftUI

@main
struct DesktopOSApp: App {
    @StateObject private var desktop = DesktopModel()

    var body: some Scene {
        WindowGroup {
            DesktopRootView()
                .environmentObject(desktop)
                .preferredColorScheme(desktop.settings.appearance.colorScheme)
        }
    }
}
