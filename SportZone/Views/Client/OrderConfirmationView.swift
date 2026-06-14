
import SwiftUI

struct OrderConfirmationView: View {
    @Environment(AppRouter.self) var router
    @Environment(PedidosViewModel.self) var pedidosVM

    @State private var escalaCheck: CGFloat = 0.3
    @State private var opacidad: Double = 0

    var ultimoPedido: PedidoDTO? { pedidosVM.pedidos.first }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("SportZone")
                    .font(.system(size: 20, weight: .black))
                    .foregroundColor(.szPrimary)
                Spacer()
                Button("Cerrar") { router.navegar(a: .home) }
                    .foregroundColor(.secondary)
            }
            .padding()

            ScrollView {
                VStack(spacing: 24) {
                    // Check animado
                    ZStack {
                        Circle()
                            .fill(Color.green.opacity(0.1))
                            .frame(width: 100, height: 100)
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 64))
                            .foregroundColor(.green)
                    }
                    .scaleEffect(escalaCheck)
                    .opacity(opacidad)

                    VStack(spacing: 8) {
                        Text("¡Pedido Confirmado!")
                            .font(.system(size: 28, weight: .black))
                            .foregroundColor(.szPrimary)
                        Text("Gracias por tu compra.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .opacity(opacidad)

                    // Tarjeta resumen
                    if let pedido = ultimoPedido {
                        VStack(spacing: 16) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Número de pedido").font(.caption).foregroundColor(.secondary)
                                    Text("#\(pedido.idPedido)").font(.system(size: 16, weight: .black)).foregroundColor(.szPrimary)
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("Total").font(.caption).foregroundColor(.secondary)
                                    Text("\(AppConstants.currency)\(String(format: "%.0f", pedido.total))")
                                        .font(.system(size: 18, weight: .black))
                                }
                            }

                            Divider()

                            infoRow(icono: "creditcard.fill", titulo: pedido.metodoPago, subtitulo: "Método de pago")
                            infoRow(icono: "mappin.circle.fill", titulo: pedido.direccionEnvio, subtitulo: "Dirección de entrega")
                            infoRow(icono: "clock.fill", titulo: EstadoPedido(rawValue: pedido.estado)?.label ?? pedido.estado, subtitulo: "Estado")
                        }
                        .padding(20)
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.06), radius: 8)
                        .opacity(opacidad)
                    }

                    // Botones
                    VStack(spacing: 12) {
                        PrimaryButton(titulo: "Rastrear Pedido", icono: "truck.box.fill") {
                            router.navegar(a: .misPedidos)
                        }
                        SecondaryButton(titulo: "Seguir comprando", icono: "storefront") {
                            router.navegar(a: .home)
                        }
                    }
                    .opacity(opacidad)
                    .padding(.bottom, 30)
                }
                .padding()
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6).delay(0.2)) {
                escalaCheck = 1
                opacidad = 1
            }
        }
    }

    func infoRow(icono: String, titulo: String, subtitulo: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icono)
                .font(.system(size: 20))
                .foregroundColor(.secondary)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(titulo).font(.system(size: 13, weight: .bold)).lineLimit(1)
                Text(subtitulo).font(.caption).foregroundColor(.secondary)
            }
            Spacer()
        }
    }
}
