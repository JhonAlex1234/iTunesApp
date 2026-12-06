//
//  APIError.swift
//  ITunesApp
//
//  Definimos los errores que pueden ocurrir al consultar la API de iTunes.
//

import Foundation

// Usamos LocalizedError para proporcionar un mensaje descriptivo para cada error.
enum APIError: LocalizedError {
    // Indicamos que no se ha podido obtener una URL válida para la petición.
    case invalidURL
    // Indicamos que la respuesta del servidor no cumple las condiciones esperadas.
    case invalidResponse
    // Conservamos el error original si falla la lectura del JSON.
    case decoding(Error)
    // Conservamos el error original si falla la petición de red.
    case networkError(Error)
    
    // Devolvemos un mensaje para cada caso e incluimos el detalle del error cuando está disponible.
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "The URL is invalid"
        case .invalidResponse: return "Invalid response from server"
        case .decoding(let error): return "Failed to decode response:\(error.localizedDescription)"
        case .networkError(let error): return "Network error: \(error.localizedDescription)"
        }
    }
}
