//
//  MusicVideoRowComponent.swift
//  ITunesApp
//
//  Mostramos la miniatura, el título, el artista y la duración
//  de cada videoclip en una fila reutilizable.
//

import SwiftUI

struct MusicVideoRowComponent: View {

    let trackName: String
    let artistName: String
    let trackTimeMillis: Int?

    // Recibimos la URL de la miniatura cuando está disponible.
    var artworkUrl100: String? = nil

    var body: some View {
        // Colocamos la carátula y los textos uno al lado del otro.
        HStack(spacing: 12) {
            // Cargamos la miniatura y la ajustamos al espacio sin recortarla.
            AsyncImage(url: URL(string: artworkUrl100 ?? "")) { image in
                image
                    .resizable()
                    .scaledToFit()
            } placeholder: {
                Image("VideoIconGrey")
                    .resizable()
                    .scaledToFit()
            }
            .frame(width: 60, height: 60)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            // Mostramos los datos del videoclip en una columna.
            VStack(alignment: .leading, spacing: 4) {

                Text(trackName)
                    .font(.headline)
                    .foregroundStyle(.primary)

                Text(artistName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(duration)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }
    
    // MARK: - Formato de la duración
    private var duration: String {
        // Mostramos un guion si la API no proporciona la duración.
        guard let trackTimeMillis else {
            return "—"
        }
        
        // Pasamos de milisegundos a segundos enteros.
        let seconds = trackTimeMillis / 1000
        
        // Separamos los minutos y los segundos, mostrando dos cifras para los segundos.
        return String(
            format: "%d:%02d",
            seconds / 60,
            seconds % 60
        )
    }
}
