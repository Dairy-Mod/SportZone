
import SwiftUI

struct AdminUsersView: View {
    @Environment(AdminViewModel.self) var adminVM
    @State private var busqueda = ""
    @State private var filtroRol = "Todos"
    @State private var usuarioSeleccionado: UsuarioDTO?

    var usuariosFiltrados: [UsuarioDTO] {
        adminVM.usuarios.filter { u in
            let matchRol = filtroRol == "Todos" || (filtroRol == "Admin" ? u.esAdmin : !u.esAdmin)
            let matchBusq = busqueda.isEmpty ||
                u.nombreCompleto.localizedCaseInsensitiveContains(busqueda) ||
                u.email.localizedCaseInsensitiveContains(busqueda)
            return matchRol && matchBusq
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Buscador
            HStack {
                Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                TextField("Buscar usuario...", text: $busqueda)
            }
            .padding(12)
            .background(Color(.systemGray6))
            .cornerRadius(12)
            .padding()

            // Filtro
            HStack(spacing: 8) {
                ForEach(["Todos", "Admin", "Cliente"], id: \.self) { rol in
                    CategoryChip(categoria: rol, isSelected: filtroRol == rol) {
                        filtroRol = rol
                    }
                }
                Spacer()
            }
            .padding(.horizontal)
            .padding(.bottom, 8)

            // Conteo
            HStack {
                Text("Usuarios (\(usuariosFiltrados.count))")
                    .font(.caption).fontWeight(.bold).foregroundColor(.secondary)
                Spacer()
            }
            .padding(.horizontal)
            .padding(.bottom, 4)

            if adminVM.cargando {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(usuariosFiltrados, id: \.idUsuario) { usuario in
                    usuarioRow(usuario)
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .onTapGesture { usuarioSeleccionado = usuario }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Usuarios")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: Binding(
            get: { usuarioSeleccionado },
            set: { usuarioSeleccionado = $0 }
        )) { u in
            usuarioDetalle(u)
        }
        .task { await adminVM.cargarUsuarios() }
    }

    func usuarioRow(_ u: UsuarioDTO) -> some View {
        HStack(spacing: 12) {
            // Iniciales
            let iniciales = u.nombreCompleto.components(separatedBy: " ")
                .compactMap { $0.first }.prefix(2).map(String.init).joined()
            Circle()
                .fill(u.esAdmin ? Color.szPrimary : Color(.systemGray4))
                .frame(width: 42, height: 42)
                .overlay(
                    Text(iniciales.uppercased())
                        .font(.system(size: 14, weight: .black))
                        .foregroundColor(.white)
                )

            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(u.nombreCompleto).font(.system(size: 14, weight: .bold))
                    if u.esAdmin {
                        Text("Admin")
                            .font(.caption2).fontWeight(.black)
                            .foregroundColor(.white)
                            .padding(.horizontal, 5).padding(.vertical, 2)
                            .background(Color.szPrimary)
                            .cornerRadius(4)
                    }
                    if u.cuentaBloqueada {
                        Image(systemName: "lock.fill").font(.caption).foregroundColor(.red)
                    }
                }
                Text(u.email).font(.caption).foregroundColor(.secondary)
            }

            Spacer()
            Image(systemName: "chevron.right").font(.caption).foregroundColor(.secondary)
        }
        .padding(12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.04), radius: 3)
    }

    func usuarioDetalle(_ u: UsuarioDTO) -> some View {
        NavigationStack {
            List {
                Section("Información") {
                    LabeledContent("Nombre", value: u.nombreCompleto)
                    LabeledContent("Email", value: u.email)
                    LabeledContent("Teléfono", value: u.telefono ?? "N/A")
                    LabeledContent("Rol", value: u.esAdmin ? "Administrador" : "Cliente")
                    LabeledContent("Registro", value: u.fechaRegistro)
                }
                Section("Acciones") {
                    Button(u.cuentaBloqueada ? "Desbloquear cuenta" : "Bloquear cuenta") {
                        Task {
                            await adminVM.toggleBloqueoUsuario(id: u.idUsuario)
                            usuarioSeleccionado = nil
                        }
                    }
                    .foregroundColor(u.cuentaBloqueada ? .green : .red)
                }
            }
            .navigationTitle(u.nombreCompleto)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cerrar") { usuarioSeleccionado = nil }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

extension UsuarioDTO: Identifiable {
    public var id: Int { idUsuario }
}
