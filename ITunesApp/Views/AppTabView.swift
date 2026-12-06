//
//  AppTabView.swift
//  ITunesApp
//
//  Organizamos la pantalla principal en dos pestañas con navegación independiente.
//

import SwiftUI

struct AppTabView: View {
    var body: some View {
        TabView {
            // Creamos una pila de navegación para la pestaña de canciones.
            NavigationStack {
                SongsView(title: "Songs")
            }.tabItem {
                Label("Songs", systemImage: "music.note")
            }
            
            // Creamos otra pila de navegación para la pestaña de videoclips.
            NavigationStack {
                MusicVideosView(title: "Music Videos")
            }.tabItem {
                Label("Music Videos", systemImage: "play.rectangle")
            }
            // Aplicamos el color de acento a la interfaz de pestañas.
        }.tint(Color.accent)
    }
}
     
// MARK: - Vista previa
#Preview {
    // Proporcionamos el MusicStore que las vistas necesitan en la vista previa.
    AppTabView().environment(MusicStore())
}
