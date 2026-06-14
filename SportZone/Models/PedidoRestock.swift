
import Foundation
import SwiftData

enum EstadoRestock: String, Codable, CaseIterable {
    case solicitado = "solicitado"
    case enviado    = "enviado"
    case recibido   = "recibido"
    case cancelado  = "cancelado"

    var label: String { rawValue.capitalized }
}

@Model
final class PedidoRestock {
    @Attribute(.unique) var idRestock: Int
    var producto: Producto?
    var proveedor: Proveedor?
    var cantidadSolicitada: Int
    var fechaSolicitud: Date
    var fechaEstimadaEntrega: Date?
    var fechaRealEntrega: Date?
    var estado: EstadoRestock
    var notas: String?

    init(idRestock: Int = 0,
         producto: Producto? = nil,
         proveedor: Proveedor? = nil,
         cantidadSolicitada: Int,
         fechaSolicitud: Date = Date(),
         fechaEstimadaEntrega: Date? = nil,
         fechaRealEntrega: Date? = nil,
         estado: EstadoRestock = .solicitado,
         notas: String? = nil) {
        self.idRestock              = idRestock
        self.producto               = producto
        self.proveedor              = proveedor
        self.cantidadSolicitada     = cantidadSolicitada
        self.fechaSolicitud         = fechaSolicitud
        self.fechaEstimadaEntrega   = fechaEstimadaEntrega
        self.fechaRealEntrega       = fechaRealEntrega
        self.estado                 = estado
        self.notas                  = notas
    }
}
