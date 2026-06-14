
import Foundation
import SwiftUI

struct CarritoItemLocal: Identifiable {
    let id: String
    var producto: ProductoDTO
    var variante: ProductoVarianteDTO?
    var cantidad: Int
    var precioUnitario: Double
    var subtotal: Double { precioUnitario * Double(cantidad) }
}

@Observable
final class CarritoViewModel {
    var items: [CarritoItemLocal] = []
    var cuponAplicado: CuponDTO?
    var codigoCupon: String = ""
    var cargando: Bool = false
    var errorMensaje: String?

    var totalItems: Int { items.reduce(0) { $0 + $1.cantidad } }
    var subtotal: Double { items.reduce(0) { $0 + $1.subtotal } }

    var descuento: Double {
        guard let c = cuponAplicado else { return 0 }
        if c.tipo == "PORCENTAJE" {
            return subtotal * (c.valor / 100)
        } else {
            return min(c.valor, subtotal)
        }
    }

    var total: Double { max(0, subtotal - descuento) }

    var estaVacio: Bool { items.isEmpty }

    private let api = APIClient.shared

    // MARK: - Agregar al carrito (local primero, luego sync con API)
    func agregar(producto: ProductoDTO, variante: ProductoVarianteDTO?, cantidad: Int = 1) {
        let precio = producto.precioOferta ?? producto.precioNormal
        let key = "\(producto.idProducto)-\(variante?.idVariante ?? 0)"

        if let idx = items.firstIndex(where: { $0.id == key }) {
            items[idx].cantidad += cantidad
        } else {
            items.append(CarritoItemLocal(id: key, producto: producto,
                                         variante: variante, cantidad: cantidad,
                                         precioUnitario: precio))
        }
    }

    func actualizar(itemId: String, nuevaCantidad: Int) {
        if nuevaCantidad <= 0 {
            eliminar(itemId: itemId)
            return
        }
        if let idx = items.firstIndex(where: { $0.id == itemId }) {
            items[idx].cantidad = nuevaCantidad
        }
    }

    func eliminar(itemId: String) {
        items.removeAll { $0.id == itemId }
    }

    func vaciar() {
        items = []
        cuponAplicado = nil
        codigoCupon = ""
    }

    // MARK: - Cupón
    func aplicarCupon(cupones: [CuponDTO]) -> Bool {
        let code = codigoCupon.trimmingCharacters(in: .whitespaces).uppercased()
        guard !code.isEmpty else { return false }
        if let found = cupones.first(where: { $0.codigo.uppercased() == code && $0.activo }) {
            cuponAplicado = found
            return true
        }
        return false
    }

    func removerCupon() {
        cuponAplicado = nil
        codigoCupon = ""
    }
}
