//
//  SongsView.swift
//
//  Mostramos la búsqueda de canciones, ordenamos los resultados
//  y permitimos consultar las canciones favoritas.
//

import SwiftUI

struct SongsView: View {

    // Guardamos el texto que introduce el usuario en el buscador.
    @State private var searchText: String = ""
    
    // Controlamos si está abierta la hoja de favoritas.
    @State private var showFavorites = false
    
    // Guardamos el criterio y el sentido de la ordenación.
    @State private var sortOption: SortOption = .relevance
    @State private var sortOrder: SortOrder = .ascending
    
    // Accedemos al ViewModel compartido para buscar canciones y consultar favoritas.
    @Environment(MusicStore.self) private var store

    let title: String
    
    // MARK: - Contenido de la vista
    var body: some View {
        Group {
            // Elegimos qué mostrar según el estado de la búsqueda.
            switch store.songsState {
                
            case .idle:
                // Indicamos al usuario cómo iniciar una búsqueda.
                SearchStateComponent(
                    icon: "music.note",
                    title: "Type to search",
                    message: "Search by title or artist, then tap Search."
                )
                
            case .loading:
                // Mostramos un indicador de carga mientras esperamos la respuesta.
                SearchStateComponent(
                    icon: "music.note",
                    title: "Loading",
                    message: "Searching for songs...",
                    isLoading: true
                )
                
            case .loaded(let songs):
                // Mostramos las canciones según el criterio y el orden seleccionados.
                List(store.sortedSongs(songs, by: sortOption, order: sortOrder)) { song in
                    // Abrimos el detalle al pulsar una fila de la lista.
                    NavigationLink(
                        destination: SongDetailView(song: song)
                    ) {
                        // Mostramos la carátula, el título, el artista y el álbum.
                        MusicRowComponent(
                            trackName: song.trackName,
                            artistName: song.artistName,
                            secondaryText: song.collectionName,
                            artworkUrl100: song.artworkUrl100
                        )
                    }
                }
                
            case .empty:
                // Avisamos de que la búsqueda ha terminado sin coincidencias.
                SearchStateComponent(
                    icon: "magnifyingglass",
                    title: "No results found",
                    message: "Try searching for another song or artist."
                )
                
            case .error(let message):
                // Mostramos el mensaje del error y ofrecemos repetir la consulta.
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
        // Vinculamos el buscador con searchText para mantener actualizado el texto.
        .searchable(
            text: $searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search by title or artist"
        )
        // Lanzamos la consulta cuando el usuario confirma la búsqueda.
        .onSubmit(of: .search) {
            store.getSongs(searchText)
        }
        .toolbar {
            // Colocamos el menú de ordenación en la barra superior.
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    // Vinculamos el primer selector con el criterio de ordenación.
                    Picker("Sort by", selection: $sortOption) {
                        ForEach(SortOption.allCases, id: \.self) { option in
                            Text(option.rawValue)
                                .tag(option)
                        }
                    }
                    
                    Divider()
                    
                    // Vinculamos el segundo selector con el orden ascendente o descendente.
                    Picker("Sort order", selection: $sortOrder) {
                        ForEach(SortOrder.allCases, id: \.self) { order in
                            Text(order.rawValue)
                                .tag(order)
                        }
                    }
                    // Desactivamos el selector con relevancia porque conservamos el orden de la API.
                    .disabled(sortOption == .relevance)
                    
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                }
                .tint(Color.accentColor)
                .accessibilityLabel("Sort results")
            }
            
            // Abrimos la hoja de favoritas al pulsar el corazón.
            ToolbarItem(placement: .topBarTrailing) {
                Button("Favorites", systemImage: "heart") {
                    showFavorites = true
                }
                .tint(Color.accentColor)
            }
        }
        // Presentamos la hoja mientras showFavorites sea true.
        .sheet(isPresented: $showFavorites) {
            // Añadimos navegación dentro de la hoja para poder abrir el detalle.
            NavigationStack {
                Group {
                    if store.favoriteSongs.isEmpty {
                        // Mostramos un aviso si todavía no hay canciones favoritas.
                        ContentUnavailableView("No favorite songs yet", systemImage: "heart")
                    } else {
                        // Mostramos el título y el artista de cada canción favorita.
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
                    // Cerramos la hoja al poner showFavorites en false.
                    Button("Close") {
                        showFavorites = false
                    }
                }
            }
        }
    }
}


// MARK: - Vista previa
#Preview {
    // Preparamos la navegación y proporcionamos un MusicStore para la vista previa.
    NavigationStack {
        SongsView(title: "Songs")
    }
    .environment(MusicStore())
}
