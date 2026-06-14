
import SwiftUI

struct AdminDashboardView: View {
    @Environment(AppRouter.self) var router
    @Environment(PedidosViewModel.self) var pedidosVM
    @Environment(AdminViewModel.self) var adminVM
    @Environment(AuthViewModel.self) var authVM
    @State private var busqueda = ""
    @State private var filtroEstado = "Todos"
    @State private var mostrarCuponSheet = false
    @State private var codigoCupon = ""
    @State private var tipoCupon = "PORCENTAJE"
    @State private var valorCupon = ""

    let filtros = ["Todos", "pendiente", "pagado", "enviado", "entregado", "cancelado"]

    var pedidosFiltrados: [PedidoDTO] {
        pedidosVM.pedidos.filter { p in
            let matchFiltro = filtroEstado == "Todos" || p.estado == filtroEstado
            let matchBusq = busqueda.isEmpty ||
                "\(p.idPedido)".contains(busqueda) ||
                p.direccionEnvio.localizedCaseInsensitiveContains(busqueda)
            return matchFiltro && matchBusq
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header admin
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Panel Admin").font(.system(size: 22, weight: .black))
                        Text("SportZone").font(.subheadline).foregroundColor(.szPrimary)
                    }
                    Spacer()
                    Button { authVM.logout(); router.navegar(a: .login) } label: {
                        Image(systemName: "arrow.right.square.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.red)
                    }
                }
                .padding(.horizontal)

                // Stats cards
                statsGrid

                // Buscador + filtro
                VStack(spacing: 10) {
                    HStack {
                        Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                        TextField("Buscar pedido...", text: $busqueda)
                    }
                    .padding(10)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(filtros, id: \.self) { f in
                                CategoryChip(categoria: f == "Todos" ? "Todos" : EstadoPedido(rawValue: f)?.label ?? f,
                                             isSelected: filtroEstado == f) {
                                    filtroEstado = f
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)

                // Pedidos
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Pedidos (\(pedidosFiltrados.count))")
                            .font(.system(size: 16, weight: .black))
                        Spacer()
                        Button("+ Cupón") { mostrarCuponSheet = true }
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(Color.szPrimary)
                            .cornerRadius(8)
                    }
                    .padding(.horizontal)

                    ForEach(pedidosFiltrados, id: \.idPedido) { pedido in
                        pedidoAdminRow(pedido)
                    }
                    .padding(.horizontal)
                }

                Spacer(minLength: 30)
            }
            .padding(.top)
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $mostrarCuponSheet) { cuponSheet }
        .task {
            await pedidosVM.cargarPedidos()
            await adminVM.cargarCupones()
        }
    }

    var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            statCard(titulo: "Ventas totales",
                     valor: "\(AppConstants.currency)\(Int(pedidosVM.totalVentas))",
                     icono: "dollarsign.circle.fill", color: .green)
            statCard(titulo: "Total pedidos",
                     valor: "\(pedidosVM.pedidos.count)",
                     icono: "shippingbox.fill", color: .szPrimary)
            statCard(titulo: "Pendientes",
                     valor: "\(pedidosVM.pedidosPendientes)",
                     icono: "clock.fill", color: .orange)
            statCard(titulo: "Cancelados",
                     valor: "\(pedidosVM.pedidosCancelados)",
                     icono: "xmark.circle.fill", color: .red)
        }
        .padding(.horizontal)
    }

    func statCard(titulo: String, valor: String, icono: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icono).foregroundColor(color).font(.system(size: 18))
                Spacer()
            }
            Text(valor).font(.system(size: 20, weight: .black)).foregroundColor(color)
            Text(titulo).font(.caption).foregroundColor(.secondary)
        }
        .padding(14)
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    func pedidoAdminRow(_ pedido: PedidoDTO) -> some View {
        let colores: [String: Color] = [
            "pendiente": .orange, "pagado": .purple,
            "enviado": .blue, "entregado": .green, "cancelado": .red
        ]
        let color = colores[pedido.estado] ?? .gray

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("#\(pedido.idPedido)").font(.system(size: 13, weight: .black))
                    Text(pedido.metodoPago).font(.caption).foregroundColor(.secondary)
                }
                Spacer()
                Text(EstadoPedido(rawValue: pedido.estado)?.label ?? pedido.estado)
                    .font(.caption2).fontWeight(.black)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(color.opacity(0.15))
                    .foregroundColor(color)
                    .cornerRadius(6)
            }

            HStack {
                Image(systemName: "mappin").foregroundColor(.secondary).font(.caption)
                Text(pedido.direccionEnvio).font(.caption).foregroundColor(.secondary).lineLimit(1)
                Spacer()
                Text("\(AppConstants.currency)\(String(format: "%.0f", pedido.total))")
                    .font(.system(size: 14, weight: .black)).foregroundColor(.szPrimary)
            }

            // Cambiar estado
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(EstadoPedido.allCases, id: \.self) { estado in
                        if estado.rawValue != pedido.estado {
                            Button(estado.label) {
                                Task { await pedidosVM.actualizarEstado(pedidoId: pedido.idPedido, nuevoEstado: estado.rawValue) }
                            }
                            .font(.system(size: 10, weight: .semibold))
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(Color(.systemGray6))
                            .cornerRadius(6)
                        }
                    }
                }
            }
        }
        .padding(14)
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    var cuponSheet: some View {
        NavigationStack {
            Form {
                Section("Nuevo cupón") {
                    TextField("Código (ej: SPORT20)", text: $codigoCupon)
                        .textInputAutocapitalization(.characters)
                    Picker("Tipo", selection: $tipoCupon) {
                        Text("Porcentaje %").tag("PORCENTAJE")
                        Text("Monto fijo").tag("MONTO")
                    }
                    TextField(tipoCupon == "PORCENTAJE" ? "Valor (ej: 10)" : "Monto (ej: 200)",
                              text: $valorCupon)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle("Crear Cupón")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { mostrarCuponSheet = false }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Crear") {
                        guard !codigoCupon.isEmpty, let valor = Double(valorCupon) else { return }
                        let fmt = DateFormatter(); fmt.dateFormat = "yyyy-MM-dd"
                        let hoy = fmt.string(from: Date())
                        let fin = fmt.string(from: Calendar.current.date(byAdding: .month, value: 3, to: Date()) ?? Date())
                        let req = CuponCreateRequest(codigo: codigoCupon.uppercased(),
                                                      tipo: tipoCupon, valor: valor,
                                                      fechaInicio: hoy, fechaFin: fin, maxUso: nil)
                        Task {
                            let _ = await adminVM.crearCupon(req)
                            mostrarCuponSheet = false
                        }
                    }
                    .fontWeight(.bold)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
