import SwiftUI
import WebKit
import UIKit

struct ContentView: View {
    var body: some View {
        GameWebView()
            .ignoresSafeArea()
            .background(Color(red: 0.91, green: 0.76, blue: 0.60))
    }
}

/// WKWebView 加载打包进 App 的 game/index.html，
/// 并接收 JS 通过 window.webkit.messageHandlers.haptic 发来的震动消息。
struct GameWebView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.userContentController.add(context.coordinator, name: "haptic")

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 0.91, green: 0.76, blue: 0.60, alpha: 1)
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        if #available(iOS 16.4, *) {
            webView.isInspectable = false
        }

        if let url = Self.gameURL() {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        } else {
            webView.loadHTMLString(
                "<html><body style='font-family:-apple-system;text-align:center;padding-top:40%'>游戏文件没找到</body></html>",
                baseURL: nil
            )
        }
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    /// index.html 可能以 game/ 文件夹引用或散文件形式进包，两种都找。
    private static func gameURL() -> URL? {
        if let url = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "game") {
            return url
        }
        return Bundle.main.url(forResource: "index", withExtension: "html")
    }

    final class Coordinator: NSObject, WKScriptMessageHandler {
        private let light = UIImpactFeedbackGenerator(style: .light)
        private let medium = UIImpactFeedbackGenerator(style: .medium)
        private let heavy = UIImpactFeedbackGenerator(style: .heavy)

        override init() {
            super.init()
            light.prepare(); medium.prepare(); heavy.prepare()
        }

        func userContentController(_ userContentController: WKUserContentController,
                                   didReceive message: WKScriptMessage) {
            guard message.name == "haptic" else { return }
            let level = (message.body as? String) ?? "light"
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                switch level {
                case "heavy":
                    self.heavy.impactOccurred(intensity: 1.0)
                    self.heavy.prepare()
                case "medium":
                    self.medium.impactOccurred(intensity: 0.8)
                    self.medium.prepare()
                default:
                    self.light.impactOccurred(intensity: 0.6)
                    self.light.prepare()
                }
            }
        }
    }
}
