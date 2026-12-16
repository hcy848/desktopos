import SwiftUI
import WebKit

struct BrowserWebView: UIViewRepresentable {
    let url: URL
    let reloadID: UUID
    func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView(); view.allowsBackForwardNavigationGestures = true; view.load(URLRequest(url: url)); return view
    }
    func updateUIView(_ view: WKWebView, context: Context) {
        if view.url != url { view.load(URLRequest(url: url)) }
        if context.coordinator.lastReloadID != reloadID { context.coordinator.lastReloadID = reloadID; view.reload() }
    }
    func makeCoordinator() -> Coordinator { Coordinator() }
    final class Coordinator { var lastReloadID = UUID() }
}
