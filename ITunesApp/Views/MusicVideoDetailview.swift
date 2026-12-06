//
//  MusicVideoDetailView.swift
//  ITunesApp
//
//  Mostramos la información del videoclip, reproducimos su vista previa
//  cuando está disponible y permitimos marcarlo como favorito.
//

import SwiftUI
import AVKit

struct MusicVideoDetailView: View {
    
    // Accedemos al MusicStore compartido para consultar y modificar los favoritos.
    @Environment(MusicStore.self) private var musicStore
    
    let video: MusicVideo
    
    // Mantenemos el reproductor como estado local de la vista.
    @State private var player: AVPlayer?

    // MARK: - Vista de detalle
    var body: some View {
        // Permitimos hacer scroll si el contenido supera la altura de la pantalla.
        ScrollView {

            VStack(spacing: 24) {
                // Mostramos el reproductor si está preparado o la vista alternativa si falta.
                if let player {
                    VideoPlayer(player: player)
                        .aspectRatio(16.0 / 9.0, contentMode: .fit)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 16)
                        )
                } else {
                videoPreview
                }
                
                // Mostramos el título del videoclip y el nombre del artista.
                VStack(spacing: 6) {
                    Text(video.trackName)
                        .font(.largeTitle)
                        .bold()

                    Text(video.artistName)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)
                
                // Agrupamos el género, la fecha, la duración y el precio en filas.
                VStack(alignment: .leading, spacing: 8) {

                    Text("INFORMATION")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.leading, 12)

                    VStack(spacing: 0) {

                        row("Genre", video.primaryGenreName)

                        Divider()

                        row("Release date", releaseDate)

                        Divider()

                        row("Duration", duration)

                        Divider()

                        row("Price", price)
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
        .navigationTitle("Video Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // Colocamos el botón de favoritos al final de la barra superior.
            ToolbarItem(placement: .topBarTrailing) {
                // Comprobamos si el id del videoclip está en la lista de favoritos.
                let isFavorite = musicStore.favoriteVideos.contains { $0.id == video.id }

                Button {
                    // Añadimos o quitamos el videoclip de favoritos al pulsar el corazón.
                    musicStore.toggleFavorite(video)
                } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(Color.accentColor)
                }
            }
        }
        .onAppear {
            // Al entrar, creamos el reproductor si podemos construir una URL a partir de la vista previa.
            if let previewUrl = video.previewUrl,
               let url = URL(string: previewUrl),
               !previewUrl.isEmpty {

                player = AVPlayer(url: url)
            }
        }
        .onDisappear {
            // Al salir, pausamos la reproducción y quitamos la referencia al reproductor.
            player?.pause()
            player = nil
        }
    }

    
    // MARK: - Vista previa
    private var videoPreview: some View {

        ZStack {

            Color.black

            if let player {

                VideoPlayer(player: player)

            } else {

                VStack(spacing: 12) {

                    Image("VideoIconGrey")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )

                    Text("Preview unavailable")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
        }
        .aspectRatio(16.0 / 9.0, contentMode: .fit)
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }

    
    // MARK: - Formato de la duración
    private var duration: String {
        // Mostramos un guion si la API no proporciona la duración.
        guard let trackTimeMillis = video.trackTimeMillis else {
            return "—"
        }
        // Pasamos de milisegundos a segundos y mostramos el formato minutos:segundos.
        let seconds = trackTimeMillis / 1000

        return String(
            format: "%d:%02d",
            seconds / 60,
            seconds % 60
        )
    }

    
    // MARK: - Formato de la fecha de lanzamiento
    private var releaseDate: String {

        let formatter = ISO8601DateFormatter()
        
        // Convertimos la fecha de la API a un formato con día, mes abreviado y año.
        if let date = formatter.date(from: video.releaseDate) {

            return date.formatted(
                .dateTime.day().month(.abbreviated).year()
                    .locale(Locale(identifier: "en_GB"))
            )
        }
        // Mostramos el texto original si no podemos interpretar la fecha.
        return video.releaseDate
    }

    
    // MARK: - Formato del precio
    private var price: String {
        // Mostramos un guion si la API no proporciona el precio.
        guard let trackPrice = video.trackPrice else {
            return "—"
        }
        // Mostramos el importe con dos decimales seguido del código de moneda.
        return "\(trackPrice.formatted(.number.precision(.fractionLength(2)))) \(video.currency)"
    }


    // MARK: - Fila de información
    private func row(_ label: String, _ value: String) -> some View {
        // Colocamos la etiqueta a la izquierda y su valor a la derecha.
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
