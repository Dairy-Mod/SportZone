
import SwiftUI

struct CatalogView: View {
    @Environment(AppRouter.self) var router
    @Environment(ProductosViewModel.self) var productosVM
    @Environment(PerfilViewModel.self) var perfilVM
    @State private var mostrarFiltros = false

    var body: some View {
        VStack(spacing: 0) {
            // Search bar
            HStack(spacing: 10) {
                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                    TextField("¿Qué estás buscando hoy?", text: Bindable(productosVM).busqueda)
                        .textInputAutocapitalization(.never)
                    if !productosVM.busqueda.isEmpty {
                        Button { productosVM.busqueda = "" } label: {
                            Image(systemName: "xmark.circle.fill").foregroundColor(.secondary)
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color(.systemGray6))
                .cornerRadius(12)

                Button { mostrarFiltros.toggle() } label: {
                    Image(systemName: "slider.horizontal.3")
                        .padding(10)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                }
            }
            .padding()

            // Categorías chips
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
            .padding(.bottom, 8)

            // Conteo
            HStack {
                Text("Resultados (\(productosVM.productosFiltrados.count))")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.secondary)
                Spacer()
            }
            .padding(.horizontal)
            .padding(.bottom, 4)

            // Grid
            if productosVM.cargando {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if productosVM.productosFiltrados.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text("No se encontraron productos.")
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(productosVM.productosFiltrados, id: \.idProducto) { p in
                            ProductCard(producto: p,
                                        onTap: { router.navegar(a: .productoDetalle(id: p.idProducto)) },
                                        onFavorito: { perfilVM.toggleFavorito(p) },
                                        esFavorito: perfilVM.esFavorito(p.idProducto))
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
            }
        }
        .navigationTitle("Catálogo")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if productosVM.productos.isEmpty {
                await productosVM.cargarProductos()
                await productosVM.cargarCategorias()
            }
        }
    }
}
