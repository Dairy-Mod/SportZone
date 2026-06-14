
import Foundation
import SwiftData

@Model
final class Usuario {
    @Attribute(.unique) var idUsuario: Int
    var nombreCompleto: String
    @Attribute(.unique) var email: String
    var telefono: String?
    var contrasenaHash: String
    var aceptaTerminos: Bool
    var recibePromociones: Bool
    var esAdmin: Bool
    var cuentaBloqueada: Bool
    var fechaRegistro: Date

    @Relationship(deleteRule: .cascade, inverse: \Carrito.usuario)
    var carritos: [Carrito] = []

    @Relationship(deleteRule: .nullify, inverse: \Pedido.usuario)
    var pedidos: [Pedido] = []

    init(idUsuario: Int = 0,
         nombreCompleto: String,
         email: String,
         telefono: String? = nil,
         contrasenaHash: String,
         aceptaTerminos: Bool = false,
         recibePromociones: Bool = false,
         esAdmin: Bool = false,
         cuentaBloqueada: Bool = false,
         fechaRegistro: Date = Date()) {
        self.idUsuario         = idUsuario
        self.nombreCompleto    = nombreCompleto
        self.email             = email
        self.telefono          = telefono
        self.contrasenaHash    = contrasenaHash
        self.aceptaTerminos    = aceptaTerminos
        self.recibePromociones = recibePromociones
        self.esAdmin           = esAdmin
        self.cuentaBloqueada   = cuentaBloqueada
        self.fechaRegistro     = fechaRegistro
    }
}
