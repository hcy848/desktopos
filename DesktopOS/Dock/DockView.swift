import SwiftUI

struct DockView: View {
    @EnvironmentObject private var model: DesktopModel
    @State private var hoveredID: String?
    private let apps: [BuiltInApp] = [.finder, .browser, .notes, .music, .calculator, .terminal, .pet]
    var body: some View {
        HStack(spacing: 9) {
            ForEach(apps) { app in
                dockButton(id: app.id, name: app.title, symbol: app.symbol) { model.open(app) }
            }
            ForEach(model.externalApps) { app in
                dockButton(id: app.id.uuidString, name: app.name, symbol: app.symbol) { model.launchExternalApp(app) }
                    .contextMenu { Button("Remove from Dock", systemImage: "trash") { model.removeExternalApp(app.id) } }
            }
            if model.windows.contains(where: \.isMinimized) {
                Rectangle().fill(.white.opacity(0.25)).frame(width: 1, height: 34)
                ForEach(model.windows.filter { $0.isMinimized }) { window in
                    Button { model.restore(window.id) } label: { Image(systemName: BuiltInApp(rawValue: window.appID)?.symbol ?? "macwindow").font(.system(size: 22)).foregroundStyle(.white).frame(width: 40, height: 42).background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 10)) }.buttonStyle(.plain).help("Restore \(window.title)")
                }
            }
            Rectangle().fill(.white.opacity(0.25)).frame(width: 1, height: 34)
            Button { model.showLauncher = true } label: { Image(systemName: "square.grid.3x3.fill").font(.system(size: 22)).foregroundStyle(.white).frame(width: 42, height: 42) }.buttonStyle(.plain).help("Applications")
            Button { model.showMissionControl = true } label: { Image(systemName: "rectangle.3.group").font(.system(size: 21)).foregroundStyle(.white).frame(width: 42, height: 42) }.buttonStyle(.plain).help("Mission Control")
        }
        .padding(.horizontal, 13).padding(.vertical, 9)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.22), lineWidth: 1))
        .shadow(color: .black.opacity(0.25), radius: 18, y: 8)
        .padding(.horizontal, 8)
    }
    private func dockButton(id: String, name: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Image(systemName: symbol).font(.system(size: hoveredID == id && model.settings.dockMagnification ? 31 : 24, weight: .medium)).foregroundStyle(.white)
                    .frame(width: 43, height: 42).background(LinearGradient(colors: [Color.white.opacity(0.25), Color.white.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 12))
                if model.windows.contains(where: { $0.appID == id && !$0.isMinimized }) { Circle().fill(.white).frame(width: 4, height: 4) } else { Color.clear.frame(height: 4) }
            }.frame(width: 44)
        }.buttonStyle(.plain).onHover { hovering in withAnimation(.spring(response: 0.22, dampingFraction: 0.68)) { hoveredID = hovering ? id : nil } }.help(name)
    }
}
