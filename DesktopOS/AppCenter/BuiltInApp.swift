import SwiftUI

enum BuiltInApp: String, CaseIterable, Identifiable {
    case finder, browser, notes, music, calculator, terminal, pet
    var id: String { rawValue }
    var title: String {
        switch self { case .finder: "Finder"; case .browser: "Browser"; case .notes: "Notes"; case .music: "Music"; case .calculator: "Calculator"; case .terminal: "Terminal"; case .pet: "Pet" }
    }
    var symbol: String {
        switch self { case .finder: "folder.fill"; case .browser: "safari.fill"; case .notes: "note.text"; case .music: "music.note"; case .calculator: "calculator"; case .terminal: "terminal.fill"; case .pet: "pawprint.fill" }
    }
    var subtitle: String { "Desktop OS · \(title)" }
}
