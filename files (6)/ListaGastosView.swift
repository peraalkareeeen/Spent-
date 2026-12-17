import SwiftUI
import SwiftData

struct ListaGastosView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Gasto.fecha, order: .reverse) private var gastos: [Gasto]

    enum Modo: String, CaseIterable, Identifiable {
        case cronologico = "Cronológico"
        case categoria = "Por categoría"
        var id: Self { self }
    }

    private struct Grupo: Identifiable {
        let categoria: Categoria
        let gastos: [Gasto]
        var subtotal: Double { gastos.reduce(0) { $0 + $1.monto } }
        var id: Categoria { categoria }
    }

    @State private var modo: Modo = .cronologico
    @State private var mostrandoNuevo = false
    @State private var gastoAEditar: Gasto?
    @State private var colapsadas: Set<Categoria> = []
    @State private var guardados = 0
    @State private var eliminados = 0

    private var grupos: [Grupo] {
        Dictionary(grouping: gastos, by: \.categoria)
            .map { Grupo(categoria: $0.key, gastos: $0.value) }
            .sorted { $0.subtotal > $1.subtotal }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                if gastos.isEmpty {
                    ContentUnavailableView(
                        "Sin gastos todavía",
                        systemImage: "tray",
                        description: Text("Toca + para registrar tu primer gasto.")
                    )
                } else {
                    lista
                }
                botonFlotante
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Gastos")
            .safeAreaInset(edge: .top, spacing: 0) {
                if !gastos.isEmpty {
                    Picker("Vista", selection: $modo) {
                        ForEach(Modo.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(Color(.systemGroupedBackground))
                }
            }
            .sheet(isPresented: $mostrandoNuevo) {
                GastoFormView(alGuardar: { guardados += 1 })
            }
            .sheet(item: $gastoAEditar) { gasto in
                GastoFormView(gasto: gasto, alGuardar: { guardados += 1 })
            }
            .sensoryFeedback(.success, trigger: guardados)
            .sensoryFeedback(.warning, trigger: eliminados)
        }
    }

    // MARK: - Lista

    private var lista: some View {
        List {
            if modo == .cronologico {
                ForEach(gastos) { gasto in
                    fila(gasto, mostrarCategoria: true)
                }
            } else {
                ForEach(grupos) { grupo in
                    Section {
                        if !colapsadas.contains(grupo.categoria) {
                            ForEach(grupo.gastos) { gasto in
                                fila(gasto, mostrarCategoria: false)
                            }
                        }
                    } header: {
                        encabezado(grupo)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .contentMargins(.bottom, 90, for: .scrollContent)
        .animation(.default, value: colapsadas)
        .animation(.default, value: modo)
    }

    private func encabezado(_ grupo: Grupo) -> some View {
        Button {
            if colapsadas.contains(grupo.categoria) {
                colapsadas.remove(grupo.categoria)
            } else {
                colapsadas.insert(grupo.categoria)
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .rotationEffect(.degrees(colapsadas.contains(grupo.categoria) ? 0 : 90))
                    .foregroundStyle(.secondary)
                Text(grupo.categoria.nombre)
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text(grupo.subtotal.moneda)
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
            }
            .foregroundStyle(.primary)
            .textCase(nil)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func fila(_ gasto: Gasto, mostrarCategoria: Bool) -> some View {
        HStack(spacing: 12) {
            IconoCategoria(categoria: gasto.categoria)

            VStack(alignment: .leading, spacing: 2) {
                Text(gasto.concepto)
                    .font(.body)
                    .lineLimit(1)
                Text(subtitulo(gasto, mostrarCategoria: mostrarCategoria))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            Text(gasto.monto.moneda)
                .font(.body.weight(.medium))
                .monospacedDigit()
        }
        .padding(.vertical, 2)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                withAnimation {
                    context.delete(gasto)
                    eliminados += 1
                }
            } label: {
                Label("Eliminar", systemImage: "trash")
            }

            Button {
                gastoAEditar = gasto
            } label: {
                Label("Editar", systemImage: "pencil")
            }
            .tint(.acento)
        }
    }

    private func subtitulo(_ gasto: Gasto, mostrarCategoria: Bool) -> String {
        let fecha = gasto.fecha.formatted(.dateTime.day().month(.abbreviated).year())
        return mostrarCategoria ? "\(gasto.categoria.nombre) · \(fecha)" : fecha
    }

    // MARK: - Botón flotante

    private var botonFlotante: some View {
        Button {
            mostrandoNuevo = true
        } label: {
            Image(systemName: "plus")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 58, height: 58)
                .background(Color.acento, in: Circle())
                .shadow(color: .black.opacity(0.18), radius: 8, y: 4)
        }
        .padding(.trailing, 20)
        .padding(.bottom, 16)
        .accessibilityLabel("Nuevo gasto")
    }
}
