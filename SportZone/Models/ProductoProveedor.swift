
import Foundation
import SwiftData

@Model
final class ProductoProveedor {
    var producto: Producto?
    var proveedor: Proveedor?
    var costoUnitario: Double?
    var esProveedorPrincipal: Bool

    init(producto: Producto? = nil,
         proveedor: Proveedor? = nil,
         costoUnitario: Double? = nil,
         esProveedorPrincipal: Bool = false) {
        self.producto             = producto
        self.proveedor            = proveedor
        self.costoUnitario        = costoUnitario
        self.esProveedorPrincipal = esProveedorPrincipal
    }
}
