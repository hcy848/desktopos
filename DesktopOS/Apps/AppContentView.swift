import SwiftUI
import UniformTypeIdentifiers
import AVFoundation
import UIKit

struct AppContentView: View {
    let appID: String
    var body: some View {
        Group {
            switch appID {
            case BuiltInApp.finder.id: FinderHomeView()
            case BuiltInApp.browser.id: BrowserHomeView()
            case BuiltInApp.notes.id: NotesHomeView()
            case BuiltInApp.music.id: MusicHomeView()
            case BuiltInApp.calculator.id: CalculatorHomeView()
            case BuiltInApp.terminal.id: TerminalHomeView()
            case BuiltInApp.pet.id: PetHomeView()
            default: PlaceholderAppView(title: "Application", symbol: "app", detail: "应用尚未实现。")
            }
        }
    }
}

struct PlaceholderAppView: View {
    let title: String; let symbol: String; let detail: String
    var body: some View { VStack(spacing: 12) { Image(systemName: symbol).font(.system(size: 42)).foregroundStyle(DesktopTheme.accent); Text(title).font(.title2.bold()); Text(detail).foregroundStyle(.secondary) }.frame(maxWidth: .infinity, maxHeight: .infinity) }
}

struct FinderHomeView: View {
    @State private var selected = "Documents"
    @State private var files: [URL] = []
    @State private var showingImporter = false
    @State private var search = ""
    private let sections = ["Recents", "Documents", "Downloads", "Desktop", "Imported"]
    private var documentsURL: URL { FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0] }
    private var visibleFiles: [URL] {
        let source = selected == "Imported" ? files : ((try? FileManager.default.contentsOfDirectory(at: documentsURL, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles])) ?? [])
        return source.filter { search.isEmpty || $0.lastPathComponent.localizedCaseInsensitiveContains(search) }.sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
    }
    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 13) {
                ForEach(sections, id: \.self) { item in Button { selected = item } label: { Label(item, systemImage: item == "Recents" ? "clock" : (item == "Imported" ? "tray.full" : "folder")).font(.system(size: 12)).foregroundStyle(selected == item ? .primary : .secondary) }.buttonStyle(.plain) }
                Spacer()
                Button { showingImporter = true } label: { Label("Import Files…", systemImage: "plus") }.font(.system(size: 12))
            }.padding(14).frame(width: 145, alignment: .leading).background(Color.primary.opacity(0.04))
            VStack(alignment: .leading, spacing: 10) {
                HStack { Text(selected).font(.title3.bold()); Spacer(); TextField("Search", text: $search).textFieldStyle(.roundedBorder).frame(maxWidth: 220); Button { showingImporter = true } label: { Image(systemName: "square.and.arrow.down") } }
                if visibleFiles.isEmpty { ContentUnavailableView("No Items", systemImage: "folder", description: Text("导入文件后，它们会显示在这里。")) }
                else { List(visibleFiles, id: \.absoluteString) { url in HStack { Image(systemName: "doc").foregroundStyle(DesktopTheme.accent); VStack(alignment: .leading) { Text(url.lastPathComponent); Text(url.pathExtension.uppercased().isEmpty ? "FILE" : url.pathExtension.uppercased()).font(.caption2).foregroundStyle(.secondary) }; Spacer(); Button { shareFile(url) } label: { Image(systemName: "square.and.arrow.up") }.buttonStyle(.borderless) } } .listStyle(.plain) }
            }.padding(14).frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear { files = (try? FileManager.default.contentsOfDirectory(at: documentsURL, includingPropertiesForKeys: nil)) ?? [] }
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.item], allowsMultipleSelection: true) { result in
            guard case .success(let urls) = result else { return }
            for url in urls { let access = url.startAccessingSecurityScopedResource(); defer { if access { url.stopAccessingSecurityScopedResource() } }; let destination = documentsURL.appendingPathComponent(url.lastPathComponent); if url != destination { try? FileManager.default.removeItem(at: destination); try? FileManager.default.copyItem(at: url, to: destination) } }
            files = (try? FileManager.default.contentsOfDirectory(at: documentsURL, includingPropertiesForKeys: nil)) ?? []
        }
    }
    private func shareFile(_ url: URL) { ShareSheet.present(url: url) }
}

struct ShareSheet {
    static func present(url: URL) {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = scene.windows.first(where: \.isKeyWindow)?.rootViewController else { return }
        let controller = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        if let popover = controller.popoverPresentationController {
            popover.sourceView = root.view
            popover.sourceRect = CGRect(x: root.view.bounds.midX, y: root.view.bounds.midY, width: 1, height: 1)
        }
        root.present(controller, animated: true)
    }
}

struct BrowserHomeView: View {
    @State private var address = "https://www.apple.com"
    @State private var url = URL(string: "https://www.apple.com")!
    @State private var reloadID = UUID()
    var body: some View {
        VStack(spacing: 7) {
            HStack(spacing: 8) {
                TextField("Search or enter website", text: $address).textFieldStyle(.roundedBorder).keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled().onSubmit(load)
                Button("Go", action: load).buttonStyle(.borderedProminent)
                Button { reloadID = UUID() } label: { Image(systemName: "arrow.clockwise") }
            }.padding(.horizontal, 10).padding(.top, 8)
            BrowserWebView(url: url, reloadID: reloadID)
        }
    }
    private func load() { let raw = address.contains("://") ? address : "https://" + address; if let parsed = URL(string: raw), let scheme = parsed.scheme, ["http", "https"].contains(scheme) { url = parsed } }
}

