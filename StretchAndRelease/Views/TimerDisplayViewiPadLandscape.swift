//
//  TimerDisplayViewiPadLandscape.swift
//  StretchAndRelease
//
//  Created by Lucas Barker on 12/3/26.
//

import SwiftUI
import SwiftData

struct TimerDisplayViewiPadLandscape: View {
    //Environment properties
    @Environment(\.accessibilityDifferentiateWithoutColor) var differentiateWithoutColor
    @Environment(StretchTimer.self) var timer
    
    //SwiftData query
    @Query(sort: \PlaylistItem.index) var playlist: [PlaylistItem]
    
    //variables for button view
    var deviceType: DeviceType = .phone
    
    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                ZStack {
                    MainArcView()
                }
                .frame(width: proxy.size.width * 0.85, height: proxy.size.height * 0.33)
                .position(x: proxy.frame(in: .global).midX, y: proxy.frame(in: .global).maxY * 0.4)
                
                //Take the vertical button groupings from the iPhone landscape view
                Group {
                    
                }
                .padding(.bottom)
            }
        }
        .background {
            Color.clear
                .gradientBackground()
                .ignoresSafeArea()
        }
    }
}

#Preview {
    TimerDisplayViewiPadLandscape()
}
