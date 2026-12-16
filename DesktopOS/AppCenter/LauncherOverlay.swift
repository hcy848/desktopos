import SwiftUI
import UIKit

struct LauncherOverlay: View {
    @EnvironmentObject private var model: DesktopModel
    @State private var query = ""
    private let apps = BuiltInApp.allCases
    var body: some View {
        ZStack {
            Color.black.opacity(0.48).ignoresSafeArea().onTapGesture { model.showLauncher = false }
            VStack(spacing: 18) {
                HStack { Image(systemName: "magnifyingglass"); TextField("Search applications", text: $query); Button { model.showLauncher = false } label: { Image(systemName: "xmark.circle.fill") } }.padding(12).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 92))], spacing: 22) {
                        ForEach(apps.filter { query.isEmpty || $0.title.localizedCaseInsensitiveContains(query) }) { app in appTile(name: app.title, symbol: app.symbol) { model.open(app); model.showLauncher = false } }
                        ForEach(model.externalApps.filter { query.isEmpty || $0.name.localizedCaseInsensitiveContains(query) }) { app in appTile(name: app.name, symbol: app.symbol) { model.launchExternalApp(app); model.showLauncher = false } }
                    }.padding(.vertical, 8)
                }
                HStack { Text("内置应用 · 用户添加的外部应用").font(.caption).foregroundStyle(.secondary); Spacer(); Button("Done") { model.showLauncher = false }.buttonStyle(.bordered) }
            }.padding(22).frame(maxWidth: 700, maxHeight: 590).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22)).padding(24)
        }
    }
    private func appTile(name: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { VStack(spacing: 8) { Image(systemName: symbol).font(.system(size: 30)).frame(width: 60, height: 60).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16)); Text(name).font(.caption).foregroundStyle(.primary).lineLimit(1) }.frame(width: 82) }.buttonStyle(.plain)
    }
}

struct AddExternalAppView: View {
    @EnvironmentObject private var model: DesktopModel
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var scheme = ""
    @State private var symbol = "app.fill"
    private let symbols = ["app.fill", "book.fill", "pencil.and.outline", "gamecontroller.fill", "music.note", "folder.fill", "camera.fill", "heart.fill"]
    var body: some View {
        NavigationStack {
            Form {
                Section("Application") {
                    TextField("App name", text: $name)
                    TextField("URL scheme or launch URL", text: $scheme).textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(.URL)
                    Picker("Icon", selection: $symbol) { ForEach(symbols, id: \.self) { Image(systemName: $0).tag($0) } }
                }
                Section("How it works") { Text("iPadOS does not allow apps to enumerate all installed applications. Add a known URL scheme (for example, an app's documented scheme) or universal link. The target app must support that link. Desktop OS cannot embed or control the external app's live window.").font(.footnote).foregroundStyle(.secondary) }
            }.navigationTitle("Add External App").toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { model.addExternalApp(name: name.trimmingCharacters(in: .whitespacesAndNewlines), scheme: scheme.trimmingCharacters(in: .whitespacesAndNewlines), symbol: symbol); dismiss() }.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || scheme.trimmingCharacters(in: .whitespaces).isEmpty) }
            }
        }
    }
}
