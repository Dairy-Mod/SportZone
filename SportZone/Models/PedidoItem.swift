
import Foundation
import SwiftData

@Model
final class PedidoItem {
    @Attribute(.unique) var idPedidoItem: Int
    var pedido: Pedido?
    var variante: ProductoVariante?
    var cantidad: Int
    var precioVenta: Double

    var subtotalItem: Double { precioVenta * Double(cantidad) }

    init(idPedidoItem: Int = 0,
         pedido: Pedido? = nil,
         variante: ProductoVariante? = nil,
         cantidad: Int,
         precioVenta: Double) {
        self.idPedidoItem = idPedidoItem
        self.pedido       = pedido
        self.variante     = variante
        self.cantidad     = cantidad
        self.precioVenta  = precioVenta
    }
}
