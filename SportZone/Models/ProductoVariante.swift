
import Foundation
import SwiftData

@Model
final class ProductoVariante {
    @Attribute(.unique) var idVariante: Int
    var producto: Producto?
    var color: String?
    var talla: String?
    var stockVariante: Int
    @Attribute(.unique) var sku: String

    @Relationship(deleteRule: .cascade, inverse: \CarritoItem.variante)
    var carritoItems: [CarritoItem] = []

    @Relationship(deleteRule: .nullify, inverse: \PedidoItem.variante)
    var pedidoItems: [PedidoItem] = []

    init(idVariante: Int = 0,
         producto: Producto? = nil,
         color: String? = nil,
         talla: String? = nil,
         stockVariante: Int = 0,
         sku: String) {
        self.idVariante    = idVariante
        self.producto      = producto
        self.color         = color
        self.talla         = talla
        self.stockVariante = stockVariante
        self.sku           = sku
    }
}
