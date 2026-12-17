import SwiftUI
import SwiftData

@main
struct GastosApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .tint(.acento)
        }
        .modelContainer(for: Gasto.self)
    }
}
