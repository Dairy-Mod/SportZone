
import Foundation

enum APIEndpoint {
    // Auth
    case login
    case register
    case resetPassword

    // Usuarios
    case getUsuarios
    case getUsuario(id: Int)
    case updateUsuario(id: Int)
    case toggleBloqueo(id: Int)

    // Categorias
    case getCategorias

    // Productos
    case getProductos
    case getProducto(id: Int)
    case createProducto
    case updateProducto(id: Int)
    case deleteProducto(id: Int)

    // Variantes
    case getVariantes(productoId: Int)

    // Carrito
    case getCarrito(usuarioId: Int)
    case addItemCarrito(usuarioId: Int)
    case updateItemCarrito(itemId: Int)
    case removeItemCarrito(itemId: Int)
    case aplicarCupon(usuarioId: Int)
    case removerCupon(usuarioId: Int)

    // Cupones
    case getCupones
    case createCupon
    case deleteCupon(id: Int)
    case validarCupon(codigo: String)

    // Pedidos
    case getPedidos
    case getPedidosUsuario(usuarioId: Int)
    case getPedido(id: Int)
    case createPedido
    case updateEstadoPedido(id: Int)

    // Proveedores
    case getProveedores
    case createProveedor
    case updateProveedor(id: Int)

    // Restock
    case getRestocks
    case createRestock
    case updateRestock(id: Int)

    var path: String {
        let base = AppConstants.apiBaseURL
        switch self {
        case .login:                      return "\(base)/auth/login"
        case .register:                   return "\(base)/auth/register"
        case .resetPassword:              return "\(base)/auth/reset-password"
        case .getUsuarios:                return "\(base)/usuarios"
        case .getUsuario(let id):         return "\(base)/usuarios/\(id)"
        case .updateUsuario(let id):      return "\(base)/usuarios/\(id)"
        case .toggleBloqueo(let id):      return "\(base)/usuarios/\(id)/bloqueo"
        case .getCategorias:              return "\(base)/categorias"
        case .getProductos:               return "\(base)/productos"
        case .getProducto(let id):        return "\(base)/productos/\(id)"
        case .createProducto:             return "\(base)/productos"
        case .updateProducto(let id):     return "\(base)/productos/\(id)"
        case .deleteProducto(let id):     return "\(base)/productos/\(id)"
        case .getVariantes(let pId):      return "\(base)/productos/\(pId)/variantes"
        case .getCarrito(let uId):          return "\(base)/carrito/usuario/\(uId)"
        case .addItemCarrito(let uId):      return "\(base)/carrito/usuario/\(uId)/items"
        case .updateItemCarrito(let id):    return "\(base)/carrito/items/\(id)"
        case .removeItemCarrito(let id):    return "\(base)/carrito/items/\(id)"
        case .aplicarCupon(let uId):        return "\(base)/carrito/usuario/\(uId)/cupon"
        case .removerCupon(let uId):        return "\(base)/carrito/usuario/\(uId)/cupon"
        case .getCupones:                 return "\(base)/cupones"
        case .createCupon:                return "\(base)/cupones"
        case .deleteCupon(let id):        return "\(base)/cupones/\(id)"
        case .validarCupon(let c):        return "\(base)/cupones/validar/\(c)"
        case .getPedidos:                 return "\(base)/pedidos"
        case .getPedidosUsuario(let uId): return "\(base)/pedidos/usuario/\(uId)"
        case .getPedido(let id):          return "\(base)/pedidos/\(id)"
        case .createPedido:               return "\(base)/pedidos"
        case .updateEstadoPedido(let id): return "\(base)/pedidos/\(id)/estado"
        case .getProveedores:             return "\(base)/proveedores"
        case .createProveedor:            return "\(base)/proveedores"
        case .updateProveedor(let id):    return "\(base)/proveedores/\(id)"
        case .getRestocks:                return "\(base)/restocks"
        case .createRestock:              return "\(base)/restocks"
        case .updateRestock(let id):      return "\(base)/restocks/\(id)"
        }
    }
}
