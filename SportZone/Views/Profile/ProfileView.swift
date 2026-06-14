
import SwiftUI

struct ProfileView: View {
    @Environment(AppRouter.self) var router
    @Environment(AuthViewModel.self) var authVM
    @Environment(PedidosViewModel.self) var pedidosVM
    @Environment(PerfilViewModel.self) var perfilVM

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Avatar hero
                VStack(spacing: 10) {
                    ZStack(alignment: .bottomTrailing) {
                        Circle()
                            .fill(Color.szPrimary)
                            .frame(width: 88, height: 88)
                            .overlay(
                                Text(authVM.usuarioActual?.nombreCompleto.prefix(2).uppercased() ?? "US")
                                    .font(.system(size: 28, weight: .black))
                                    .foregroundColor(.white)
                            )
                            .shadow(color: .szPrimary.opacity(0.4), radius: 8)

                        Circle()
                            .fill(Color.szPrimary)
                            .frame(width: 26, height: 26)
                            .overlay(Image(systemName: "camera.fill").font(.system(size: 11)).foregroundColor(.white))
                            .offset(x: 2, y: 2)
                    }

                    Text(authVM.usuarioActual?.nombreCompleto ?? "Deportista")
                        .font(.system(size: 22, weight: .black))
                    Text(authVM.usuarioActual?.email ?? "atleta@sportzone.com")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    if authVM.esAdmin {
                        Button("Ir al Panel Admin") { router.navegar(a: .adminDashboard) }
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.szPrimary)
                    }
                }
                .padding(.top, 10)

                // Estadísticas rápidas
                HStack(spacing: 0) {
                    statItem(valor: "\(pedidosVM.pedidos.count)", label: "Pedidos")
                    Divider().frame(height: 40)
                    statItem(valor: "\(perfilVM.favoritos.count)", label: "Favoritos")
                    Divider().frame(height: 40)
                    statItem(valor: "\(perfilVM.direcciones.count)", label: "Direcciones")
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(14)
                .shadow(color: .black.opacity(0.05), radius: 4)
                .padding(.horizontal)

                // Secciones
                menuGroup(titulo: "Mi Cuenta") {
                    menuRow(icono: "bag.fill", titulo: "Mis Pedidos", color: .szPrimary) { router.navegar(a: .misPedidos) }
                    Divider().padding(.leading, 52)
                    menuRow(icono: "heart.fill", titulo: "Favoritos", color: .red) { router.navegar(a: .favoritos) }
                    Divider().padding(.leading, 52)
                    menuRow(icono: "mappin.circle.fill", titulo: "Mis Direcciones", color: .blue) { router.navegar(a: .misDirectiones) }
                    Divider().padding(.leading, 52)
                    menuRow(icono: "creditcard.fill", titulo: "Métodos de Pago", color: .green) { router.navegar(a: .misPagos) }
                }

                menuGroup(titulo: "Preferencias") {
                    Toggle(isOn: Bindable(perfilVM).notificacionesActivas) {
                        Label("Notificaciones", systemImage: "bell.fill")
                            .foregroundColor(.orange)
                    }
                    .tint(.szPrimary)
                    .padding(.horizontal)
                    .padding(.vertical, 12)
                }

                menuGroup(titulo: "Soporte") {
                    menuRow(icono: "questionmark.circle.fill", titulo: "Ayuda y soporte", color: .purple) {}
                    Divider().padding(.leading, 52)
                    menuRow(icono: "doc.text.fill", titulo: "Términos y condiciones", color: .gray) {}
                    Divider().padding(.leading, 52)
                    menuRow(icono: "shield.fill", titulo: "Privacidad", color: .teal) {}
                }

                // Cerrar sesión
                Button {
                    authVM.logout()
                    router.navegar(a: .login)
                } label: {
                    Label("Cerrar sesión", systemImage: "arrow.right.square.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(12)
                }
                .padding(.horizontal)

                // Permite desplazar el botón completamente por encima del TabBar.
                Color.clear
                    .frame(height: 80)
            }
        }
        .navigationTitle("Mi Perfil")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if let uid = authVM.usuarioActual?.idUsuario {
                await pedidosVM.cargarPedidosUsuario(id: uid)
            }
        }
    }

    func statItem(valor: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(valor).font(.system(size: 20, weight: .black)).foregroundColor(.szPrimary)
            Text(label).font(.caption).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    func menuGroup<Content: View>(titulo: String, @ViewBuilder contenido: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(titulo)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.secondary)
                .padding(.leading)
                .padding(.bottom, 6)

            VStack(spacing: 0) {
                contenido()
            }
            .background(Color(.systemBackground))
            .cornerRadius(14)
            .shadow(color: .black.opacity(0.05), radius: 4)
        }
        .padding(.horizontal)
    }

    func menuRow(icono: String, titulo: String, color: Color, accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            HStack(spacing: 14) {
                Image(systemName: icono)
                    .font(.system(size: 16))
                    .foregroundColor(color)
                    .frame(width: 28)
                Text(titulo)
                    .font(.system(size: 15))
                    .foregroundColor(.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
            .padding(.vertical, 14)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
