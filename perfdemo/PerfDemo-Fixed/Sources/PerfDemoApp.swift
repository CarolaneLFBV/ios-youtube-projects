import SwiftUI

@main
struct PerfDemoApp: App {

    // Le store est construit ici, donc son init tourne AVANT
    // que la première image de l'app soit dessinée. Voir BUG #1.
    @State private var store = ItemStore()

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
                    .task { await store.load() }
        }
    }
}
