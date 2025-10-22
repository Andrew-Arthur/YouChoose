import WebKit
import UIKit
import SwiftUI
import AVKit


struct ContentView: View {
    @State private var menu = false
    @State private var isShowingVideo = false
    @State private var videoURL: URL?
    @Environment(\.colorScheme) var colorScheme
    @StateObject var viewModel = YTWebViewModel()
    @State var isMiniplayer = false
    
    @State var rotate = false
    var body: some View {
        ZStack {
            YTView(isShowingVideo: $isShowingVideo, videoURL: $videoURL, viewModel: viewModel, isMiniplayer: $isMiniplayer)
                .background(colorScheme == .dark ? Color(red: 15/255.0, green: 15/255.0, blue: 15/255.0, opacity: 1.0) : .white)
            if menu {
                HStack {
                    Spacer()
                    VStack {
                        Spacer()
                        Form {
                            YoutubeSettingsView(shouldRefreshScripts: $viewModel.shouldRefreshScripts, shouldRefreshScriptsVideo: $viewModel.shouldRefreshScriptsVideo)
                        }
                        .scrollDisabled(true)
                        .frame(height: 325)
                        .background(Color.black)
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                        Spacer()
                    }
                    Spacer()
                }
            }
            VStack{
                Spacer()
                HStack() {
                    Spacer()
                    Image(systemName: "switch.2")
                        .frame(width: 50, height: 50)
                        .foregroundColor(.white)
                        .font(.system(size: 30))
                        .background(Circle().fill(Color(red: 51/255.0, green: 102/255.0, blue: 0/255.0, opacity: 1.0)))
                        .onTapGesture {
                            menu.toggle()
                        }
                        .padding(.trailing, 5)
                        .padding(.bottom, 5 + (isShowingVideo ? 0 : 50) + (isMiniplayer ? 50 + miniHeight : 0))
                        .animation(.linear, value: isShowingVideo)
                        .animation(.linear, value: isMiniplayer)
                }
            }
        }
    }
}

// Our custom view modifier to track rotation and call our action
struct DeviceRotationViewModifier: ViewModifier {
    let action: (UIDeviceOrientation) -> Void

    func body(content: Content) -> some View {
        content
            .onAppear()
            .onReceive(NotificationCenter.default.publisher(for: UIDevice.orientationDidChangeNotification)) { _ in
                action(UIDevice.current.orientation)
            }
    }
}

// A View wrapper to make the modifier easier to use
extension View {
    func onRotate(perform action: @escaping (UIDeviceOrientation) -> Void) -> some View {
        self.modifier(DeviceRotationViewModifier(action: action))
    }
}

#Preview {
    ContentView()
}
