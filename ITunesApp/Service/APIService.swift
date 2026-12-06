//
//  APIService.swift
//  ITunesApp
//
//  Construimos las consultas a la API de iTunes y convertimos
//  las respuestas JSON en listas de canciones o videoclips.
//

import Foundation

struct APIService{
    
    // MARK: - Petición a la API.
    // Enviamos una petición asíncrona, comprobamos la respuesta HTTP y decodificamos el JSON para devolver un array del tipo solicitado.
    static func fetchData<T: Decodable>(stringURL:String) async throws -> [T]{
        // Convertimos el texto en una URL y lanzamos un error si no se puede crear.
        guard let url = URL(string: stringURL) else{
            throw APIError.invalidURL
        }
            
        do{
            // Enviamos la petición y esperamos los datos y la respuesta del servidor.
            let (data, response) = try await
            URLSession.shared.data(from:url)
            
            // Comprobamos que la respuesta sea HTTP y tenga un código de éxito entre 200 y 299.
            guard let responseHttp = response as? HTTPURLResponse,
                  (200...299).contains(responseHttp.statusCode)else{
                throw APIError.invalidResponse
            }
            
            // Convertimos el JSON en una respuesta con resultados del tipo T.
            let decodeResponse = try JSONDecoder().decode(ITunesResponse <T>.self, from: data)
            
            // Devolvemos el array de resultados que contiene la respuesta.
            return decodeResponse.results
            
        } catch let error as APIError{
            // Propagamos el error de API que ya hemos identificado.
            throw error
        } catch let error as DecodingError{
            // Conservamos el error original si el JSON no encaja con el modelo.
            throw APIError.decoding(error)
        } catch{
            // Clasificamos los demás errores como fallos de red.
            throw APIError.networkError(error)
          }
        }
    
    
    // MARK: - Búsqueda de canciones
    // Construimos la URL con el término de búsqueda y usamos fetchData para obtener las canciones que devuelve la API de iTunes.
    static func fetchSongs(searchText: String) async throws -> [Song] {
        // Partimos de la URL de búsqueda de iTunes.
        var components = URLComponents(
            string: "https://itunes.apple.com/search"
        )
        
        // Añadimos el texto de búsqueda y seleccionamos canciones con entity = song.
        components?.queryItems = [
            URLQueryItem(name: "term", value: searchText),
            URLQueryItem(name: "media", value: "music"),
            URLQueryItem(name: "entity", value: "song")
        ]
        
        // Comprobamos que se ha podido construir la URL con los parámetros.
        guard let url = components?.url else {
            throw APIError.invalidURL
        }
        
        // Llamamos a fetchData y esperamos los resultados como un array de Song.
        return try await fetchData(
            stringURL: url.absoluteString
        )
    }
    
    
    // MARK: - Búsqueda de videoclips
    // Construimos la URL con el término de búsqueda y usamos fetchData para obtener los videoclips que devuelve la API de iTunes.
    static func fetchMusicVideos(searchText: String) async throws -> [MusicVideo] {

        var components = URLComponents(
            string: "https://itunes.apple.com/search"
        )

        // Añadimos el texto de búsqueda y seleccionamos canciones con entity = musicVideo.
        components?.queryItems = [
            URLQueryItem(name: "term", value: searchText),
            URLQueryItem(name: "media", value: "musicVideo"),
            URLQueryItem(name: "entity", value: "musicVideo")
        ]

        // Comprobamos que se ha podido construir la URL con los parámetros.
        guard let url = components?.url else {
            throw APIError.invalidURL
        }

        // Llamamos a fetchData y esperamos los resultados como un array de MusicVideo.
        return try await fetchData(
            stringURL: url.absoluteString
        )
    }
}
