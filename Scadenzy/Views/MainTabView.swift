import SwiftUI

extension Color {
    static let scPrimary = Color(red: 0.48, green: 0.29, blue: 1.00)
    static let scPink = Color(red: 0.95, green: 0.16, blue: 0.55)
    static let scCyan = Color(red: 0.05, green: 0.68, blue: 0.96)
    static let scGreen = Color(red: 0.08, green: 0.78, blue: 0.51)
    static let scOrange = Color(red: 1.00, green: 0.56, blue: 0.08)
    static let scSurface = Color(red: 0.055, green: 0.075, blue: 0.105)
    static let scSurface2 = Color(red: 0.085, green: 0.105, blue: 0.14)
}

@MainActor
final class AppPreferences: ObservableObject {
    @AppStorage("profileName") var profileName = "Alessandro"
    @AppStorage("theme") var theme = "Sistema"
    @AppStorage("currency") var currency = "EUR"
    @AppStorage("defaultReminder") var defaultReminder = 3
    @AppStorage("notificationsEnabled") var notificationsEnabled = true
    @AppStorage("language") var language = "Italiano"
    @Published var categories: [String] = [] { didSet { saveCategories() } }

    init() {
        if let data = UserDefaults.standard.data(forKey: "customCategories"),
           let decoded = try? JSONDecoder().decode([String].self, from: data), !decoded.isEmpty {
            categories = decoded
        } else {
            categories = ["Intrattenimento", "Casa", "Tecnologia", "Salute", "Assicurazioni", "Software", "Altro"]
        }
    }

    private func saveCategories() {
        guard let data = try? JSONEncoder().encode(categories) else { return }
        UserDefaults.standard.set(data, forKey: "customCategories")
    }

    var colorScheme: ColorScheme? {
        switch theme { case "Chiaro": return .light; case "Scuro": return .dark; default: return nil }
    }
}

struct AppBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.015, green: 0.035, blue: 0.055), Color(red: 0.025, green: 0.055, blue: 0.08), .black], startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
            Circle().fill(Color.scPrimary.opacity(0.20)).frame(width: 340).blur(radius: 80).offset(x: 190, y: -360)
            Circle().fill(Color.scCyan.opacity(0.10)).frame(width: 300).blur(radius: 90).offset(x: -190, y: 280)
        }
    }
}

struct GlassCard<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content.padding(16)
            .background(LinearGradient(colors: [Color.scSurface2.opacity(0.96), Color.scSurface.opacity(0.90)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.white.opacity(0.08), lineWidth: 1))
    }
}

struct CategoryStyle {
    let icon: String; let colors: [Color]
    static func forName(_ value: String) -> CategoryStyle {
        switch value.lowercased() {
        case let x where x.contains("intratten") || x.contains("stream"): return .init(icon: "play.rectangle.fill", colors: [Color.scPink, Color.scPrimary])
        case let x where x.contains("casa") || x.contains("uten"): return .init(icon: "house.fill", colors: [Color.scOrange, .yellow])
        case let x where x.contains("tec") || x.contains("telefon") || x.contains("internet"): return .init(icon: "desktopcomputer", colors: [Color.scCyan, .blue])
        case let x where x.contains("salute") || x.contains("palestra"): return .init(icon: "heart.fill", colors: [Color.scGreen, .green])
        case let x where x.contains("assic"): return .init(icon: "shield.fill", colors: [Color.scOrange, .red])
        default: return .init(icon: "sparkles", colors: [Color.scPrimary, Color.scPink])
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject private var prefs: AppPreferences
    @State private var showAdd = false
    init() {
        let appearance = UITabBarAppearance(); appearance.configureWithTransparentBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
        appearance.backgroundColor = UIColor.black.withAlphaComponent(0.45)
        UITabBar.appearance().standardAppearance = appearance; UITabBar.appearance().scrollEdgeAppearance = appearance
    }
    var body: some View {
        TabView {
            HomeView().tabItem { Label("Home", systemImage: "house.fill") }
            DeadlinesView().tabItem { Label("Scadenze", systemImage: "calendar") }
            Color.clear.tabItem { Label("Aggiungi", systemImage: "plus.circle.fill") }.onAppear { showAdd = true }
            StatisticsView().tabItem { Label("Statistiche", systemImage: "chart.bar.fill") }
            SettingsView().tabItem { Label("Impostazioni", systemImage: "gearshape.fill") }
        }
        .tint(Color.scPrimary).preferredColorScheme(prefs.colorScheme)
        .sheet(isPresented: $showAdd) { AddDeadlineView() }
    }
}
