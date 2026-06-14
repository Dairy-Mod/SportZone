
import Foundation
import SwiftData

@Model
final class Carrito {
    @Attribute(.unique) var idCarrito: Int
    var usuario: Usuario?
    var fechaCreacion: Date
    var fechaActualizacion: Date
    var cuponCodigo: String?
    var cuponDescuento: Double?

    @Relationship(deleteRule: .cascade, inverse: \CarritoItem.carrito)
    var items: [CarritoItem] = []

    var subtotal: Double {
        items.reduce(0) { $0 + ($1.precioUnitario * Double($1.cantidad)) }
    }

    var totalConDescuento: Double {
        let desc = cuponDescuento ?? 0
        return max(0, subtotal - desc)
    }

    init(idCarrito: Int = 0,
         usuario: Usuario? = nil,
         fechaCreacion: Date = Date(),
         fechaActualizacion: Date = Date(),
         cuponCodigo: String? = nil,
         cuponDescuento: Double? = nil) {
        self.idCarrito          = idCarrito
        self.usuario            = usuario
        self.fechaCreacion      = fechaCreacion
        self.fechaActualizacion = fechaActualizacion
        self.cuponCodigo        = cuponCodigo
        self.cuponDescuento     = cuponDescuento
    }
}
