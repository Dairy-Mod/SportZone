
import SwiftUI

struct ProfileOrdersView: View {
    @Environment(AppRouter.self) var router
    @Environment(PedidosViewModel.self) var pedidosVM
    @Environment(AuthViewModel.self) var authVM
    @State private var pedidoSeleccionado: PedidoDTO?

    var body: some View {
        Group {
            if pedidosVM.pedidos.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "archivebox")
                        .font(.system(size: 56)).foregroundColor(.secondary)
                    Text("Aún no tienes pedidos.")
                        .font(.title3).fontWeight(.bold)
                    Button("Ir al catálogo") { router.navegar(a: .catalogo) }
                        .foregroundColor(.szPrimary).fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(pedidosVM.pedidos, id: \.idPedido) { pedido in
                    pedidoRow(pedido)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Mis Pedidos")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $pedidoSeleccionado) { pedido in
            pedidoDetalle(pedido)
        }
        .task {
            if let uid = authVM.usuarioActual?.idUsuario {
                await pedidosVM.cargarPedidosUsuario(id: uid)
            }
        }
    }

    func pedidoRow(_ pedido: PedidoDTO) -> some View {
        Button { pedidoSeleccionado = pedido } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("#\(pedido.idPedido)").font(.system(size: 14, weight: .black)).foregroundColor(.szPrimary)
                        Text(fechaFormateada(pedido.fechaPedido)).font(.caption).foregroundColor(.secondary)
                    }
                    Spacer()
                    estadoBadge(pedido.estado)
                }

                if let items = pedido.items, !items.isEmpty {
                    HStack(spacing: 8) {
                        ForEach(items.prefix(3), id: \.idPedidoItem) { item in
                            if let url = URL(string: item.imagenUrl ?? "") {
                                AsyncImage(url: url) { phase in
                                    if case .success(let img) = phase { img.resizable().scaledToFill() }
                                    else { Color(.systemGray5) }
                                }
                                .frame(width: 40, height: 40)
                                .cornerRadius(8)
                            }
                        }
                        if (items.count) > 3 {
                            Text("+\(items.count - 3)")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.szPrimary)
                        }
                        Spacer()
                        Text("\(AppConstants.currency)\(String(format: "%.0f", pedido.total))")
                            .font(.system(size: 15, weight: .black))
                    }
                }
            }
            .padding(14)
            .background(Color(.systemBackground))
            .cornerRadius(14)
            .shadow(color: .black.opacity(0.05), radius: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }

    func pedidoDetalle(_ pedido: PedidoDTO) -> some View {
        NavigationStack {
            List {
                Section("Información del pedido") {
                    LabeledContent("Número", value: "#\(pedido.idPedido)")
                    LabeledContent("Fecha", value: fechaFormateada(pedido.fechaPedido))
                    LabeledContent("Estado", value: EstadoPedido(rawValue: pedido.estado)?.label ?? pedido.estado)
                    LabeledContent("Total", value: "\(AppConstants.currency)\(String(format: "%.0f", pedido.total))")
                    LabeledContent("Método de pago", value: pedido.metodoPago)
                }
                Section("Envío") {
                    Text(pedido.direccionEnvio).font(.subheadline)
                }
                if let items = pedido.items {
                    Section("Productos (\(items.count))") {
                        ForEach(items, id: \.idPedidoItem) { item in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.nombreProducto ?? "Producto").fontWeight(.semibold)
                                    if let t = item.talla { Text("Talla: \(t)").font(.caption).foregroundColor(.secondary) }
                                    if let c = item.color { Text("Color: \(c)").font(.caption).foregroundColor(.secondary) }
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("x\(item.cantidad)").font(.caption).foregroundColor(.secondary)
                                    Text("\(AppConstants.currency)\(String(format: "%.0f", item.precioVenta * Double(item.cantidad)))")
                                        .fontWeight(.bold)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Pedido #\(pedido.idPedido)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cerrar") { pedidoSeleccionado = nil }
                }
            }
        }
        .presentationDetents([.large])
    }

    func estadoBadge(_ estado: String) -> some View {
        let e = EstadoPedido(rawValue: estado)
        let colores: [String: Color] = [
            "pendiente": .orange, "pagado": .purple,
            "enviado": .blue, "entregado": .green, "cancelado": .red
        ]
        return Text(e?.label ?? estado)
            .font(.caption2).fontWeight(.black)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background((colores[estado] ?? .gray).opacity(0.15))
            .foregroundColor(colores[estado] ?? .gray)
            .cornerRadius(6)
    }

    func fechaFormateada(_ str: String) -> String {
        let iso = ISO8601DateFormatter()
        let fmt = DateFormatter()
        fmt.dateStyle = .medium
        fmt.locale = Locale(identifier: "es_MX")
        if let d = iso.date(from: str) { return fmt.string(from: d) }
        return str
    }
}

extension PedidoDTO: Identifiable {
    public var id: Int { idPedido }
}
