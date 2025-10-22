import WebKit
import _AVKit_SwiftUI
import AVFoundation
import SwiftUI

let dragThreshold: CGFloat = 400
let circleRadius: CGFloat = 6
let pad: CGFloat = 10
let miniHeight: CGFloat = 60
let dt_spacing: CGFloat = 30

struct YTVideo: View {
    @ObservedObject var viewModel: YTWebViewModel
    @ObservedObject var videoViewModel = YTVideoViewModel()
    @Binding var url: URL?
    @Binding var isShowingVideo: Bool
    @Binding var isMiniplayer: Bool
    @State private var width = UIScreen.main.bounds.width
    @State private var height = UIScreen.main.bounds.width / 16 * 9
    @State private var aspectRatio: CGFloat = 16 / 9
    @State private var isLoaded = false;
    @State private var settingsMenu = false;
    @Binding var viewOffset: CGFloat
    @GestureState private var dragState = DragState.inactive
    
    @State private var isPaused = false
    @State private var showControls = false
    @State private var lastActivityTime = Date() - 3
    
    @State private var currTime: CGFloat = 0
    @State private var duration: CGFloat = 1
    
    @State var qualityOptions: [String] = []
    @State var currentQuality: String = ""
    
    @State var title = ""
    @State var channel = ""
    
    @Binding var resetVideo: Bool
    
    @Environment(\.colorScheme) var colorScheme
    
    //@Binding var fullscreen: Bool
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack(alignment: .top) {
            if !isMiniplayer { // fadeaway background
                Color.black
                    .opacity(1 * (dragThreshold - viewOffset/3) / dragThreshold)
            } else { // miniplayer bars
                VStack {
                    Spacer()
                    HStack(spacing: 10) {
                        VStack(alignment: .leading) {
                            Text(title).foregroundColor(.white)
                            Spacer()
                            Text(channel).foregroundColor(.gray)
                        }
                        .font(.system(size: 10))
                        .padding(.vertical, 10)
                        
                        Spacer()
                        if (isPaused) {
                            Image(systemName: "play")
                                .onTapGesture {
                                    videoViewModel.playVideo = true;
                                    isPaused = false;
                                }
                        } else {
                            Image(systemName: "pause")
                                .onTapGesture {
                                    videoViewModel.pauseVideo = true;
                                    isPaused = true;
                                }
                        }
                        Image(systemName: "xmark.circle")
                            .onTapGesture {
                                isShowingVideo = false
                                isMiniplayer = false
                            }
                            
                    }
                    .padding(.leading, miniHeight * 16/9)
                    .padding(.horizontal, 10)
                    .foregroundColor(.white)
                    .font(.system(size: 20))
                    .contentShape(Rectangle())
                    .frame(height: miniHeight)
                    .background(colorScheme == .dark ? Color(red: 15/255.0, green: 15/255.0, blue: 15/255.0, opacity: 1.0) : .white)
                    .onTapGesture {
                        isMiniplayer = false
                    }
                    
                }
                .padding(.bottom, 49)
            }
            //YTVideoLower(viewModel: viewModel, url: $url).padding(.top, -48).clipped().padding(.bottom, -34)
                //.opacity(fullscreen ? 0 : 1)
                //.animation(fullscreen ? .none : .easeIn, value: fullscreen)
                //.offset(y: self.viewOffset)
            GeometryReader { geo in
                YTVideoUpper(viewModel: videoViewModel, url: $url, width: $width, height: $height, aspectRatio: $aspectRatio, isLoaded: $isLoaded, isPaused: $isPaused, currTime: $currTime, duration: $duration, qualityOptions: $qualityOptions, resetVideo: $resetVideo, otherURL: $viewModel.newMenuLink, isMiniplayer: $isMiniplayer, title: $title, channel: $channel)
                    .padding(.top, -48)
                    .clipped()
                
                    .offset(y: self.viewOffset)
                
                    .offset(y: isMiniplayer ? geo.size.height - height : 0)
                    .clipped()
                    .padding(.bottom, isMiniplayer ? 0 : -34) //
                    .padding(.vertical, isMiniplayer ? (height - width / 16*9) / 2 : 0)
                    .offset(y: isMiniplayer ? (height - width / 16*9) / 2 : 0)
                    .scaleEffect(isMiniplayer ? miniHeight * 16/9 / width : 1, anchor: .bottomLeading)
                    .offset(y: isMiniplayer ? -49 : 0)
                    .allowsHitTesting(!isMiniplayer)
                
                
                //Group {
                //VStack {
                Group {//ZStack { // Video Player Overlay
                    if (isLoaded) { Color.blue.opacity(0).contentShape(Rectangle()) } else { Color.black } // Loading Background and Blank Touch Box
                    
                    DoubleTapSkip(width: $width, height: $height)
                        .opacity(isMiniplayer ? 0 : 1)
                    
                    Controls(videoViewModel: videoViewModel, isPaused: $isPaused, currTime: $currTime, duration: $duration, width: $width, height: $height, isMiniplayer: $isMiniplayer)
                        .background(Color.black.opacity(0.5).allowsHitTesting(false))
                        .opacity(showControls ? 0.9 : 0)
                        .animation(.spring, value: showControls)
                        .opacity(isMiniplayer ? 0 : 1)
                    
                    
                    ProgressBar_Slider(videoViewModel: videoViewModel, currTime: $currTime, duration: $duration, width: $width, showControls: $showControls, isPaused: $isPaused, isMiniplayer: $isMiniplayer)
                        .offset(y: isMiniplayer ? geo.size.height - height - 48.5 : 0)
                    
                    
                    
                }
                .frame(width: width, height: height)
                //.animation(.linear, value: height)
                //.modifier(ApplyFrameModifier(active: !fullscreen, width: $width, height: $height))//width / aspectRatio)
                .onReceive(timer) { _ in
                    if Date().timeIntervalSince(lastActivityTime) > 3 {
                        showControls = false
                    }
                }
                .onTapGesture {
                    showControls.toggle()
                    lastActivityTime = Date()
                }
                .offset(y: self.viewOffset)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            if value.translation.height > 0 { // if dragging down
                                self.viewOffset = value.translation.height
                            }
                        }
                        .onEnded { value in
                            if value.translation.height + value.predictedEndTranslation.height > dragThreshold {
                                //self.isShowingVideo = false
                                isMiniplayer = true
                                //fullscreen = false
                            }
                            self.viewOffset = 0
                        }
                )
            }
                    
                    //Spacer()//if (!fullscreen) {Spacer()}
                //}
            if videoViewModel.isSettingsOpen && !isMiniplayer { // Settings Menu
                VideoSettings(videoViewModel: videoViewModel, qualityOptions: $qualityOptions)
            }
            //}
            //.rotationEffect(.degrees(fullscreen ? 90 : 0))
            //.animation(.easeIn, value: fullscreen)
            
        }
        .onRotate { rotation in
            if !isMiniplayer && rotation.isLandscape {
                videoViewModel.openFullscreen = true;
                isPaused = true
            }
            //fullscreen = rotation.isLandscape
        }
    }
    
    enum DragState {
        case inactive
        case dragging(translation: CGSize)
        
        var translation: CGSize {
            switch self {
            case .inactive:
                return .zero
            case .dragging(let translation):
                return translation
            }
        }
    }
}

struct MiniplayerMode: ViewModifier {
    var active: Bool
    var geo: GeometryProxy
    var height: CGFloat

    @ViewBuilder
    func body(content: Content) -> some View {
        if active {
            content
                .offset(y: geo.size.height - height)
                .clipped()
                .scaleEffect(0.25)
        } else {
            content
                
        }
    }
}


