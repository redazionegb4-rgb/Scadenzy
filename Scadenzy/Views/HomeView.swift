import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: DeadlineStore
    @State private var showAdd = false
    private var active: [Deadline] { store.deadlines.filter(\.isActive).sorted { $0.dueDate < $1.dueDate } }
    private var monthly: Double { active.reduce(0) { result, d in
        switch d.renewal { case .monthly: result + d.amount; case .quarterly: result + d.amount / 3; case .semiannual: result + d.amount / 6; case .yearly: result + d.amount / 12; case .once: result }
    }}
    private var urgent: Int { active.filter { Calendar.current.dateComponents([.day], from: Date(), to: $0.dueDate).day ?? 99 <= 7 }.count }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        header
                        hero
                        quickStats
                        upcoming
                    }.padding(.horizontal, 18).padding(.bottom, 110)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showAdd) { AddDeadlineView() }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("SCADENZY").font(.caption.bold()).tracking(2).foregroundStyle(Color.scPrimary)
                Text("Le tue scadenze").font(.system(size: 30, weight: .bold, design: .rounded))
                Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide))).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Button { showAdd = true } label: {
                Image(systemName: "plus").font(.title3.bold()).foregroundStyle(.white).frame(width: 52, height: 52)
                    .background(LinearGradient(colors: [Color.scPink, Color.scPrimary], startPoint: .topLeading, endPoint: .bottomTrailing), in: Circle())
                    .shadow(color: Color.scPrimary.opacity(0.35), radius: 14, y: 7)
            }
        }.padding(.top, 16)
    }

    private var hero: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .fill(LinearGradient(colors: [Color.scPrimary, Color(red: 0.35, green: 0.10, blue: 0.78), Color.scPink], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(height: 210)
            Circle().fill(.white.opacity(0.12)).frame(width: 180).offset(x: 230, y: -45)
            Circle().fill(.white.opacity(0.10)).frame(width: 90).offset(x: 275, y: -115)
            VStack(alignment: .leading, spacing: 10) {
                Label("SPESA MEDIA MENSILE", systemImage: "creditcard.fill").font(.caption.bold()).foregroundStyle(.white.opacity(0.80))
                Text(monthly, format: .currency(code: "EUR")).font(.system(size: 40, weight: .bold, design: .rounded)).foregroundStyle(.white)
                Text("Hai \(active.count) servizi attivi").foregroundStyle(.white.opacity(0.82))
                HStack(spacing: 8) {
                    Image(systemName: urgent > 0 ? "exclamationmark.circle.fill" : "checkmark.circle.fill")
                    Text(urgent > 0 ? "\(urgent) scadenze entro 7 giorni" : "Nessuna urgenza questa settimana")
                }.font(.subheadline.bold()).foregroundStyle(.white).padding(.horizontal, 13).padding(.vertical, 9).background(.white.opacity(0.16), in: Capsule())
            }.padding(24)
        }.clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous)).shadow(color: Color.scPrimary.opacity(0.30), radius: 24, y: 14)
    }

    private var quickStats: some View {
        HStack(spacing: 12) {
            smallStat("In arrivo", value: "\(urgent)", icon: "bell.badge.fill", colors: [Color.scOrange, Color.scPink])
            smallStat("Annuale", value: active.reduce(0) { $0 + $1.amount }.formatted(.currency(code: "EUR")), icon: "chart.line.uptrend.xyaxis", colors: [Color.scCyan, .blue])
        }
    }
    private func smallStat(_ title: String, value: String, icon: String, colors: [Color]) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: icon).foregroundStyle(.white).frame(width: 38, height: 38).background(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 12))
                Text(value).font(.title2.bold()).lineLimit(1).minimumScaleFactor(0.7)
                Text(title).font(.caption).foregroundStyle(.secondary)
            }.frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var upcoming: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack { Text("Prossime scadenze").font(.title3.bold()); Spacer(); NavigationLink("Vedi tutte") { DeadlinesView() }.font(.subheadline.bold()).foregroundStyle(Color.scPrimary) }
            if active.isEmpty {
                GlassCard { VStack(spacing: 12) { Image(systemName: "calendar.badge.plus").font(.system(size: 34)).foregroundStyle(Color.scPrimary); Text("Nessuna scadenza").font(.headline); Text("Aggiungi il primo servizio e non dimenticare più nessun pagamento.").font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center) }.frame(maxWidth: .infinity).padding(.vertical, 16) }
            } else {
                ForEach(active.prefix(4)) { item in DeadlineRow(item: item) }
            }
        }
    }
}

struct DeadlineRow: View {
    let item: Deadline
    private var style: CategoryStyle { .forName(item.category) }
    private var days: Int { Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Date()), to: Calendar.current.startOfDay(for: item.dueDate)).day ?? 0 }
    var body: some View {
        GlassCard {
            HStack(spacing: 14) {
                Image(systemName: style.icon).font(.title3.bold()).foregroundStyle(.white).frame(width: 50, height: 50)
                    .background(LinearGradient(colors: style.colors, startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
                VStack(alignment: .leading, spacing: 4) { Text(item.title).font(.headline); Text(item.category).font(.caption).foregroundStyle(.secondary); Text(item.dueDate.formatted(date: .abbreviated, time: .omitted)).font(.caption.bold()).foregroundStyle(days <= 3 ? .red : Color.scPrimary) }
                Spacer()
                VStack(alignment: .trailing, spacing: 5) { Text(item.amount, format: .currency(code: item.currencyCode)).font(.headline); Text(days < 0 ? "Scaduta" : days == 0 ? "Oggi" : "tra \(days) gg").font(.caption.bold()).padding(.horizontal, 9).padding(.vertical, 5).background((days <= 3 ? Color.red : Color.scPrimary).opacity(0.10), in: Capsule()).foregroundStyle(days <= 3 ? .red : Color.scPrimary) }
            }
        }
    }
}
