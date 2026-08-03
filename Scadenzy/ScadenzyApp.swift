import SwiftUI

@main
struct ScadenzyApp: App {
    @StateObject private var store = DeadlineStore()
    @StateObject private var preferences = AppPreferences()
    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(store).environmentObject(preferences)
                .preferredColorScheme(preferences.colorScheme)
        }
    }
}
