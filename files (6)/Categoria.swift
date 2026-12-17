import SwiftUI

enum Categoria: String, CaseIterable, Identifiable, Codable {
    case alimentacion
    case transporte
    case vivienda
    case ocio
    case salud
    case educacion
    case otros

    var id: String { rawValue }

    var nombre: String {
        switch self {
        case .alimentacion: "Alimentación"
        case .transporte: "Transporte"
        case .vivienda: "Vivienda/Servicios"
        case .ocio: "Ocio"
        case .salud: "Salud"
        case .educacion: "Educación"
        case .otros: "Otros"
        }
    }

    var icono: String {
        switch self {
        case .alimentacion: "fork.knife"
        case .transporte: "bus.fill"
        case .vivienda: "house.fill"
        case .ocio: "popcorn.fill"
        case .salud: "cross.case.fill"
        case .educacion: "book.fill"
        case .otros: "ellipsis.circle.fill"
        }
    }

    /// Colores suaves, legibles en modo claro y oscuro.
    var color: Color {
        switch self {
        case .alimentacion: Color(red: 0.93, green: 0.58, blue: 0.35)
        case .transporte: Color(red: 0.38, green: 0.60, blue: 0.85)
        case .vivienda: Color(red: 0.35, green: 0.70, blue: 0.65)
        case .ocio: Color(red: 0.65, green: 0.52, blue: 0.85)
        case .salud: Color(red: 0.88, green: 0.45, blue: 0.52)
        case .educacion: Color(red: 0.85, green: 0.70, blue: 0.30)
        case .otros: Color(red: 0.58, green: 0.60, blue: 0.65)
        }
    }
}
