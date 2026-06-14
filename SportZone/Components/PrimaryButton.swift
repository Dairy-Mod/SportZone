
import SwiftUI

struct PrimaryButton: View {
    let titulo: String
    var icono: String? = nil
    var cargando: Bool = false
    var esDestructivo: Bool = false
    var accion: () -> Void

    var body: some View {
        Button(action: accion) {
            HStack(spacing: 8) {
                if cargando {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.9)
                } else {
                    if let icono {
                        Image(systemName: icono)
                    }
                    Text(titulo)
                        .fontWeight(.bold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(esDestructivo ? Color.red : Color.szPrimary)
            .foregroundColor(.white)
            .cornerRadius(14)
            .shadow(color: (esDestructivo ? Color.red : Color.szPrimary).opacity(0.25),
                    radius: 6, x: 0, y: 3)
        }
        .disabled(cargando)
        .animation(.easeInOut(duration: 0.2), value: cargando)
    }
}

struct SecondaryButton: View {
    let titulo: String
    var icono: String? = nil
    var accion: () -> Void

    var body: some View {
        Button(action: accion) {
            HStack(spacing: 8) {
                if let icono { Image(systemName: icono) }
                Text(titulo).fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.szPrimary.opacity(0.1))
            .foregroundColor(.szPrimary)
            .cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.szPrimary.opacity(0.3), lineWidth: 1))
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        PrimaryButton(titulo: "Agregar al carrito", icono: "cart.fill") {}
        PrimaryButton(titulo: "Cargando...", cargando: true) {}
        SecondaryButton(titulo: "Ver catálogo") {}
    }
    .padding()
}
