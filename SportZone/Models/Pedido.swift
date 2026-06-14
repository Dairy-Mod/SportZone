
import Foundation
import SwiftData

enum EstadoPedido: String, Codable, CaseIterable {
    case pendiente  = "pendiente"
    case pagado     = "pagado"
    case enviado    = "enviado"
    case entregado  = "entregado"
    case cancelado  = "cancelado"

    var label: String {
        switch self {
        case .pendiente:  return "Pendiente"
        case .pagado:     return "Pagado"
        case .enviado:    return "Enviado"
        case .entregado:  return "Entregado"
        case .cancelado:  return "Cancelado"
        }
    }

    var color: String {
        switch self {
        case .pendiente:  return "yellow"
        case .pagado:     return "purple"
        case .enviado:    return "blue"
        case .entregado:  return "green"
        case .cancelado:  return "red"
        }
    }
}

@Model
final class Pedido {
    @Attribute(.unique) var idPedido: Int
    var usuario: Usuario?
    var fechaPedido: Date
    var total: Double
    var estado: EstadoPedido
    var direccionEnvio: String
    var metodoPago: String
    var cuponAplicado: Cupon?
    var notas: String?

    @Relationship(deleteRule: .cascade, inverse: \PedidoItem.pedido)
    var items: [PedidoItem] = []

    init(idPedido: Int = 0,
         usuario: Usuario? = nil,
         fechaPedido: Date = Date(),
         total: Double,
         estado: EstadoPedido = .pendiente,
         direccionEnvio: String,
         metodoPago: String,
         cuponAplicado: Cupon? = nil,
         notas: String? = nil) {
        self.idPedido       = idPedido
        self.usuario        = usuario
        self.fechaPedido    = fechaPedido
        self.total          = total
        self.estado         = estado
        self.direccionEnvio = direccionEnvio
        self.metodoPago     = metodoPago
        self.cuponAplicado  = cuponAplicado
        self.notas          = notas
    }
}
