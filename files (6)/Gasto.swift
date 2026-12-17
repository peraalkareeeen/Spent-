import Foundation
import SwiftData

@Model
final class Gasto {
    var monto: Double
    var concepto: String
    var categoriaRaw: String
    var fecha: Date

    var categoria: Categoria {
        get { Categoria(rawValue: categoriaRaw) ?? .otros }
        set { categoriaRaw = newValue.rawValue }
    }

    init(monto: Double, concepto: String, categoria: Categoria, fecha: Date = .now) {
        self.monto = monto
        self.concepto = concepto
        self.categoriaRaw = categoria.rawValue
        self.fecha = fecha
    }
}
