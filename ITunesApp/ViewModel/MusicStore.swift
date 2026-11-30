//
//  MusicStore.swift
//  ITunesApp
//
//  Created by user306392 on 26/11/26.
//

import Observation
import Foundation

@Observable
class MusicStore {

    private(set) var songsState: APIState<Song> = .idle
    private(set) var musicVideosState: APIState<MusicVideo> = .idle

    func getSongs(_ searchText: String) {

        let trimmedText = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard trimmedText.isEmpty == false else {
            songsState = .idle
            return
        }

        songsState = .loading

        Task {
            do {
                let songs = try await APIService.fetchSongs(
                    searchText: trimmedText
                )

                if songs.isEmpty {
                    songsState = .empty
                } else {
                    songsState = .loaded(songs)
                }

            } catch {
                songsState = .error(error.localizedDescription)
            }
        }
    }
    
    func getMusicVideos(_ searchText: String) {
        let trimmedText = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard trimmedText.isEmpty == false else {
            musicVideosState = .idle
            return
        }

        musicVideosState = .loading

        Task {
            do {
                let videos = try await APIService.fetchMusicVideos(
                    searchText: trimmedText
                )

                if videos.isEmpty {
                    musicVideosState = .empty
                } else {
                    musicVideosState = .loaded(videos)
                }

            } catch {
                musicVideosState = .error(error.localizedDescription)
            }
        }
    }
}
