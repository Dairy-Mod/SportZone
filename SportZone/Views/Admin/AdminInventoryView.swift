
import SwiftUI

struct AdminInventoryView: View {
    @Environment(ProductosViewModel.self) var productosVM
    @Environment(AdminViewModel.self) var adminVM
    @State private var busqueda = ""
    @State private var categoriaFiltro = "Todos"
    @State private var soloStockBajo = false
    @State private var mostrarFormulario = false
    @State private var productoEditando: ProductoDTO?

    // Formulario
    @State private var fNombre = ""
    @State private var fMarca = ""
    @State private var fPrecio = ""
    @State private var fPrecioOferta = ""
    @State private var fCategoria = ""
    @State private var fStock = ""
    @State private var fStockMinimo = "5"
    @State private var fDescripcion = ""
    @State private var fImagenUrl = ""

    var productosMostrados: [ProductoDTO] {
        productosVM.productos.filter { p in
            let matchCat = categoriaFiltro == "Todos" || p.nombreCategoria == categoriaFiltro
            let matchBusq = busqueda.isEmpty || p.nombre.localizedCaseInsensitiveContains(busqueda)
            let matchStock = soloStockBajo ? p.stockBajo : true
            return matchCat && matchBusq && matchStock
        }
    }

    var categorias: [String] {
        ["Todos"] + Array(Set(productosVM.productos.compactMap { $0.nombreCategoria })).sorted()
    }

    var stockBajoCount: Int { productosVM.productosStockBajo.count }

