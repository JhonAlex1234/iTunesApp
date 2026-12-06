//
//  APIState.swift
//  ITunesApp
//
//  Representamos los estados de una búsqueda de canciones o videoclips.
//

// Exigimos que T cumpla Equatable para poder comparar los estados que contienen resultados.
enum APIState<T: Equatable>: Equatable {
    // Todavía no hemos iniciado ninguna búsqueda.
    case idle
    // Esperamos la respuesta de la API.
    case loading
    // Hemos recibido resultados y los guardamos en un array.
    case loaded([T])
    // La búsqueda ha terminado sin resultados.
    case empty
    // Guardamos un mensaje para mostrar cuando falla la búsqueda.
    case error(String)
}
