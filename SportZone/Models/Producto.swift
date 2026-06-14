
import Foundation
import SwiftData

@Model
final class Producto {
    @Attribute(.unique) var idProducto: Int
    var nombre: String
    var descripcion: String?
    var categoria: Categoria?
    var marca: String?
    var precioNormal: Double
    var precioOferta: Double?
    var stockActual: Int
    var stockMinimo: Int
    var imagenUrl: String?
    var activo: Bool
    var fechaCreacion: Date

    @Relationship(deleteRule: .cascade, inverse: \ProductoVariante.producto)
    var variantes: [ProductoVariante] = []

    @Relationship(deleteRule: .cascade, inverse: \ProductoProveedor.producto)
    var proveedores: [ProductoProveedor] = []

    @Relationship(deleteRule: .nullify, inverse: \PedidoRestock.producto)
    var restocks: [PedidoRestock] = []

    // Computed helpers
    var precioDisplay: Double { precioOferta ?? precioNormal }
    var tieneDescuento: Bool { precioOferta != nil && precioOferta! < precioNormal }
    var porcentajeDescuento: Int {
        guard tieneDescuento, let oferta = precioOferta else { return 0 }
        return Int(((precioNormal - oferta) / precioNormal) * 100)
    }
    var stockBajo: Bool { stockActual <= stockMinimo }

    init(idProducto: Int = 0,
         nombre: String,
         descripcion: String? = nil,
         categoria: Categoria? = nil,
         marca: String? = nil,
         precioNormal: Double,
         precioOferta: Double? = nil,
         stockActual: Int = 0,
         stockMinimo: Int = 5,
         imagenUrl: String? = nil,
         activo: Bool = true,
         fechaCreacion: Date = Date()) {
        self.idProducto    = idProducto
        self.nombre        = nombre
        self.descripcion   = descripcion
        self.categoria     = categoria
        self.marca         = marca
        self.precioNormal  = precioNormal
        self.precioOferta  = precioOferta
        self.stockActual   = stockActual
        self.stockMinimo   = stockMinimo
        self.imagenUrl     = imagenUrl
        self.activo        = activo
        self.fechaCreacion = fechaCreacion
    }
}
