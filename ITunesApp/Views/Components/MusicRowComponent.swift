//
//  MusicRowComponent.swift
//  ITunesApp
//
//  Mostramos la carátula, el título, el artista y un dato secundario
//  de cada canción en una fila reutilizable.
//

import SwiftUI

struct MusicRowComponent: View {
    
    // Usamos esta imagen de los recursos como marcador de posición.
    private let imageName = "MusicalIconGrey"

    let trackName: String
    let artistName: String
    let secondaryText: String
    var artworkUrl100: String? = nil

    var body: some View {
        // Colocamos la carátula y los textos uno al lado del otro.
        HStack {
            // Cargamos la carátula desde la URL y mostramos un icono mientras no esté disponible.
            AsyncImage(url: URL(string: artworkUrl100 ?? "")){ image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
            // Fijamos el tamaño de la carátula y redondeamos sus esquinas.
            }
            .frame(width: 64, height: 64)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .padding(.all, 8)

            // Destacamos el título sobre el artista y el dato secundario.
            VStack(alignment: .leading) {

                Text(trackName)
                    .font(.headline)

                Text(artistName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(secondaryText)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
