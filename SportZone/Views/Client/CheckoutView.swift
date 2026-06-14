
import SwiftUI

struct CheckoutView: View {
    @Environment(AppRouter.self) var router
    @Environment(AuthViewModel.self) var authVM
    @Environment(CarritoViewModel.self) var carritoVM
    @Environment(PedidosViewModel.self) var pedidosVM
    @Environment(PerfilViewModel.self) var perfilVM
    @State private var mostrarDireccionSheet = false
    @State private var mostrarPagoSheet = false
    @State private var notas = ""
    @State private var procesando = false

    var direccion: DireccionLocal? { perfilVM.direccionPrincipal }
    var metodoPago: MetodoPagoLocal? { perfilVM.metodosPago.first }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Header
                HStack {
                    Button { router.retroceder() } label: {
                        Image(systemName: "chevron.left").font(.system(size: 17, weight: .semibold))
                    }
                    Text("Checkout").font(.system(size: 20, weight: .black)).padding(.leading, 4)
                    Spacer()
                }
                .padding(.horizontal)

                // Dirección
                seccionCard(titulo: "Dirección de envío", icono: "mappin.circle.fill") {
                    if let d = direccion {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(d.nombreCompleto).fontWeight(.bold)
                            Text(d.calle).font(.subheadline).foregroundColor(.secondary)
                            Text("\(d.colonia), \(d.ciudad)").font(.subheadline).foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    } else {
                        Button("+ Agregar dirección") { mostrarDireccionSheet = true }
                            .foregroundColor(.szPrimary)
                            .fontWeight(.semibold)
                    }
                } accion: { mostrarDireccionSheet = true }

                // Pago
                seccionCard(titulo: "Método de pago", icono: "creditcard.fill") {
                    if let pm = metodoPago {
                        HStack {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.szPrimary)
                                .frame(width: 44, height: 28)
                                .overlay(Text(pm.tipo.uppercased()).font(.system(size: 9, weight: .black)).foregroundColor(.white))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(pm.titulo).font(.subheadline).fontWeight(.bold)
                                Text(pm.subtitulo).font(.caption).foregroundColor(.secondary)
                            }
                            Spacer()
                        }
                    } else {
                        Button("+ Agregar tarjeta") { mostrarPagoSheet = true }
                            .foregroundColor(.szPrimary)
                            .fontWeight(.semibold)
                    }
                } accion: { mostrarPagoSheet = true }

                // Resumen de orden
                seccionCard(titulo: "Resumen de orden", icono: "list.bullet.rectangle") {
                    VStack(spacing: 8) {
                        ForEach(carritoVM.items) { item in
                            HStack {
                                AsyncImage(url: URL(string: item.producto.imagenUrl ?? "")) { phase in
                                    if case .success(let img) = phase { img.resizable().scaledToFill() }
                                    else { Color(.systemGray5) }
                                }
                                .frame(width: 44, height: 44)
                                .cornerRadius(8)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.producto.nombre).font(.caption).fontWeight(.bold).lineLimit(1)
                                    if let t = item.variante?.talla { Text("Talla: \(t)").font(.caption2).foregroundColor(.secondary) }
                                }
                                Spacer()
                                Text("x\(item.cantidad)").font(.caption).foregroundColor(.secondary)
                                Text("\(AppConstants.currency)\(String(format: "%.0f", item.subtotal))")
                                    .font(.caption).fontWeight(.bold)
                            }
                        }
                        Divider()
                        if carritoVM.descuento > 0 {
                            HStack {
                                Text("Descuento").font(.subheadline).foregroundColor(.green)
                                Spacer()
                                Text("-\(AppConstants.currency)\(String(format: "%.0f", carritoVM.descuento))")
                                    .font(.subheadline).fontWeight(.bold).foregroundColor(.green)
                            }
                        }
                        HStack {
                            Text("Total a pagar").font(.system(size: 16, weight: .black))
                            Spacer()
                            Text("\(AppConstants.currency)\(String(format: "%.0f", carritoVM.total))")
                                .font(.system(size: 18, weight: .black)).foregroundColor(.szPrimary)
                        }
                    }
                } accion: {}

                // Notas opcionales
                VStack(alignment: .leading, spacing: 6) {
                    Text("Notas (opcional)").font(.caption).fontWeight(.semibold).foregroundColor(.secondary)
                    TextField("Instrucciones especiales...", text: $notas, axis: .vertical)
                        .lineLimit(3)
                        .padding(12)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                }
                .padding(.horizontal)

                // Confirmar
                PrimaryButton(titulo: "Confirmar Pedido",
                              icono: "checkmark.circle.fill",
                              cargando: procesando) {
                    Task { await confirmarPedido() }
                }
                .padding(.horizontal)
                .disabled(direccion == nil || metodoPago == nil)
                .padding(.bottom, 30)
            }
            .padding(.top)
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $mostrarDireccionSheet) {
            DireccionSheet(perfilVM: perfilVM, onCerrar: { mostrarDireccionSheet = false })
        }
    }

    func confirmarPedido() async {
        guard let usuario = authVM.usuarioActual,
              let dir = direccion,
              let pm = metodoPago else { return }
        procesando = true

        let items = carritoVM.items.map { item in
            PedidoItemRequest(idVariante: item.variante?.idVariante ?? 0,
                              cantidad: item.cantidad,
                              precioVenta: item.precioUnitario)
        }
        let req = PedidoCreateRequest(
            idUsuario: usuario.idUsuario,
            direccionEnvio: "\(dir.calle), \(dir.colonia), \(dir.ciudad)",
            metodoPago: pm.titulo,
            idCupon: nil,
            notas: notas.isEmpty ? nil : notas,
            items: items
        )
        if let _ = await pedidosVM.crearPedido(req: req) {
            carritoVM.vaciar()
            router.navegar(a: .confirmacionPedido)
        }
        procesando = false
    }

    func seccionCard<Content: View>(titulo: String, icono: String, @ViewBuilder contenido: () -> Content, accion: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icono).foregroundColor(.szPrimary)
                Text(titulo).font(.system(size: 14, weight: .bold))
                Spacer()
                Button("Cambiar") { accion() }
                    .font(.caption)
                    .foregroundColor(.szPrimary)
            }
            contenido()
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 4)
        .padding(.horizontal)
    }
}

struct DireccionSheet: View {
    var perfilVM: PerfilViewModel
    var onCerrar: () -> Void
    @State private var nombre = ""
    @State private var nombreCompleto = ""
    @State private var calle = ""
    @State private var colonia = ""
    @State private var ciudad = ""
    @State private var telefono = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Datos de entrega") {
                    TextField("Nombre del domicilio (ej: Casa)", text: $nombre)
                    TextField("Nombre completo del receptor", text: $nombreCompleto)
                    TextField("Calle y número", text: $calle)
                    TextField("Colonia", text: $colonia)
                    TextField("Ciudad", text: $ciudad)
                    TextField("Teléfono de contacto", text: $telefono)
                        .keyboardType(.phonePad)
                }
            }
            .navigationTitle("Nueva Dirección")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { onCerrar() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Guardar") {
                        guard !nombre.isEmpty, !calle.isEmpty else { return }
                        perfilVM.agregarDireccion(DireccionLocal(
                            nombre: nombre, nombreCompleto: nombreCompleto,
                            calle: calle, colonia: colonia,
                            ciudad: ciudad, telefono: telefono, esPrincipal: false))
                        onCerrar()
                    }
                    .fontWeight(.bold)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
