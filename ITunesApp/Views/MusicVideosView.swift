//
//  MusicVideosView.swift
//  ITunesApp
//
//  Created by user306392 on 25/11/26.
//

import SwiftUI

struct MusicVideosView: View {

    // Variable para buscar videoclips
    @State private var searchText: String = ""
    
    @State private var showFavorites = false
    @State private var sortOption: SortOption = .relevance
    @State private var sortOrder: SortOrder = .ascending
    
    // Variable para los vídeos musicales
    @Environment(MusicStore.self) private var store

    let title: String

    var body: some View {

        Group {
            switch store.musicVideosState {

            case .idle:

                SearchStateComponent(
                    icon: "play.rectangle",
                    title: "Type to search",
                    message: "Search by title or artist, then tap Search."
                )

            case .loading:

                SearchStateComponent(
                    icon: "play.rectangle",
                    title: "Loading",
                    message: "Searching for music videos...",
                    isLoading: true
                )

            case .loaded(let videos):

                List(store.sortedMusicVideos(videos, by: sortOption, order: sortOrder)) { video in

                    NavigationLink(destination: MusicVideoDetailView(video: video)) {
                        MusicVideoRowComponent(
                            trackName: video.trackName,
                            artistName: video.artistName,
                            trackTimeMillis: video.trackTimeMillis,
                            artworkUrl100: video.artworkUrl100
                        )
                    }
                }

            case .empty:

                SearchStateComponent(
                    icon: "magnifyingglass",
                    title: "No results found",
                    message: "Try searching for another music video or artist."
                )

            case .error(let message):

                SearchStateComponent(
                    icon: "exclamationmark.triangle",
                    title: "Error",
                    message: message,
                    buttonTitle: "Try again",
                    action: {
                        store.getMusicVideos(searchText)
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
            store.getMusicVideos(searchText)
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
                    if store.favoriteVideos.isEmpty {
                        ContentUnavailableView("No favorite music videos yet", systemImage: "heart")
                    } else {
                        List(store.favoriteVideos) { video in
                            NavigationLink {
                                MusicVideoDetailView(video: video)
                            } label: {
                                VStack(alignment: .leading) {
                                    Text(video.trackName)
                                    Text(video.artistName)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
                .navigationTitle("Favorites")
                .toolbar {
                    Button("Close") { showFavorites = false }
                }
            }
        }    }
}

#Preview {
    NavigationStack {
        MusicVideosView(title: "Music Videos")
    }
    .environment(MusicStore())
}
