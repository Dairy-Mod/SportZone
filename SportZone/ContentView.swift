//
//  ContentView.swift
//  SportZone
//
//  Created by LIC-N1 on 29/05/26.
//

import SwiftUI

struct ContentView: View {
    @Environment(AppRouter.self) var router
    @Environment(AuthViewModel.self) var authVM

    var body: some View {
        Group {
            if router.mostrarSplash {
                SplashView {
                    withAnimation {
                        router.mostrarSplash = false
                    }
                }
            } else if !authVM.estaAutenticado {
                NavigationStack(path: Bindable(router).path) {
                    LoginView()
                        .navigationDestination(for: Ruta.self) { ruta in
                            switch ruta {
                            case .register: RegisterView()
                            default:        LoginView()
                            }
                        }
                }
            } else if authVM.esAdmin {
                AdminRootView()
            } else {
                ClientRootView()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: authVM.estaAutenticado)
        .animation(.easeInOut(duration: 0.3), value: router.mostrarSplash)
    }
}

#Preview {
    ContentView()
        .environment(AppRouter())
        .environment(AuthViewModel())
}
