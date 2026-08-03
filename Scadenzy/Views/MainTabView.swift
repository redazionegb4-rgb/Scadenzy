import SwiftUI

extension Color {
    static let scPrimary = Color(red: 0.42, green: 0.20, blue: 0.98)
    static let scPink = Color(red: 1.00, green: 0.25, blue: 0.58)
    static let scCyan = Color(red: 0.10, green: 0.78, blue: 0.92)
    static let scOrange = Color(red: 1.00, green: 0.55, blue: 0.16)
}

struct AppBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.96, green: 0.94, blue: 1), Color(red: 0.90, green: 0.97, blue: 1), Color.white], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            Circle().fill(Color.scPink.opacity(0.18)).frame(width: 280).blur(radius: 35).offset(x: 150, y: -310)
            Circle().fill(Color.scCyan.opacity(0.16)).frame(width: 260).blur(radius: 40).offset(x: -160, y: 250)
        }
    }
}

struct GlassCard<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(18)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(.white.opacity(0.75), lineWidth: 1))
            .shadow(color: Color.scPrimary.opacity(0.10), radius: 20, y: 10)
    }
}

struct CategoryStyle {
    let icon: String
    let colors: [Color]
    static func forName(_ value: String) -> CategoryStyle {
        switch value.lowercased() {
        case let x where x.contains("stream"): return .init(icon: "play.tv.fill", colors: [Color.scPink, Color.scPrimary])
        case let x where x.contains("casa") || x.contains("uten"): return .init(icon: "house.fill", colors: [Color.scCyan, .blue])
        case let x where x.contains("telefon") || x.contains("internet"): return .init(icon: "wifi", colors: [.blue, Color.scPrimary])
        case let x where x.contains("assic"): return .init(icon: "shield.fill", colors: [Color.scOrange, .red])
        case let x where x.contains("salute") || x.contains("palestra"): return .init(icon: "heart.fill", colors: [.pink, .red])
        default: return .init(icon: "sparkles", colors: [Color.scPrimary, Color.scCyan])
        }
    }
}

struct MainTabView: View {
    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterial)
        appearance.backgroundColor = UIColor.white.withAlphaComponent(0.45)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
    var body: some View {
        TabView {
            HomeView().tabItem { Label("Home", systemImage: "house.fill") }
            DeadlinesView().tabItem { Label("Scadenze", systemImage: "calendar.badge.clock") }
            StatisticsView().tabItem { Label("Analisi", systemImage: "chart.bar.fill") }
            SettingsView().tabItem { Label("Impostazioni", systemImage: "gearshape.fill") }
        }
        .tint(Color.scPrimary)
    }
}
