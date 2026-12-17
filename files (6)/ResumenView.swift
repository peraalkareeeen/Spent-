import SwiftUI
import SwiftData
import Charts

struct ResumenView: View {
    @Query private var gastos: [Gasto]

    enum Periodo: String, CaseIterable, Identifiable {
        case mes = "Este mes"
        case historico = "Histórico"
        var id: Self { self }
    }

    private struct ItemResumen: Identifiable {
        let categoria: Categoria
        let total: Double
        let porcentaje: Double
        var id: Categoria { categoria }
    }

    @State private var periodo: Periodo = .mes

    private var filtrados: [Gasto] {
        switch periodo {
        case .mes:
            gastos.filter { Calendar.current.isDate($0.fecha, equalTo: .now, toGranularity: .month) }
        case .historico:
            gastos
        }
    }

    private var total: Double {
        filtrados.reduce(0) { $0 + $1.monto }
    }

    private var desglose: [ItemResumen] {
        guard total > 0 else { return [] }
        return Dictionary(grouping: filtrados, by: \.categoria)
            .map { categoria, items in
                let suma = items.reduce(0) { $0 + $1.monto }
                return ItemResumen(categoria: categoria, total: suma, porcentaje: suma / total)
            }
            .sorted { $0.total > $1.total }
    }

    private var tituloPeriodo: String {
        switch periodo {
        case .mes: "Gasto total · \(Date.now.formatted(.dateTime.month(.wide).year()))"
        case .historico: "Gasto total · histórico"
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Picker("Periodo", selection: $periodo) {
                        ForEach(Periodo.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    tarjetaTotal

                    if desglose.isEmpty {
                        ContentUnavailableView(
                            "Sin datos",
                            systemImage: "chart.pie",
                            description: Text("No hay gastos registrados en este periodo.")
                        )
                        .padding(.top, 24)
                    } else {
                        tarjetaGrafico
                        tarjetaDesglose
                    }
                }
                .padding()
                .animation(.default, value: periodo)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Resumen")
        }
    }

    // MARK: - Tarjetas

    private var tarjetaTotal: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(tituloPeriodo)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(total.moneda)
                .font(.system(size: 38, weight: .bold, design: .rounded))
                .monospacedDigit()
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text("\(filtrados.count) \(filtrados.count == 1 ? "gasto" : "gastos")")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .tarjeta()
    }

    private var tarjetaGrafico: some View {
        Chart(desglose) { item in
            SectorMark(
                angle: .value("Monto", item.total),
                innerRadius: .ratio(0.62),
                angularInset: 1.5
            )
            .cornerRadius(4)
            .foregroundStyle(item.categoria.color)
        }
        .chartLegend(.hidden)
        .frame(height: 200)
        .tarjeta()
    }

    private var tarjetaDesglose: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Por categoría")
                .font(.headline)

            ForEach(desglose) { item in
                VStack(spacing: 8) {
                    HStack(spacing: 10) {
                        IconoCategoria(categoria: item.categoria, tamano: 30)
                        Text(item.categoria.nombre)
                            .font(.subheadline.weight(.medium))
                        Spacer()
                        VStack(alignment: .trailing, spacing: 1) {
                            Text(item.total.moneda)
                                .font(.subheadline.weight(.semibold))
                                .monospacedDigit()
                            Text(item.porcentaje.formatted(.percent.precision(.fractionLength(0))))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                    }
                    barra(porcentaje: item.porcentaje, color: item.categoria.color)
                }
            }
        }
        .tarjeta()
    }

    private func barra(porcentaje: Double, color: Color) -> some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(color.opacity(0.16))
                Capsule().fill(color)
                    .frame(width: max(6, geo.size.width * porcentaje))
            }
        }
        .frame(height: 6)
    }
}
