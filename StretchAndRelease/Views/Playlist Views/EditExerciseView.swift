//
//  AddExerciseToPlaylistView.swift
//  StretchAndRelease
//
//  Created by Lucas Barker on 2/26/26.
//

import SwiftUI
import SwiftData

struct EditExerciseView: View {
    //Environment properties
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.accessibilityDifferentiateWithoutColor) var differentiateWithoutColor
    @Environment(\.dynamicTypeSize) var sizeCategory
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) var modelContext
    
    @State var name = ""
    @State var stretch = 10
    @State var rest = 5
    @State var reps = 3
    
    @Bindable var playlistItem: PlaylistItem
    
    @ScaledMetric var buttonWidth = 100
    
    var body: some View {
        VStack {
                if !sizeCategory.isAccessibilitySize {
                    PhoneAddExerciseViewTypical(
                        name: $name,
                        stretch: $stretch,
                        rest: $rest,
                        reps: $reps
                    )
                } else {
                    VStack {
                        PhoneAddExerciseViewAccessible(
                            name: $name,
                            stretch: $stretch,
                            rest: $rest,
                            reps: $reps
                        )
                        Spacer()
                    }
                    .padding(.horizontal)
                }
            }
        .background {
            Color.clear.gradientBackground()
                .ignoresSafeArea()
        }
        .navigationTitle("Edit Exercise")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            name = playlistItem.name ?? "Exercise"
            stretch = playlistItem.stretchDuration ?? 10
            rest = playlistItem.restDuration ?? 5
            reps = playlistItem.repsToComplete ?? 3
        }
        .onChange(of: name) {
            playlistItem.name = name
        }
        .onChange(of: stretch) {
            playlistItem.stretchDuration = stretch
        }
        .onChange(of: rest) {
            playlistItem.restDuration = rest
        }
        .onChange(of: reps) {
            playlistItem.repsToComplete = reps
        }
    }
}

#Preview {
    @Previewable @State var item = PlaylistItem.sampleData[0]
    
    EditExerciseView(playlistItem: item)
}
