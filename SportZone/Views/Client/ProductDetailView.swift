
import SwiftUI

struct ProductDetailView: View {
    let productoId: Int
    @Environment(AppRouter.self) var router
    @Environment(ProductosViewModel.self) var productosVM
    @Environment(CarritoViewModel.self) var carritoVM
    @Environment(PerfilViewModel.self) var perfilVM
    @Environment(AuthViewModel.self) var authVM

    @State private var cantidad = 1
    @State private var varianteSeleccionada: ProductoVarianteDTO?
    @State private var mostrarToast = false
    @State private var toastMsg = ""

    var producto: ProductoDTO? {
        productosVM.productos.first(where: { $0.idProducto == productoId })
    }

    // Colores y tallas únicos de variantes
    var coloresDisponibles: [String] {
        Array(Set(productosVM.variantesProductoActual.compactMap { $0.color })).sorted()
    }
    var tallasDisponibles: [String] {
        Array(Set(productosVM.variantesProductoActual.compactMap { $0.talla })).sorted()
    }

    var body: some View {
        Group {
            if let p = producto {
                ScrollView {
                    VStack(spacing: 0) {
                        // Imagen hero
                        ZStack(alignment: .topLeading) {
                            AsyncImage(url: URL(string: p.imagenUrl ?? "")) { phase in
                                switch phase {
                                case .success(let img): img.resizable().scaledToFill()
                                default: Color(.systemGray5)
                                }
                            }
                            .frame(height: 320)
                            .clipped()

                            // Nav buttons
                            HStack {
                                Button { router.retroceder() } label: {
                                    circleButton(icono: "chevron.left")
                                }
                                Spacer()
                                Button { perfilVM.toggleFavorito(p) } label: {
                                    circleButton(icono: perfilVM.esFavorito(p.idProducto) ? "heart.fill" : "heart",
                                                 color: perfilVM.esFavorito(p.idProducto) ? .red : .primary)
                                }
                            }
                            .padding()
                        }

                        // Info
                        VStack(alignment: .leading, spacing: 16) {
                            // Marca + nombre
                            VStack(alignment: .leading, spacing: 4) {
                                if let marca = p.marca {
                                    Text(marca.uppercased())
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(.secondary)
                                        .tracking(2)
                                }
                                Text(p.nombre)
                                    .font(.system(size: 24, weight: .black))
                            }

                            // Precio
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                Text("\(AppConstants.currency)\(String(format: "%.0f", p.precioDisplay))")
                                    .font(.system(size: 28, weight: .black))
                                    .foregroundColor(.szPrimary)
                                if p.tieneDescuento {
                                    Text("\(AppConstants.currency)\(String(format: "%.0f", p.precioNormal))")
                                        .font(.system(size: 16))
                                        .strikethrough()
                                        .foregroundColor(.secondary)
                                    Text("-\(p.porcentajeDescuento)%")
                                        .font(.caption)
                                        .fontWeight(.black)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.red)
                                        .cornerRadius(6)
                                }
                            }

                            // Rating simulado
                            HStack(spacing: 6) {
                                StarRating(rating: 4.3)
                                Text("4.3")
                                    .font(.system(size: 13, weight: .bold))
                                Text("(128 reseñas)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            Divider()

                            // Tallas
                            if !tallasDisponibles.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Talla").font(.system(size: 14, weight: .bold))
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 8) {
                                            ForEach(tallasDisponibles, id: \.self) { talla in
                                                let seleccionada = varianteSeleccionada?.talla == talla
                                                Button {
                                                    // Seleccionar variante que coincida con esta talla
                                                    varianteSeleccionada = productosVM.variantesProductoActual.first { $0.talla == talla }
                                                } label: {
                                                    Text(talla)
                                                        .font(.system(size: 13, weight: .semibold))
                                                        .padding(.horizontal, 14)
                                                        .padding(.vertical, 8)
                                                        .background(seleccionada ? Color.szPrimary : Color(.systemGray6))
                                                        .foregroundColor(seleccionada ? .white : .primary)
                                                        .cornerRadius(8)
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            // Colores
                            if !coloresDisponibles.isEmpty {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Color").font(.system(size: 14, weight: .bold))
                                    HStack(spacing: 10) {
                                        ForEach(coloresDisponibles, id: \.self) { color in
                                            let seleccionado = varianteSeleccionada?.color == color
                                            Button {
                                                if let v = productosVM.variantesProductoActual.first(where: { $0.color == color }) {
                                                    varianteSeleccionada = v
                                                }
                                            } label: {
                                                Text(color)
                                                    .font(.caption)
                                                    .fontWeight(.semibold)
                                                    .padding(.horizontal, 12)
                                                    .padding(.vertical, 6)
                                                    .background(seleccionado ? Color.szPrimary.opacity(0.1) : Color(.systemGray6))
                                                    .foregroundColor(seleccionado ? .szPrimary : .primary)
                                                    .cornerRadius(8)
                                                    .overlay(RoundedRectangle(cornerRadius: 8)
                                                        .stroke(seleccionado ? Color.szPrimary : Color.clear, lineWidth: 1.5))
                                            }
                                        }
                                    }
                                }
                            }

                            Divider()

                            // Descripción
                            if let desc = p.descripcion {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("Descripción").font(.system(size: 14, weight: .bold))
                                    Text(desc)
                                        .font(.system(size: 14))
                                        .foregroundColor(.secondary)
                                        .lineSpacing(4)
                                }
                            }

                            // Stock
                            HStack {
                                Image(systemName: p.stockBajo ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                                    .foregroundColor(p.stockBajo ? .orange : .green)
                                Text(p.stockBajo ? "¡Solo quedan \(p.stockActual) unidades!" : "En stock (\(p.stockActual) disponibles)")
                                    .font(.caption)
                                    .foregroundColor(p.stockBajo ? .orange : .green)
                            }

                            Spacer(minLength: 100)
                        }
                        .padding(20)
                        .background(Color(.systemBackground))
                        .cornerRadius(24, corners: [.topLeft, .topRight])
                        .offset(y: -24)
                    }
                }

                // Bottom bar: cantidad + botón
                .overlay(alignment: .bottom) {
                    HStack(spacing: 16) {
                        // Selector cantidad
                        HStack(spacing: 12) {
                            Button { if cantidad > 1 { cantidad -= 1 } } label: {
                                Image(systemName: "minus")
                                    .frame(width: 32, height: 32)
                                    .background(Color(.systemGray5))
                                    .cornerRadius(8)
                            }
                            Text("\(cantidad)")
                                .font(.system(size: 16, weight: .bold))
                                .frame(minWidth: 28)
                            Button { cantidad += 1 } label: {
                                Image(systemName: "plus")
                                    .frame(width: 32, height: 32)
                                    .background(Color.szPrimary.opacity(0.15))
                                    .cornerRadius(8)
                                    .foregroundColor(.szPrimary)
                            }
                        }
                        .font(.system(size: 16, weight: .semibold))

                        PrimaryButton(titulo: "Agregar al carrito", icono: "cart.badge.plus") {
                            carritoVM.agregar(producto: p, variante: varianteSeleccionada, cantidad: cantidad)
                            toastMsg = "¡\(p.nombre) añadido al carrito!"
                            withAnimation { mostrarToast = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                                withAnimation { mostrarToast = false }
                            }
                        }
                    }
                    .padding(16)
                    .background(Color(.systemBackground).shadow(radius: 8))
                }

            } else {
                ProgressView("Cargando producto...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationBarHidden(true)
        .toast(mostrar: $mostrarToast, mensaje: toastMsg, tipo: .success)
        .task {
            await productosVM.cargarVariantes(productoId: productoId)
            varianteSeleccionada = productosVM.variantesProductoActual.first
        }
    }

    func circleButton(icono: String, color: Color = .primary) -> some View {
        Image(systemName: icono)
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(color)
            .frame(width: 40, height: 40)
            .background(.ultraThinMaterial)
            .clipShape(Circle())
    }
}
