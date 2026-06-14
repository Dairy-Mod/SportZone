
import SwiftUI

struct AdminSuppliersView: View {
    @Environment(AdminViewModel.self) var adminVM
    @Environment(ProductosViewModel.self) var productosVM
    @State private var mostrarNuevoProveedor = false
    @State private var mostrarOrdenRestock = false
    @State private var proveedorSeleccionado: ProveedorDTO?

    // Formulario nuevo proveedor
    @State private var fNombre = ""
    @State private var fContacto = ""
    @State private var fTelefono = ""
    @State private var fEmail = ""
    @State private var fDireccion = ""
    @State private var fTiempoEntrega = ""

    // Formulario restock
    @State private var restockProducto = ""
    @State private var restockCantidad = "50"
    @State private var restockProveedorId = 0
    @State private var restockEstado: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Stock bajo alert
                if !productosVM.productosStockBajo.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill").foregroundColor(.orange)
                            Text("\(productosVM.productosStockBajo.count) producto(s) con stock bajo")
                                .font(.system(size: 14, weight: .bold)).foregroundColor(.orange)
                        }
                        Button("Crear pedido de restock →") { mostrarOrdenRestock = true }
                            .font(.system(size: 13, weight: .semibold)).foregroundColor(.szPrimary)
                    }
                    .padding(14)
                    .background(Color.orange.opacity(0.08))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }

                // Proveedores
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Proveedores (\(adminVM.proveedores.count))")
                            .font(.system(size: 16, weight: .black))
                        Spacer()
                        Button { mostrarNuevoProveedor = true } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 22)).foregroundColor(.szPrimary)
                        }
                    }
                    .padding(.horizontal)

                    if adminVM.cargando {
                        ProgressView().frame(maxWidth: .infinity)
                    } else {
                        ForEach(adminVM.proveedores, id: \.idProveedor) { p in
                            proveedorRow(p)
                                .padding(.horizontal)
                        }
                    }
                }

                // Historial restock
                if !adminVM.restocks.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Pedidos de Restock").font(.system(size: 16, weight: .black)).padding(.horizontal)
                        ForEach(adminVM.restocks, id: \.idRestock) { r in
                            restockRow(r).padding(.horizontal)
                        }
                    }
                }

                Spacer(minLength: 30)
            }
            .padding(.top)
        }
        .navigationTitle("Proveedores")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $mostrarNuevoProveedor) { nuevoProveedorSheet }
        .sheet(isPresented: $mostrarOrdenRestock) { restockSheet }
        .task {
            await adminVM.cargarProveedores()
            await adminVM.cargarRestocks()
            if productosVM.productos.isEmpty { await productosVM.cargarProductos() }
        }
    }

    func proveedorRow(_ p: ProveedorDTO) -> some View {
        HStack(spacing: 14) {
            // Avatar inicial
            let inicial = String(p.nombre.prefix(2)).uppercased()
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.szPrimary.opacity(0.12))
                .frame(width: 48, height: 48)
                .overlay(Text(inicial).font(.system(size: 14, weight: .black)).foregroundColor(.szPrimary))

            VStack(alignment: .leading, spacing: 4) {
                Text(p.nombre).font(.system(size: 14, weight: .bold))
                if let email = p.contactoEmail {
                    Label(email, systemImage: "envelope").font(.caption).foregroundColor(.secondary)
                }
                if let tel = p.contactoTelefono {
                    Label(tel, systemImage: "phone").font(.caption).foregroundColor(.secondary)
                }
                if let dias = p.tiempoEntregaEstimado {
                    Label("\(dias) días entrega est.", systemImage: "clock")
                        .font(.caption2).foregroundColor(.szPrimary)
                }
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundColor(.secondary).font(.caption)
        }
        .padding(14)
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    func restockRow(_ r: PedidoRestockDTO) -> some View {
        let colores: [String: Color] = [
            "solicitado": .orange, "enviado": .blue, "recibido": .green, "cancelado": .red
        ]
        return HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(r.nombreProducto ?? "Producto #\(r.idProducto)")
                    .font(.system(size: 13, weight: .bold))
                Text("Proveedor: \(r.nombreProveedor ?? "#\(r.idProveedor)")")
                    .font(.caption).foregroundColor(.secondary)
                Text("Cantidad: \(r.cantidadSolicitada) unidades")
                    .font(.caption).foregroundColor(.secondary)
            }
            Spacer()
            Text(r.estado.capitalized)
                .font(.caption2).fontWeight(.black)
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background((colores[r.estado] ?? .gray).opacity(0.15))
                .foregroundColor(colores[r.estado] ?? .gray)
                .cornerRadius(6)
        }
        .padding(12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.04), radius: 3)
    }

    // MARK: - Sheets
    var nuevoProveedorSheet: some View {
        NavigationStack {
            Form {
                Section("Datos del proveedor") {
                    TextField("Nombre *", text: $fNombre)
                    TextField("Contacto", text: $fContacto)
                    TextField("Teléfono", text: $fTelefono).keyboardType(.phonePad)
                    TextField("Email", text: $fEmail).keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                    TextField("Dirección", text: $fDireccion)
                    TextField("Días de entrega estimados", text: $fTiempoEntrega).keyboardType(.numberPad)
                }
            }
            .navigationTitle("Nuevo Proveedor")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { mostrarNuevoProveedor = false }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Guardar") {
                        guard !fNombre.isEmpty else { return }
                        let req = ProveedorDTO(idProveedor: 0, nombre: fNombre,
                                              contactoNombre: fContacto.isEmpty ? nil : fContacto,
                                              contactoTelefono: fTelefono.isEmpty ? nil : fTelefono,
                                              contactoEmail: fEmail.isEmpty ? nil : fEmail,
                                              direccion: fDireccion.isEmpty ? nil : fDireccion,
                                              tiempoEntregaEstimado: Int(fTiempoEntrega),
                                              activo: true)
                        Task {
                            let _ = await adminVM.crearProveedor(req)
                            mostrarNuevoProveedor = false
                        }
                    }
                    .fontWeight(.bold)
                }
            }
        }
        .presentationDetents([.large])
    }

    var restockSheet: some View {
        NavigationStack {
            Form {
                Section("Producto") {
                    Picker("Seleccionar producto", selection: $restockProducto) {
                        ForEach(productosVM.productosStockBajo, id: \.idProducto) { p in
                            Text(p.nombre).tag(p.nombre)
                        }
                        ForEach(productosVM.productos, id: \.idProducto) { p in
                            Text(p.nombre).tag(p.nombre)
                        }
                    }
                }
                Section("Proveedor") {
                    Picker("Proveedor", selection: $restockProveedorId) {
                        ForEach(adminVM.proveedores, id: \.idProveedor) { p in
                            Text(p.nombre).tag(p.idProveedor)
                        }
                    }
                }
                Section("Cantidad") {
                    TextField("Cantidad a pedir", text: $restockCantidad)
                        .keyboardType(.numberPad)
                }
            }
            .navigationTitle("Pedido de Restock")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { mostrarOrdenRestock = false }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Enviar") {
                        guard let cantidad = Int(restockCantidad),
                              let p = productosVM.productos.first(where: { $0.nombre == restockProducto }) else { return }
                        let req = RestockCreateRequest(
                            idProducto: p.idProducto, idProveedor: restockProveedorId,
                            cantidadSolicitada: cantidad, fechaEstimadaEntrega: nil, notas: nil)
                        Task {
                            restockEstado = await adminVM.crearRestock(req)
                            mostrarOrdenRestock = false
                        }
                    }
                    .fontWeight(.bold)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
