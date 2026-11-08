//
//  PlaylistView.swift
//  StretchAndRelease
//
//  Created by Lucas Barker on 2/26/26.
//

import SwiftUI
import SwiftData

struct PlaylistView: View {
    //Environment properties
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.accessibilityDifferentiateWithoutColor) var differentiateWithoutColor
    @Environment(\.dynamicTypeSize) var sizeCategory
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    @Environment(\.verticalSizeClass) var verticalSizeClass
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) var modelContext
    
    // Properties stored in UserDefaults
    @AppStorage("stretch") private var totalStretch = 10
    @AppStorage("rest") private var totalRest = 5
    @AppStorage("reps") private var totalReps = 3
    @AppStorage("playlist") private var isPlaylistActive = false
    
    //SwiftData property
    @Query(sort: \PlaylistItem.index) var playlist: [PlaylistItem]
    
    //State properties
    @State private var name: String = ""
    @State private var stretchDuration: Int = 0
    @State private var restDuration: Int = 0
    @State private var repsNumber: Int = 0
    @State private var isShowingActive = false
    @State private var isPlaylistInactive = false
    @State private var selection: Int = 0
    
    //Define columns for LazyVGrid
    private let playlistColumns: [GridItem] = [
        GridItem(.flexible(minimum: 150), alignment: .leading),
        GridItem(.fixed(60), alignment: .center),
        GridItem(.fixed(60), alignment: .center),
        GridItem(.fixed(70), alignment: .center),
    ]
    
    
    //variable for determining landscape vs portrait view
    var isDeviceLandscape: Bool {
        if horizontalSizeClass == .regular && verticalSizeClass == .compact {
            return true
        } else {
            return false
        }
    }
    
    //The manager SwiftData actually registers against.
    private var undoManager: UndoManager? { modelContext.undoManager }
    
    var body: some View {
        NavigationSplitView {
            
        } detail: {
            
        }
        
//        NavigationStack {
//            ZStack {
//                Color.clear.gradientBackground()
//                
//                if !playlist.isEmpty {
//                    VStack {
//                        List {
//                            Section(header: playlistHeaderView(columns: playlistColumns)) {
//                                ForEach(playlist) { exercise in
//                                    NavigationLink {
//                                        EditExerciseView(playlistItem: exercise)
//                                            .navigationBarBackButtonHidden()
//                                    } label: {
//                                        PlaylistRowView(item: exercise, columns: playlistColumns)
//                                    }
//                                    .navigationLinkIndicatorVisibility(.hidden)
//                                    .accessibilityLabel("Edit \(exercise.name ?? "exercise")")
//                                    .listRowBackground(Color.clear)
//                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
//                                        Button(role: .destructive) {
//                                            delete(exercise)
//                                        } label: {
//                                            Label("Delete", systemImage: "trash")
//                                                .tint(.red)
//                                                .accessibilityLabel("Delete \(exercise.name ?? "exercise")")
//                                                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
//                                        }
//                                    }
//                                }
//                                .onMove(perform: move)
//                            }
//                        }
//                        .listStyle(.plain)
//                        .scrollContentBackground(.hidden)
//                        .safeAreaPadding(.leading, 15.0)
//                        
//                        HStack {
//                            NavigationLink {
//                                AddExerciseView()
//                                    .navigationBarBackButtonHidden()
//                            } label: {
//                                if #available(iOS 26.0, *) {
//                                    Image(systemName: "plus.circle.fill")
//                                        .font(.largeTitle)
//                                        .foregroundStyle(.green)
//                                        .glassEffect()
//                                        .accessibilityLabel("Add exercise")
//                                } else {
//                                    Image(systemName: "plus.circle.fill")
//                                        .font(.largeTitle)
//                                        .foregroundStyle(.green)
//                                        .accessibilityLabel("Add exercise")
//                                }
//                            }
//                            .buttonStyle(.plain)
//                            
//                            Spacer()
//                        }
//                        .padding(.horizontal, 25)
//                        .padding(.bottom, 25)
//                    }
//                } else {
//                    VStack {
//                        ContentUnavailableView {
//                            Label("Playlist is Empty", systemImage: "plus.circle")
//                                .font(.largeTitle)
//                                .padding(.bottom)
//                        } description: {
//                            Text("Press ADD to add a stretch to your playlist")
//                                .font(.title2)
//                                .foregroundStyle(colorScheme == .dark ? .white : .black)
//                        }
//                        
//                        NavigationLink {
//                            AddExerciseView()
//                                .navigationBarBackButtonHidden()
//                        } label: {
//                            if #available(iOS 26.0, *) {
//                                Image(systemName: "plus.circle.fill")
//                                    .font(.largeTitle)
//                                    .foregroundStyle(.green)
//                                    .glassEffect()
//                                    .accessibilityLabel("Add exercise")
//                            } else {
//                                Image(systemName: "plus.circle.fill")
//                                    .font(.largeTitle)
//                                    .foregroundStyle(.green)
//                                    .accessibilityLabel("Add exercise")
//                            }
//                        }
//                        .buttonStyle(.plain)
//                    }
//                }
//            }
//            .navigationBarTitleDisplayMode(.inline)
//            .onChange(of: playlist) {
//                if playlist.isEmpty {
//                    isPlaylistActive = false
//                } else {
//                    if !isPlaylistActive {
//                        isPlaylistInactive = true
//                    }
//                }
//            }        }
    }
}

