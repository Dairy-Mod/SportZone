
import SwiftUI

struct AdminRootView: View {
    @Environment(AppRouter.self) var router
    @State private var tabSeleccionado: TabAdmin = .dashboard

    var body: some View {
        NavigationStack(path: Bindable(router).path) {
            tabContenido
                .navigationDestination(for: Ruta.self) { ruta in
                    destino(ruta)
                }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            AdminTabBar(tabSeleccionado: $tabSeleccionado)
        }
        .onChange(of: tabSeleccionado) { _, nuevo in
            router.irARaiz()
            switch nuevo {
            case .dashboard:   break
            case .inventario:  router.navegar(a: .adminInventario)
            case .usuarios:    router.navegar(a: .adminUsuarios)
            case .proveedores: router.navegar(a: .adminProveedores)
            }
        }
    }

    @ViewBuilder
    var tabContenido: some View {
        AdminDashboardView()
    }

    @ViewBuilder
    func destino(_ ruta: Ruta) -> some View {
        switch ruta {
        case .adminDashboard:   AdminDashboardView()
        case .adminInventario:  AdminInventoryView()
        case .adminUsuarios:    AdminUsersView()
        case .adminProveedores: AdminSuppliersView()
        default:                AdminDashboardView()
        }
    }
}
