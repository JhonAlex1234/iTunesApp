//
//  SongsView.swift
//  ITunesApp
//
//  Created by user306392 on 25/11/26.
//

import SwiftUI

struct SongsView: View {

    // Variable para buscar canciones
    @State private var searchText: String = ""
    
    @State private var showFavorites = false
    @State private var sortOption: SortOption = .relevance
    @State private var sortOrder: SortOrder = .ascending
    
    // ViewModel de la música
    @Environment(MusicStore.self) private var store

    let title: String

    var body: some View {

        Group {

            switch store.songsState {

            case .idle:

                SearchStateComponent(
                    icon: "music.note",
                    title: "Type to search",
                    message: "Search by title or artist, then tap Search."
                )

            case .loading:

                SearchStateComponent(
                    icon: "music.note",
                    title: "Loading",
                    message: "Searching for songs...",
                    isLoading: true
                )

            case .loaded(let songs):

                List(store.sortedSongs(songs, by: sortOption, order: sortOrder)) { song in

                    NavigationLink(
                        destination: SongDetailView(song: song)
                    ) {

                        MusicRowComponent(
                            trackName: song.trackName,
                            artistName: song.artistName,
                            secondaryText: song.collectionName,
                            artworkUrl100: song.artworkUrl100
                        )
                    }
                }

            case .empty:

                SearchStateComponent(
                    icon: "magnifyingglass",
                    title: "No results found",
                    message: "Try searching for another song or artist."
                )

            case .error(let message):

                SearchStateComponent(
                    icon: "exclamationmark.triangle",
                    title: "Error",
                    message: message,
                    buttonTitle: "Try again",
                    action: {
                        store.getSongs(searchText)
                    }
                )
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .searchable(
            text: $searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search by title or artist"
        )
        .onSubmit(of: .search) {
            store.getSongs(searchText)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Picker("Sort by", selection: $sortOption) {
                        ForEach(SortOption.allCases, id: \.self) { option in
                            Text(option.rawValue)
                                .tag(option)
                        }
                    }

                    Divider()

                    Picker("Sort order", selection: $sortOrder) {
                        ForEach(SortOrder.allCases, id: \.self) { order in
                            Text(order.rawValue)
                                .tag(order)
                        }
                    }
                    .disabled(sortOption == .relevance)

                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                }
                .tint(Color.accentColor)
                .accessibilityLabel("Sort results")
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button("Favorites", systemImage: "heart") {
                    showFavorites = true
                }
                .tint(Color.accentColor)
            }
        }
        .sheet(isPresented: $showFavorites) {
            NavigationStack {
                Group {
                    if store.favoriteSongs.isEmpty {
                        ContentUnavailableView("No favorite songs yet", systemImage: "heart")
                    } else {
                        List(store.favoriteSongs) { song in
                            NavigationLink {
                                SongDetailView(song: song)
                            } label: {
                                VStack(alignment: .leading) {
                                    Text(song.trackName)
                                    Text(song.artistName)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
                .navigationTitle("Favorite Songs")
                .toolbar {
                    Button("Close") {
                        showFavorites = false
                    }
                }
            }
        }    }
}

#Preview {

    NavigationStack {
        SongsView(title: "Songs")
    }
    .environment(MusicStore())
}
