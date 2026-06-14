
import Foundation

// Unifica lógica de Admin: Usuarios, Proveedores, Cupones, Restock
@Observable
final class AdminViewModel {
    var usuarios: [UsuarioDTO] = []
    var proveedores: [ProveedorDTO] = []
    var cupones: [CuponDTO] = []
    var restocks: [PedidoRestockDTO] = []
    var cargando: Bool = false
    var errorMensaje: String?

    private let api = APIClient.shared

    // MARK: - Usuarios
    func cargarUsuarios() async {
        cargando = true
        do { usuarios = try await api.get(.getUsuarios) }
        catch { errorMensaje = error.localizedDescription }
        cargando = false
    }

    func toggleBloqueoUsuario(id: Int) async {
        struct Req: Encodable {}
        do {
            let _: UsuarioDTO = try await api.put(.toggleBloqueo(id: id), body: Req())
            if let idx = usuarios.firstIndex(where: { $0.idUsuario == id }) {
                let u = usuarios[idx]
                usuarios[idx] = UsuarioDTO(idUsuario: u.idUsuario,
                                           nombreCompleto: u.nombreCompleto,
                                           email: u.email,
                                           telefono: u.telefono,
                                           aceptaTerminos: u.aceptaTerminos,
                                           recibePromociones: u.recibePromociones,
                                           esAdmin: u.esAdmin,
                                           cuentaBloqueada: !u.cuentaBloqueada,
                                           fechaRegistro: u.fechaRegistro)
            }
        } catch { errorMensaje = error.localizedDescription }
    }

    // MARK: - Proveedores
    func cargarProveedores() async {
        do { proveedores = try await api.get(.getProveedores) }
        catch { errorMensaje = error.localizedDescription }
    }

    func crearProveedor(_ req: ProveedorDTO) async -> Bool {
        do {
            let nuevo: ProveedorDTO = try await api.post(.createProveedor, body: req)
            proveedores.append(nuevo)
            return true
        } catch {
            errorMensaje = error.localizedDescription
            return false
        }
    }

    // MARK: - Cupones
    func cargarCupones() async {
        do { cupones = try await api.get(.getCupones) }
        catch { errorMensaje = error.localizedDescription }
    }

    func crearCupon(_ req: CuponCreateRequest) async -> Bool {
        do {
            let nuevo: CuponDTO = try await api.post(.createCupon, body: req)
            cupones.append(nuevo)
            return true
        } catch {
            errorMensaje = error.localizedDescription
            return false
        }
    }

    func eliminarCupon(id: Int) async {
        do {
            try await api.delete(.deleteCupon(id: id))
            cupones.removeAll { $0.idCupon == id }
        } catch { errorMensaje = error.localizedDescription }
    }

    // MARK: - Restock
    func cargarRestocks() async {
        do { restocks = try await api.get(.getRestocks) }
        catch { errorMensaje = error.localizedDescription }
    }

    func crearRestock(_ req: RestockCreateRequest) async -> Bool {
        do {
            let nuevo: PedidoRestockDTO = try await api.post(.createRestock, body: req)
            restocks.insert(nuevo, at: 0)
            return true
        } catch {
            errorMensaje = error.localizedDescription
            return false
        }
    }

    // MARK: - Mock
    static func mockCupones() -> [CuponDTO] {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        return [
            CuponDTO(idCupon: 1, codigo: "SPORT10", tipo: "PORCENTAJE", valor: 10,
                     fechaInicio: "2025-01-01", fechaFin: "2025-12-31",
                     maxUso: 100, usosActuales: 15, activo: true),
            CuponDTO(idCupon: 2, codigo: "VERANO200", tipo: "MONTO", valor: 200,
                     fechaInicio: "2025-06-01", fechaFin: "2025-08-31",
                     maxUso: nil, usosActuales: 42, activo: true),
        ]
    }

    static func mockProveedores() -> [ProveedorDTO] {
        [
            ProveedorDTO(idProveedor: 1, nombre: "Nike México", contactoNombre: "Juan Pérez",
                         contactoTelefono: "+52 55 1234 5678", contactoEmail: "ventas@nike.mx",
                         direccion: "CDMX", tiempoEntregaEstimado: 7, activo: true),
            ProveedorDTO(idProveedor: 2, nombre: "Adidas", contactoNombre: "Laura Gómez",
                         contactoTelefono: "+52 81 8765 4321", contactoEmail: "orders@adidas.com",
                         direccion: "Monterrey", tiempoEntregaEstimado: 5, activo: true),
            ProveedorDTO(idProveedor: 3, nombre: "Puma", contactoNombre: "Roberto Díaz",
                         contactoTelefono: "+52 33 2222 1111", contactoEmail: "contacto@puma.mx",
                         direccion: "Guadalajara", tiempoEntregaEstimado: 10, activo: true),
        ]
    }
}
