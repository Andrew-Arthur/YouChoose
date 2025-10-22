//
//  ProgressBar&Slider.swift
//  Youchoose
//
//  Created by Andrew Arthur on 1/6/24.
//

import SwiftUI

struct ProgressBar_Slider: View {
    @ObservedObject var videoViewModel: YTVideoViewModel
    @Binding var currTime: CGFloat
    @Binding var duration: CGFloat
    @Binding var width: CGFloat
    @Binding var showControls: Bool
    @Binding var isPaused: Bool
    @Binding var isMiniplayer: Bool
    
    var body: some View {
        ZStack {
            VStack { // Progress Bar
                Spacer()
                HStack (spacing: 0){
                    Rectangle()
                        .foregroundColor(.red)
                        .frame(width: width * currTime / duration)
                    Rectangle()
                        .foregroundColor(.gray)
                }
                .frame(height: 1)
                .padding(.vertical, -0.5)
            }
            if !isMiniplayer {
                VStack () { // Progress Slider
                    Spacer()
                    HStack {
                        ZStack(alignment: .bottomLeading) {
                            Circle()
                                .opacity(0)
                                .contentShape(Circle())
                                .frame(width: 2 * circleRadius + pad, height: 2 * circleRadius + pad)
                                .padding(-(circleRadius + pad/2))
                            Circle()
                                .opacity(showControls ? 1 : 0)
                                .foregroundColor(.red)
                                .frame(width: 2 * circleRadius, height: 2 * circleRadius)
                                .padding(-circleRadius)
                        }
                        .offset(x: (width - 2 * circleRadius) * currTime / duration + circleRadius)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    if (!isPaused) {
                                        videoViewModel.pauseVideo = true
                                    }
                                    self.currTime = (value.location.x - circleRadius) * duration / (width - 2 * circleRadius)
                                    videoViewModel.changeTime = self.currTime
                                }
                                .onEnded { value in
                                    if (!isPaused) {
                                        videoViewModel.playVideo = true
                                    }
                                }
                        )
                        Spacer()
                    }
                }
            }
        }
    }
}
