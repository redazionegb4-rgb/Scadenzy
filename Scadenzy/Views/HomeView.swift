import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: DeadlineStore
    @EnvironmentObject private var prefs: AppPreferences
    @State private var showAdd = false
    private var active: [Deadline] { store.deadlines.filter(\.isActive).sorted { $0.dueDate < $1.dueDate } }
    private var monthly: Double { active.reduce(0) { r, d in switch d.renewal { case .monthly: r+d.amount; case .quarterly: r+d.amount/3; case .semiannual: r+d.amount/6; case .yearly: r+d.amount/12; case .once: r } } }
    private var urgent: [Deadline] { active.filter { let d = Calendar.current.dateComponents([.day], from: Date(), to: $0.dueDate).day ?? 99; return d >= 0 && d <= 30 } }

    var body: some View {
        NavigationStack {
            ZStack { AppBackground(); ScrollView(showsIndicators: false) {
                VStack(spacing: 16) { header; upcomingCard; spendingCard; categoryStrip; todayCard }
                    .padding(.horizontal, 16).padding(.bottom, 110)
            }}.toolbar(.hidden, for: .navigationBar).sheet(isPresented: $showAdd) { AddDeadlineView() }
        }
    }
    private var header: some View {
        HStack { VStack(alignment: .leading, spacing: 4) { Text("Ciao, \(prefs.profileName) 👋").font(.subheadline).foregroundStyle(.white.opacity(0.75)); Text("Riepilogo").font(.system(size: 32, weight: .bold, design: .rounded)).foregroundStyle(.white) }
            Spacer(); Button { NotificationService.shared.requestAuthorization() } label: { Image(systemName: "bell.fill").foregroundStyle(.white).frame(width: 46, height: 46).background(.white.opacity(0.08), in: Circle()).overlay(alignment: .topTrailing) { Circle().fill(Color.scPink).frame(width: 10, height: 10).offset(x: -2, y: 3) } }
        }.padding(.top, 12)
    }
    private var upcomingCard: some View {
        ZStack { LinearGradient(colors: [Color.scPink.opacity(0.92), Color.scPrimary.opacity(0.92)], startPoint: .topLeading, endPoint: .bottomTrailing)
            VStack(alignment: .leading, spacing: 12) { HStack { VStack(alignment: .leading) { Text("Prossime scadenze").font(.title3.bold()); Text("\(urgent.count) nei prossimi 30 giorni").font(.caption).opacity(0.8) }; Spacer(); NavigationLink("Vedi tutte") { DeadlinesView() }.font(.caption.bold()).padding(.horizontal, 12).padding(.vertical, 7).background(.white.opacity(0.15), in: Capsule()) }
                if urgent.isEmpty { Text("Nessuna scadenza imminente").font(.subheadline).padding(.vertical, 20) } else { ForEach(urgent.prefix(3)) { MiniDeadlineRow(item: $0) } }
            }.padding(18).foregroundStyle(.white)
        }.clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
    private var spendingCard: some View {
        ZStack(alignment: .bottomTrailing) { LinearGradient(colors: [Color.scCyan.opacity(0.85), Color.scGreen.opacity(0.92)], startPoint: .topLeading, endPoint: .bottomTrailing)
            Path { p in p.move(to: CGPoint(x: 20, y: 105)); p.addCurve(to: CGPoint(x: 210, y: 50), control1: CGPoint(x: 75, y: 85), control2: CGPoint(x: 145, y: 30)); p.addCurve(to: CGPoint(x: 335, y: 90), control1: CGPoint(x: 265, y: 70), control2: CGPoint(x: 300, y: 65)) }.stroke(.white.opacity(0.45), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            VStack(alignment: .leading, spacing: 5) { Text("Spesa mensile").font(.headline); Text(Date.now.formatted(.dateTime.month(.wide).year())).font(.caption).opacity(0.8); Text(monthly, format: .currency(code: prefs.currency)).font(.system(size: 34, weight: .bold, design: .rounded)); Text("Tieni sotto controllo tutti i rinnovi").font(.caption).opacity(0.8) }.frame(maxWidth: .infinity, alignment: .leading).padding(18).foregroundStyle(.white)
        }.frame(height: 155).clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
    private var categoryStrip: some View { HStack(spacing: 8) { ForEach(Array(prefs.categories.prefix(4)), id: \.self) { name in let s = CategoryStyle.forName(name); VStack(spacing: 7) { Image(systemName: s.icon).foregroundStyle(.white).frame(width: 42, height: 42).background(LinearGradient(colors: s.colors, startPoint: .topLeading, endPoint: .bottomTrailing), in: Circle()); Text(name).font(.caption2).foregroundStyle(.white).lineLimit(1) }.frame(maxWidth: .infinity) } }.padding(14).background(Color.scSurface2.opacity(0.95), in: RoundedRectangle(cornerRadius: 22)) }
    private var todayCard: some View { GlassCard { HStack { Image(systemName: "checkmark.circle.fill").font(.title2).foregroundStyle(Color.scGreen); VStack(alignment: .leading) { Text("Promemoria oggi").font(.headline).foregroundStyle(.white); Text(active.contains { Calendar.current.isDateInToday($0.dueDate) } ? "Hai una scadenza oggi" : "Nessuna scadenza oggi").font(.subheadline).foregroundStyle(.white.opacity(0.6)) }; Spacer(); Button { showAdd = true } label: { Image(systemName: "plus").foregroundStyle(.white).frame(width: 38, height: 38).background(Color.scPrimary, in: Circle()) } } } }
}

struct MiniDeadlineRow: View { let item: Deadline; var body: some View { HStack(spacing: 10) { let s = CategoryStyle.forName(item.category); Image(systemName: s.icon).frame(width: 34, height: 34).background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 10)); VStack(alignment: .leading, spacing: 2) { Text(item.title).font(.subheadline.bold()); Text(item.dueDate.formatted(date: .abbreviated, time: .omitted)).font(.caption).opacity(0.75) }; Spacer(); Text(item.amount, format: .currency(code: item.currencyCode)).font(.subheadline.bold()) } } }

struct DeadlineRow: View { let item: Deadline; private var style: CategoryStyle { .forName(item.category) }; private var days: Int { Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Date()), to: Calendar.current.startOfDay(for: item.dueDate)).day ?? 0 }
    var body: some View { GlassCard { HStack(spacing: 12) { Image(systemName: style.icon).font(.title3).foregroundStyle(.white).frame(width: 46, height: 46).background(LinearGradient(colors: style.colors, startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 14)); VStack(alignment: .leading, spacing: 3) { Text(item.title).font(.headline).foregroundStyle(.white); Text(item.dueDate.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.white.opacity(0.55)) }; Spacer(); VStack(alignment: .trailing, spacing: 3) { Text(item.amount, format: .currency(code: item.currencyCode)).font(.headline).foregroundStyle(.white); Text(days < 0 ? "Scaduta" : days == 0 ? "Oggi" : "tra \(days) giorni").font(.caption.bold()).foregroundStyle(days <= 3 ? Color.scPink : Color.scCyan) } } } }

}
