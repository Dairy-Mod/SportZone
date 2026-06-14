
import SwiftUI

struct ProfileAddressesView: View {
    @Environment(PerfilViewModel.self) var perfilVM
    @State private var mostrarAgregar = false
    @State private var nombre = ""
    @State private var nombreCompleto = ""
    @State private var calle = ""
    @State private var colonia = ""
    @State private var ciudad = ""
    @State private var telefono = ""

    var body: some View {
        List {
            ForEach(perfilVM.direcciones) { dir in
                direccionRow(dir)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
            .onDelete { idx in
                idx.forEach { perfilVM.eliminarDireccion(id: perfilVM.direcciones[$0].id) }
            }
        }
        .listStyle(.plain)
        .overlay {
            if perfilVM.direcciones.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "mappin.circle").font(.system(size: 48)).foregroundColor(.secondary)
                    Text("No tienes direcciones guardadas.").foregroundColor(.secondary)
                }
            }
        }
        .navigationTitle("Mis Direcciones")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { mostrarAgregar = true } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $mostrarAgregar) { agregarSheet }
    }

    func direccionRow(_ dir: DireccionLocal) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "mappin.circle.fill")
                .font(.system(size: 22))
                .foregroundColor(dir.esPrincipal ? .szPrimary : .secondary)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(dir.nombre).font(.system(size: 14, weight: .bold))
                    if dir.esPrincipal {
                        Text("Principal")
                            .font(.caption2).fontWeight(.black)
                            .foregroundColor(.white)
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Color.szPrimary)
                            .cornerRadius(6)
                    }
                }
                Text(dir.calle).font(.subheadline).foregroundColor(.secondary)
                Text("\(dir.colonia), \(dir.ciudad)").font(.caption).foregroundColor(.secondary)
            }

            Spacer()

            if !dir.esPrincipal {
                Button("Principal") { perfilVM.setPrincipal(id: dir.id) }
                    .font(.caption).foregroundColor(.szPrimary)
            }
        }
        .padding(14)
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    var agregarSheet: some View {
        NavigationStack {
            Form {
                Section("Datos de la dirección") {
                    TextField("Nombre (ej: Casa)", text: $nombre)
                    TextField("Nombre del receptor", text: $nombreCompleto)
                    TextField("Calle y número", text: $calle)
                    TextField("Colonia", text: $colonia)
                    TextField("Ciudad", text: $ciudad)
                    TextField("Teléfono", text: $telefono).keyboardType(.phonePad)
                }
            }
            .navigationTitle("Nueva Dirección")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { mostrarAgregar = false }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Guardar") {
                        guard !nombre.isEmpty, !calle.isEmpty else { return }
                        perfilVM.agregarDireccion(DireccionLocal(
                            nombre: nombre, nombreCompleto: nombreCompleto,
                            calle: calle, colonia: colonia,
                            ciudad: ciudad, telefono: telefono, esPrincipal: false))
                        mostrarAgregar = false
                    }
                    .fontWeight(.bold)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
