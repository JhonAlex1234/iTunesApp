//
//  MusicStore.swift
//  ITunesApp
//
//  Created by user306392 on 26/11/26.
//

import Observation
import Foundation

// Opciones para ordenar la búsqueda
enum SortOption: String, CaseIterable {
    case relevance = "Relevance"
    case releaseDate = "Release date"
    case duration = "Duration"
    case price = "Price"
}

// Definir el orden de los resultados
enum SortOrder: String, CaseIterable {
    case ascending = "Ascending"
    case descending = "Descending"
}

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
    
    
    private(set) var favoriteSongs: [Song] =
    MusicStore.loadFavorites(forKey: "favoriteSongs")
    
    private(set) var favoriteVideos: [MusicVideo] =
    MusicStore.loadFavorites(forKey: "favoriteVideos")
    
    func toggleFavorite(_ song: Song) {
        if let index = favoriteSongs.firstIndex(where: { $0.id == song.id }) {
            favoriteSongs.remove(at: index)
        } else {
            favoriteSongs.append(song)
        }

        saveFavorites(favoriteSongs, forKey: "favoriteSongs")
    }

    func toggleFavorite(_ video: MusicVideo) {
        if let index = favoriteVideos.firstIndex(where: { $0.id == video.id }) {
            favoriteVideos.remove(at: index)
        } else {
            favoriteVideos.append(video)
        }

        saveFavorites(favoriteVideos, forKey: "favoriteVideos")
    }

    private static func loadFavorites<Item: Decodable>(forKey key: String) -> [Item] {
        guard let data = UserDefaults.standard.data(forKey: key) else {
            return []
        }

        return (try? JSONDecoder().decode([Item].self, from: data)) ?? []
    }

    private func saveFavorites<Item: Encodable>(_ items: [Item], forKey key: String) {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
    
    func sortedSongs(
        _ songs: [Song],
        by option: SortOption,
        order: SortOrder
    ) -> [Song] {

        switch option {
        case .relevance:
            return songs

        case .releaseDate:
            return songs.sorted {
                order == .ascending
                    ? $0.releaseDate < $1.releaseDate
                    : $0.releaseDate > $1.releaseDate
            }

        case .duration:
            return songs.sorted {
                order == .ascending
                    ? $0.trackTimeMillis < $1.trackTimeMillis
                    : $0.trackTimeMillis > $1.trackTimeMillis
            }

        case .price:
            return songs.sorted {
                order == .ascending
                    ? $0.trackPrice < $1.trackPrice
                    : $0.trackPrice > $1.trackPrice
            }
        }
    }

    func sortedMusicVideos(
        _ videos: [MusicVideo],
        by option: SortOption,
        order: SortOrder
    ) -> [MusicVideo] {

        switch option {
        case .relevance:
            return videos

        case .releaseDate:
            return videos.sorted {
                order == .ascending
                    ? $0.releaseDate < $1.releaseDate
                    : $0.releaseDate > $1.releaseDate
            }

        case .duration:
            return videos.sorted {
                guard let first = $0.trackTimeMillis else {
                    return false
                }

                guard let second = $1.trackTimeMillis else {
                    return true
                }

                return order == .ascending
                    ? first < second
                    : first > second
            }

        case .price:
            return videos.sorted {
                guard let first = $0.trackPrice else {
                    return false
                }

                guard let second = $1.trackPrice else {
                    return true
                }

                return order == .ascending
                    ? first < second
                    : first > second
            }
        }
    }

    private func sortByReleaseDate<T>(
        _ items: [T],
        date: (T) -> String
    ) -> [T] {
        let formatter = ISO8601DateFormatter()

        return items.sorted {
            (formatter.date(from: date($0)) ?? Date.distantPast) >
            (formatter.date(from: date($1)) ?? Date.distantPast)
        }
    }
}