struct NotesHomeView: View {
    @AppStorage("desktopNoteText") private var note = "欢迎使用 Desktop OS Notes。\n\n你的笔记会自动保存在本机。"
    @AppStorage("desktopNoteTitle") private var title = "我的笔记"
    var body: some View { VStack(spacing: 8) { TextField("标题", text: $title).font(.title2.bold()).textFieldStyle(.plain).padding(.horizontal, 16).padding(.top, 12); Divider(); TextEditor(text: $note).font(.system(size: 16)).padding(12); HStack { Spacer(); Label("已自动保存", systemImage: "checkmark.icloud").font(.caption).foregroundStyle(.secondary).padding() } } }
}

struct CalculatorHomeView: View {
    @State private var display = "0"
    @State private var stored = 0.0
    @State private var operation: String?
    @State private var startsNewNumber = true
    private let keys = [["7","8","9","÷"],["4","5","6","×"],["1","2","3","−"],["0",".","=","+"]]
    var body: some View {
        VStack(spacing: 10) {
            Text(display).font(.system(size: 42, weight: .light, design: .rounded)).frame(maxWidth: .infinity, alignment: .trailing).padding().lineLimit(1).minimumScaleFactor(0.4)
            HStack { calcButton("AC"); calcButton("±"); calcButton("%"); calcButton("⌫") }
            ForEach(keys, id: \.self) { row in HStack { ForEach(row, id: \.self) { calcButton($0) } } }
        }.padding(16)
    }
    private func calcButton(_ key: String) -> some View { Button(key) { tap(key) }.font(.title2).frame(maxWidth: .infinity, minHeight: 48).background(["=","+","−","×","÷"].contains(key) ? DesktopTheme.accent : Color.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12)).foregroundStyle(["=","+","−","×","÷"].contains(key) ? .white : .primary) }
    private func applyOp(_ op: String, _ a: Double, _ b: Double) -> Double {
        switch op { case "+": return a + b; case "−": return a - b; case "×": return a * b; default: return b == 0 ? .nan : a / b }
    }
    private func showResult(_ result: Double) {
        display = result.isFinite ? String(format: "%.8g", result) : "Error"
        stored = result.isFinite ? result : 0
    }
    private func tap(_ key: String) {
        if key == "AC" { display = "0"; stored = 0; operation = nil; startsNewNumber = true; return }
        if key == "⌫" { display = display.count > 1 ? String(display.dropLast()) : "0"; return }
        if key == "±" { if let n = Double(display) { display = String(-n) }; return }
        if key == "%" { if let n = Double(display) { display = String(n / 100) }; return }
        if ["+","−","×","÷"].contains(key) {
            // 已有待运算且输入了新数：先结算上一步，支持 5 + 3 × 2 这类连续运算
            if let op = operation, !startsNewNumber, let current = Double(display) {
                showResult(applyOp(op, stored, current))
            } else {
                stored = Double(display) ?? 0
            }
            operation = key; startsNewNumber = true; return
        }
        if key == "=" {
            guard let op = operation, let current = Double(display) else { return }
            showResult(applyOp(op, stored, current))
            operation = nil; startsNewNumber = true; return
        }
        if key == "." { if startsNewNumber { display = "0."; startsNewNumber = false } else if !display.contains(".") { display += "." }; return }
        if startsNewNumber || display == "0" || display == "Error" { display = key; startsNewNumber = false } else { display += key }
    }
}

struct TerminalHomeView: View {
    @State private var command = ""
    @State private var lines = ["Desktop OS Terminal", "沙盒模拟终端 · 不执行系统 Shell", "输入 help 查看命令。"]
    private var root: URL { FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0] }
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ScrollViewReader { proxy in ScrollView { VStack(alignment: .leading, spacing: 5) { ForEach(Array(lines.enumerated()), id: \.offset) { i, line in Text(line).font(.system(size: 12, design: .monospaced)).frame(maxWidth: .infinity, alignment: .leading).id(i) } } }.onChange(of: lines.count) { _, _ in proxy.scrollTo(lines.count - 1, anchor: .bottom) } }
            HStack { Text("user@desktop %").font(.system(size: 12, design: .monospaced)); TextField("command", text: $command).font(.system(size: 12, design: .monospaced)).onSubmit(run) }
        }.padding(14).background(Color.black).foregroundStyle(.green)
    }
    private func run() {
        let c = command.trimmingCharacters(in: .whitespacesAndNewlines); guard !c.isEmpty else { return }
        lines.append("user@desktop % \(c)"); let parts = c.split(separator: " ", maxSplits: 1).map(String.init)
        switch parts.first ?? "" {
        case "help": lines.append("help · about · date · pwd · ls · mkdir NAME · touch NAME · echo TEXT · clear")
        case "about": lines.append("Desktop OS · Sandboxed Terminal Simulator")
        case "date": lines.append(Date().formatted(date: .complete, time: .standard))
        case "pwd": lines.append("/Documents")
        case "ls": lines.append(((try? FileManager.default.contentsOfDirectory(atPath: root.path)) ?? []).joined(separator: "   "))
        case "mkdir": if parts.count > 1 { do { try FileManager.default.createDirectory(at: root.appendingPathComponent(parts[1]), withIntermediateDirectories: true); lines.append("Created directory \(parts[1])") } catch { lines.append("Error: \(error.localizedDescription)") } } else { lines.append("usage: mkdir NAME") }
        case "touch": if parts.count > 1 { let file = root.appendingPathComponent(parts[1]); FileManager.default.createFile(atPath: file.path, contents: Data()); lines.append("Created \(parts[1])") } else { lines.append("usage: touch NAME") }
        case "echo": lines.append(parts.count > 1 ? parts[1] : "")
        case "clear": lines = []
        default: lines.append("command not found: \(parts[0])")
        }
        command = ""
    }
}

