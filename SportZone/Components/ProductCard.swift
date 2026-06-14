
import SwiftUI

struct ProductCard: View {
    let producto: ProductoDTO
    var onTap: (() -> Void)? = nil
    var onFavorito: (() -> Void)? = nil
    var esFavorito: Bool = false

    var body: some View {
        Button(action: { onTap?() }) {
            VStack(alignment: .leading, spacing: 0) {
                // Imagen
                ZStack(alignment: .topTrailing) {
                    AsyncImage(url: URL(string: producto.imagenUrl ?? "")) { phase in
                        switch phase {
                        case .success(let img):
                            img.resizable().scaledToFill()
                        case .failure, .empty:
                            ZStack {
                                Color(.systemGray5)
                                Image(systemName: "photo")
                                    .foregroundColor(.secondary)
                                    .font(.largeTitle)
                            }
                        @unknown default:
                            Color(.systemGray5)
                        }
                    }
                    .frame(height: 150)
                    .clipped()
                    .cornerRadius(12, corners: [.topLeft, .topRight])

                    // Badge descuento
                    if producto.tieneDescuento {
                        Text("-\(producto.porcentajeDescuento)%")
                            .font(.caption2)
                            .fontWeight(.black)
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(Color.red)
                            .cornerRadius(6)
                            .padding(8)
                    }

                    // Botón favorito
                    if onFavorito != nil {
                        Button(action: { onFavorito?() }) {
                            Image(systemName: esFavorito ? "heart.fill" : "heart")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(esFavorito ? .red : .white)
                                .padding(6)
                                .background(Color.black.opacity(0.3))
                                .clipShape(Circle())
                        }
                        .padding(8)
                        .offset(x: producto.tieneDescuento ? 0 : 0, y: producto.tieneDescuento ? 28 : 0)
                    }
                }

                // Info
                VStack(alignment: .leading, spacing: 4) {
                    if let marca = producto.marca {
                        Text(marca.uppercased())
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.secondary)
                    }
                    Text(producto.nombre)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.primary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(AppConstants.currency)\(String(format: "%.0f", producto.precioDisplay))")
                            .font(.system(size: 15, weight: .black))
                            .foregroundColor(.szPrimary)
                        if producto.tieneDescuento {
                            Text("\(AppConstants.currency)\(String(format: "%.0f", producto.precioNormal))")
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                                .strikethrough()
                        }
                    }

                    // Stock bajo
                    if producto.stockBajo {
                        Text("¡Últimas unidades!")
                            .font(.caption2)
                            .fontWeight(.semibold)
                            .foregroundColor(.orange)
                    }
                }
                .padding(10)
            }
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.07), radius: 6, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// Helper for rounding specific corners
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners,
                                cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

extension ProductoDTO {
    var precioDisplay: Double { precioOferta ?? precioNormal }
    var tieneDescuento: Bool { precioOferta != nil && precioOferta! < precioNormal }
    var porcentajeDescuento: Int {
        guard tieneDescuento, let o = precioOferta else { return 0 }
        return Int(((precioNormal - o) / precioNormal) * 100)
    }
    var stockBajo: Bool { stockActual <= stockMinimo }
}
