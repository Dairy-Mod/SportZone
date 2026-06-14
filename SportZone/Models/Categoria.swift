
import Foundation
import SwiftData

@Model
final class Categoria {
    @Attribute(.unique) var idCategoria: Int
    @Attribute(.unique) var nombreCategoria: String
    var descripcion: String?
    var imagenUrl: String?
    var orden: Int
    var activo: Bool

    @Relationship(deleteRule: .nullify, inverse: \Producto.categoria)
    var productos: [Producto] = []

    init(idCategoria: Int = 0,
         nombreCategoria: String,
         descripcion: String? = nil,
         imagenUrl: String? = nil,
         orden: Int = 0,
         activo: Bool = true) {
        self.idCategoria    = idCategoria
        self.nombreCategoria = nombreCategoria
        self.descripcion    = descripcion
        self.imagenUrl      = imagenUrl
        self.orden          = orden
        self.activo         = activo
    }
}
