
import Foundation
import SwiftData

enum TipoCupon: String, Codable {
    case monto      = "MONTO"
    case porcentaje = "PORCENTAJE"
}

@Model
final class Cupon {
    @Attribute(.unique) var idCupon: Int
    @Attribute(.unique) var codigo: String
    var tipo: TipoCupon
    var valor: Double
    var fechaInicio: Date
    var fechaFin: Date
    var maxUso: Int?
    var usosActuales: Int
    var activo: Bool

    var esValido: Bool {
        let hoy = Date()
        let dentroDeFechas = hoy >= fechaInicio && hoy <= fechaFin
        let dentroDeLimite = maxUso == nil || usosActuales < (maxUso ?? Int.max)
        return activo && dentroDeFechas && dentroDeLimite
    }

    func calcularDescuento(sobre subtotal: Double) -> Double {
        guard esValido else { return 0 }
        switch tipo {
        case .porcentaje:
            return subtotal * (valor / 100)
        case .monto:
            return min(valor, subtotal)
        }
    }

    init(idCupon: Int = 0,
         codigo: String,
         tipo: TipoCupon,
         valor: Double,
         fechaInicio: Date,
         fechaFin: Date,
         maxUso: Int? = nil,
         usosActuales: Int = 0,
         activo: Bool = true) {
        self.idCupon       = idCupon
        self.codigo        = codigo
        self.tipo          = tipo
        self.valor         = valor
        self.fechaInicio   = fechaInicio
        self.fechaFin      = fechaFin
        self.maxUso        = maxUso
        self.usosActuales  = usosActuales
        self.activo        = activo
    }
}
