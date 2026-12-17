import SwiftUI
import SwiftData

struct GastoFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    private let gasto: Gasto?
    private let alGuardar: () -> Void

    @State private var montoTexto: String
    @State private var concepto: String
    @State private var categoria: Categoria
    @State private var fecha: Date
    @FocusState private var montoEnfocado: Bool

    init(gasto: Gasto? = nil, alGuardar: @escaping () -> Void = {}) {
        self.gasto = gasto
        self.alGuardar = alGuardar
        _montoTexto = State(initialValue: gasto.map { Self.textoDeMonto($0.monto) } ?? "")
        _concepto = State(initialValue: gasto?.concepto ?? "")
        _categoria = State(initialValue: gasto?.categoria ?? .alimentacion)
        _fecha = State(initialValue: gasto?.fecha ?? .now)
    }

    /// Monto numérico a partir del texto (acepta coma o punto decimal).
    private var monto: Double? {
        let limpio = montoTexto
            .replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespaces)
        guard let valor = Double(limpio), valor > 0 else { return nil }
        return valor
    }

    private static func textoDeMonto(_ valor: Double) -> String {
        let texto = valor.truncatingRemainder(dividingBy: 1) == 0
            ? String(Int(valor))
            : String(valor)
        let separador = Locale.current.decimalSeparator ?? "."
        return texto.replacingOccurrences(of: ".", with: separador)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Monto") {
                    HStack(spacing: 8) {
                        Text(Locale.current.currencySymbol ?? "$")
                            .font(.system(size: 34, weight: .medium, design: .rounded))
                            .foregroundStyle(.secondary)
                        TextField("0", text: $montoTexto)
                            .font(.system(size: 40, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .keyboardType(.decimalPad)
                            .focused($montoEnfocado)
                    }
                    .padding(.vertical, 4)
                }

                Section("Concepto") {
                    TextField("Ej. Supermercado, Café", text: $concepto)
                        .submitLabel(.done)
                }

                Section("Categoría") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Categoria.allCases) { opcion in
                                chip(opcion)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                    }
                    .listRowInsets(EdgeInsets())
                }

                Section {
                    DatePicker("Fecha", selection: $fecha, displayedComponents: .date)
                        .datePickerStyle(.compact)
                }
            }
            .navigationTitle(gasto == nil ? "Nuevo gasto" : "Editar gasto")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar", action: guardar)
                        .fontWeight(.semibold)
                        .disabled(monto == nil)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Listo") { montoEnfocado = false }
                }
            }
            .task {
                try? await Task.sleep(for: .milliseconds(400))
                montoEnfocado = true
            }
            .sensoryFeedback(.selection, trigger: categoria)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    private func chip(_ opcion: Categoria) -> some View {
        let seleccionada = opcion == categoria
        return Button {
            categoria = opcion
        } label: {
            Label(opcion.nombre, systemImage: opcion.icono)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    seleccionada ? opcion.color.opacity(0.28) : Color(.tertiarySystemFill),
                    in: Capsule()
                )
                .overlay(
                    Capsule().stroke(seleccionada ? opcion.color : .clear, lineWidth: 1.5)
                )
        }
        .buttonStyle(.plain)
    }

    private func guardar() {
        guard let monto else { return }
        let texto = concepto.trimmingCharacters(in: .whitespacesAndNewlines)
        let descripcion = texto.isEmpty ? categoria.nombre : texto

        if let gasto {
            gasto.monto = monto
            gasto.concepto = descripcion
            gasto.categoria = categoria
            gasto.fecha = fecha
        } else {
            context.insert(Gasto(monto: monto, concepto: descripcion, categoria: categoria, fecha: fecha))
        }
        alGuardar()
        dismiss()
    }
}