    var body: some View {
        VStack(spacing: 0) {
            // Buscador
            HStack {
                Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                TextField("Buscar producto...", text: $busqueda)
                Spacer()
                if stockBajoCount > 0 {
                    Button {
                        soloStockBajo.toggle()
                    } label: {
                        Label("\(stockBajoCount)", systemImage: "exclamationmark.triangle.fill")
                            .font(.caption).fontWeight(.bold)
                            .foregroundColor(soloStockBajo ? .white : .orange)
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(soloStockBajo ? Color.orange : Color.orange.opacity(0.15))
                            .cornerRadius(8)
                    }
                }
            }
            .padding(12)
            .background(Color(.systemGray6))
            .cornerRadius(12)
            .padding()

            // Categorías
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(categorias, id: \.self) { cat in
                        CategoryChip(categoria: cat, isSelected: categoriaFiltro == cat) {
                            categoriaFiltro = cat
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(.bottom, 8)

            // Conteo
            HStack {
                Text("Productos (\(productosMostrados.count))")
                    .font(.caption).fontWeight(.bold).foregroundColor(.secondary)
                Spacer()
            }
            .padding(.horizontal)

            // Lista
            List(productosMostrados, id: \.idProducto) { p in
                productoRow(p)
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            Task { await productosVM.eliminarProducto(id: p.idProducto) }
                        } label: {
                            Label("Eliminar", systemImage: "trash")
                        }
                        Button {
                            abrirEditar(p)
                        } label: {
                            Label("Editar", systemImage: "pencil")
                        }
                        .tint(.blue)
                    }
            }
            .listStyle(.plain)
        }
        .navigationTitle("Inventario")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { abrirNuevo() } label: {
                    Image(systemName: "plus").fontWeight(.bold)
                }
            }
        }
        .sheet(isPresented: $mostrarFormulario) { formularioSheet }
        .task { if productosVM.productos.isEmpty { await productosVM.cargarProductos() } }
    }

    func productoRow(_ p: ProductoDTO) -> some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: p.imagenUrl ?? "")) { phase in
                if case .success(let img) = phase { img.resizable().scaledToFill() }
                else { Color(.systemGray5) }
            }
            .frame(width: 56, height: 56)
            .cornerRadius(10)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(p.nombre).font(.system(size: 13, weight: .bold)).lineLimit(1)
                    Spacer()
                    Text("\(AppConstants.currency)\(String(format: "%.0f", p.precioDisplay))")
                        .font(.system(size: 13, weight: .black)).foregroundColor(.szPrimary)
                }
                HStack {
                    if let cat = p.nombreCategoria {
                        Text(cat).font(.caption2)
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Color(.systemGray5))
                            .cornerRadius(4)
                    }
                    if let marca = p.marca {
                        Text(marca).font(.caption2).foregroundColor(.secondary)
                    }
                    Spacer()
                    stockBadge(p)
                }
            }
        }
        .padding(10)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.04), radius: 3)
    }

    func stockBadge(_ p: ProductoDTO) -> some View {
        let esBajo = p.stockBajo
        return Label("\(p.stockActual)", systemImage: esBajo ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
            .font(.caption2).fontWeight(.bold)
            .foregroundColor(esBajo ? .orange : .green)
    }

    // MARK: - Formulario
    func abrirNuevo() {
        productoEditando = nil
        fNombre = ""; fMarca = ""; fPrecio = ""; fPrecioOferta = ""
        fCategoria = ""; fStock = ""; fStockMinimo = "5"; fDescripcion = ""; fImagenUrl = ""
        mostrarFormulario = true
    }

    func abrirEditar(_ p: ProductoDTO) {
        productoEditando = p
        fNombre = p.nombre; fMarca = p.marca ?? ""
        fPrecio = "\(p.precioNormal)"
        fPrecioOferta = p.precioOferta != nil ? "\(p.precioOferta!)" : ""
        fCategoria = p.nombreCategoria ?? ""
        fStock = "\(p.stockActual)"; fStockMinimo = "\(p.stockMinimo)"
        fDescripcion = p.descripcion ?? ""; fImagenUrl = p.imagenUrl ?? ""
        mostrarFormulario = true
    }

    var formularioSheet: some View {
        NavigationStack {
            Form {
                Section("Información básica") {
                    TextField("Nombre del producto *", text: $fNombre)
                    TextField("Marca", text: $fMarca)
                    TextField("Categoría", text: $fCategoria)
                    TextField("Descripción", text: $fDescripcion, axis: .vertical)
                        .lineLimit(3)
                }
                Section("Precios") {
                    HStack {
                        Text(AppConstants.currency)
                        TextField("Precio normal *", text: $fPrecio).keyboardType(.decimalPad)
                    }
                    HStack {
                        Text(AppConstants.currency)
                        TextField("Precio oferta (opcional)", text: $fPrecioOferta).keyboardType(.decimalPad)
                    }
                }
                Section("Stock") {
                    TextField("Stock actual *", text: $fStock).keyboardType(.numberPad)
                    TextField("Stock mínimo", text: $fStockMinimo).keyboardType(.numberPad)
                }
                Section("Imagen") {
                    TextField("URL de imagen", text: $fImagenUrl)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                }
            }
            .navigationTitle(productoEditando == nil ? "Nuevo Producto" : "Editar Producto")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { mostrarFormulario = false }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Guardar") {
                        guard !fNombre.isEmpty, let precio = Double(fPrecio) else { return }
                        let req = ProductoCreateRequest(
                            nombre: fNombre, descripcion: fDescripcion.isEmpty ? nil : fDescripcion,
                            idCategoria: nil, marca: fMarca.isEmpty ? nil : fMarca,
                            precioNormal: precio,
                            precioOferta: Double(fPrecioOferta),
                            stockActual: Int(fStock) ?? 0,
                            stockMinimo: Int(fStockMinimo) ?? 5,
                            imagenUrl: fImagenUrl.isEmpty ? nil : fImagenUrl)
                        Task {
                            if let editando = productoEditando {
                                let _ = await productosVM.actualizarProducto(id: editando.idProducto, req: req)
                            } else {
                                let _ = await productosVM.crearProducto(req)
                            }
                            mostrarFormulario = false
                        }
                    }
                    .fontWeight(.bold)
                }
            }
        }
        .presentationDetents([.large])
    }
}
