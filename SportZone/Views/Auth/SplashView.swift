
import SwiftUI

struct SplashView: View {
    @State private var escala: CGFloat = 0.7
    @State private var opacidad: Double = 0
    @State private var brilloFondo: Double = 0

    var onTerminar: () -> Void

    var body: some View {
        ZStack {
            // Fondo oscuro
            Color(red: 0.067, green: 0.094, blue: 0.153)
                .ignoresSafeArea()

            // Glow radial
            RadialGradient(
                gradient: Gradient(colors: [
                    Color.szPrimary.opacity(0.2 * brilloFondo),
                    Color.clear
                ]),
                center: .center,
                startRadius: 10,
                endRadius: 300
            )
            .ignoresSafeArea()
            .animation(.easeIn(duration: 1.2), value: brilloFondo)

            // Contenido central
            VStack(spacing: 20) {
                Spacer()

                // Logo
                ZStack {
                    Circle()
                        .fill(Color.szPrimary.opacity(0.15))
                        .blur(radius: 30)
                        .frame(width: 150, height: 150)

                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.white)
                        .frame(width: 100, height: 100)
                        .shadow(color: .black.opacity(0.3), radius: 20)

                    Image(systemName: "bolt.fill")
                        .font(.system(size: 54, weight: .black))
                        .foregroundColor(.szPrimary)
                }
                .scaleEffect(escala)
                .opacity(opacidad)

                Text("SportZone")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .opacity(opacidad)

                Text("Tu equipo, tu estilo")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.6))
                    .opacity(opacidad)

                Spacer()

                // Loading dots
                HStack(spacing: 6) {
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .fill(Color.szPrimary.opacity(opacidad))
                            .frame(width: 7, height: 7)
                            .scaleEffect(opacidad > 0 ? 1 : 0)
                            .animation(.spring().delay(Double(i) * 0.15 + 0.8), value: opacidad)
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.65)) {
                escala = 1
                opacidad = 1
            }
            brilloFondo = 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                onTerminar()
            }
        }
    }
}

#Preview {
    SplashView(onTerminar: {})
}
