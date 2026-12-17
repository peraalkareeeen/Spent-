import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            ListaGastosView()
                .tabItem { Label("Gastos", systemImage: "list.bullet") }

            ResumenView()
                .tabItem { Label("Resumen", systemImage: "chart.pie.fill") }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Gasto.self, inMemory: true)
}
