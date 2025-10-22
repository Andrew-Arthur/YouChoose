import WebKit
import SwiftUI

struct YTView : View {
    @Binding var isShowingVideo : Bool
    @Binding var videoURL: URL?
    @StateObject var viewModel : YTWebViewModel
    @Environment(\.colorScheme) var colorScheme
    @State var resetVideo = false
    @Binding var isMiniplayer: Bool
    @State var viewOffset: CGFloat = 0

    
    var body: some View {
        ZStack {
            YTMenu(viewModel: viewModel, videoURL: $videoURL, isShowingVideo: $isShowingVideo, resetVideo: $resetVideo)
            
            if isShowingVideo && !resetVideo {
                YTVideo(viewModel: viewModel, url: $videoURL, isShowingVideo: $isShowingVideo, isMiniplayer: $isMiniplayer, viewOffset: $viewOffset, resetVideo: $resetVideo)
                    .onDisappear {
                        if (resetVideo) {
                            resetVideo = false
                            isMiniplayer = false
                        }
                    }
                    .animation(.linear, value: isMiniplayer)
            }
        }
    }
}



class YTWebViewModel: ObservableObject {
    @Published var shouldRefreshScripts = false
    @Published var shouldRefreshScriptsVideo = false
    @Published var newMenuLink = ""
}

#Preview {
    ContentView()
}

