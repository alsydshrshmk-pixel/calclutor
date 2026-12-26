import SwiftUI
import WebKit

struct SecretBrowserView: View {
    @State private var urlString = "https://www.google.com"
    @State private var currentURL = "https://www.google.com"
    @State private var canGoBack = false
    @State private var canGoForward = false
    @State private var isLoading = false
    @State private var webView = WKWebView(frame: .zero, configuration: {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = WKWebsiteDataStore.nonPersistent()
        return config
    }())

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                HStack {
                    Image(systemName: "lock.shield.fill").foregroundColor(.green)
                    TextField("بحث أو رابط...", text: $urlString, onCommit: { loadURL() })
                        .keyboardType(.URL).autocapitalization(.none).disableAutocorrection(true)
                }
                .padding(8).background(Color(.systemGray6)).cornerRadius(10)

                Button(action: loadURL) {
                    Image(systemName: "arrow.right.circle.fill").font(.system(size: 24)).foregroundColor(.orange)
                }
            }.padding()

            if isLoading { ProgressView().progressViewStyle(LinearProgressViewStyle(tint: .orange)) }

            WebViewRepresentable(webView: webView, urlString: $urlString, isLoading: $isLoading, canGoBack: $canGoBack, canGoForward: $canGoForward)

            HStack {
                Button(action: { webView.goBack() }) { Image(systemName: "chevron.backward") }.disabled(!canGoBack)
                Spacer()
                Button(action: { webView.goForward() }) { Image(systemName: "chevron.forward") }.disabled(!canGoForward)
                Spacer()
                Button(action: { 
                    if isLoading { 
                        webView.stopLoading() 
                    } else { 
                        webView.reload() 
                    } 
                }) { Image(systemName: isLoading ? "xmark" : "arrow.clockwise") }
                Spacer()
                Button(action: { urlString = "https://www.google.com"; loadURL() }) { Image(systemName: "house") }
            }.padding().foregroundColor(.orange)
        }.onAppear { loadURL() }
    }

    private func loadURL() {
        var query = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return }
        if !query.lowercased().hasPrefix("http") {
            if query.contains(".") && !query.contains(" ") { query = "https://" + query }
            else { query = "https://www.google.com/search?q=\(query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query)" }
        }
        currentURL = query
        if let url = URL(string: query) { webView.load(URLRequest(url: url)) }
    }
}

struct WebViewRepresentable: UIViewRepresentable {
    let webView: WKWebView
    @Binding var urlString: String
    @Binding var isLoading: Bool
    @Binding var canGoBack: Bool
    @Binding var canGoForward: Bool

    func makeCoordinator() -> Coordinator { Coordinator(self) }
    func makeUIView(context: Context) -> WKWebView {
        webView.navigationDelegate = context.coordinator
        return webView
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}

    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebViewRepresentable
        init(_ parent: WebViewRepresentable) { self.parent = parent }
        func webView(_ webView: WKWebView, didStartProvisionalNavigation n: WKNavigation!) { parent.isLoading = true }
        func webView(_ webView: WKWebView, didFinish n: WKNavigation!) {
            parent.isLoading = false
            parent.canGoBack = webView.canGoBack
            parent.canGoForward = webView.canGoForward
            if let url = webView.url?.absoluteString { parent.urlString = url }
        }
        func webView(_ webView: WKWebView, didFail n: WKNavigation!, withError error: Error) {
            parent.isLoading = false
        }
        func webView(_ webView: WKWebView, didFailProvisionalNavigation n: WKNavigation!, withError error: Error) {
            parent.isLoading = false
        }
    }
}
