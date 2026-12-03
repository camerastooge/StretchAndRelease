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
            HStack {
                //previous exercise & play-pause buttons
                VStack {
                    Group {
                        //Previous Exercise button
                        if timer.isPlaylistActive {
                            Button {
                                timer.selectPreviousItem()
                            } label: {
                                ButtonView(buttonRoles: .previousItem, deviceType: deviceType)
                                    .opacity(0.75)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Go to previous item in set list")
                            .accessibilityInputLabels(["Previous Stretch"])
                        }
                    
                        Spacer()
                        
                        //start-pause button
                        Button {
                            timer.togglePlayPause()
                        } label: {
                            ButtonView(buttonRoles: !timer.isActive ? .play : .pause, deviceType: deviceType)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(!timer.isActive ? "Start Timer" : "Pause Timer")
                        .accessibilityInputLabels(["Start Timer", "Pause Timer"])
                    }
                    .position(x: proxy.frame(in: .global).maxX / 6, y: proxy.frame(in: .global).midY / 30)
                }
                .frame(height: proxy.size.height * 0.25)
                .position(x: proxy.frame(in: .global).minX, y: proxy.frame(in: .global).midY)
                
                Spacer()
                
                //timer graphic
                MainArcView()
                    .frame(width: proxy.size.width * 0.5, height: proxy.size.height * 0.3)
                
                Spacer()
                
                //next exercise & reset buttons
                VStack {
                    Group {
                        if timer.isPlaylistActive {
                            Button {
                                timer.selectNextItem()
                            } label: {
                                ButtonView(buttonRoles: .nextItem, deviceType: deviceType)
                            }
                            .buttonStyle(.plain)                    .accessibilityLabel("Go to next exercise")
                            .accessibilityInputLabels(["Next Stretch"])
                        }
                        
                        Spacer()
                        
                        Button {
                            timer.reset()
                        } label: {
                            ButtonView(buttonRoles: .reset, deviceType: deviceType)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Reset Timer")
                        .accessibilityInputLabels(["Reset Timer"])
                    }
                    .position(x: proxy.frame(in: .global).midX / 1.8, y: proxy.frame(in: .global).midY / 30)
                }
                .frame(height: proxy.size.height * 0.25)
                .position(x: proxy.frame(in: .global).minX, y: proxy.frame(in: .global).midY)
            }
        }
        .padding()
        .background {
            Color.clear
                .gradientBackground()
                .ignoresSafeArea()
        }
        
        //keep the timer's copy of the set list current
        .onChange(of: playlist, initial: true) {
            timer.syncPlaylist(playlist)
        }
        
        .onChange(of: timer.isPlaylistActive) {
            timer.syncPlaylist(playlist)
        }
        
        .onDisappear {
            timer.reset()
        }
    }
}

#Preview {
    TimerDisplayViewiPadLandscape()
        .environment(StretchTimer())
        .modelContainer(previewContainer)
}