extension PlaylistView {
    private func delete(_ exercise: PlaylistItem) {
        //Capture the name BEFORE deleting -- reading a property off a deleted
        //model is unreliable once the context has tombstoned it.
        let name = exercise.name ?? "Exercise"

        modelContext.delete(exercise)

        //Must come AFTER the mutation -- it names the group SwiftData just opened
        undoManager?.setActionName("Delete \(name)")
    }
    
    private func move(from source: IndexSet, to destination: Int) {
        //creates mutable version of the playlist array
        var mutableList = playlist
        
        //moves the item from source to destination in the list
        mutableList.move(fromOffsets: source, toOffset: destination)
        
        //updates the index poperty of the item to persist position in array
        for(index, item) in mutableList.enumerated() {
            item.index = index
        }
        
        undoManager?.setActionName("Reorder Playlist")
    }
    
}

struct playlistHeaderView: View {
    //Environment properties
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.accessibilityDifferentiateWithoutColor) var differentiateWithoutColor
    @Environment(\.dynamicTypeSize) var sizeCategory
    
    var columns: [GridItem]
    
    var body: some View {
        LazyVGrid(columns: columns) {
            Text("Name")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundStyle(colorScheme == .dark ? .secondary : differentiateWithoutColor ? Color.black : Color.white.opacity(0.7))
                .shadow(color: differentiateWithoutColor ? .clear : .black, radius: 1, x: 2, y: 2)
                .lineLimit(1)
                .padding(.leading, 5)
                .accessibilityLabel("Name")
                .accessibilityHint("The name of the selected sretch")
            
            Text(sizeCategory >= .xLarge ? "S" : "Stretch")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundStyle(differentiateWithoutColor ? Color.black : Color.green)
                .shadow(color: differentiateWithoutColor ? .clear : .black, radius: 1, x: 2, y: 2)
                .lineLimit(1)
                .accessibilityLabel("Stretch Duration")
                .accessibilityHint("The length of time to hold the selected stretch")
            
            Text(sizeCategory >= .xLarge ? "R" : "Rest")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundStyle(differentiateWithoutColor ? Color.black : Color.yellow)
                .shadow(color: differentiateWithoutColor ? .clear : .black, radius: 1, x: 2, y: 2)
                .lineLimit(1)
                .accessibilityLabel("Rest Duration")
                .accessibilityHint("The length of time to rest between stretches")
            
            Text(sizeCategory >= .xLarge ? "R" : "Reps")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundStyle(differentiateWithoutColor ? Color.black : Color.red)
                .shadow(color: differentiateWithoutColor ? .clear : .black, radius: 1, x: 2, y: 2)
                .lineLimit(1)
                .accessibilityLabel("Number of repetitions")
                .accessibilityHint("How many times to perform this stretch in the set")
        }
        .padding(.vertical, 5)
        .safeAreaPadding(.leading, 15.0)

    }
}

#Preview {
    PlaylistView()
        .modelContainer(previewContainer)
//        .modelContainer(for: PlaylistItem.self)
}
