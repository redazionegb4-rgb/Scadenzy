import SwiftUI
import Charts

struct StatisticsView: View {
    @EnvironmentObject private var store: DeadlineStore
    private var totals: [(String, Double)] {
        Dictionary(grouping: store.deadlines.filter(\.isActive), by: \.category).map { key, values in (key, values.reduce(0) { $0 + $1.amount }) }.sorted { $0.1 > $1.1 }
    }
    private var total: Double { totals.reduce(0) { $0 + $1.1 } }
    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        Text("Statistiche").font(.system(size: 32, weight: .bold, design: .rounded)).foregroundStyle(.white)
                        GlassCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Spese registrate").font(.subheadline).foregroundStyle(.white.opacity(0.55))
                                Text(total, format: .currency(code: "EUR")).font(.system(size: 38, weight: .bold, design: .rounded))
                                Text("Distribuzione per categoria").font(.caption).foregroundStyle(.white.opacity(0.55))
                            }.frame(maxWidth: .infinity, alignment: .leading)
                        }
                        if totals.isEmpty {
                            GlassCard { ContentUnavailableView("Dati non disponibili", systemImage: "chart.bar", description: Text("Aggiungi alcune scadenze per visualizzare l'analisi.")) }
                        } else {
                            GlassCard {
                                Chart(totals, id: \.0) { item in
                                    SectorMark(angle: .value("Importo", item.1), innerRadius: .ratio(0.62), angularInset: 3)
                                        .foregroundStyle(by: .value("Categoria", item.0)).cornerRadius(5)
                                }.frame(height: 250).chartLegend(position: .bottom, alignment: .leading)
                            }
                            VStack(spacing: 12) {
                                ForEach(totals, id: \.0) { item in
                                    GlassCard {
                                        HStack {
                                            let style = CategoryStyle.forName(item.0)
                                            Image(systemName: style.icon).foregroundStyle(.white).frame(width: 42, height: 42).background(LinearGradient(colors: style.colors, startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 14))
                                            VStack(alignment: .leading) { Text(item.0).font(.headline); Text(total > 0 ? "\(Int(item.1 / total * 100))% del totale" : "0%").font(.caption).foregroundStyle(.white.opacity(0.55)) }
                                            Spacer(); Text(item.1, format: .currency(code: "EUR")).font(.headline)
                                        }
                                    }
                                }
                            }
                        }
                    }.padding(18).padding(.bottom, 110)
                }
            }.toolbar(.hidden, for: .navigationBar)
        }
    }
}
