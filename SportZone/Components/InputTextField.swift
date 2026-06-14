
import SwiftUI

struct InputTextField: View {
    let label: String
    var placeholder: String = ""
    @Binding var text: String
    var icono: String? = nil
    var esPassword: Bool = false
    var teclado: UIKeyboardType = .default
    var autoCapitalizacion: TextInputAutocapitalization = .sentences

    @State private var mostrarPassword = false
    @FocusState private var enfocado: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !label.isEmpty {
                Text(label)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)
            }

            HStack(spacing: 10) {
                if let icono {
                    Image(systemName: icono)
                        .foregroundColor(enfocado ? .szPrimary : .secondary)
                        .frame(width: 20)
                }

                if esPassword && !mostrarPassword {
                    SecureField(placeholder, text: $text)
                        .keyboardType(teclado)
                        .focused($enfocado)
                } else {
                    TextField(placeholder, text: $text)
                        .keyboardType(teclado)
                        .textInputAutocapitalization(autoCapitalizacion)
                        .focused($enfocado)
                }

                if esPassword {
                    Button {
                        mostrarPassword.toggle()
                    } label: {
                        Image(systemName: mostrarPassword ? "eye.slash" : "eye")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Color(.systemGray6))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(enfocado ? Color.szPrimary : Color.clear, lineWidth: 1.5)
            )
            .animation(.easeInOut(duration: 0.15), value: enfocado)
        }
    }
}

#Preview {
    @Previewable @State var texto = ""
    @Previewable @State var pass = ""
    VStack(spacing: 16) {
        InputTextField(label: "Correo electrónico",
                       placeholder: "tu@email.com",
                       text: $texto,
                       icono: "envelope",
                       teclado: .emailAddress)
        InputTextField(label: "Contraseña",
                       placeholder: "Mínimo 8 caracteres",
                       text: $pass,
                       icono: "lock",
                       esPassword: true)
    }
    .padding()
}
