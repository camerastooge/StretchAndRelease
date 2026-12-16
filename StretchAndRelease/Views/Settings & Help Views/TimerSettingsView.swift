//
//  TimerSettingsView.swift
//  StretchAndRelease
//
//  Created by Lucas Barker on 6/13/25.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    // Environment variables
    @Environment(\.colorScheme) var colorScheme
	@Environment(\.dismiss) var dismiss
    @Environment(\.accessibilityDifferentiateWithoutColor) var differentiateWithoutColor
    @Environment(\.dynamicTypeSize) var sizeCategory
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @Environment(\.verticalSizeClass) var verticalSizeClass
    @Environment(StretchTimer.self) private var timer
    
    // Properties stored in UserDefaults
    @AppStorage("stretch") private var totalStretch = 10
    @AppStorage("rest") private var totalRest = 5
    @AppStorage("reps") private var totalReps = 3
    
    @AppStorage("audio") private var audio = true
    @AppStorage("haptics") private var haptics = true
    @AppStorage("promptVolume") private var promptVolume = 1.0
    @AppStorage("playlist") private var isPlaylistActive = false
    
    //SwiftData query
    @Query(sort: \PlaylistItem.index) var playlist: [PlaylistItem]
    
    //local variables
    @State private var isEditing = false
	@State private var isShowingEmptyPlaylistAlert = false
    @State private var showAddExerciseView = false
    
    @ScaledMetric var buttonWidth = 100
    
    
    var isScrollDisabled: Bool {
        var isTypeSizeAccessible: Bool {
            switch sizeCategory {
            case .accessibility3, .accessibility4, .accessibility5:  return true
            default: return false
            }
        }
        
        var isDeviceLandscape: Bool {
            if verticalSizeClass == .compact {
                return true
            } else {
                return false
            }
        }
        
        if isTypeSizeAccessible || isDeviceLandscape {
            return false
        } else {
            return true
        }
    }
    
    private var volumeSlider: some View {
        Slider(
            value: $promptVolume,
            in: 0.0...1.0
        ) {
            Text("Prompt Volume")
        } minimumValueLabel: {
            Image(systemName: "speaker.slash.fill")
        } maximumValueLabel: {
            Image(systemName: "speaker.wave.3")
        } onEditingChanged: { editing in
            isEditing = editing
        }
        .accessibilityLabel("Volume")
        .accessibilityHint("Adjust volume of voice prompts")
        .accessibilityValue(String(promptVolume.formatted(.percent)))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: promptVolume += 0.1
            case .decrement: promptVolume -= 0.1
            @unknown default: print("not handled")
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    if !sizeCategory.isAccessibilitySize {
                        PhoneTimerSettingsTypicalView(stretch: $totalStretch, rest: $totalRest, reps: $totalReps, isEditing: $isEditing)
                            .scrollDisabled(true)
                    } else {
                        PhoneTimerSettingsAccessibleView(stretch: $totalStretch, rest: $totalRest, reps: $totalReps, isEditing: $isEditing)
                            .scrollDisabled(false)
                    }
                }
                            
                VStack(spacing: 25) {
                    HStack {
                        Toggle("Use playlist", isOn: $isPlaylistActive)
                            .accessibilityHint("Turn playlist on or off")
                    }
                    HStack {
                        Toggle("Haptic feedback", isOn: $haptics)
                            .accessibilityHint("Turn haptic feedback on or off")
                    }
                    HStack {
                        Toggle("Audio cues", isOn: $audio)
                            .accessibilityHint("Turn audio cues on or off")
                    }
                    HStack {
                        volumeSlider
                    }
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .scrollDisabled(isScrollDisabled)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
			.alert("Empty Setlists", isPresented: $isShowingEmptyPlaylistAlert) {
                Button("Add Exercise") {
                    showAddExerciseView = true
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("There is nothing in the set list. \n Please add some exercises.")
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        SoundManager.instance.volume = promptVolume
                        timer.settings.didChange = true
                        dismiss()
                    } label: {
                        if #available(iOS 26.0, *) {
                            Image(systemName: "chevron.left")
                                .foregroundStyle(.green)
                        } else {
                            Image(systemName: "chevron.left")
                                .foregroundStyle(.green)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Save changes and return to set list view")
                }
            }
        }
		.fullScreenCover(isPresented: $showAddExerciseView,
						 onDismiss: {
			if !playlist.isEmpty {
				isPlaylistActive = true
			}
		},
						 content: {
			NavigationStack {
				AddExerciseView()
					.navigationBarBackButtonHidden()
			}
		})
        
        .onAppear {
            timer.reset()
        }
        
        .onChange(of: isPlaylistActive, initial: false) {
			if isPlaylistActive && playlist.isEmpty {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
					isShowingEmptyPlaylistAlert = true
                    isPlaylistActive = false
				}
            }
        }
    }
}





#Preview {
    SettingsView()
        .environment(StretchTimer())
//        .modelContainer(previewContainer)
}
