
import Foundation
import SwiftData

@Model
final class Proveedor {
    @Attribute(.unique) var idProveedor: Int
    var nombre: String
    var contactoNombre: String?
    var contactoTelefono: String?
    var contactoEmail: String?
    var direccion: String?
    var tiempoEntregaEstimado: Int?
    var activo: Bool

    @Relationship(deleteRule: .cascade, inverse: \ProductoProveedor.proveedor)
    var productos: [ProductoProveedor] = []

    @Relationship(deleteRule: .nullify, inverse: \PedidoRestock.proveedor)
    var restocks: [PedidoRestock] = []

    init(idProveedor: Int = 0,
         nombre: String,
         contactoNombre: String? = nil,
         contactoTelefono: String? = nil,
         contactoEmail: String? = nil,
         direccion: String? = nil,
         tiempoEntregaEstimado: Int? = nil,
         activo: Bool = true) {
        self.idProveedor            = idProveedor
        self.nombre                 = nombre
        self.contactoNombre         = contactoNombre
        self.contactoTelefono       = contactoTelefono
        self.contactoEmail          = contactoEmail
        self.direccion              = direccion
        self.tiempoEntregaEstimado  = tiempoEntregaEstimado
        self.activo                 = activo
    }
}
