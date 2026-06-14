
import SwiftUI

struct ToastView: View {
    let mensaje: String
    let tipo: ToastTipo

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: tipo.icono)
                .font(.system(size: 16, weight: .bold))
            Text(mensaje)
                .font(.system(size: 14, weight: .semibold))
                .lineLimit(2)
        }
        .foregroundColor(.white)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(tipo.color.cornerRadius(12))
        .shadow(radius: 8)
        .padding(.horizontal, 24)
    }
}

// Modifier for easy use
struct ToastModifier: ViewModifier {
    @Binding var mostrar: Bool
    let mensaje: String
    let tipo: ToastTipo

    func body(content: Content) -> some View {
        ZStack {
            content
            if mostrar {
                VStack {
                    Spacer()
                    ToastView(mensaje: mensaje, tipo: tipo)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                                withAnimation { mostrar = false }
                            }
                        }
                }
                .padding(.bottom, 90)
                .zIndex(999)
                .animation(.spring(response: 0.4), value: mostrar)
            }
        }
    }
}

extension View {
    func toast(mostrar: Binding<Bool>, mensaje: String, tipo: ToastTipo) -> some View {
        modifier(ToastModifier(mostrar: mostrar, mensaje: mensaje, tipo: tipo))
    }
}
