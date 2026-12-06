//
//  MusicVideosView.swift
//  ITunesApp
//
//  Mostramos la búsqueda de videoclips, ordenamos los resultados
//  y permitimos consultar los favoritos.
//

import SwiftUI

struct MusicVideosView: View {

    // Guardamos el texto que introduce el usuario en el buscador.
    @State private var searchText: String = ""
    
    // Controlamos si está abierta la hoja de favoritos.
    @State private var showFavorites = false
    
    // Guardamos el criterio y el sentido de la ordenación.
    @State private var sortOption: SortOption = .relevance
    @State private var sortOrder: SortOrder = .ascending
    
    // Accedemos al ViewModel compartido para buscar videoclips y consultar favoritos.
    @Environment(MusicStore.self) private var store

    let title: String

    // MARK: - Contenido de la vista
    var body: some View {
        
        Group {
            // Elegimos qué mostrar según el estado de la búsqueda.
            switch store.musicVideosState {
                
            case .idle:
                // Indicamos cómo iniciar una búsqueda.
                SearchStateComponent(
                    icon: "play.rectangle",
                    title: "Type to search",
                    message: "Search by title or artist, then tap Search."
                )
                
            case .loading:
                // Mostramos el indicador de carga mientras esperamos la respuesta.
                SearchStateComponent(
                    icon: "play.rectangle",
                    title: "Loading",
                    message: "Searching for music videos...",
                    isLoading: true
                )
                
            case .loaded(let videos):
                // Mostramos los resultados en el orden seleccionado.
                List(store.sortedMusicVideos(videos, by: sortOption, order: sortOrder)) { video in
                    // Usamos la fila reutilizable y abrimos el detalle al pulsarla.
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
                // Avisamos de que la búsqueda ha terminado sin coincidencias.
                SearchStateComponent(
                    icon: "magnifyingglass",
                    title: "No results found",
                    message: "Try searching for another music video or artist."
                )
                
            case .error(let message):
                // Mostramos el mensaje del error y ofrecemos repetir la búsqueda.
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
        // Vinculamos el buscador con el texto guardado en searchText.
        .searchable(
            text: $searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search by title or artist"
        )
        // Lanzamos la consulta cuando el usuario confirma la búsqueda.
        .onSubmit(of: .search) {
            store.getMusicVideos(searchText)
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
                    // Desactivamos el selector al ordenar por relevancia para conservar el orden de la API.
                    .disabled(sortOption == .relevance)
                    
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                }
                .tint(Color.accentColor)
                .accessibilityLabel("Sort results")
            }
            
            // Abrimos la hoja de favoritos al pulsar el corazón.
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
                    // Mostramos un aviso cuando todavía no hay favoritos.
                    if store.favoriteVideos.isEmpty {
                        ContentUnavailableView("No favorite music videos yet", systemImage: "heart")
                        // Mostramos el título y el artista de cada videoclip favorito.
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
                    // Cerramos la hoja al poner showFavorites en false.
                    Button("Close") { showFavorites = false }
                }
            }
        }
    }
}

// MARK: - Vista previa
#Preview {
    // Preparamos la navegación y proporcionamos un MusicStore para la vista previa.
    NavigationStack {
        MusicVideosView(title: "Music Videos")
    }
    .environment(MusicStore())
}
