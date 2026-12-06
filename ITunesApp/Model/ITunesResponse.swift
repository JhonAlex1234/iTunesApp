//
//  ITunesResponse.swift
//  ITunesApp
//
//  Representamos la respuesta JSON de la API de iTunes.
//  Usamos el tipo genérico T para reutilizar la estructura
//  con canciones (Song) y videoclips (MusicVideo).
//

import Foundation

// Hacemos que T e ITunesResponse cumplan Decodable para que JSONDecoder pueda leer cada resultado y la respuesta completa.
struct ITunesResponse<T: Decodable>: Decodable {
    // Recogemos el número de resultados que indica la API.
    let resultCount: Int
    
    // Recogemos la lista de canciones o videoclips de la respuesta.
    let results: [T]
}
