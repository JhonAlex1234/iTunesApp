//
//  SearchStateComponent.swift
//  ITunesApp
//
//  Mostramos los estados de búsqueda de canciones y videoclips.
//  Según el estado, mostramos un icono o un indicador de carga
//  y podemos añadir un botón para reintentar la búsqueda.
//

import SwiftUI

// Mostramos los estados de búsqueda de canciones y videoclips con el mismo componente.
struct SearchStateComponent: View {

    let icon: String
    let title: String
    let message: String

    // Configuramos si se muestra la carga y si el estado ofrece un botón.
    var isLoading: Bool = false
    var buttonTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {

        VStack(spacing: 12) {
            // Superponemos el indicador o el icono sobre un fondo circular.
            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.10))
                    .frame(width: 80, height: 80)
                // Mostramos ProgressView durante la carga y el icono en los demás estados.
                if isLoading {
                    ProgressView()
                        .tint(Color.accentColor)
                        .controlSize(.large)
                // Cuando no hay una búsqueda en curso, mostramos el símbolo indicado por icon con tamaño de título y el color de acento de la app.
                } else {
                    Image(systemName: icon)
                        .font(.title)
                        .foregroundStyle(Color.accentColor)
                }
            }
            
            // Destacamos el título del estado de búsqueda con un tamaño mayor y en negrita.
            Text(title)
                .font(.title2)
                .bold()
            
            // Mostramos el mensaje explicativo con un tamaño menor y un color secundario.
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            // Añadimos el botón solo si recibimos su texto y la acción que debe ejecutar.
            if let buttonTitle, let action {
                Button(buttonTitle, action: action)
                    .buttonStyle(.borderedProminent)
                    .padding(.top, 8)
            }
        // Centramos el contenido y aplicamos un fondo que se adapta al modo claro u oscuro.
        }
        .multilineTextAlignment(.center)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
}
