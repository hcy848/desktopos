import Foundation
import UIKit

struct ExternalApp: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var scheme: String
    var symbol: String = "app.fill"

    // 自定义 init(from:) 会移除合成的成员构造器，这里显式补齐
    init(id: UUID = UUID(), name: String, scheme: String, symbol: String = "app.fill") {
        self.id = id; self.name = name; self.scheme = scheme; self.symbol = symbol
    }
    init() { self.id = UUID(); self.name = ""; self.scheme = ""; self.symbol = "app.fill" }

    enum CodingKeys: String, CodingKey { case id, name, scheme, symbol }
    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try values.decode(String.self, forKey: .name)
        scheme = try values.decode(String.self, forKey: .scheme)
        symbol = try values.decodeIfPresent(String.self, forKey: .symbol) ?? "app.fill"
    }
    func encode(to encoder: Encoder) throws {
        var values = encoder.container(keyedBy: CodingKeys.self)
        try values.encode(id, forKey: .id); try values.encode(name, forKey: .name)
        try values.encode(scheme, forKey: .scheme); try values.encode(symbol, forKey: .symbol)
    }
    static func loadAll() -> [ExternalApp] {
        guard let data = UserDefaults.standard.data(forKey: "externalApps"), let apps = try? JSONDecoder().decode([ExternalApp].self, from: data) else { return [] }
        return apps
    }
    static func saveAll(_ apps: [ExternalApp]) { if let data = try? JSONEncoder().encode(apps) { UserDefaults.standard.set(data, forKey: "externalApps") } }
}

@MainActor
enum ExternalAppLauncher {
    static func open(_ app: ExternalApp, completion: @escaping (Bool) -> Void = { _ in }) { open(raw: app.scheme, completion: completion) }
    static func open(raw: String, completion: @escaping (Bool) -> Void = { _ in }) {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return }
        let normalized: String
        if value.contains("://") || value.hasPrefix("http://") || value.hasPrefix("https://") { normalized = value }
        else { normalized = value.hasSuffix(":") ? value + "//" : value + "://" }
        guard let url = URL(string: normalized) else { completion(false); return }
        UIApplication.shared.open(url, options: [:], completionHandler: completion)
    }
}
