
import Foundation

// MARK: - Auth
struct LoginRequest: Encodable {
    let email: String
    let password: String
}

struct LoginResponse: Decodable {
    let token: String
    let usuario: UsuarioDTO
}

struct RegisterRequest: Encodable {
    let nombreCompleto: String
    let email: String
    let telefono: String?
    let password: String
    let aceptaTerminos: Bool
    let recibePromociones: Bool
}

// MARK: - Usuario
struct UsuarioDTO: Codable {
    let idUsuario: Int
    let nombreCompleto: String
    let email: String
    let telefono: String?
    let aceptaTerminos: Bool
    let recibePromociones: Bool
    let esAdmin: Bool
    let cuentaBloqueada: Bool
    let fechaRegistro: String

    func toModel() -> Usuario {
        let fmt = ISO8601DateFormatter()
        return Usuario(
            idUsuario: idUsuario,
            nombreCompleto: nombreCompleto,
            email: email,
            telefono: telefono,
            contrasenaHash: "",
            aceptaTerminos: aceptaTerminos,
            recibePromociones: recibePromociones,
            esAdmin: esAdmin,
            cuentaBloqueada: cuentaBloqueada,
            fechaRegistro: fmt.date(from: fechaRegistro) ?? Date()
        )
    }
}

// MARK: - Categoria
struct CategoriaDTO: Codable {
    let idCategoria: Int
    let nombreCategoria: String
    let descripcion: String?
    let imagenUrl: String?
    let orden: Int
    let activo: Bool

    func toModel() -> Categoria {
        Categoria(idCategoria: idCategoria,
                  nombreCategoria: nombreCategoria,
                  descripcion: descripcion,
                  imagenUrl: imagenUrl,
                  orden: orden,
                  activo: activo)
    }
}

// MARK: - Producto
struct ProductoDTO: Codable {
    let idProducto: Int
    let nombre: String
    let descripcion: String?
    let idCategoria: Int?
    let nombreCategoria: String?
    let marca: String?
    let precioNormal: Double
    let precioOferta: Double?
    let stockActual: Int
    let stockMinimo: Int
    let imagenUrl: String?
    let activo: Bool
    let fechaCreacion: String

    func toModel() -> Producto {
        let fmt = ISO8601DateFormatter()
        return Producto(
            idProducto: idProducto,
            nombre: nombre,
            descripcion: descripcion,
            marca: marca,
            precioNormal: precioNormal,
            precioOferta: precioOferta,
            stockActual: stockActual,
            stockMinimo: stockMinimo,
            imagenUrl: imagenUrl,
            activo: activo,
            fechaCreacion: fmt.date(from: fechaCreacion) ?? Date()
        )
    }
}

struct ProductoCreateRequest: Encodable {
    let nombre: String
    let descripcion: String?
    let idCategoria: Int?
    let marca: String?
    let precioNormal: Double
    let precioOferta: Double?
    let stockActual: Int
    let stockMinimo: Int
    let imagenUrl: String?
}

// MARK: - Variante
struct ProductoVarianteDTO: Codable {
    let idVariante: Int
    let idProducto: Int
    let color: String?
    let talla: String?
    let stockVariante: Int
    let sku: String

    func toModel() -> ProductoVariante {
        ProductoVariante(idVariante: idVariante,
                         color: color,
                         talla: talla,
                         stockVariante: stockVariante,
                         sku: sku)
    }
}

// MARK: - Cupon
struct CuponDTO: Codable {
    let idCupon: Int
    let codigo: String
    let tipo: String
    let valor: Double
    let fechaInicio: String
    let fechaFin: String
    let maxUso: Int?
    let usosActuales: Int
    let activo: Bool

    func toModel() -> Cupon {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        return Cupon(
            idCupon: idCupon,
            codigo: codigo,
            tipo: tipo == "PORCENTAJE" ? .porcentaje : .monto,
            valor: valor,
            fechaInicio: fmt.date(from: fechaInicio) ?? Date(),
            fechaFin: fmt.date(from: fechaFin) ?? Date(),
            maxUso: maxUso,
            usosActuales: usosActuales,
            activo: activo
        )
    }
}

struct CuponCreateRequest: Encodable {
    let codigo: String
    let tipo: String
    let valor: Double
    let fechaInicio: String
    let fechaFin: String
    let maxUso: Int?
}

// MARK: - Pedido
struct PedidoDTO: Codable {
    let idPedido: Int
    let idUsuario: Int
    let fechaPedido: String
    let total: Double
    let estado: String
    let direccionEnvio: String
    let metodoPago: String
    let notas: String?
    let items: [PedidoItemDTO]?

    func toModel() -> Pedido {
        let fmt = ISO8601DateFormatter()
        let estadoEnum = EstadoPedido(rawValue: estado) ?? .pendiente
        return Pedido(
            idPedido: idPedido,
            fechaPedido: fmt.date(from: fechaPedido) ?? Date(),
            total: total,
            estado: estadoEnum,
            direccionEnvio: direccionEnvio,
            metodoPago: metodoPago,
            notas: notas
        )
    }
}

struct PedidoItemDTO: Codable {
    let idPedidoItem: Int
    let idVariante: Int
    let cantidad: Int
    let precioVenta: Double
    let nombreProducto: String?
    let imagenUrl: String?
    let talla: String?
    let color: String?
}

struct PedidoCreateRequest: Encodable {
    let idUsuario: Int
    let direccionEnvio: String
    let metodoPago: String
    let idCupon: Int?
    let notas: String?
    let items: [PedidoItemRequest]
}

struct PedidoItemRequest: Encodable {
    let idVariante: Int
    let cantidad: Int
    let precioVenta: Double
}

// MARK: - Proveedor
struct ProveedorDTO: Codable {
    let idProveedor: Int
    let nombre: String
    let contactoNombre: String?
    let contactoTelefono: String?
    let contactoEmail: String?
    let direccion: String?
    let tiempoEntregaEstimado: Int?
    let activo: Bool

    func toModel() -> Proveedor {
        Proveedor(idProveedor: idProveedor,
                  nombre: nombre,
                  contactoNombre: contactoNombre,
                  contactoTelefono: contactoTelefono,
                  contactoEmail: contactoEmail,
                  direccion: direccion,
                  tiempoEntregaEstimado: tiempoEntregaEstimado,
                  activo: activo)
    }
}

// MARK: - Restock
struct PedidoRestockDTO: Codable {
    let idRestock: Int
    let idProducto: Int
    let nombreProducto: String?
    let idProveedor: Int
    let nombreProveedor: String?
    let cantidadSolicitada: Int
    let fechaSolicitud: String
    let fechaEstimadaEntrega: String?
    let fechaRealEntrega: String?
    let estado: String
    let notas: String?
}

struct RestockCreateRequest: Encodable {
    let idProducto: Int
    let idProveedor: Int
    let cantidadSolicitada: Int
    let fechaEstimadaEntrega: String?
    let notas: String?
}

// MARK: - Generic API response wrapper
struct APIResponse<T: Decodable>: Decodable {
    let success: Bool
    let message: String?
    let data: T?
}

struct MessageResponse: Decodable {
    let success: Bool
    let message: String
}