struct MusicHomeView: View {
    @State private var selectedURL: URL?
    @State private var player: AVAudioPlayer?
    @State private var isPlaying = false
    @State private var showingImporter = false
    @State private var errorMessage: String?
    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "waveform.circle.fill").font(.system(size: 86)).foregroundStyle(DesktopTheme.accent)
            Text(selectedURL?.lastPathComponent ?? "选择一首本地音乐").font(.title3.bold()).lineLimit(1)
            Text("支持用户授权导入的音频文件").font(.caption).foregroundStyle(.secondary)
            HStack(spacing: 30) {
                Button { player?.currentTime = max(0, (player?.currentTime ?? 0) - 10) } label: { Image(systemName: "gobackward.10").font(.title2) }
                Button { togglePlayback() } label: { Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill").font(.system(size: 54)) }
                Button { player?.currentTime = min(player?.duration ?? 0, (player?.currentTime ?? 0) + 10) } label: { Image(systemName: "goforward.10").font(.title2) }
            }
            Button("导入音乐文件…") { showingImporter = true }.buttonStyle(.borderedProminent)
            if let errorMessage { Text(errorMessage).font(.caption).foregroundStyle(.red) }
            Spacer()
        }.frame(maxWidth: .infinity, maxHeight: .infinity).padding()
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.audio], allowsMultipleSelection: false) { result in
            guard case .success(let urls) = result, let url = urls.first else { return }
            let access = url.startAccessingSecurityScopedResource(); defer { if access { url.stopAccessingSecurityScopedResource() } }
            let destination = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(url.lastPathComponent)
            do { try? FileManager.default.removeItem(at: destination); try FileManager.default.copyItem(at: url, to: destination); selectedURL = destination; activateAudioSession(); player = try AVAudioPlayer(contentsOf: destination); player?.prepareToPlay(); isPlaying = false; errorMessage = nil } catch { errorMessage = error.localizedDescription }
        }
    }
    private func activateAudioSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [])
        try? session.setActive(true)
    }
    private func togglePlayback() { guard let player else { errorMessage = "请先导入音乐文件。"; return }; activateAudioSession(); if player.isPlaying { player.pause(); isPlaying = false } else { player.play(); isPlaying = true } }
}

struct PetHomeView: View {
    @AppStorage("petName") private var petName = "豆豆"
    @AppStorage("petHunger") private var hunger = 75.0
    @AppStorage("petMood") private var mood = 80.0
    @AppStorage("petXP") private var xp = 0
    @State private var message = "你好！今天也要一起努力。"
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "pawprint.fill").font(.system(size: 82)).foregroundStyle(DesktopTheme.accent).padding(28).background(.ultraThinMaterial, in: Circle())
            TextField("宠物名字", text: $petName).font(.title2.bold()).multilineTextAlignment(.center).textFieldStyle(.roundedBorder).frame(maxWidth: 220)
            Text(message).font(.subheadline).foregroundStyle(.secondary)
            VStack(spacing: 9) { petMeter("饱腹度", value: hunger, symbol: "fork.knife"); petMeter("心情", value: mood, symbol: "heart.fill"); petMeter("成长经验", value: Double(xp % 100), symbol: "sparkles") }.frame(maxWidth: 340)
            HStack { Button { hunger = min(100, hunger + 20); mood = min(100, mood + 4); xp += 5; message = "谢谢投喂！好开心！" } label: { Label("喂食", systemImage: "carrot.fill") }.buttonStyle(.borderedProminent); Button { mood = min(100, mood + 15); xp += 3; message = "和你玩真开心！" } label: { Label("互动", systemImage: "hand.tap.fill") }.buttonStyle(.bordered) }
            Spacer()
        }.padding()
    }
    private func petMeter(_ title: String, value: Double, symbol: String) -> some View { HStack { Label(title, systemImage: symbol).frame(width: 110, alignment: .leading); ProgressView(value: value, total: 100); Text("\(Int(value))%").monospacedDigit().frame(width: 42, alignment: .trailing) }.font(.caption) }
}
