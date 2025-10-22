//
//  Controls.swift
//  Youchoose
//
//  Created by Andrew Arthur on 1/6/24.
//

import SwiftUI

struct Controls: View {
    @ObservedObject var videoViewModel: YTVideoViewModel
    @Binding var isPaused: Bool
    @Binding var currTime: CGFloat
    @Binding var duration: CGFloat
    //@Binding var fullscreen: Bool
    @Binding var width: CGFloat
    @Binding var height: CGFloat
    @State var isLoading: Bool = false
    @Binding var isMiniplayer: Bool
    
    var body: some View {
        VStack { // Controls
            HStack { // Upper Controls
                Image(systemName: "chevron.down")
                    .onTapGesture {
                        isMiniplayer = true
                    }
                Spacer()
                Image(systemName: "ellipsis.circle")
                    .onTapGesture {
                        print("tap")
                        videoViewModel.openSettings = true;
                    }
            }
            Spacer()
            HStack() { // Center Controls
                Spacer()
                Image(systemName: "backward.end")
                    .onTapGesture {
                        videoViewModel.prevVideo = true;
                    }
                Spacer()
                Group {
                    if (isLoading) {
                        ProgressView()
                            .controlSize(.large)
                    }
                    else if (isPaused) {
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
                }
                .font(.system(size: 30))
                Spacer()
                Image(systemName: "forward.end")
                    .onTapGesture {
                        videoViewModel.skipVideo = true;
                    }
                Spacer()
            }
            Spacer()
            HStack { // Lower Controls
                Text("\(timeFormatted(from: currTime))/\(timeFormatted(from: duration))")
                    .font(.system(size: 10))
                Spacer()
                Image(systemName: "arrow.down.left.and.arrow.up.right.square")
                    .onTapGesture {
                        //fullscreen.toggle()
                        videoViewModel.openFullscreen = true
                        isPaused = true
                    }
                    //.onChange(of: fullscreen) {
                        //if fullscreen {
                            //width = UIScreen.main.bounds.height
                            //height = UIScreen.main.bounds.width
                            //videoViewModel.openFullscreen = true
                        //} else {
                            //width = UIScreen.main.bounds.width
                            //height = UIScreen.main.bounds.width / 16 * 9
                            //videoViewModel.closeFullscreen = true
                        //}
                    //}
            }
        }
        .foregroundColor(.white)
        .font(.system(size: 20))
        .contentShape(Rectangle())
        .padding(.all, 5)
    }
    
    func timeFormatted(from seconds: CGFloat) -> String {
        let formatter = DateComponentsFormatter()
        
        //print(seconds)
        
        if TimeInterval(CGFloat(seconds)) >= 3600 {
            formatter.allowedUnits = [.hour, .minute, .second]
        } else {
            formatter.allowedUnits = [.minute, .second]
        }
        
        formatter.unitsStyle = .positional
        formatter.zeroFormattingBehavior = .pad

        return formatter.string(from: TimeInterval(CGFloat(seconds))) ?? "00:00"
    }
}
