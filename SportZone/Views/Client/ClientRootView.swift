
import SwiftUI

struct ClientRootView: View {
    @Environment(AppRouter.self) var router
    @Environment(CarritoViewModel.self) var carritoVM
    @State private var tabSeleccionado: TabCliente = .home

    var body: some View {
        NavigationStack(path: Bindable(router).path) {
            tabContenido
                .navigationDestination(for: Ruta.self) { ruta in
                    destino(ruta)
                }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            TabBar(
                tabSeleccionado: $tabSeleccionado,
                itemsCarrito: carritoVM.totalItems
            )
        }
        .onChange(of: tabSeleccionado) { _, nuevo in
            router.irARaiz()
            switch nuevo {
            case .home:     break
            case .catalogo: router.navegar(a: .catalogo)
            case .carrito:  router.navegar(a: .carrito)
            case .perfil:   router.navegar(a: .perfil)
            }
        }
    }

    @ViewBuilder
    var tabContenido: some View {
        HomeView()
    }

    @ViewBuilder
    func destino(_ ruta: Ruta) -> some View {
        switch ruta {
        case .home:                 HomeView()
        case .catalogo:             CatalogView()
        case .productoDetalle(let id): ProductDetailView(productoId: id)
        case .carrito:              CartView()
        case .checkout:             CheckoutView()
        case .confirmacionPedido:   OrderConfirmationView()
        case .perfil:               ProfileView()
        case .misPedidos:           ProfileOrdersView()
        case .misDirectiones:       ProfileAddressesView()
        case .misPagos:             ProfilePaymentView()
        case .favoritos:            ProfileFavoritesView()
        default:                    HomeView()
        }
    }
}
