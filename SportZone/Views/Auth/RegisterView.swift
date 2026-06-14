
import SwiftUI

struct RegisterView: View {
    @Environment(AppRouter.self) var router
    @Environment(AuthViewModel.self) var authVM
    @State private var nombre = ""
    @State private var email = ""
    @State private var password = ""
    @State private var telefono = ""
    @State private var aceptaTerminos = false
    @State private var recibePromociones = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "person.badge.plus")
                        .font(.system(size: 44, weight: .bold))
                        .foregroundColor(.szPrimary)
                    Text("Crear Cuenta")
                        .font(.system(size: 28, weight: .black))
                    Text("Únete a SportZone y comienza a comprar")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 20)

                // Campos
                VStack(spacing: 14) {
                    InputTextField(label: "Nombre completo *", placeholder: "Tu nombre",
                                   text: $nombre, icono: "person")
                    InputTextField(label: "Correo electrónico *", placeholder: "tu@email.com",
                                   text: $email, icono: "envelope",
                                   teclado: .emailAddress, autoCapitalizacion: .never)
                    InputTextField(label: "Contraseña *", placeholder: "Mínimo 8 caracteres",
                                   text: $password, icono: "lock", esPassword: true)
                    InputTextField(label: "Teléfono (opcional)", placeholder: "+52 55 0000 0000",
                                   text: $telefono, icono: "phone", teclado: .phonePad)
                }

                // Checkboxes
                VStack(alignment: .leading, spacing: 12) {
                    Toggle(isOn: $aceptaTerminos) {
                        Text("Acepto los ")
                            .foregroundColor(.primary) +
                        Text("Términos y Condiciones")
                            .foregroundColor(.szPrimary)
                            .underline()
                    }
                    .toggleStyle(CheckboxToggleStyle())

                    Toggle(isOn: $recibePromociones) {
                        Text("Deseo recibir promociones y novedades")
                    }
                    .toggleStyle(CheckboxToggleStyle())
                }

                PrimaryButton(titulo: "Crear Cuenta",
                              icono: "checkmark.circle",
                              cargando: authVM.cargando) {
                    Task {
                        await authVM.register(nombre: nombre, email: email,
                                             password: password, telefono: telefono,
                                             aceptaTerminos: aceptaTerminos,
                                             recibePromociones: recibePromociones)
                    }
                }

                HStack(spacing: 4) {
                    Text("¿Ya tienes cuenta?").foregroundColor(.secondary)
                    Button("Inicia sesión") { router.retroceder() }
                        .fontWeight(.bold)
                        .foregroundColor(.szPrimary)
                }
                .font(.system(size: 14))
                .padding(.bottom, 30)
            }
            .padding(.horizontal, 24)
        }
        .navigationTitle("Crear Cuenta")
        .navigationBarTitleDisplayMode(.inline)
        .toast(mostrar: Binding(get: { authVM.mostrarToast },
                                set: { authVM.mostrarToast = $0 }),
               mensaje: authVM.toastMensaje,
               tipo: authVM.toastTipo)
    }
}

// MARK: - Custom Checkbox Toggle
struct CheckboxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: configuration.isOn ? "checkmark.square.fill" : "square")
                    .font(.system(size: 20))
                    .foregroundColor(configuration.isOn ? .szPrimary : Color(.systemGray3))
                configuration.label
                    .font(.system(size: 14))
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}
