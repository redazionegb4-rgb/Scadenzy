import SwiftUI

@main
struct ScadenzyApp: App {
    @StateObject private var store = DeadlineStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(nil)
        }
    }
}
