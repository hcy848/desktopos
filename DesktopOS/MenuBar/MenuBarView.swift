import SwiftUI
import UIKit

struct MenuBarView: View {
    @EnvironmentObject private var model: DesktopModel
    @Binding var showAddApp: Bool
    @State private var now = Date()
    @State private var batteryLevel = UIDevice.current.batteryLevel
    private let clock = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    var body: some View {
        HStack(spacing: 15) {
            Menu {
                Button("About Desktop OS") {}
                Button("Applications") { model.showLauncher = true }
                Button("System Settings") { model.showSettings = true }
                Divider()
                Button("Restart Desktop") { model.windows.removeAll(); model.open(.finder) }
            } label: { Image(systemName: "apple.logo").font(.system(size: 16, weight: .semibold)) }
            Text(model.activeWindow?.title ?? "Desktop").fontWeight(.semibold).lineLimit(1)
            Menu("File") { Button("New Finder Window") { model.open(.finder) }; Button("Add External App…") { showAddApp = true }; Button("New Desktop Folder") { createFolder() } }
            Menu("Edit") { Button("Settings…") { model.showSettings = true }.keyboardShortcut(",", modifiers: .command); Button("Show Widgets") { model.showWidgets.toggle() } }
            Menu("Window") { Button("Mission Control") { model.showMissionControl = true }; Button("Minimize") { if let id = model.activeWindowID { model.minimize(id) } }.keyboardShortcut("m", modifiers: .command); Button("Close") { if let id = model.activeWindowID { model.close(id) } }.keyboardShortcut("w", modifiers: .command) }
            Menu("Spaces") {
                ForEach(model.spaces) { space in Button(space.name) { model.switchSpace(space) } }
                Divider(); Button("Add Desktop") { model.addSpace() }; Button("Manage Desktops…") { model.showMissionControl = true }
            }
            Spacer(minLength: 5)
            Button { model.showWidgets.toggle() } label: { Image(systemName: "rectangle.grid.1x2") }.buttonStyle(.plain).help("Widgets")
            Image(systemName: "wifi")
            Image(systemName: batterySymbol).help(batteryLevel >= 0 ? "Battery \(Int(batteryLevel * 100))%" : "Battery")
            Button { model.showSettings = true } label: { Image(systemName: "slider.horizontal.3") }.buttonStyle(.plain)
            Text(now.formatted(date: .abbreviated, time: .shortened)).monospacedDigit().lineLimit(1)
        }
        .font(.system(size: 12)).foregroundStyle(.white).padding(.horizontal, 14).frame(height: 34).background(.ultraThinMaterial)
        .onAppear { UIDevice.current.isBatteryMonitoringEnabled = true; batteryLevel = UIDevice.current.batteryLevel }
        .onReceive(clock) { now = $0; batteryLevel = UIDevice.current.batteryLevel }
    }
    private var batterySymbol: String { batteryLevel < 0 ? "battery.100" : (batteryLevel < 0.2 ? "battery.25" : batteryLevel < 0.5 ? "battery.50" : batteryLevel < 0.8 ? "battery.75" : "battery.100") }
    private func createFolder() { let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("New Folder", isDirectory: true); try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true); model.open(.finder) }
}
