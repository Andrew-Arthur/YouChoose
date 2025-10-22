//
//  VideoSettings.swift
//  Youchoose
//
//  Created by Andrew Arthur on 1/6/24.
//

import SwiftUI

struct VideoSettings: View {
    @ObservedObject var videoViewModel: YTVideoViewModel
    @Binding var qualityOptions: [String]
    
    var body: some View {
        ZStack {
            Color.black
                .opacity(0.3)
                .onTapGesture {
                    videoViewModel.openSettings = false
                    qualityOptions = []
                }
            VStack() {
                Spacer()
                List {
                    Picker ("Select Quality", selection: $videoViewModel.qualitySelect){
                        ForEach(qualityOptions, id: \.self) { qualityOption in
                            Text(qualityOption).tag(qualityOption)
                        }
                    }
                }
                .frame(height: 100)
            }
        }
    }
}
