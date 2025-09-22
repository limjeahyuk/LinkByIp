//
//  WebPageView.swift
//  LinkByIp
//
//  Created by 임재혁 on 9/22/25.
//

import SwiftUI
import WebKit

struct WebPageView: View {
    let urlString: String
    @State private var canGoBack: Bool = false
    @State private var canGoForward: Bool = false
    @State private var titleText: String = ""
    
    var body: some View {
        VStack(spacing: 0) {
            BrowserBar(title: titleText,
                       canBack: canGoBack,
                       canForward: canGoForward) {
                NotificationCenter.default.post(name: .webViewGoBack, object: nil)
            } onForward: {
                NotificationCenter.default.post(name: .webViewGoForward, object: nil)
            } onReload: {
                NotificationCenter.default.post(name: .webViewReload, object: nil)
            }
        }
    }
}

struct BrowserBar: View {
    let title: String
    let canBack: Bool
    let canForward: Bool
    let onBack: () -> Void
    let onForward: () -> Void
    let onReload: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: "chevron.backward")
                    .imageScale(.large)
            }.disabled(!canBack)
            
            Button(action: onForward) {
                Image(systemName: "chevron.forward")
                    .imageScale(.large)
            }.disabled(!canForward)
            
            Button(action: onReload) {
                Image(systemName: "arrow.clockwise")
                    .imageScale(.large)
            }
            
            Spacer()
            
            Text(title.isEmpty ? "" : title)
                .font(.subheadline)
                .lineLimit(1)
                .truncationMode(.middle)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.thinMaterial)
    }
}

struct WebViewContainer: UIViewRepresentable {
    
    let urlString: String
    @Binding var canGoBack: Bool
    @Binding var canGoForward: Bool
    @Binding var titleText: String
    
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        
        webView.allowsBackForwardNavigationGestures = true
        
        if let url = URL(string: urlString){
            print("url \(url)")
            webView.load(URLRequest(url: url))
        }
        
        NotificationCenter.default.addObserver(forName: .webViewGoBack, object: nil, queue: .main) { _ in
            if webView.canGoBack { webView.goBack() }
        }
        
        NotificationCenter.default.addObserver(forName: .webViewGoForward, object: nil, queue: .main) { _ in
            if webView.canGoForward { webView.goForward() }
        }
        
        NotificationCenter.default.addObserver(forName: .webViewReload, object: nil, queue: .main) { _ in
            webView.reload()
        }
        
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        if let current = webView.url?.absoluteString,
           current != urlString,
           let url = URL(string: urlString){
            print("url \(url)")
            webView.load(URLRequest(url: url))
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    final class Coordinator: NSObject, WKNavigationDelegate {
        private let parent: WebViewContainer
        init(_ parent: WebViewContainer) {
            self.parent = parent
        }
        
        func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
            parent.canGoBack = webView.canGoBack
            parent.canGoForward = webView.canGoForward
        }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            parent.canGoBack = webView.canGoBack
            parent.canGoForward = webView.canGoForward
            parent.titleText = webView.title ?? ""
        }
        
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            parent.canGoBack = webView.canGoBack
            parent.canGoForward = webView.canGoForward
        }
        
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            parent.canGoBack = webView.canGoBack
            parent.canGoForward = webView.canGoForward
        }
    }
    
}

