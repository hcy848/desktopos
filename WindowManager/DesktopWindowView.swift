import SwiftUI

struct DesktopWindowView: View {
    @EnvironmentObject private var model: DesktopModel
    @State var window: DesktopWindow
    @State private var dragOrigin: CGPoint = .zero
    @State private var resizeOrigin: CGSize = .zero
    let bounds: CGSize

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 7) {
                TrafficLight(color: Color(red: 1, green: 0.36, blue: 0.33)) { model.close(window.id) }.help("Close")
                TrafficLight(color: Color(red: 1, green: 0.74, blue: 0.18)) { model.minimize(window.id) }.help("Minimize")
                TrafficLight(color: Color(red: 0.20, green: 0.78, blue: 0.32)) { model.toggleMaximize(window.id, bounds: bounds) }.help("Zoom")
                Spacer(minLength: 8)
                Text(window.title).font(.system(size: 12, weight: .semibold)).lineLimit(1)
                Spacer(minLength: 8)
                Button { model.toggleMaximize(window.id, bounds: bounds) } label: { Image(systemName: "arrow.up.left.and.arrow.down.right").font(.system(size: 10)) }.buttonStyle(.plain).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12).frame(height: 38).background(.regularMaterial)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 2).onChanged { value in
                guard !window.isMaximized else { return }
                window.position = CGPoint(x: min(max(0, dragOrigin.x + value.translation.width), max(0, bounds.width - 180)), y: min(max(0, dragOrigin.y + value.translation.height), max(0, bounds.height - 100)))
                model.update(window)
            }.onEnded { _ in dragOrigin = window.position })
            AppContentView(appID: window.appID).frame(maxWidth: .infinity, maxHeight: .infinity).background(Color(uiColor: .secondarySystemBackground))
            HStack { Spacer(); Image(systemName: "line.3.horizontal").font(.system(size: 10)).foregroundStyle(.secondary).padding(5).contentShape(Rectangle()).gesture(DragGesture().onChanged { value in
                guard !window.isMaximized else { return }
                window.size = CGSize(width: min(max(300, resizeOrigin.width + value.translation.width), max(320, bounds.width - window.position.x)), height: min(max(230, resizeOrigin.height + value.translation.height), max(250, bounds.height - window.position.y)))
                model.update(window)
            }.onEnded { _ in resizeOrigin = window.size }) }
        }
        .frame(width: window.size.width, height: window.size.height)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 13))
        .clipShape(RoundedRectangle(cornerRadius: 13))
        .overlay(RoundedRectangle(cornerRadius: 13).stroke(.white.opacity(0.24), lineWidth: 1))
        .shadow(color: .black.opacity(0.30), radius: 24, y: 12)
        .position(x: window.position.x + window.size.width / 2, y: window.position.y + window.size.height / 2)
        .onTapGesture { model.focus(window.id) }
        .onAppear { dragOrigin = window.position; resizeOrigin = window.size }
        .onChange(of: model.windows) { _, newValue in if let updated = newValue.first(where: { $0.id == window.id }) { window = updated } }
        .contextMenu { Button("Minimize", systemImage: "minus") { model.minimize(window.id) }; Button("Zoom", systemImage: "arrow.up.left.and.arrow.down.right") { model.toggleMaximize(window.id, bounds: bounds) }; Button("Close", systemImage: "xmark") { model.close(window.id) } }
    }
}

struct TrafficLight: View {
    let color: Color
    let action: () -> Void
    var body: some View { Button(action: action) { Circle().fill(color).frame(width: 12, height: 12).overlay(Circle().stroke(.black.opacity(0.10), lineWidth: 0.5)) }.buttonStyle(.plain) }
}
