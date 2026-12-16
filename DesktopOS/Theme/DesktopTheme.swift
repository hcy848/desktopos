import SwiftUI

enum DesktopTheme {
    static let accent = Color(red: 0.40, green: 0.68, blue: 1.0)
    static let glass = Color.white.opacity(0.13)
    static let border = Color.white.opacity(0.20)
    static let wallpaperTop = Color(red: 0.035, green: 0.075, blue: 0.18)
    static let wallpaperBottom = Color(red: 0.10, green: 0.20, blue: 0.36)
}

enum AppearanceChoice: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var colorScheme: ColorScheme? { self == .system ? nil : (self == .dark ? .dark : .light) }
}

struct DesktopSettings {
    var appearance: AppearanceChoice = .dark
    var showDesktopIcons = true
    var dockMagnification = true
    static func load() -> DesktopSettings {
        let defaults = UserDefaults.standard
        return DesktopSettings(appearance: AppearanceChoice(rawValue: defaults.string(forKey: "appearance") ?? "dark") ?? .dark,
                               showDesktopIcons: defaults.object(forKey: "showDesktopIcons") as? Bool ?? true,
                               dockMagnification: defaults.object(forKey: "dockMagnification") as? Bool ?? true)
    }
    func save() {
        UserDefaults.standard.set(appearance.rawValue, forKey: "appearance")
        UserDefaults.standard.set(showDesktopIcons, forKey: "showDesktopIcons")
        UserDefaults.standard.set(dockMagnification, forKey: "dockMagnification")
    }
}
