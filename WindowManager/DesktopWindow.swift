import SwiftUI

struct DesktopWindow: Identifiable, Equatable {
    let id: UUID
    var appID: String
    var title: String
    var position: CGPoint
    var size: CGSize
    var restorePosition: CGPoint
    var restoreSize: CGSize
    var isMinimized: Bool
    var isMaximized: Bool
    var isVisible: Bool
    var zIndex: Double
    var spaceID: UUID

    init(id: UUID = UUID(), appID: String, title: String, position: CGPoint, size: CGSize, isMinimized: Bool = false, isMaximized: Bool = false, isVisible: Bool = true, zIndex: Double = 1, spaceID: UUID) {
        self.id = id; self.appID = appID; self.title = title; self.position = position; self.size = size
        self.restorePosition = position; self.restoreSize = size
        self.isMinimized = isMinimized; self.isMaximized = isMaximized; self.isVisible = isVisible
        self.zIndex = zIndex; self.spaceID = spaceID
    }
}

struct DesktopSpace: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
}
