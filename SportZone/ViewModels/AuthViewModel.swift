
import Foundation
import SwiftUI

@Observable
@MainActor
final class AuthViewModel {
    var usuarioActual: UsuarioDTO?
    var estaAutenticado: Bool = false
    var cargando: Bool = false
    var errorMensaje: String?

    // Toast
    var toastMensaje: String = ""
    var toastTipo: ToastTipo = .info
    var mostrarToast: Bool = false

    private let api = APIClient.shared

    var esAdmin: Bool { usuarioActual?.esAdmin ?? false }

    // MARK: - Login
    func login(email: String, password: String) async {
        let emailNormalizado = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard !emailNormalizado.isEmpty, !password.isEmpty else {
            mostrarError("Completa los campos de email y contraseña.")
            return
        }
        cargando = true
        errorMensaje = nil
        do {
            let response: LoginResponse = try await api.post(
                .login,
                body: LoginRequest(email: emailNormalizado, password: password)
            )
            api.setToken(response.token)
            usuarioActual = response.usuario
            estaAutenticado = true
            mostrarToastMsg("Bienvenido, \(response.usuario.nombreCompleto.components(separatedBy: " ").first ?? "")!", tipo: .success)
        } catch {
            mostrarError(error.localizedDescription)
        }
        cargando = false
    }

    // MARK: - Register
    func register(nombre: String, email: String, password: String, telefono: String,
                  aceptaTerminos: Bool, recibePromociones: Bool) async {
        guard !nombre.isEmpty, !email.isEmpty, !password.isEmpty else {
            mostrarError("Completa los campos obligatorios.")
            return
        }
        guard password.count >= 8 else {
            mostrarError("La contraseña debe tener al menos 8 caracteres.")
            return
        }
        guard aceptaTerminos else {
            mostrarError("Debes aceptar los términos y condiciones.")
            return
        }
        cargando = true
        do {
            let body = RegisterRequest(nombreCompleto: nombre, email: email,
                                       telefono: telefono.isEmpty ? nil : telefono,
                                       password: password,
                                       aceptaTerminos: aceptaTerminos,
                                       recibePromociones: recibePromociones)
            let response: LoginResponse = try await api.post(.register, body: body)
            api.setToken(response.token)
            usuarioActual = response.usuario
            estaAutenticado = true
            mostrarToastMsg("¡Cuenta creada! Bienvenido a SportZone.", tipo: .success)
        } catch {
            mostrarError(error.localizedDescription)
        }
        cargando = false
    }

    // MARK: - Logout
    func logout() {
        usuarioActual = nil
        estaAutenticado = false
        api.setToken(nil)
    }

    // MARK: - Helpers
    func mostrarError(_ msg: String) {
        errorMensaje = msg
        mostrarToastMsg(msg, tipo: .error)
    }

    func mostrarToastMsg(_ msg: String, tipo: ToastTipo) {
        toastMensaje = msg
        toastTipo = tipo
        mostrarToast = true
    }
}

enum ToastTipo {
    case success, error, info
    var color: Color {
        switch self {
        case .success: return .green
        case .error:   return Color(red: 0.8, green: 0.1, blue: 0.1)
        case .info:    return Color.szPrimary
        }
    }
    var icono: String {
        switch self {
        case .success: return "checkmark.circle.fill"
        case .error:   return "xmark.circle.fill"
        case .info:    return "info.circle.fill"
        }
    }
}
