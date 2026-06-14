
import SwiftUI

struct HomeView: View {
    @Environment(AppRouter.self) var router
    @Environment(AuthViewModel.self) var authVM
    @Environment(ProductosViewModel.self) var productosVM
    @Environment(CarritoViewModel.self) var carritoVM
    @Environment(PerfilViewModel.self) var perfilVM

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                headerView

                // Buscador (tappable, abre catalogo)
                Button { router.navegar(a: .catalogo) } label: {
                    HStack {
                        Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                        Text("Buscar productos, marcas...")
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal)

                // Banners
                BannerCarousel()
                    .padding(.horizontal)

                // Categorías
                VStack(alignment: .leading, spacing: 10) {
                    Text("Categorías").font(.system(size: 18, weight: .black)).padding(.leading)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            CategoryChip(categoria: "Todos",
                                         isSelected: productosVM.categoriaSeleccionada == "Todos") {
                                productosVM.categoriaSeleccionada = "Todos"
                            }
                            ForEach(productosVM.categorias, id: \.idCategoria) { cat in
                                CategoryChip(categoria: cat.nombreCategoria,
                                             isSelected: productosVM.categoriaSeleccionada == cat.nombreCategoria) {
                                    productosVM.categoriaSeleccionada = cat.nombreCategoria
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }

                // Productos destacados
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Ofertas destacadas").font(.system(size: 18, weight: .black))
                        Spacer()
                        Button("Ver todo") { router.navegar(a: .catalogo) }
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.szPrimary)
                    }
                    .padding(.horizontal)

                    if productosVM.cargando {
                        ProgressView().frame(maxWidth: .infinity)
                    } else {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(productosVM.productosFiltrados, id: \.idProducto) { p in
                                ProductCard(producto: p,
                                            onTap: { router.navegar(a: .productoDetalle(id: p.idProducto)) },
                                            onFavorito: { perfilVM.toggleFavorito(p) },
                                            esFavorito: perfilVM.esFavorito(p.idProducto))
                            }
                        }
                        .padding(.horizontal)
                    }
                }

                Spacer(minLength: 30)
            }
            .padding(.top, 8)
        }
        .navigationBarHidden(true)
        .task {
            await productosVM.cargarProductos()
            await productosVM.cargarCategorias()
        }
    }

    var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Hola, \(authVM.usuarioActual?.nombreCompleto.components(separatedBy: " ").first ?? "Atleta")")
                    .font(.system(size: 22, weight: .black))
                Text("¿Qué buscas hoy?")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Spacer()
            HStack(spacing: 12) {
                // Carrito
                Button { router.navegar(a: .carrito) } label: {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "cart")
                            .font(.system(size: 22))
                            .foregroundColor(.primary)
                        if carritoVM.totalItems > 0 {
                            Text("\(carritoVM.totalItems)")
                                .font(.system(size: 9, weight: .black))
                                .foregroundColor(.white)
                                .padding(3)
                                .background(Color.red)
                                .clipShape(Circle())
                                .offset(x: 8, y: -6)
                        }
                    }
                }
                // Avatar
                Button { router.navegar(a: .perfil) } label: {
                    Circle()
                        .fill(Color.szPrimary)
                        .frame(width: 36, height: 36)
                        .overlay(
                            Text(authVM.usuarioActual?.nombreCompleto.prefix(2).uppercased() ?? "US")
                                .font(.system(size: 13, weight: .black))
                                .foregroundColor(.white)
                        )
                }
            }
        }
        .padding(.horizontal)
    }
}
