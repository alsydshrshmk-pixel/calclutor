import SwiftUI
import WebKit
import AVFoundation
import Combine

struct BrowserTab: Identifiable, Equatable {
    let id = UUID()
    var urlString: String = "https://www.google.com"
    var title: String = "Google"
    var isLoading: Bool = false
    var canGoBack: Bool = false
    var canGoForward: Bool = false
    var webView: WKWebView

    init() {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.allowsPictureInPictureMediaPlayback = true
        config.allowsAirPlayForMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.websiteDataStore = WKWebsiteDataStore.nonPersistent()
        self.webView = WKWebView(frame: .zero, configuration: config)
    }
    static func == (lhs: BrowserTab, rhs: BrowserTab) -> Bool { lhs.id == rhs.id }
}

struct SecretBrowserView: View {
    @State private var tabs: [BrowserTab] = [BrowserTab()]
    @State private var activeIndex: Int = 0
    @State private var showTabs = false
    @State private var urlInput = ""
    @State private var adBlockEnabled = true

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                HStack {
                    Image(systemName: "lock.shield.fill").foregroundColor(adBlockEnabled ? .green : .gray)
                    TextField("Search or enter URL", text: $urlInput, onCommit: loadURL)
                        .keyboardType(.URL).autocapitalization(.none).disableAutocorrection(true)
                }.padding(10).background(Color(.systemGray6)).cornerRadius(12)
                Button(action: { adBlockEnabled.toggle() }) {
                    Image(systemName: adBlockEnabled ? "shield.fill" : "shield.slash").foregroundColor(adBlockEnabled ? .orange : .gray)
                }
            }.padding()

            if tabs[activeIndex].isLoading { ProgressView().progressViewStyle(LinearProgressViewStyle(tint: .orange)).frame(height: 2) }

            ZStack {
                ForEach(tabs.indices, id: \.self) { index in
                    WebViewWrapper(tab: $tabs[index]).opacity(index == activeIndex ? 1 : 0).allowsHitTesting(index == activeIndex)
                }
            }

            HStack {
                Button(action: { tabs[activeIndex].webView.goBack() }) { Image(systemName: "chevron.backward") }.disabled(!tabs[activeIndex].canGoBack)
                Spacer()
                Button(action: { tabs[activeIndex].webView.goForward() }) { Image(systemName: "chevron.forward") }.disabled(!tabs[activeIndex].canGoForward)
                Spacer()
                Menu {
                    ForEach([0.5, 0.75, 1.0, 1.25, 1.5, 2.0], id: \.self) { speed in
                        Button("\(speed)x") { setSpeed(speed) }
                    }
                } label: { Image(systemName: "speedometer") }
                Spacer()
                Button(action: { showTabs = true }) {
                    ZStack { Image(systemName: "square").font(.title3); Text("\(tabs.count)").font(.caption2).bold() }
                }
                Spacer()
                Button(action: burn) { Image(systemName: "flame.fill").foregroundColor(.red) }
            }.padding().foregroundColor(.orange)
        }
        .sheet(isPresented: $showTabs) { TabSelector(tabs: $tabs, activeIndex: $activeIndex) }
        .onAppear { try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback) }
    }

    private func loadURL() {
        var q = urlInput.trimmingCharacters(in: .whitespacesAndNewlines)
        if !q.lowercased().hasPrefix("http") {
            if q.contains(".") && !q.contains(" ") { q = "https://" + q }
            else { q = "https://www.google.com/search?q=\(q.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? q)" }
        }
        if let url = URL(string: q) { tabs[activeIndex].webView.load(URLRequest(url: url)) }
    }

    private func setSpeed(_ s: Double) { tabs[activeIndex].webView.evaluateJavaScript("document.querySelectorAll('video').forEach(v => v.playbackRate = \(s));") }

    private func burn() { tabs = [BrowserTab()]; activeIndex = 0; urlInput = "" }
}

struct WebViewWrapper: UIViewRepresentable {
    @Binding var tab: BrowserTab
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    func makeUIView(context: Context) -> WKWebView {
        tab.webView.navigationDelegate = context.coordinator
        return tab.webView
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebViewWrapper
        init(_ p: WebViewWrapper) { parent = p }
        func webView(_ w: WKWebView, didStartProvisionalNavigation n: WKNavigation!) { parent.tab.isLoading = true }
        func webView(_ w: WKWebView, didFinish n: WKNavigation!) {
            parent.tab.isLoading = false
            parent.tab.canGoBack = w.canGoBack
            parent.tab.canGoForward = w.canGoForward
        }
    }
}

struct TabSelector: View {
    @Binding var tabs: [BrowserTab]
    @Binding var activeIndex: Int
    @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationView {
            List {
                ForEach(tabs.indices, id: \.self) { i in
                    Button(action: { activeIndex = i; dismiss() }) {
                        HStack { Text(tabs[i].title); Spacer(); if i == activeIndex { Image(systemName: "checkmark") } }
                    }
                }.onDelete { idx in tabs.remove(atOffsets: idx); if tabs.isEmpty { tabs = [BrowserTab()]; activeIndex = 0 } }
            }
            .navigationTitle("Tabs")
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button(action: { tabs.append(BrowserTab()); activeIndex = tabs.count - 1; dismiss() }) { Image(systemName: "plus") } } }
        }
    }
}
