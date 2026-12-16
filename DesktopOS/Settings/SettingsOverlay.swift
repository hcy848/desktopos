import SwiftUI

struct SettingsOverlay: View {
    @EnvironmentObject private var model: DesktopModel
    var body: some View {
        ZStack {
            Color.black.opacity(0.42).ignoresSafeArea().onTapGesture { model.showSettings = false }
            VStack(alignment: .leading, spacing: 14) {
                HStack { Text("System Settings").font(.title2.bold()); Spacer(); Button { model.showSettings = false } label: { Image(systemName: "xmark.circle.fill") } }
                Form {
                    Section("Appearance") {
                        Picker("Appearance", selection: $model.settings.appearance) { ForEach(AppearanceChoice.allCases) { choice in Text(choice.rawValue.capitalized).tag(choice) } }
                        Toggle("Show desktop icons", isOn: $model.settings.showDesktopIcons)
                        Toggle("Dock magnification", isOn: $model.settings.dockMagnification)
                    }
                    Section("Spaces") {
                        ForEach(model.spaces) { space in HStack { Text(space.name); Spacer(); if model.activeSpaceID == space.id { Image(systemName: "checkmark.circle.fill").foregroundStyle(.green) } } }
                        Text("在 Mission Control 中创建、切换或移除桌面空间。").font(.caption).foregroundStyle(.secondary)
                    }
                    Section("External Applications") {
                        if model.externalApps.isEmpty { Text("No external apps added.").foregroundStyle(.secondary) }
                        ForEach(model.externalApps) { app in HStack { Image(systemName: app.symbol); VStack(alignment: .leading) { Text(app.name); Text(app.scheme).font(.caption).foregroundStyle(.secondary) }; Spacer(); Button(role: .destructive) { model.removeExternalApp(app.id) } label: { Image(systemName: "trash") }.buttonStyle(.borderless) } }
                        Text("通过菜单栏 File → Add External App 添加应用启动入口。无法自动读取所有已安装 App。").font(.caption).foregroundStyle(.secondary)
                    }
                    Section("About") { LabeledContent("Desktop OS", value: "Version 1.0"); LabeledContent("Platform", value: "iPadOS 18+"); Text("这是运行在 iPadOS 内的桌面模拟环境，不会替换系统桌面。").font(.caption).foregroundStyle(.secondary) }
                }.scrollContentBackground(.hidden)
                Button("Save Settings") { model.saveSettings(); model.showSettings = false }.buttonStyle(.borderedProminent).frame(maxWidth: .infinity)
            }.padding(22).frame(maxWidth: 680, maxHeight: 680).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22)).padding(20)
        }
    }
}
