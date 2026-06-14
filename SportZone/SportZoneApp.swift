//
//  SportZoneApp.swift
//  SportZone
//
//  Created by LIC-N1 on 29/05/26.
//

import SwiftUI
import SwiftData

@main
struct SportZoneApp: App {
    // MARK: - SwiftData container con los 12 modelos
    let container: ModelContainer = {
        let schema = Schema([
            Usuario.self,
            Categoria.self,
            Producto.self,
            ProductoVariante.self,
            Carrito.self,
            CarritoItem.self,
            Cupon.self,
            Pedido.self,
            PedidoItem.self,
            Proveedor.self,
            ProductoProveedor.self,
            PedidoRestock.self,
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("No se pudo crear el ModelContainer: \(error)")
        }
    }()

    // MARK: - ViewModels compartidos
    @State private var router      = AppRouter()
    @State private var authVM      = AuthViewModel()
    @State private var productosVM = ProductosViewModel()
    @State private var carritoVM   = CarritoViewModel()
    @State private var pedidosVM   = PedidosViewModel()
    @State private var perfilVM    = PerfilViewModel()
    @State private var adminVM     = AdminViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(router)
                .environment(authVM)
                .environment(productosVM)
                .environment(carritoVM)
                .environment(pedidosVM)
                .environment(perfilVM)
                .environment(adminVM)
                .modelContainer(container)
                .onAppear {
                    if productosVM.productos.isEmpty {
                        productosVM.productos = ProductosViewModel.mockProductos()
                        productosVM.categorias = ProductosViewModel.mockCategorias()
                    }
                    if adminVM.cupones.isEmpty {
                        adminVM.cupones = AdminViewModel.mockCupones()
                    }
                    if adminVM.proveedores.isEmpty {
                        adminVM.proveedores = AdminViewModel.mockProveedores()
                    }
                }
        }
    }
}
