//
//  Song.swift
//  ITunesApp
//
//  Modelamos los datos de una canción que devuelve la API de iTunes.
//

import Foundation

// Usamos Identifiable para identificar cada canción en las listas.
// Usamos Codable para leer el JSON y guardar favoritos.
// Usamos Equatable para comparar canciones.
struct Song: Identifiable, Codable, Equatable{
    
    // Usamos el identificador único que devuelve iTunes.
    var id: Int
    
    // Guardamos los datos principales de la canción y permitimos leerlos desde fuera del modelo y modificarlos solo desde dentro.
    private(set) var trackName: String
    private(set) var artistName: String
    private(set) var artworkUrl100: String
    private(set) var primaryGenreName: String
    private(set) var releaseDate: String
    private(set) var collectionName: String
    
    // Guardamos la duración en milisegundos, el precio y su moneda.
    private(set) var trackTimeMillis: Int
    private(set) var trackPrice: Double
    private(set) var currency: String
    
    // Asociamos las propiedades con las claves del JSON y usamos trackId como clave de id.
    enum CodingKeys: String, CodingKey {
        case id = "trackId"
        case trackName
        case artistName
        case artworkUrl100
        case primaryGenreName
        case releaseDate
        case collectionName
        case trackTimeMillis
        case trackPrice
        case currency
    }
}
