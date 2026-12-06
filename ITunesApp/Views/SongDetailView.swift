//
//  SongDetailView.swift
//  ITunesApp
//
//  Mostramos la carátula y los datos de una canción y permitimos
//  marcarla o desmarcarla como favorita.
//

import SwiftUI

struct SongDetailView: View {
    
    // Accedemos al MusicStore compartido para consultar y modificar los favoritos.
    @Environment(MusicStore.self) private var musicStore
    
    let song: Song

    // MARK: - Vista de detalle
    var body: some View {
        // Permitimos desplazar el contenido si no cabe en la pantalla.
        ScrollView {
            
            VStack(spacing: 24) {
                // Cargamos la carátula desde su URL y usamos un indicador como marcador de posición.
                AsyncImage(url: URL(string: song.artworkUrl100)) { image in
                    image
                        .resizable()
                        .scaledToFit()
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 250, height: 250)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                
                // Destacamos el título de la canción y mostramos el artista debajo.
                VStack(spacing: 6) {
                    
                    Text(song.trackName)
                        .font(.largeTitle)
                        .bold()
                    
                    Text(song.artistName)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)
                
                // Agrupamos el género, la fecha, el álbum, la duración y el precio.
                VStack(alignment: .leading, spacing: 8) {
                    
                    Text("INFORMATION")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.leading, 12)
                    
                    VStack(spacing: 0) {
                        
                        row("Genre", song.primaryGenreName)
                        
                        Divider()
                        
                        row("Release date", releaseDate)
                        
                        Divider()
                        
                        row("Album", song.collectionName)
                        
                        Divider()
                        
                        row("Duration", duration)
                        
                        Divider()
                        // Mostramos el precio con dos decimales y su código de moneda.
                        row(
                            "Price",
                            "\(song.trackPrice.formatted(.number.precision(.fractionLength(2)))) \(song.currency)"
                        )
                    }
                    .padding(.horizontal, 16)
                    .background(
                        Color(.secondarySystemGroupedBackground)
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 16)
                    )
                }
            }
            .frame(maxWidth: .infinity)
            .padding(20)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Song Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // Colocamos el botón de favoritos al final de la barra superior.
            ToolbarItem(placement: .topBarTrailing) {
                // Comprobamos si la lista de favoritas contiene una canción con el mismo id.
                let isFavorite = musicStore.favoriteSongs.contains { $0.id == song.id }
                
                Button {
                    // Añadimos o quitamos la canción de favoritos al pulsar el botón.
                    musicStore.toggleFavorite(song)
                } label: {
                    // Mostramos el corazón relleno si la canción ya está guardada.
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(Color.accentColor)
                }
            }
        }
    }

    
    // MARK: - Formato de la duración
    private var duration: String {
        // Convertimos los milisegundos en segundos enteros.
        let seconds = song.trackTimeMillis / 1000
        
        // Mostramos los minutos y los segundos, con dos cifras para los segundos.
        return String(
            format: "%d:%02d",
            seconds / 60,
            seconds % 60
        )
    }

    
    // MARK: - Formato de la fecha de lanzamiento
    private var releaseDate: String {

        let formatter = ISO8601DateFormatter()

        // Leemos la fecha de la API y mostramos el día, el mes abreviado y el año.
        if let date = formatter.date(from: song.releaseDate) {
            return date.formatted(
                .dateTime.day().month(.abbreviated).year()
                    .locale(Locale(identifier: "en_GB"))
            )
        }
        // Mostramos el texto original si no podemos interpretar la fecha.
        return song.releaseDate
    }

    
    // MARK: - Fila de información
    private func row(_ label: String, _ value: String) -> some View {
        // Separamos la etiqueta de su valor y alineamos el valor a la derecha.
        HStack {

            Text(label)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .fontWeight(.medium)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
        .padding(.vertical, 14)
    }
}
