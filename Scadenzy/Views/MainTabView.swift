import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Home", systemImage: "sparkles") }
            DeadlinesView()
                .tabItem { Label("Scadenze", systemImage: "calendar") }
            StatisticsView()
                .tabItem { Label("Statistiche", systemImage: "chart.pie.fill") }
            SettingsView()
                .tabItem { Label("Impostazioni", systemImage: "gearshape.fill") }
        }
        .tint(.purple)
    }
}
