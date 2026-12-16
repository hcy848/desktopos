import SwiftUI
import UIKit

@MainActor
final class DesktopModel: ObservableObject {
    @Published var windows: [DesktopWindow] = []
    @Published var activeWindowID: UUID?
    @Published var showLauncher = false
    @Published var showSettings = false
    @Published var showMissionControl = false
    @Published var showWidgets = false
    @Published var settings = DesktopSettings.load()
    @Published var externalApps = ExternalApp.loadAll()
    @Published var externalLaunchMessage: String?
    @Published var spaces: [DesktopSpace] = DesktopSpace.load()
    @Published var activeSpaceID: UUID = UUID()

    init() { activeSpaceID = spaces.first?.id ?? activeSpaceID }
    var activeWindow: DesktopWindow? { windows.first { $0.id == activeWindowID } }
    var visibleWindows: [DesktopWindow] { windows.filter { !$0.isMinimized && $0.isVisible && $0.spaceID == activeSpaceID } }

    func open(_ app: BuiltInApp) {
        if let existing = windows.first(where: { $0.appID == app.id && !$0.isMinimized && $0.spaceID == activeSpaceID }) { focus(existing.id); return }
        let size = CGSize(width: min(820, max(360, UIScreen.main.bounds.width * 0.76)), height: min(620, max(300, UIScreen.main.bounds.height * 0.70)))
        let offset = CGFloat(windows.count % 6) * 22
        let window = DesktopWindow(appID: app.id, title: app.title, position: CGPoint(x: 70 + offset, y: 58 + offset), size: size, spaceID: activeSpaceID)
        windows.append(window); focus(window.id)
    }

    func focus(_ id: UUID) {
        guard let index = windows.firstIndex(where: { $0.id == id }) else { return }
        windows[index].isMinimized = false; windows[index].isVisible = true
        activeSpaceID = windows[index].spaceID
        activeWindowID = id
        windows[index].zIndex = (windows.map(\.zIndex).max() ?? 0) + 1
    }
    func close(_ id: UUID) {
        windows.removeAll { $0.id == id }
        if activeWindowID == id { activateTopWindow() }
    }
    func minimize(_ id: UUID) {
        guard let index = windows.firstIndex(where: { $0.id == id }) else { return }
        windows[index].isMinimized = true
        if activeWindowID == id { activateTopWindow() }
    }
    func restore(_ id: UUID) { focus(id) }
    func toggleMaximize(_ id: UUID, bounds: CGSize? = nil) {
        guard let index = windows.firstIndex(where: { $0.id == id }) else { return }
        if windows[index].isMaximized {
            windows[index].position = windows[index].restorePosition
            windows[index].size = windows[index].restoreSize
            windows[index].isMaximized = false
        } else {
            windows[index].restorePosition = windows[index].position
            windows[index].restoreSize = windows[index].size
            if let bounds {
                windows[index].position = CGPoint(x: 8, y: 8)
                windows[index].size = CGSize(width: max(320, bounds.width - 16), height: max(260, bounds.height - 16))
            }
            windows[index].isMaximized = true
        }
        focus(id)
    }
    func update(_ window: DesktopWindow) { guard let i = windows.firstIndex(where: { $0.id == window.id }) else { return }; windows[i] = window }
    func activateTopWindow() { activeWindowID = windows.filter { !$0.isMinimized && $0.spaceID == activeSpaceID }.max { $0.zIndex < $1.zIndex }?.id }
    func switchSpace(_ space: DesktopSpace) { activeSpaceID = space.id; activateTopWindow() }
    func addSpace() { let s = DesktopSpace(name: "Desktop \(spaces.count + 1)"); spaces.append(s); DesktopSpace.save(spaces); switchSpace(s) }
    func renameSpace(_ id: UUID, name: String) { guard let i = spaces.firstIndex(where: { $0.id == id }) else { return }; spaces[i].name = name; DesktopSpace.save(spaces) }
    func removeSpace(_ id: UUID) {
        guard spaces.count > 1, let fallback = spaces.first(where: { $0.id != id }) else { return }
        windows.indices.filter { windows[$0].spaceID == id }.forEach { windows[$0].spaceID = fallback.id }
        spaces.removeAll { $0.id == id }; DesktopSpace.save(spaces); switchSpace(fallback)
    }
    func addExternalApp(name: String, scheme: String, symbol: String = "app.fill") {
        let app = ExternalApp(name: name, scheme: scheme, symbol: symbol)
        externalApps.append(app); ExternalApp.saveAll(externalApps)
    }
    func removeExternalApp(_ id: UUID) { externalApps.removeAll { $0.id == id }; ExternalApp.saveAll(externalApps) }
    func launchExternalApp(_ app: ExternalApp) {
        ExternalAppLauncher.open(app) { [weak self] success in
            if !success { self?.externalLaunchMessage = "无法打开「\(app.name)」。请检查它是否支持这个 URL Scheme 或 Universal Link。" }
        }
    }
    func saveSettings() { settings.save() }
}

extension DesktopSpace {
    static func load() -> [DesktopSpace] {
        if let data = UserDefaults.standard.data(forKey: "desktopSpaces"), let value = try? JSONDecoder().decode([DesktopSpace].self, from: data), !value.isEmpty { return value }
        let defaults = [DesktopSpace(name: "Desktop 1"), DesktopSpace(name: "Study"), DesktopSpace(name: "Work")]
        save(defaults); return defaults
    }
    static func save(_ spaces: [DesktopSpace]) { if let data = try? JSONEncoder().encode(spaces) { UserDefaults.standard.set(data, forKey: "desktopSpaces") } }
}
