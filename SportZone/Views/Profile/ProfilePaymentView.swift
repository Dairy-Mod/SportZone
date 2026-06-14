
import SwiftUI

struct ProfilePaymentView: View {
    @Environment(PerfilViewModel.self) var perfilVM
    @State private var mostrarAgregar = false
    @State private var numero = ""
    @State private var expiracion = ""
    @State private var tipoTarjeta: String = "visa"

    var body: some View {
        List {
            ForEach(perfilVM.metodosPago) { pm in
                pagoRow(pm)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
            .onDelete { idx in
                idx.forEach { perfilVM.eliminarMetodoPago(id: perfilVM.metodosPago[$0].id) }
            }
        }
        .listStyle(.plain)
        .overlay {
            if perfilVM.metodosPago.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "creditcard").font(.system(size: 48)).foregroundColor(.secondary)
                    Text("No tienes métodos de pago guardados.").foregroundColor(.secondary)
                }
            }
        }
        .navigationTitle("Métodos de Pago")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { mostrarAgregar = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $mostrarAgregar) { agregarSheet }
    }

    func pagoRow(_ pm: MetodoPagoLocal) -> some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 8)
                .fill(pm.tipo == "visa" ? Color.szPrimary : Color.orange)
                .frame(width: 52, height: 34)
                .overlay(
                    Text(pm.tipo.uppercased())
                        .font(.system(size: 10, weight: .black))
                        .foregroundColor(.white)
                )

            VStack(alignment: .leading, spacing: 3) {
                Text(pm.titulo).font(.system(size: 14, weight: .bold))
                Text(pm.subtitulo).font(.caption).foregroundColor(.secondary)
            }

            Spacer()

            Button {
                perfilVM.eliminarMetodoPago(id: pm.id)
            } label: {
                Image(systemName: "trash").foregroundColor(.red).font(.system(size: 15))
            }
        }
        .padding(14)
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 4)
    }

    var agregarSheet: some View {
        NavigationStack {
            Form {
                Section("Tipo de tarjeta") {
                    Picker("Tipo", selection: $tipoTarjeta) {
                        Text("Visa").tag("visa")
                        Text("Mastercard").tag("mastercard")
                    }
                    .pickerStyle(.segmented)
                }
                Section("Datos de la tarjeta") {
                    TextField("Número de tarjeta", text: $numero)
                        .keyboardType(.numberPad)
                    TextField("MM/AA", text: $expiracion)
                        .keyboardType(.numbersAndPunctuation)
                }
            }
            .navigationTitle("Nueva Tarjeta")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { mostrarAgregar = false }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Guardar") {
                        guard !numero.isEmpty else { return }
                        let ultimos = String(numero.suffix(4))
                        perfilVM.agregarMetodoPago(MetodoPagoLocal(
                            tipo: tipoTarjeta,
                            titulo: "\(tipoTarjeta == "visa" ? "Visa" : "Mastercard") •••• \(ultimos)",
                            subtitulo: "Expira \(expiracion)"))
                        mostrarAgregar = false
                    }
                    .fontWeight(.bold)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
