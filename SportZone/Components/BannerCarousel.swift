
import SwiftUI

struct BannerItem: Identifiable {
    let id = UUID()
    let titulo: String
    let subtitulo: String
    let colorFondo: Color
    let icono: String
}

struct BannerCarousel: View {
    let banners: [BannerItem] = [
        BannerItem(titulo: "¡Ofertas de temporada!", subtitulo: "Hasta 40% en calzado", colorFondo: Color.szPrimary, icono: "bolt.fill"),
        BannerItem(titulo: "Nueva colección", subtitulo: "Ropa deportiva 2025", colorFondo: Color.indigo, icono: "tshirt.fill"),
        BannerItem(titulo: "Envío gratis", subtitulo: "En compras +\(AppConstants.currency)\(Int(AppConstants.freeShippingThreshold))", colorFondo: Color.teal, icono: "shippingbox.fill"),
    ]

    @State private var paginaActual = 0
    private let timer = Timer.publish(every: 4, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 8) {
            TabView(selection: $paginaActual) {
                ForEach(Array(banners.enumerated()), id: \.offset) { idx, banner in
                    bannerCard(banner)
                        .tag(idx)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .frame(height: 130)
            .cornerRadius(16)

            // Dots
            HStack(spacing: 6) {
                ForEach(0..<banners.count, id: \.self) { i in
                    Circle()
                        .fill(i == paginaActual ? Color.szPrimary : Color(.systemGray4))
                        .frame(width: i == paginaActual ? 20 : 6, height: 6)
                        .animation(.spring(response: 0.4), value: paginaActual)
                }
            }
        }
        .onReceive(timer) { _ in
            withAnimation {
                paginaActual = (paginaActual + 1) % banners.count
            }
        }
    }

    @ViewBuilder
    private func bannerCard(_ banner: BannerItem) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(banner.titulo)
                    .font(.system(size: 16, weight: .black))
                    .foregroundColor(.white)
                Text(banner.subtitulo)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.85))
                Spacer()
                Text("Ver más →")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(8)
            }
            Spacer()
            Image(systemName: banner.icono)
                .font(.system(size: 50))
                .foregroundColor(.white.opacity(0.3))
        }
        .padding(20)
        .background(
            LinearGradient(colors: [banner.colorFondo, banner.colorFondo.opacity(0.75)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(16)
    }
}
