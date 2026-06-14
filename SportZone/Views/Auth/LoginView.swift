
import SwiftUI

struct LoginView: View {
    @Environment(AppRouter.self) var router
    @Environment(AuthViewModel.self) var authVM
    @State private var email = ""
    @State private var password = ""
    @State private var mostrarRecuperacion = false
    @State private var emailRecuperar = ""
    @State private var nuevaPass = ""
    @State private var confirmarPass = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Header hero
                ZStack {
                    LinearGradient(colors: [Color(red: 0.067, green: 0.094, blue: 0.153), Color.szPrimary.opacity(0.8)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                    VStack(spacing: 12) {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 48, weight: .black))
                            .foregroundColor(.white)
                        Text("SportZone")
                            .font(.system(size: 32, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                        Text("Inicia sesión para continuar")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.vertical, 50)
                }
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 0))

                // Formulario
                VStack(spacing: 20) {
                    VStack(spacing: 14) {
                        InputTextField(label: "Correo electrónico",
                                       placeholder: "tu@email.com",
                                       text: $email,
                                       icono: "envelope",
                                       teclado: .emailAddress,
                                       autoCapitalizacion: .never)
                        InputTextField(label: "Contraseña",
                                       placeholder: "Mínimo 8 caracteres",
                                       text: $password,
                                       icono: "lock",
                                       esPassword: true)
                    }

                    HStack {
                        Spacer()
                        Button("¿Olvidaste tu contraseña?") {
                            mostrarRecuperacion = true
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.szPrimary)
                    }

                    PrimaryButton(titulo: "Iniciar Sesión",
                                  icono: "arrow.right",
                                  cargando: authVM.cargando) {
                        Task { await authVM.login(email: email, password: password) }
                    }

                    HStack(spacing: 4) {
                        Text("¿No tienes cuenta?").foregroundColor(.secondary)
                        Button("Regístrate") { router.navegar(a: .register) }
                            .fontWeight(.bold)
                            .foregroundColor(.szPrimary)
                    }
                    .font(.system(size: 14))

                    // Demo credentials hint
                    VStack(spacing: 4) {
                        Text("Demo Admin: admin@sportzone.com / password123")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                }
                .padding(24)
            }
        }
        .ignoresSafeArea(edges: .top)
        .sheet(isPresented: $mostrarRecuperacion) {
            recuperacionSheet
        }
        .toast(mostrar: Binding(get: { authVM.mostrarToast },
                                set: { authVM.mostrarToast = $0 }),
               mensaje: authVM.toastMensaje,
               tipo: authVM.toastTipo)
    }

    // MARK: - Recuperación de contraseña
    var recuperacionSheet: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Restablece tu contraseña ingresando tu correo registrado.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                InputTextField(label: "Correo registrado", placeholder: "tu@email.com",
                               text: $emailRecuperar, icono: "envelope",
                               teclado: .emailAddress, autoCapitalizacion: .never)
                InputTextField(label: "Nueva contraseña", placeholder: "Mínimo 8 caracteres",
                               text: $nuevaPass, icono: "lock", esPassword: true)
                InputTextField(label: "Confirmar contraseña", placeholder: "Repite la contraseña",
                               text: $confirmarPass, icono: "lock.fill", esPassword: true)

                PrimaryButton(titulo: "Cambiar Contraseña", icono: "checkmark") {
                    // La lógica real la maneja el backend
                    mostrarRecuperacion = false
                }

                Spacer()
            }
            .padding(24)
            .navigationTitle("Recuperar Contraseña")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cerrar") { mostrarRecuperacion = false }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
