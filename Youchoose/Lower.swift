import SwiftUI
import WebKit

struct YTVideoLower: UIViewRepresentable {
    @ObservedObject var viewModel: YTWebViewModel
    
    @Binding var url: URL?
    
    func makeUIView(context: Context) -> WKWebView {
        let webConfiguration = WKWebViewConfiguration()
        webConfiguration.mediaTypesRequiringUserActionForPlayback = .all
        let webView = WKWebView(frame: .zero, configuration: webConfiguration)
        webView.navigationDelegate = context.coordinator
        webView.isInspectable = true
        webView.addObserver(context.coordinator, forKeyPath: #keyPath(WKWebView.url), options: .new, context: nil)
        webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_1_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.1.2 Mobile/15E148 Safari/604.1"
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        if viewModel.shouldRefreshScriptsVideo {
            context.coordinator.refreshScripts(webView: uiView)
            viewModel.shouldRefreshScriptsVideo = false // Reset the flag
        }
        
        else if let url = url, uiView.url == nil {
            uiView.load(URLRequest(url: url))
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: YTVideoLower
        init(_ parent: YTVideoLower) {
            self.parent = parent
        }
        
        // When initial page loaded
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            webView.evaluateJavaScript(Settings().getInitialJS(isVideo: true), completionHandler: nil)
        }
        
        // When link changes
        override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
            //if (keyPath == #keyPath(WKWebView.url)) {
            //    (object as? WKWebView)?.evaluateJavaScript(Settings().getInterimJS(), completionHandler: nil)
            //}
        }
        
        // Pulls CSS from settings again
        func refreshScripts(webView: WKWebView) {
            let Settings = Settings()
            webView.evaluateJavaScript(Settings.getRemoveCSSJS()) { (result, error) in
                if error == nil {
                    webView.evaluateJavaScript(Settings.getRefreshJS(isVideo: true), completionHandler: nil)
                }
            }
        }
        
        func pauseVideo(webView: WKWebView) {
            let script =
                /*
                var settingsButton = document.querySelector('.icon-button.player-settings-icon');
                if (settingsButton) {
                    console.log("selected");
                } else {
                    console.log("not selected");
                }
                 
                settingsButton.click();
                */
                """
                var qualitySelector = document.querySelector('.player-quality-settings').children.item(0);
                for(let option of qualitySelector.options) {
                    console.log(option.text);
                }
                
                
                console.log("press");
                
                
                console.log(vid.currentTime);
                console.log(vid.duration);
                """
            webView.evaluateJavaScript(script, completionHandler: nil)
        }
    }
}
