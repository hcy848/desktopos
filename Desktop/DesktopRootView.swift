import SwiftUI

struct DesktopRootView: View {
    @EnvironmentObject private var model: DesktopModel
    @State private var showAddApp = false
    @State private var showAddSpaceName = false
    @State private var newSpaceName = ""

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .top) {
                WallpaperView()
                VStack(spacing: 0) {
                    MenuBarView(showAddApp: $showAddApp)
                    ZStack(alignment: .topLeading) {
                        if model.settings.showDesktopIcons { DesktopIconsView() }
                        ForEach(model.visibleWindows) { window in
                            DesktopWindowView(window: window, bounds: CGSize(width: proxy.size.width, height: max(200, proxy.size.height - 100)))
                                .environmentObject(model).zIndex(window.zIndex)
                        }
                        if model.showWidgets { DesktopWidgetsView().padding(.top, 18).padding(.trailing, 18).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing) }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    DockView().padding(.bottom, proxy.size.height < 500 ? 5 : 12)
                }
                if model.showLauncher { LauncherOverlay().environmentObject(model) }
                if model.showSettings { SettingsOverlay().environmentObject(model) }
                if model.showMissionControl { MissionControlOverlay().environmentObject(model) }
                KeyboardShortcutLayer()
            }
            .frame(width: proxy.size.width, height: proxy.size.height).ignoresSafeArea()
            .sheet(isPresented: $showAddApp) { AddExternalAppView().environmentObject(model) }
            .alert("Unable to Open App", isPresented: Binding(get: { model.externalLaunchMessage != nil }, set: { if !$0 { model.externalLaunchMessage = nil } })) {
                Button("OK") { model.externalLaunchMessage = nil }
            } message: { Text(model.externalLaunchMessage ?? "") }
            .onAppear { if model.windows.isEmpty { model.open(.finder) } }
            .contextMenu {
                Button("New Folder", systemImage: "folder.badge.plus") { createDesktopFolder() }
                Button("Add Application…", systemImage: "plus.app") { showAddApp = true }
                Button("Change Wallpaper", systemImage: "photo") { model.showSettings = true }
                Button("Mission Control", systemImage: "rectangle.3.group") { model.showMissionControl = true }
            }
        }.background(Color.black)
    }
    private func createDesktopFolder() {
        let root = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let folder = root.appendingPathComponent("New Folder", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        model.open(.finder)
    }
}

struct WallpaperView: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [DesktopTheme.wallpaperTop, DesktopTheme.wallpaperBottom, Color(red: 0.04, green: 0.10, blue: 0.23)], startPoint: .topLeading, endPoint: .bottomTrailing)
            Circle().fill(Color.cyan.opacity(0.16)).frame(width: 420).blur(radius: 85).offset(x: 180, y: 80)
            Ellipse().fill(Color.blue.opacity(0.25)).frame(width: 600, height: 230).blur(radius: 75).rotationEffect(.degrees(-24)).offset(x: -80, y: 130)
        }.ignoresSafeArea()
    }
}

struct DesktopIconsView: View {
    @EnvironmentObject private var model: DesktopModel
    private let apps: [BuiltInApp] = [.finder, .browser, .notes, .music, .calculator, .terminal, .pet]
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(apps) { app in desktopIcon(app.title, symbol: app.symbol) { model.open(app) } }
            ForEach(model.externalApps) { app in desktopIcon(app.name, symbol: app.symbol) { model.launchExternalApp(app) }.contextMenu { Button("Remove from Desktop", systemImage: "trash") { model.removeExternalApp(app.id) } } }
        }.padding(.leading, 18).padding(.top, 22)
    }
    private func desktopIcon(_ title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { VStack(spacing: 5) { Image(systemName: symbol).font(.system(size: 26)).foregroundStyle(.white).frame(width: 54, height: 48).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 13)); Text(title).font(.system(size: 10, weight: .medium)).foregroundStyle(.white).shadow(radius: 3).lineLimit(1) }.frame(width: 76) }.buttonStyle(.plain).contextMenu { Button("Open", systemImage: "arrow.up.forward.app", action: action) }
    }
}

