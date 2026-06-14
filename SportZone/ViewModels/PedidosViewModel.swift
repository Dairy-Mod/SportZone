
import Foundation

@Observable
final class PedidosViewModel {
    var pedidos: [PedidoDTO] = []
    var pedidoActual: PedidoDTO?
    var cargando: Bool = false
    var errorMensaje: String?

    private let api = APIClient.shared

    var pedidosPorEstado: [String: [PedidoDTO]] {
        Dictionary(grouping: pedidos, by: { $0.estado })
    }

    var totalVentas: Double {
        pedidos.filter { $0.estado != "cancelado" }
               .reduce(0) { $0 + $1.total }
    }

    var pedidosPendientes: Int {
        pedidos.filter { $0.estado == "pendiente" }.count
    }

    var pedidosCancelados: Int {
        pedidos.filter { $0.estado == "cancelado" }.count
    }

    func cargarPedidos() async {
        cargando = true
        do {
            pedidos = try await api.get(.getPedidos)
        } catch {
            errorMensaje = error.localizedDescription
        }
        cargando = false
    }

    func cargarPedidosUsuario(id: Int) async {
        cargando = true
        do {
            pedidos = try await api.get(.getPedidosUsuario(usuarioId: id))
        } catch {
            errorMensaje = error.localizedDescription
        }
        cargando = false
    }

    func crearPedido(req: PedidoCreateRequest) async -> PedidoDTO? {
        cargando = true
        do {
            let nuevo: PedidoDTO = try await api.post(.createPedido, body: req)
            pedidos.insert(nuevo, at: 0)
            pedidoActual = nuevo
            cargando = false
            return nuevo
        } catch {
            errorMensaje = error.localizedDescription
            cargando = false
            return nil
        }
    }

    func actualizarEstado(pedidoId: Int, nuevoEstado: String) async {
        struct EstadoReq: Encodable { let estado: String }
        do {
            let _: PedidoDTO = try await api.put(.updateEstadoPedido(id: pedidoId),
                                                  body: EstadoReq(estado: nuevoEstado))
            if let idx = pedidos.firstIndex(where: { $0.idPedido == pedidoId }) {
                // Reconstruct with new estado since PedidoDTO is a struct
                let old = pedidos[idx]
                pedidos[idx] = PedidoDTO(idPedido: old.idPedido, idUsuario: old.idUsuario,
                                         fechaPedido: old.fechaPedido, total: old.total,
                                         estado: nuevoEstado, direccionEnvio: old.direccionEnvio,
                                         metodoPago: old.metodoPago, notas: old.notas,
                                         items: old.items)
            }
        } catch {
            errorMensaje = error.localizedDescription
        }
    }
}
