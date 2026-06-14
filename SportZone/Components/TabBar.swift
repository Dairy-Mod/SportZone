
import SwiftUI

enum TabCliente: Int, CaseIterable {
    case home, catalogo, carrito, perfil

    var titulo: String {
        switch self {
        case .home:     return "Inicio"
        case .catalogo: return "Tienda"
        case .carrito:  return "Carrito"
        case .perfil:   return "Perfil"
        }
    }

    var icono: String {
        switch self {
        case .home:     return "house.fill"
        case .catalogo: return "square.grid.2x2.fill"
        case .carrito:  return "cart.fill"
        case .perfil:   return "person.fill"
        }
    }
}

struct TabBar: View {
    @Binding var tabSeleccionado: TabCliente
    var itemsCarrito: Int = 0

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TabCliente.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        tabSeleccionado = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: tab.icono)
                                .font(.system(size: 22))
                                .foregroundColor(tabSeleccionado == tab ? .szPrimary : Color(.systemGray3))

                            if tab == .carrito && itemsCarrito > 0 {
                                Text("\(itemsCarrito)")
                                    .font(.system(size: 9, weight: .black))
                                    .foregroundColor(.white)
                                    .padding(3)
                                    .background(Color.red)
                                    .clipShape(Circle())
                                    .offset(x: 8, y: -6)
                            }
                        }
                        Text(tab.titulo)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(tabSeleccionado == tab ? .szPrimary : Color(.systemGray3))
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 10)
        .padding(.bottom, 8)
        .background(
            Color(.systemBackground)
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: -4)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}

enum TabAdmin: Int, CaseIterable {
    case dashboard, inventario, usuarios, proveedores

    var titulo: String {
        switch self {
        case .dashboard:   return "Dashboard"
        case .inventario:  return "Inventario"
        case .usuarios:    return "Usuarios"
        case .proveedores: return "Proveedores"
        }
    }

    var icono: String {
        switch self {
        case .dashboard:   return "chart.bar.fill"
        case .inventario:  return "cube.box.fill"
        case .usuarios:    return "person.2.fill"
        case .proveedores: return "shippingbox.fill"
        }
    }
}

struct AdminTabBar: View {
    @Binding var tabSeleccionado: TabAdmin

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TabAdmin.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        tabSeleccionado = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icono)
                            .font(.system(size: 20))
                            .foregroundColor(tabSeleccionado == tab ? .szPrimary : Color(.systemGray3))
                        Text(tab.titulo)
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(tabSeleccionado == tab ? .szPrimary : Color(.systemGray3))
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 10)
        .padding(.bottom, 8)
        .background(
            Color(.systemBackground)
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: -4)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}
