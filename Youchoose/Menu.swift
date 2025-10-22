import WebKit
import SwiftUI
import AVFoundation

struct YTMenu: UIViewRepresentable {
    @ObservedObject var viewModel: YTWebViewModel
    @Binding var videoURL: URL?
    @Binding var isShowingVideo: Bool
    @Binding var resetVideo: Bool
    
    let url = URL(string: "https://m.youtube.com")
    
    func makeUIView(context: Context) -> WKWebView {
        let webConfiguration = WKWebViewConfiguration()
        webConfiguration.allowsInlineMediaPlayback = true
        webConfiguration.mediaTypesRequiringUserActionForPlayback = .all
        webConfiguration.userContentController.add(context.coordinator, name: "videoLinkClicked")
        let webView = WKWebView(frame: .zero, configuration: webConfiguration)
        webView.navigationDelegate = context.coordinator
        webView.isInspectable = true
        webView.addObserver(context.coordinator, forKeyPath: #keyPath(WKWebView.url), options: .new, context: nil)
        webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_1_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.1.2 Mobile/15E148 Safari/604.1"
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        if viewModel.shouldRefreshScripts {
            context.coordinator.refreshScripts(webView: uiView)
            viewModel.shouldRefreshScripts = false // Reset the flag
        } 
        else if viewModel.newMenuLink != "" {
            print(viewModel.newMenuLink)
            let script = """
                console.log('\(viewModel.newMenuLink)');
                var newElement = document.createElement('a');
                newElement.href = '\(viewModel.newMenuLink)';
                document.body.appendChild(newElement);
                var event = new MouseEvent('click', {
                    bubbles: true
                });
                newElement.dispatchEvent(event);
            """
            uiView.evaluateJavaScript(script)
            viewModel.newMenuLink = ""
        }
        else if let url = url, uiView.url == nil {
            uiView.load(URLRequest(url: url))
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        var parent: YTMenu
        init(_ parent: YTMenu) {
            self.parent = parent
        }
        
        // When initial page loaded
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            webView.evaluateJavaScript(Settings().getInitialJS(isVideo: false), completionHandler: nil)
            var script = """
                function observeElement(selector, callback) {
                  const observer = new MutationObserver(mutations => {
                    const element = document.querySelector(selector);
                    if (element) {
                      callback(element);
                    }
                  });
                  observer.observe(document.body, {
                    childList: true,
                    subtree: true
                  });
                  return observer;
                }

                const previewBountyHunter = observeElement("ytm-pages-dwell-detection", elm => {
                  elm.remove()
                  console.log("removed");
                });

                //previewBountyHunter.disconnect();

                
                document.addEventListener('click', function(event) {
                    var target = event.target;
                    while (target && target.nodeName !== 'A') {
                        target = target.parentNode;
                    }
                    if (target && target.href) {
                        if (target.href.includes('watch?v=')) {
                            window.webkit.messageHandlers.videoLinkClicked.postMessage(target.href);
                            event.preventDefault();
                            event.stopPropagation();
                        }
                """
            if Settings().disableShorts {
                script += """
                    else if (target.href.includes('/shorts/')) {
                        event.preventDefault();
                        event.stopPropagation();
                    }
                """
            }
            script += """
                    }
                }, true);
                """
            webView.evaluateJavaScript(script, completionHandler: nil)
        }
        
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            if message.name == "videoLinkClicked", let videoURLString = message.body as? String, let videoURL = URL(string: videoURLString) {
                parent.videoURL = videoURL
                if(parent.isShowingVideo) {
                    parent.resetVideo = true
                }
                parent.isShowingVideo = true
            }
        }
        
        // When link changes
        override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
            
            //if (keyPath == #keyPath(WKWebView.url)) {
            //    guard let webView = object as? WKWebView else { return }
                //webView.evaluateJavaScript(Settings().getInterimJS(), completionHandler: nil)
            //}
        }
        
        // Pulls CSS from settings again
        func refreshScripts(webView: WKWebView) {
            let Settings = Settings()
            webView.evaluateJavaScript(Settings.getRemoveCSSJS()) { (result, error) in
                if error == nil {
                    webView.evaluateJavaScript(Settings.getRefreshJS(isVideo: false), completionHandler: nil)
                }
            }
        }
    }
}
