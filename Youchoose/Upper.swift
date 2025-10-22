import SwiftUI
import WebKit

struct YTVideoUpper: UIViewRepresentable {
    @ObservedObject var viewModel: YTVideoViewModel
    @Binding var url: URL?
    @Binding var width: CGFloat
    @Binding var height: CGFloat
    @Binding var aspectRatio: CGFloat
    @Binding var isLoaded: Bool
    @Binding var isPaused: Bool
    var styleBackup = ""
    
    @Binding var currTime: CGFloat
    @Binding var duration: CGFloat
    
    @Binding var qualityOptions: [String]
    
    @Binding var resetVideo: Bool
    
    @Binding var otherURL: String
    @Binding var isMiniplayer: Bool
    
    @Binding var title: String
    @Binding var channel: String
    
    func makeUIView(context: Context) -> WKWebView {
        let webConfiguration = WKWebViewConfiguration()
        webConfiguration.allowsInlineMediaPlayback = true
        webConfiguration.mediaTypesRequiringUserActionForPlayback = []
        webConfiguration.userContentController.add(context.coordinator, name: "aspectRatio")
        webConfiguration.userContentController.add(context.coordinator, name: "currTime")
        webConfiguration.userContentController.add(context.coordinator, name: "duration")
        webConfiguration.userContentController.add(context.coordinator, name: "height")
        webConfiguration.userContentController.add(context.coordinator, name: "defaultQuality")
        webConfiguration.userContentController.add(context.coordinator, name: "qualityOption")
        webConfiguration.userContentController.add(context.coordinator, name: "styleBackup")
        webConfiguration.userContentController.add(context.coordinator, name: "videoLinkClicked")
        webConfiguration.userContentController.add(context.coordinator, name: "otherLinkClicked")
        webConfiguration.userContentController.add(context.coordinator, name: "title")
        webConfiguration.userContentController.add(context.coordinator, name: "channel")
        webConfiguration.allowsPictureInPictureMediaPlayback = true
        webConfiguration.allowsAirPlayForMediaPlayback = true
        let webView = WKWebView(frame: .zero, configuration: webConfiguration)
        webView.navigationDelegate = context.coordinator
        webView.isInspectable = true
        webView.addObserver(context.coordinator, forKeyPath: #keyPath(WKWebView.url), options: .new, context: nil)
        webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_1_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.1.2 Mobile/15E148 Safari/604.1"
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        if viewModel.pauseVideo {
            uiView.evaluateJavaScript("video.pause();")
            viewModel.pauseVideo = false;
        }
        else if viewModel.playVideo {
            uiView.evaluateJavaScript("video.play();")
            viewModel.playVideo = false
        }
        else if viewModel.skipVideo {
            uiView.evaluateJavaScript("document.querySelector('button[aria-label=\"Next video\"]').click();")
            viewModel.skipVideo = false
        }
        else if viewModel.prevVideo {
            uiView.evaluateJavaScript("video.controls = true;")
            //uiView.evaluateJavaScript("prev.click();")
            viewModel.prevVideo = false
        }
        else if viewModel.qualitySelect != viewModel.currentQuality {
            viewModel.currentQuality = viewModel.qualitySelect;
            let index = qualityOptions.firstIndex(of: viewModel.qualitySelect) ?? -1
            uiView.evaluateJavaScript("""
                if (\(index) != -1) {
                    qualitySelector.selectedIndex = \(index);
                    var event = new Event('change', { bubbles: true });
                    qualitySelector.dispatchEvent(event);
                }
            """)
        }
        else if viewModel.changeTime != -1 {
            uiView.evaluateJavaScript("video.currentTime = \(viewModel.changeTime)")
            viewModel.changeTime = -1
        }
        else if viewModel.openSettings && !viewModel.isSettingsOpen{
            uiView.evaluateJavaScript("""
                document.querySelector('.icon-button.player-settings-icon').click();
                var qualitySelector = document.querySelector('.player-quality-settings').firstElementChild;
                for (let option of qualitySelector.options) {
                    window.webkit.messageHandlers.qualityOption.postMessage(option.text);
                }
                window.webkit.messageHandlers.defaultQuality.postMessage(qualitySelector.selectedOptions[0].text);
            """)
            //parent.viewModel.isSettingsOpen = true// <- defaultQuality message does this
        }
        else if !viewModel.openSettings && viewModel.isSettingsOpen{
            uiView.evaluateJavaScript("document.querySelector('.c3-material-button-button.sentence-case').click()")
            viewModel.isSettingsOpen = false
        }
        else if viewModel.openFullscreen {
            uiView.evaluateJavaScript("""
                document.querySelector('.icon-button.fullscreen-icon').click();
            
                //window.webkit.messageHandlers.styleBackup.postMessage(video.style);
                //video.style = "width: \(width)px; height: \(height)px; left: 0px; top: 0px;";
                //playerContainer.style['padding-bottom'] = \(height);
            """)
            viewModel.openFullscreen = false
        }
        else if viewModel.closeFullscreen {
            uiView.evaluateJavaScript("""
                //video.style = "\(styleBackup)";
                //playerContainer.style['padding-bottom'] = \(height);
            """)
            viewModel.closeFullscreen = false
        }
        
        else if let url = url, uiView.url == nil {
            uiView.load(URLRequest(url: url))
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        var parent: YTVideoUpper
        init(_ parent: YTVideoUpper) {
            self.parent = parent
        }
        
        // When initial page loaded
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            let Settings = Settings()
            let script = """
                \(Settings.getInitialJS(isVideo: true))
                
                var video = document.querySelector("video");

                var videoInterval = setInterval(function() { if (video.videoWidth != 0) { clearInterval(videoInterval); } }, 10);
                
                video.removeAttribute("controlslist");
                video.removeAttribute("disableremoteplayback");
                video.click();
                window.webkit.messageHandlers.aspectRatio.postMessage(video.videoWidth / video.videoHeight);

                var videoHeight = parseFloat(video.style.getPropertyValue('height')); // can be evaluated early!
                tru
                var playerContainer = document.querySelector('.player-api.player-size');
                let observer = new MutationObserver(function(mutations) {
                    mutations.forEach(function(mutationRecord) {
                        var val = parseFloat(window.getComputedStyle(playerContainer).paddingBottom);
                        console.log(val);
                        console.log(videoHeight);
                        window.webkit.messageHandlers.height.postMessage(Math.min(val, videoHeight));
                    });
                });
                observer.observe(playerContainer, { attributes: true, attributeFilter: ['style'] });
                if (playerContainer.hasAttribute('style')) {
                    window.webkit.messageHandlers.height.postMessage(parseFloat(playerContainer.style.getPropertyValue('padding-bottom')));
                }
                
                window.webkit.messageHandlers.duration.postMessage(video.duration);
                video.addEventListener('timeupdate', function() {
                    window.webkit.messageHandlers.currTime.postMessage(video.currentTime);
                });
                
                window.webkit.messageHandlers.title.postMessage(document.querySelector('.slim-video-information-title.slim-video-metadata-title-modern').firstElementChild.innerHTML);
                window.webkit.messageHandlers.channel.postMessage(document.querySelector('.slim-owner-channel-name').firstElementChild.innerHTML);
                
                document.addEventListener('click', function(event) {
                    var target = event.target;
                    while (target && target.nodeName !== 'A') {
                        target = target.parentNode;
                    }
                    if (target && target.href) {
                        if (target.href.includes('watch?v=')) {
                            window.webkit.messageHandlers.videoLinkClicked.postMessage(target.href);
                        }
                        else \(Settings.disableShorts ? "if (!target.href.includes('/shorts/'))" : "") {
                            window.webkit.messageHandlers.otherLinkClicked.postMessage(target.href);
                        }
                        event.preventDefault();
                        event.stopPropagation();
                    }
                }, true);
                """
            webView.evaluateJavaScript(script, completionHandler: nil)
        }
        
        // Message From Site
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            if message.name == "height", let height = message.body as? CGFloat {
                parent.height = height
                print(height)
            } else {
                if message.name == "videoLinkClicked", let videoURLString = message.body as? String, let videoURL = URL(string: videoURLString) {
                    parent.resetVideo = true
                    parent.url = videoURL
                }
                else if message.name == "otherLinkClicked", let otherURLString = message.body as? String {
                    parent.otherURL = trimURL(otherURLString)
                    parent.isMiniplayer = true
                }
                else if message.name == "aspectRatio", let aspectRatio = message.body as? CGFloat {
                    parent.aspectRatio = aspectRatio
                    parent.isLoaded = true;
                }
                else if message.name == "currTime", let currTime = message.body as? CGFloat {
                    parent.currTime = currTime
                }
                else if message.name == "duration", let duration = message.body as? CGFloat {
                    parent.duration = duration
                }
                else if message.name == "defaultQuality", let option = message.body as? String {
                    parent.viewModel.currentQuality = option
                    parent.viewModel.qualitySelect = option
                    parent.viewModel.isSettingsOpen = true
                    print("setting open true")
                }
                else if message.name == "qualityOption", let option = message.body as? String {
                    parent.qualityOptions.append(option)
                }
                
                else if message.name == "styleBackup", let styleBackup = message.body as? String {
                    parent.styleBackup = styleBackup
                }
                else if message.name == "title", let title = message.body as? String {
                    parent.title = title
                }
                else if message.name == "channel", let channel = message.body as? String {
                    parent.channel = channel
                }
            }
        }
        
        // When link changes
        override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
            if (keyPath == #keyPath(WKWebView.url)) {
                (object as? WKWebView)?.evaluateJavaScript("window.webkit.messageHandlers.duration.postMessage(video.duration);", completionHandler: nil)
            }
        }
        
        func trimURL(_ url: String) -> String {
            guard let urlComponents = URLComponents(string: url), let host = urlComponents.host else {
                return url
            }
            return String(url.dropFirst("https://\(host)".count))
        }
    }
}

class YTVideoViewModel: ObservableObject {
    @Published var pauseVideo = false
    @Published var playVideo = false
    @Published var skipVideo = false
    @Published var prevVideo = false
    @Published var fullscreenVideo = false
    @Published var settingsVideo = false
    @Published var qualitySelect: String = ""
    @Published var currentQuality: String = ""
    @Published var openSettings = false
    @Published var isSettingsOpen = false
    @Published var changeTime: CGFloat = -1
    @Published var openFullscreen = false
    @Published var closeFullscreen = false
}
