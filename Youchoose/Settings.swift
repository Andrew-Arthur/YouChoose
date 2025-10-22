import Foundation
import SwiftUI		

struct Settings {
    @AppStorage("disableShorts")     var disableShorts     = true;
    @AppStorage("disableThumbnails") var disableThumbnails = false;
    @AppStorage("disableComments")   var disableComments   = false;
    @AppStorage("disableSuggested")  var disableSuggested  = false;
    @AppStorage("disableExploreBar") var disableExploreBar = true;
    @AppStorage("disableBoxAds")     var disableBoxAds     = true;
    
    func getInitialJS(isVideo: Bool) -> String { // Only called once
        return """
            var styleElements = document.head.querySelectorAll('style');
            let style = document.createElement('style');
            \(getRefreshJS(isVideo: isVideo))
            """
    }
    
    func getRefreshJS(isVideo: Bool) -> String { // Called after remove css
        return """
            style.innerHTML = '\(getCSS(isVideo: isVideo))';
            document.head.appendChild(style);
            """
    }
    
    func getCSS(isVideo: Bool) -> String {
        //let extra = isVideo ? " .related-chips-slot-wrapper.slot-open { transform: translateY(0px) !important; } " : "" // Fixes rotation glitch when suggested is off :)
        var selectors: [String] = [".video-preview.ytm-video-preview.ytm-video-preview--show, .video-preview.ytm-video-preview"]
        if isVideo {
            selectors.append(".dialog-container")
        }
        if disableShorts {
            selectors.append(".ytm-reel-item-renderer, .reel-shelf-header, .reel-shelf-items, .big-shorts-singleton, [tab-title=\"Shorts\"], ytm-pivot-bar-renderer > :nth-child(2)")
        }
        if disableThumbnails {
            selectors.append(".media-item-thumbnail-container")
        }
        if disableComments {
            selectors.append("[section-identifier=\"comments-entry-point\"]")
        }
        if disableSuggested {
            selectors.append(".feed-item, [section-identifier=\"related-items\"], .spinner, .reel-shelf-header, .reel-shelf-items")
        }
        if disableExploreBar {
            selectors.append(".rich-grid-renderer-header.rich-grid-sticky-header")
        }
        if disableBoxAds {
            selectors.append(".ytm-promoted-video-renderer, [data-content-type=\"result\"][section-identifier=\"\"]")
        }
        return selectors.joined(separator: ", ") + " { display: none !important; }"// + extra
    }
    
    func getRemoveCSSJS() -> String { // Called after settings change
        return """
            styleElements = document.head.querySelectorAll('style');
            styleElements.forEach(function(styleEl) {
                if (styleEl.innerHTML.includes('display: none')) {
                    document.head.removeChild(styleEl);
                }
            });
            """
    }
}

struct YoutubeSettingsView: View {
    @Binding var shouldRefreshScripts: Bool
    @Binding var shouldRefreshScriptsVideo: Bool
    
    var S = Settings()
    
    var body: some View {
        Section(header: Text("Youtube Settings")) {
            SettingToggle(setting: S.$disableShorts,     label: "Disable Shorts",           shouldRefreshScripts: $shouldRefreshScripts, shouldRefreshScriptsVideo: $shouldRefreshScriptsVideo)
            SettingToggle(setting: S.$disableThumbnails, label: "Disable Video Thumbnails", shouldRefreshScripts: $shouldRefreshScripts, shouldRefreshScriptsVideo: $shouldRefreshScriptsVideo)
            SettingToggle(setting: S.$disableComments,   label: "Disable Comment Section",  shouldRefreshScripts: $shouldRefreshScripts, shouldRefreshScriptsVideo: $shouldRefreshScriptsVideo)
            SettingToggle(setting: S.$disableSuggested,  label: "Disable Suggested Videos", shouldRefreshScripts: $shouldRefreshScripts, shouldRefreshScriptsVideo: $shouldRefreshScriptsVideo)
            SettingToggle(setting: S.$disableExploreBar, label: "Disable Explore Bar",      shouldRefreshScripts: $shouldRefreshScripts, shouldRefreshScriptsVideo: $shouldRefreshScriptsVideo)
            SettingToggle(setting: S.$disableBoxAds,     label: "Disable Box Ads",          shouldRefreshScripts: $shouldRefreshScripts, shouldRefreshScriptsVideo: $shouldRefreshScriptsVideo)
        }
    }
}

struct SettingToggle: View {
    @Binding var setting: Bool
    let label: String
    @Binding var shouldRefreshScripts: Bool
    @Binding var shouldRefreshScriptsVideo: Bool

    var body: some View {
        Toggle(isOn: Binding(
            get: { self.setting },
            set: { newValue in
                self.setting = newValue
                self.shouldRefreshScripts = true
                self.shouldRefreshScriptsVideo = true
            }
        )) {
            Text(label)
        }
    }
}

