
import SwiftUI

struct CartItemRow: View {
    let item: CarritoItemLocal
    var onActualizar: (String, Int) -> Void
    var onEliminar: (String) -> Void

    var body: some View {
        HStack(spacing: 12) {
            // Imagen
            AsyncImage(url: URL(string: item.producto.imagenUrl ?? "")) { phase in
                switch phase {
                case .success(let img):
                    img.resizable().scaledToFill()
                default:
                    Color(.systemGray5)
                }
            }
            .frame(width: 72, height: 72)
            .cornerRadius(10)

            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(item.producto.nombre)
                    .font(.system(size: 14, weight: .bold))
                    .lineLimit(2)
                if let talla = item.variante?.talla {
                    Text("Talla: \(talla)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                if let color = item.variante?.color {
                    Text("Color: \(color)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Text("\(AppConstants.currency)\(String(format: "%.0f", item.precioUnitario))")
                    .font(.system(size: 14, weight: .black))
                    .foregroundColor(.szPrimary)
            }

            Spacer()

            // Controles cantidad
            VStack(alignment: .trailing, spacing: 8) {
                Button { onEliminar(item.id) } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 13))
                        .foregroundColor(.red)
                }

                HStack(spacing: 0) {
                    Button { onActualizar(item.id, item.cantidad - 1) } label: {
                        Image(systemName: "minus")
                            .frame(width: 28, height: 28)
                            .background(Color(.systemGray5))
                    }
                    Text("\(item.cantidad)")
                        .frame(width: 32, height: 28)
                        .background(Color(.systemGray6))
                        .font(.system(size: 13, weight: .bold))
                    Button { onActualizar(item.id, item.cantidad + 1) } label: {
                        Image(systemName: "plus")
                            .frame(width: 28, height: 28)
                            .background(Color.szPrimary.opacity(0.15))
                    }
                }
                .cornerRadius(8)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.primary)
            }
        }
        .padding(12)
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}