struct DesktopWidgetsView: View {
    @State private var now = Date()
    private let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(now.formatted(date: .omitted, time: .shortened)).font(.system(size: 30, weight: .light, design: .rounded)).monospacedDigit()
            Text(now.formatted(date: .complete, time: .omitted)).font(.caption).foregroundStyle(.secondary)
            Divider()
            Label("Desktop OS", systemImage: "desktopcomputer").font(.caption.bold())
            Text("保持专注，逐步完成今天的任务。\n小组件数据保存在本机。") .font(.caption2).foregroundStyle(.secondary)
        }.padding(14).frame(width: 210, alignment: .leading).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18)).overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.18))).onReceive(timer) { now = $0 }
    }
}

struct MissionControlOverlay: View {
    @EnvironmentObject private var model: DesktopModel
    var body: some View {
        ZStack {
            Color.black.opacity(0.68).ignoresSafeArea().onTapGesture { model.showMissionControl = false }
            VStack(spacing: 18) {
                HStack { Text("Mission Control").font(.title2.bold()); Spacer(); Button { model.addSpace() } label: { Label("New Desktop", systemImage: "plus") }; Button { model.showMissionControl = false } label: { Image(systemName: "xmark.circle.fill").font(.title2) } }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(model.spaces) { space in
                            Button { model.switchSpace(space); model.showMissionControl = false } label: { VStack(spacing: 5) { Image(systemName: "rectangle.on.rectangle"); Text(space.name).font(.caption) }.padding(12).frame(minWidth: 105).background(model.activeSpaceID == space.id ? DesktopTheme.accent.opacity(0.35) : Color.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 12)) }.buttonStyle(.plain)
                                .contextMenu { Button("Remove Desktop", role: .destructive) { model.removeSpace(space.id) } }
                        }
                    }
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 180))], spacing: 14) {
                    ForEach(model.windows.filter { $0.spaceID == model.activeSpaceID }) { window in Button { model.focus(window.id); model.showMissionControl = false } label: { VStack(spacing: 8) { Image(systemName: BuiltInApp(rawValue: window.appID)?.symbol ?? "app.window").font(.system(size: 32)); Text(window.title).font(.caption.bold()); if window.isMinimized { Text("已最小化").font(.caption2).foregroundStyle(.secondary) } }.frame(maxWidth: .infinity, minHeight: 110).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14)).opacity(window.isMinimized ? 0.55 : 1) }.buttonStyle(.plain) }
                }
                if model.visibleWindows.isEmpty { ContentUnavailableView("No Open Windows", systemImage: "macwindow") }
            }.padding(22).frame(maxWidth: 760, maxHeight: 620).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 24)).padding(20)
        }
    }
}

struct KeyboardShortcutLayer: View {
    @EnvironmentObject private var model: DesktopModel
    var body: some View {
        VStack {
            Button("Launcher") { model.showLauncher.toggle() }.keyboardShortcut(" ", modifiers: [.command])
            Button("Mission Control") { model.showMissionControl.toggle() }.keyboardShortcut("m", modifiers: [.command, .option])
            Button("Settings") { model.showSettings = true }.keyboardShortcut(",", modifiers: [.command])
            Button("Close Window") { if let id = model.activeWindowID { model.close(id) } }.keyboardShortcut("w", modifiers: [.command])
            Button("Minimize Window") { if let id = model.activeWindowID { model.minimize(id) } }.keyboardShortcut("m", modifiers: [.command])
            Button("Finder") { model.open(.finder) }.keyboardShortcut("1", modifiers: [.command, .option])
            Button("Notes") { model.open(.notes) }.keyboardShortcut("2", modifiers: [.command, .option])
            Button("Browser") { model.open(.browser) }.keyboardShortcut("3", modifiers: [.command, .option])
        }.opacity(0.001).frame(width: 1, height: 1).accessibilityHidden(true)
    }
}
