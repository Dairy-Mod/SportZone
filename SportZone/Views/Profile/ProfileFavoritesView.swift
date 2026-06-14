
import SwiftUI

struct ProfileFavoritesView: View {
    @Environment(AppRouter.self) var router
    @Environment(PerfilViewModel.self) var perfilVM

    var body: some View {
        Group {
            if perfilVM.favoritos.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "heart").font(.system(size: 56)).foregroundColor(.secondary)
                    Text("Aún no tienes favoritos.").font(.title3).fontWeight(.bold)
                    Button("Explorar productos") { router.navegar(a: .catalogo) }
                        .foregroundColor(.szPrimary).fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(perfilVM.favoritos, id: \.idProducto) { p in
                            ProductCard(producto: p,
                                        onTap: { router.navegar(a: .productoDetalle(id: p.idProducto)) },
                                        onFavorito: { perfilVM.toggleFavorito(p) },
                                        esFavorito: true)
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle("Favoritos")
        .navigationBarTitleDisplayMode(.inline)
    }
}
