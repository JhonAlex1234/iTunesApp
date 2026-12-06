//
//  MusicStore.swift
//  ITunesApp
//
//  Gestionamos las búsquedas, los favoritos y la ordenación
//  de canciones y videoclips.
//

import Observation
import Foundation

// Definimos los criterios de ordenación disponibles.
enum SortOption: String, CaseIterable {
    case relevance = "Relevance"
    case releaseDate = "Release date"
    case duration = "Duration"
    case price = "Price"
}

// Definimos el sentido de la ordenación.
enum SortOrder: String, CaseIterable {
    case ascending = "Ascending"
    case descending = "Descending"
}

// Usamos @Observable para que SwiftUI actualice las vistas que leen estos datos.
@Observable
class MusicStore {
    
    // Mantenemos un estado de búsqueda independiente para cada pestaña.
    private(set) var songsState: APIState<Song> = .idle
    private(set) var musicVideosState: APIState<MusicVideo> = .idle
    
    // MARK: - Búsqueda de canciones
    func getSongs(_ searchText: String) {
        // Quitamos los espacios y saltos de línea de los extremos del texto.
        let trimmedText = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        // Consultamos la API solo si hay texto de búsqueda.
        guard trimmedText.isEmpty == false else {
            songsState = .idle
            return
        }
        
        // Indicamos que la consulta está en curso.
        songsState = .loading
        
        // Iniciamos una tarea asíncrona para esperar la respuesta de la API sin bloquear la interfaz.
        Task {
            do {
                let songs = try await APIService.fetchSongs(
                    searchText: trimmedText
                )
                // Actualizamos el estado según si hemos recibido resultados.
                if songs.isEmpty {
                    songsState = .empty
                } else {
                    songsState = .loaded(songs)
                }
            } catch {
                // Guardamos el mensaje del error para mostrarlo en la vista.
                songsState = .error(error.localizedDescription)
            }
        }
    }
    
    // MARK: - Búsqueda de videoclips
    func getMusicVideos(_ searchText: String) {
        // Quitamos los espacios y saltos de línea de los extremos del texto.
        let trimmedText = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        // Consultamos la API solo si hay texto de búsqueda.
        guard trimmedText.isEmpty == false else {
            musicVideosState = .idle
            return
        }
        
        // Indicamos que la consulta está en curso.
        musicVideosState = .loading
        
        // Iniciamos una tarea asíncrona para esperar la respuesta de la API sin bloquear la interfaz.
        Task {
            do {
                let videos = try await APIService.fetchMusicVideos(
                    searchText: trimmedText
                )
                // Actualizamos el estado según si hemos recibido resultados.
                if videos.isEmpty {
                    musicVideosState = .empty
                } else {
                    musicVideosState = .loaded(videos)
                }
            } catch {
                // Guardamos el mensaje del error para mostrarlo en la vista.
                musicVideosState = .error(error.localizedDescription)
            }
        }
    }
    
    // Recuperamos ambas listas de favoritos al crear MusicStore.
    private(set) var favoriteSongs: [Song] =
    MusicStore.loadFavorites(forKey: "favoriteSongs")
    
    private(set) var favoriteVideos: [MusicVideo] =
    MusicStore.loadFavorites(forKey: "favoriteVideos")
    
    // MARK: - Marcar o desmarcar una canción favorita
    func toggleFavorite(_ song: Song) {
        // Buscamos la canción por su id para decidir si la quitamos o la añadimos.
        if let index = favoriteSongs.firstIndex(where: { $0.id == song.id }) {
            favoriteSongs.remove(at: index)
        } else {
            favoriteSongs.append(song)
        }
        // Guardamos la lista actualizada de canciones favoritas.
        saveFavorites(favoriteSongs, forKey: "favoriteSongs")
    }

    // MARK: - Marcar o desmarcar un videoclip favorito
    func toggleFavorite(_ video: MusicVideo) {
        // Aplicamos la misma comprobación en la lista de videoclips.
        if let index = favoriteVideos.firstIndex(where: { $0.id == video.id }) {
            favoriteVideos.remove(at: index)
        } else {
            favoriteVideos.append(video)
        }
        // Guardamos la lista actualizada de videoclips favoritos.
        saveFavorites(favoriteVideos, forKey: "favoriteVideos")
    }
    
    // MARK: - Recuperar favoritos
    private static func loadFavorites<Item: Decodable>(forKey key: String) -> [Item] {
        // Buscamos los datos por su clave y devolvemos un array vacío si no existen.
        guard let data = UserDefaults.standard.data(forKey: key) else {
            return []
        }
        // Reconstruimos el array desde el JSON y devolvemos [] si falla la lectura.
        return (try? JSONDecoder().decode([Item].self, from: data)) ?? []
    }

    // MARK: - Guardar favoritos
    private func saveFavorites<Item: Encodable>(_ items: [Item], forKey key: String) {
        // Convertimos el array a JSON y lo guardamos en UserDefaults si se puede codificar.
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
    
    // MARK: - Ordenar canciones
    func sortedSongs(_ songs: [Song], by option: SortOption, order: SortOrder) -> [Song] {
        // Elegimos qué propiedad comparar y en qué sentido hacerlo.
        switch option {
        // Conservamos el orden en que llegaron los resultados.
        case .relevance:
            return songs
        // Ordenamos por fecha de lanzamiento, de la más antigua a la más reciente o al revés.
        case .releaseDate:
            return songs.sorted {
                order == .ascending
                    ? $0.releaseDate < $1.releaseDate
                    : $0.releaseDate > $1.releaseDate
            }
        // Comparamos la duración en milisegundos para ordenar de menor a mayor o al revés.
        case .duration:
            return songs.sorted {
                order == .ascending
                    ? $0.trackTimeMillis < $1.trackTimeMillis
                    : $0.trackTimeMillis > $1.trackTimeMillis
            }
        // Ordenamos las canciones de menor a mayor precio o al revés.
        case .price:
            return songs.sorted {
                order == .ascending
                    ? $0.trackPrice < $1.trackPrice
                    : $0.trackPrice > $1.trackPrice
            }
        }
    }

    func sortedMusicVideos(_ videos: [MusicVideo], by option: SortOption, order: SortOrder) -> [MusicVideo] {
        // Elegimos qué propiedad comparar y en qué sentido hacerlo.
        switch option {
        // Conservamos el orden en que llegaron los resultados de la API.
        case .relevance:
            return videos
        // Ordenamos por fecha de lanzamiento, de la más antigua a la más reciente o al revés.
        case .releaseDate:
            return videos.sorted {
                order == .ascending
                    ? $0.releaseDate < $1.releaseDate
                    : $0.releaseDate > $1.releaseDate
            }
        // Comparamos la duración en milisegundos para ordenar de menor a mayor o al revés.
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
        // Ordenamos de menor a mayor precio o al revés.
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

    // MARK: - Ordenar por fecha ISO 8601
    private func sortByReleaseDate<T>(_ items: [T], date: (T) -> String) -> [T] {
        let formatter = ISO8601DateFormatter()
        // Convertimos las fechas a Date y ordenamos de más reciente a más antigua.
        // Usamos Date.distantPast si alguna fecha no se puede interpretar.
        return items.sorted {
            (formatter.date(from: date($0)) ?? Date.distantPast) >
            (formatter.date(from: date($1)) ?? Date.distantPast)
        }
    }
}
