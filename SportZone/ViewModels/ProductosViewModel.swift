
import Foundation
import SwiftData

@Observable
final class ProductosViewModel {
    var productos: [ProductoDTO] = []
    var categorias: [CategoriaDTO] = []
    var categoriaSeleccionada: String = "Todos"
    var busqueda: String = ""
    var cargando: Bool = false
    var errorMensaje: String?

    // Para ProductDetail
    var productoSeleccionado: ProductoDTO?
    var variantesProductoActual: [ProductoVarianteDTO] = []

    var productosFiltrados: [ProductoDTO] {
        productos.filter { p in
            let matchCat = categoriaSeleccionada == "Todos" || p.nombreCategoria == categoriaSeleccionada
            let matchBusq = busqueda.isEmpty || p.nombre.localizedCaseInsensitiveContains(busqueda)
            return matchCat && matchBusq && p.activo
        }
    }

    var productosDestacados: [ProductoDTO] {
        Array(productos.filter { $0.activo && $0.precioOferta != nil }.prefix(6))
    }

    var productosStockBajo: [ProductoDTO] {
        productos.filter { $0.stockActual <= $0.stockMinimo }
    }

    private let api = APIClient.shared

    // MARK: - Cargar
    func cargarProductos() async {
        cargando = true
        do {
            productos = try await api.get(.getProductos)
        } catch {
            errorMensaje = error.localizedDescription
        }
        cargando = false
    }

    func cargarCategorias() async {
        do {
            categorias = try await api.get(.getCategorias)
        } catch {
            errorMensaje = error.localizedDescription
        }
    }

    func cargarVariantes(productoId: Int) async {
        do {
            variantesProductoActual = try await api.get(.getVariantes(productoId: productoId))
        } catch {
            errorMensaje = error.localizedDescription
        }
    }

    // MARK: - Admin CRUD
    func crearProducto(_ req: ProductoCreateRequest) async -> Bool {
        cargando = true
        do {
            let nuevo: ProductoDTO = try await api.post(.createProducto, body: req)
            productos.append(nuevo)
            cargando = false
            return true
        } catch {
            errorMensaje = error.localizedDescription
            cargando = false
            return false
        }
    }

    func actualizarProducto(id: Int, req: ProductoCreateRequest) async -> Bool {
        cargando = true
        do {
            let actualizado: ProductoDTO = try await api.put(.updateProducto(id: id), body: req)
            if let idx = productos.firstIndex(where: { $0.idProducto == id }) {
                productos[idx] = actualizado
            }
            cargando = false
            return true
        } catch {
            errorMensaje = error.localizedDescription
            cargando = false
            return false
        }
    }

    func eliminarProducto(id: Int) async {
        do {
            try await api.delete(.deleteProducto(id: id))
            productos.removeAll { $0.idProducto == id }
        } catch {
            errorMensaje = error.localizedDescription
        }
    }

    // MARK: - Mock data para preview/demo sin backend
    static func mockProductos() -> [ProductoDTO] {
        [
            ProductoDTO(idProducto: 1, nombre: "Nike Air Max 270", descripcion: "Zapatillas de running premium", idCategoria: 2, nombreCategoria: "Calzado", marca: "Nike", precioNormal: 2499, precioOferta: 1999, stockActual: 15, stockMinimo: 5, imagenUrl: "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400", activo: true, fechaCreacion: "2024-01-01T00:00:00Z"),
            ProductoDTO(idProducto: 2, nombre: "Adidas Ultraboost 23", descripcion: "Zapatilla de alto rendimiento", idCategoria: 2, nombreCategoria: "Calzado", marca: "Adidas", precioNormal: 3200, precioOferta: nil, stockActual: 8, stockMinimo: 5, imagenUrl: "https://images.unsplash.com/photo-1608231387042-66d1773070a5?w=400", activo: true, fechaCreacion: "2024-01-01T00:00:00Z"),
            ProductoDTO(idProducto: 3, nombre: "Jersey Deportivo Pro", descripcion: "Jersey de entrenamiento ligero", idCategoria: 1, nombreCategoria: "Ropa", marca: "SportZone", precioNormal: 799, precioOferta: 599, stockActual: 30, stockMinimo: 5, imagenUrl: "https://images.unsplash.com/photo-1562183241-840b8af0721e?w=400", activo: true, fechaCreacion: "2024-01-01T00:00:00Z"),
            ProductoDTO(idProducto: 4, nombre: "Balón Fútbol FIFA Pro", descripcion: "Balón oficial reglamentario", idCategoria: 3, nombreCategoria: "Balones", marca: "Puma", precioNormal: 1299, precioOferta: nil, stockActual: 3, stockMinimo: 5, imagenUrl: "https://images.unsplash.com/photo-1606925797300-0b35e9d1794e?w=400", activo: true, fechaCreacion: "2024-01-01T00:00:00Z"),
            ProductoDTO(idProducto: 5, nombre: "Sudadera Puma Core", descripcion: "Sudadera cómoda para entrenamiento", idCategoria: 1, nombreCategoria: "Ropa", marca: "Puma", precioNormal: 950, precioOferta: 750, stockActual: 12, stockMinimo: 5, imagenUrl: "https://images.unsplash.com/photo-1556821840-3a63f15732ce?w=400", activo: true, fechaCreacion: "2024-01-01T00:00:00Z"),
            ProductoDTO(idProducto: 6, nombre: "Mochila Training 30L", descripcion: "Mochila impermeable para gym", idCategoria: 4, nombreCategoria: "Accesorios", marca: "Nike", precioNormal: 1199, precioOferta: nil, stockActual: 7, stockMinimo: 5, imagenUrl: "https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400", activo: true, fechaCreacion: "2024-01-01T00:00:00Z"),
        ]
    }

    static func mockCategorias() -> [CategoriaDTO] {
        [
            CategoriaDTO(idCategoria: 1, nombreCategoria: "Ropa", descripcion: nil, imagenUrl: nil, orden: 1, activo: true),
            CategoriaDTO(idCategoria: 2, nombreCategoria: "Calzado", descripcion: nil, imagenUrl: nil, orden: 2, activo: true),
            CategoriaDTO(idCategoria: 3, nombreCategoria: "Balones", descripcion: nil, imagenUrl: nil, orden: 3, activo: true),
            CategoriaDTO(idCategoria: 4, nombreCategoria: "Accesorios", descripcion: nil, imagenUrl: nil, orden: 4, activo: true),
        ]
    }
}
