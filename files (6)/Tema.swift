import SwiftUI
import UIKit

extension Color {
    /// Borgoña oscuro en modo claro, borgoña más luminoso en modo oscuro.
    static let acento = Color(UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.82, green: 0.42, blue: 0.52, alpha: 1)
            : UIColor(red: 0.45, green: 0.10, blue: 0.18, alpha: 1)
    })
}

extension Double {
    /// Formatea con la moneda del dispositivo (ej. $ 1.500,50).
    var moneda: String {
        formatted(.currency(code: Locale.current.currency?.identifier ?? "ARS"))
    }
}

struct TarjetaModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color(.separator).opacity(0.35), lineWidth: 0.5)
            )
    }
}

extension View {
    func tarjeta() -> some View { modifier(TarjetaModifier()) }
}

struct IconoCategoria: View {
    let categoria: Categoria
    var tamano: CGFloat = 36

    var body: some View {
        Image(systemName: categoria.icono)
            .font(.system(size: tamano * 0.42, weight: .semibold))
            .foregroundStyle(categoria.color)
            .frame(width: tamano, height: tamano)
            .background(categoria.color.opacity(0.18), in: Circle())
    }
}
