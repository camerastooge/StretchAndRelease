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
    @Environment(
        \.accessibilityDifferentiateWithoutColor
    ) var differentiateWithoutColor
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
    @State private var selectedID: PlaylistItem.ID?
    @State private var isShowingAddExerciseView = false
    @State private var preferredColumn: NavigationSplitViewColumn = .sidebar
    @State private var isShowingHelpView: Bool = false
    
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
        NavigationSplitView(preferredCompactColumn: $preferredColumn) {
            List(playlist, selection: $selectedID) { item in
                if let name = item.name {
                    Text(name)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                delete(item)
                            } label: {
                                Label("Delete", systemImage: "trash")
                                    .tint(.red)
                                    .accessibilityLabel(
                                        "Delete \(item.name ?? "exercise")"
                                    )
                                    .dynamicTypeSize(
                                        ...DynamicTypeSize.xxxLarge
                                    )
                            }
                        }
                }
            }
            .toolbar {
                ToolbarItem {
                    Button {
                        isShowingHelpView.toggle()
                    } label: {
                        if #available(iOS 26.0, *) {
                            Image(systemName: "questionmark.circle")
                                .foregroundStyle(.blue)
                                .glassEffect()
                                .accessibilityLabel("Show help")
                        } else {
                            Image(systemName: "questionmark.circle")
                                .accessibilityLabel("Show help")
                        }
                    }
                }
                
                if #available(iOS 26.0, *) {
                    ToolbarSpacer()
                }
                
                ToolbarItem {
                    NavigationLink {
                        SettingsView()
                            .navigationBarBackButtonHidden()
                    } label: {
                        if #available(iOS 26.0, *) {
                            Image(systemName: "gear")
                                .foregroundStyle(.blue)
                                .glassEffect()
                        } else {
                            Image(systemName: "gear")
                        }
                    }
                    .accessibilityLabel("Show Settings")
                }
                
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        isShowingAddExerciseView = true
                    } label: {
                        if #available(iOS 26.0, *) {
                            Label("Add", systemImage: "plus.circle")
                                .foregroundStyle(.green)
                                .glassEffect()
                        } else {
                            Label("Add", systemImage: "plus.circle")
                                .foregroundStyle(.green)
                        }
                    }
                    .accessibilityLabel("Add a stretch to the set list")
                    .buttonStyle(.plain)
                }
            }
        } detail: {
            if let exercise = playlist.first(where: { $0.id == selectedID}) {
                EditExerciseView(playlistItem: exercise)
                    .id(exercise.id)
            } else {
                ContentUnavailableView(
                    "No exercise selected",
                    systemImage: "plus.circle",
                    description: Text(
                        "Select a stretch from the list or tap the add button."
                    )
                )
            }
                
        }
        .sheet(isPresented: $isShowingAddExerciseView) {
            AddExerciseView()
                .navigationBarBackButtonHidden()
        }
        .onChange(of: selectedID) {
            if selectedID != nil {
                preferredColumn = .detail
            }
        }
        .onChange(of: playlist) {
            if playlist.isEmpty {
                isPlaylistActive = false
            } else {
                if !isPlaylistActive {
                    isPlaylistActive = true
                }
            }
        }
    }
}

extension PlaylistView {
    private func delete(_ exercise: PlaylistItem) {
        //Capture the name BEFORE deleting -- reading a property off a deleted
        //model is unreliable once the context has tombstoned it.
        let name = exercise.name ?? "Exercise"
        let wasSelected = selectedID

        modelContext.delete(exercise)

        //Must come AFTER the mutation -- it names the group SwiftData just opened
        undoManager?.setActionName("Delete \(name)")
        
        //reset selected id
        if wasSelected != nil, horizontalSizeClass == .regular {
            selectedID = playlist.first?.id
        } else {
            selectedID = nil
        }
    }
    
    //    private func move(from source: IndexSet, to destination: Int) {
    //        //creates mutable version of the playlist array
    //        var mutableList = playlist
    //        
    //        //moves the item from source to destination in the list
    //        mutableList.move(fromOffsets: source, toOffset: destination)
    //        
    //        //updates the index poperty of the item to persist position in array
    //        for(index, item) in mutableList.enumerated() {
    //            item.index = index
    //        }
    //        
    //        undoManager?.setActionName("Reorder Playlist")
    //    }
    
}

struct playlistHeaderView: View {
    //Environment properties
    @Environment(\.colorScheme) var colorScheme
    @Environment(
        \.accessibilityDifferentiateWithoutColor
    ) var differentiateWithoutColor
    @Environment(\.dynamicTypeSize) var sizeCategory
    
    var columns: [GridItem]
    
    var body: some View {
        LazyVGrid(columns: columns) {
            Text("Name")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundStyle(
                    colorScheme == .dark ? .secondary : differentiateWithoutColor ? Color.black : Color.white
                        .opacity(0.7)
                )
                .shadow(
                    color: differentiateWithoutColor ? .clear : .black,
                    radius: 1,
                    x: 2,
                    y: 2
                )
                .lineLimit(1)
                .padding(.leading, 5)
                .accessibilityLabel("Name")
                .accessibilityHint("The name of the selected sretch")
            
            Text(sizeCategory >= .xLarge ? "S" : "Stretch")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundStyle(
                    differentiateWithoutColor ? Color.black : Color.green
                )
                .shadow(
                    color: differentiateWithoutColor ? .clear : .black,
                    radius: 1,
                    x: 2,
                    y: 2
                )
                .lineLimit(1)
                .accessibilityLabel("Stretch Duration")
                .accessibilityHint(
                    "The length of time to hold the selected stretch"
                )
            
            Text(sizeCategory >= .xLarge ? "R" : "Rest")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundStyle(
                    differentiateWithoutColor ? Color.black : Color.yellow
                )
                .shadow(
                    color: differentiateWithoutColor ? .clear : .black,
                    radius: 1,
                    x: 2,
                    y: 2
                )
                .lineLimit(1)
                .accessibilityLabel("Rest Duration")
                .accessibilityHint(
                    "The length of time to rest between stretches"
                )
            
            Text(sizeCategory >= .xLarge ? "R" : "Reps")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundStyle(
                    differentiateWithoutColor ? Color.black : Color.red
                )
                .shadow(
                    color: differentiateWithoutColor ? .clear : .black,
                    radius: 1,
                    x: 2,
                    y: 2
                )
                .lineLimit(1)
                .accessibilityLabel("Number of repetitions")
                .accessibilityHint(
                    "How many times to perform this stretch in the set"
                )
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
