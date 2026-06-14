
import Foundation
import SwiftData

@Model
final class CarritoItem {
    @Attribute(.unique) var idItem: Int
    var carrito: Carrito?
    var variante: ProductoVariante?
    var cantidad: Int
    var precioUnitario: Double

    var subtotalItem: Double { precioUnitario * Double(cantidad) }

    init(idItem: Int = 0,
         carrito: Carrito? = nil,
         variante: ProductoVariante? = nil,
         cantidad: Int = 1,
         precioUnitario: Double) {
        self.idItem         = idItem
        self.carrito        = carrito
        self.variante       = variante
        self.cantidad       = cantidad
        self.precioUnitario = precioUnitario
    }
}
