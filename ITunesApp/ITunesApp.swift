//
//  ITunesApp.swift
//  ITunesApp
//
//  Definimos el punto de entrada de la app y configuramos
//  el ViewModel compartido.
//

import SwiftUI

// Marcamos ITunesApp como el punto de entrada de la aplicación.
@main
struct ITunesApp: App {
    
    // Definimos en body la escena principal de la app.
    var body: some Scene {
        // Usamos WindowGroup para mostrar AppTabView en la ventana principal.
        WindowGroup {
            AppTabView()
                // Compartimos MusicStore para que las vistas puedan acceder a él como variable de entorno.
                .environment(MusicStore())
        }
    }
}


