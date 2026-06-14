
import SwiftUI

struct CartView: View {
    @Environment(AppRouter.self) var router
    @Environment(CarritoViewModel.self) var carritoVM
    @Environment(AdminViewModel.self) var adminVM
    @State private var toastMsg = ""
    @State private var mostrarToast = false
    @State private var toastTipo = ToastTipo.info

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button { router.retroceder() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text("Mi Carrito")
                        .font(.system(size: 20, weight: .black))
                        .foregroundColor(.szPrimary)
                    Text("\(carritoVM.totalItems) artículos")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.leading, 4)
                Spacer()
            }
            .padding()
            .background(Color(.systemBackground).shadow(radius: 1))

            if carritoVM.estaVacio {
                // Carrito vacío
                VStack(spacing: 16) {
                    Spacer()
                    Image(systemName: "cart")
                        .font(.system(size: 64))
                        .foregroundColor(.secondary)
                    Text("Tu carrito está vacío")
                        .font(.title3)
                        .fontWeight(.bold)
                    Button("Ir a la tienda") { router.navegar(a: .catalogo) }
                        .fontWeight(.bold)
                        .foregroundColor(.szPrimary)
                    Spacer()
                }
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        // Items
                        ForEach(carritoVM.items) { item in
                            CartItemRow(item: item,
                                        onActualizar: { id, qty in carritoVM.actualizar(itemId: id, nuevaCantidad: qty) },
                                        onEliminar: { id in carritoVM.eliminar(itemId: id) })
                        }

                        // Cupón
                        cuponSection

                        // Resumen
                        resumenSection

                        Spacer(minLength: 90)
                    }
                    .padding()
                }
            }
        }
        .navigationBarHidden(true)
        .overlay(alignment: .bottom) {
            if !carritoVM.estaVacio {
                PrimaryButton(titulo: "Proceder al Checkout", icono: "arrow.right") {
                    router.navegar(a: .checkout)
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
                .background(Color(.systemBackground).shadow(radius: 8))
            }
        }
        .toast(mostrar: $mostrarToast, mensaje: toastMsg, tipo: toastTipo)
    }

    var cuponSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("¿Tienes un cupón?").font(.system(size: 14, weight: .bold))
            HStack {
                Image(systemName: "tag").foregroundColor(.secondary)
                TextField("Código de cupón", text: Bindable(carritoVM).codigoCupon)
                    .textInputAutocapitalization(.characters)
                Spacer()
                if carritoVM.cuponAplicado != nil {
                    Button { carritoVM.removerCupon() } label: {
                        Image(systemName: "xmark.circle.fill").foregroundColor(.red)
                    }
                } else {
                    Button("Aplicar") {
                        let ok = carritoVM.aplicarCupon(cupones: adminVM.cupones)
                        toastMsg = ok ? "✅ Cupón \(carritoVM.cuponAplicado?.codigo ?? "") aplicado." : "❌ Cupón inválido."
                        toastTipo = ok ? .success : .error
                        withAnimation { mostrarToast = true }
                    }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.szPrimary)
                }
            }
            .padding(12)
            .background(Color(.systemGray6))
            .cornerRadius(10)

            if let c = carritoVM.cuponAplicado {
                HStack {
                    Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                    Text("Cupón \(c.codigo) aplicado — \(c.tipo == "PORCENTAJE" ? "\(Int(c.valor))% de descuento" : "-\(AppConstants.currency)\(Int(c.valor))")")
                        .font(.caption)
                        .foregroundColor(.green)
                }
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    var resumenSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Resumen").font(.system(size: 16, weight: .black))
                Spacer()
            }
            Divider()
            row("Subtotal", valor: carritoVM.subtotal)
            if carritoVM.descuento > 0 {
                row("Descuento cupón", valor: -carritoVM.descuento, color: .green)
            }
            row("Envío", texto: "Gratis", color: .green)
            Divider()
            HStack {
                Text("Total").font(.system(size: 18, weight: .black))
                Spacer()
                Text("\(AppConstants.currency)\(String(format: "%.0f", carritoVM.total))")
                    .font(.system(size: 22, weight: .black))
                    .foregroundColor(.szPrimary)
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    func row(_ label: String, valor: Double? = nil, texto: String? = nil, color: Color = .primary) -> some View {
        HStack {
            Text(label).font(.system(size: 14)).foregroundColor(.secondary)
            Spacer()
            if let v = valor {
                Text("\(v < 0 ? "-" : "")\(AppConstants.currency)\(abs(v), specifier: "%.0f")")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(color)
            } else if let t = texto {
                Text(t).font(.system(size: 14, weight: .semibold)).foregroundColor(color)
            }
        }
    }
}
