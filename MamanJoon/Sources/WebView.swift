import SwiftUI
import WebKit

/// Full-screen WKWebView that loads the bundled `Web/index.html`
/// (the same page the Android wrapper loads from android_asset).
///
/// Link policy (mirrors the Android MainActivity):
/// - file:// URLs (the bundled page and its assets-img resources) load
///   inside the WebView.
/// - tel: / mailto: / sms: open the dialer / mail / messages apps.
/// - http(s) links are all external in this app (order.online, DoorDash,
///   Uber Eats, Google Maps) and open in the system browser.
struct WebView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.backgroundColor = UIColor(red: 150.0 / 255.0, green: 10.0 / 255.0, blue: 14.0 / 255.0, alpha: 1.0)
        webView.isOpaque = false

        if let pageURL = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "Web") {
            // Read access to the whole Web folder so assets-img/* resolves.
            webView.loadFileURL(pageURL, allowingReadAccessTo: pageURL.deletingLastPathComponent())
        }
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }

            // Bundled page and its local resources stay in the WebView.
            if url.isFileURL {
                decisionHandler(.allow)
                return
            }

            let scheme = url.scheme?.lowercased() ?? ""
            switch scheme {
            case "tel", "mailto", "sms", "http", "https":
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
                decisionHandler(.cancel)
            default:
                decisionHandler(.allow)
            }
        }

        /// The page uses target="_blank" links. WKWebView has no tab
        /// support, so route the new-window request back through the
        /// navigation policy above (which opens it externally).
        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
                if url.isFileURL {
                    webView.load(navigationAction.request)
                } else {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                }
            }
            return nil
        }
    }
}
