
import Foundation
import SwiftUI

struct DireccionLocal: Identifiable, Codable {
    var id: String = UUID().uuidString
    var nombre: String
    var nombreCompleto: String
    var calle: String
    var colonia: String
    var ciudad: String
    var telefono: String
    var esPrincipal: Bool
}

struct MetodoPagoLocal: Identifiable, Codable {
    var id: String = UUID().uuidString
    var tipo: String      // "visa" | "mastercard" | "oxxo" | "paypal"
    var titulo: String
    var subtitulo: String
}

@Observable
final class PerfilViewModel {
    var direcciones: [DireccionLocal] = []
    var metodosPago: [MetodoPagoLocal] = []
    var favoritos: [ProductoDTO] = []
    var notificacionesActivas: Bool = true
    var idioma: String = "Español"
    var moneda: String = "MXN"

    var direccionPrincipal: DireccionLocal? {
        direcciones.first(where: { $0.esPrincipal }) ?? direcciones.first
    }

    // MARK: - Direcciones
    func agregarDireccion(_ d: DireccionLocal) {
        var nuevo = d
        if direcciones.isEmpty { nuevo.esPrincipal = true }
        direcciones.append(nuevo)
    }

    func eliminarDireccion(id: String) {
        direcciones.removeAll { $0.id == id }
    }

    func setPrincipal(id: String) {
        for i in direcciones.indices {
            direcciones[i].esPrincipal = (direcciones[i].id == id)
        }
    }

    // MARK: - Pagos
    func agregarMetodoPago(_ m: MetodoPagoLocal) {
        metodosPago.append(m)
    }

    func eliminarMetodoPago(id: String) {
        metodosPago.removeAll { $0.id == id }
    }

    // MARK: - Favoritos
    func toggleFavorito(_ producto: ProductoDTO) {
        if let idx = favoritos.firstIndex(where: { $0.idProducto == producto.idProducto }) {
            favoritos.remove(at: idx)
        } else {
            favoritos.append(producto)
        }
    }

    func esFavorito(_ idProducto: Int) -> Bool {
        favoritos.contains(where: { $0.idProducto == idProducto })
    }
}
