
import SwiftUI

enum Ruta: Hashable {
    case login
    case register
    case home
    case catalogo
    case productoDetalle(id: Int)
    case carrito
    case checkout
    case confirmacionPedido
    case perfil
    case misPedidos
    case misDirectiones
    case misPagos
    case favoritos
    case adminDashboard
    case adminInventario
    case adminUsuarios
    case adminProveedores
}

@Observable
final class AppRouter {
    var path = NavigationPath()
    var mostrarSplash: Bool = true

    func navegar(a ruta: Ruta) {
        path.append(ruta)
    }

    func retroceder() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func irARaiz() {
        path.removeLast(path.count)
    }
}
