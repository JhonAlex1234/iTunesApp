//
//  MusicVideo.swift
//  ITunesApp
//
//  Modelamos los datos de un videoclip que devuelve la API de iTunes.
//

import Foundation

// Usamos Identifiable para identificar cada videoclip en las listas.
// Codable para leer el JSON y guardar favoritos.
// Equatable para comparar valores.
struct MusicVideo: Identifiable, Codable, Equatable {
    
    // Usamos el identificador único que devuelve iTunes.
    var id: Int
    
    // Guardamos los datos principales del videoclip y permitimos leerlos desde fuera del modelo, pero solo modificarlos desde dentro.
    private(set) var trackName: String
    private(set) var artistName: String
    private(set) var artworkUrl100: String
    private(set) var primaryGenreName: String
    private(set) var releaseDate: String
    // Declaramos la duración y el precio como opcionales porque pueden faltar.
    private(set) var trackTimeMillis: Int?
    private(set) var trackPrice: Double?
    private(set) var currency: String
    // Declaramos la vista previa como opcional porque puede faltar.
    private(set) var previewUrl: String?

    // Asociamos las propiedades con las claves del JSON y usamos trackId como clave de id.
    enum CodingKeys: String, CodingKey {

        case id = "trackId"
        case trackName
        case artistName
        case artworkUrl100
        case primaryGenreName
        case releaseDate
        case trackTimeMillis
        case trackPrice
        case currency
        case previewUrl
    }
}
