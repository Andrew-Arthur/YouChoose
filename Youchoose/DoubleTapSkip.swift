//
//  DoubleTapSkip.swift
//  Youchoose
//
//  Created by Andrew Arthur on 1/15/24.
//

import SwiftUI

struct DoubleTapSkip: View {
    @Binding var width: CGFloat
    @Binding var height: CGFloat
    @State private var locations: [CGPoint] = []
    @State private var scales: [CGFloat] = []
    
    var body: some View {
        HStack {
            ZStack {
                Ellipse()
                    .opacity(0).contentShape(Ellipse())
                    .onTapGesture(count: 2) { location in
                        scales.append(0.0)
                        locations.append(location)
                    }
                ForEach (locations.indices, id: \.self) { index in
                    Circle()
                        .fill(.white)
                        .opacity(0.25) 
                        .frame(width: 10, height: 10)
                        .padding(.all, -5)
                        
                        .scaleEffect(self.scales[index])
                        .position(self.locations[index])
                        .onAppear {
                            withAnimation(Animation.linear(duration: 0.5)) {
                                scales[index] = 50.0
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                self.scales.remove(at: index)
                                self.locations.remove(at: index)
                            }
                        }
                        .mask(Ellipse())
                }
            }
            .frame(width: width - dt_spacing)
            Spacer()
            Ellipse()
                .opacity(0).contentShape(Ellipse())
                .frame(width: width - dt_spacing)
        }
        .padding(.horizontal, -(width - dt_spacing)/2)
        .padding(.vertical, -height * 0.75)
        .mask(Rectangle())

    }
}
