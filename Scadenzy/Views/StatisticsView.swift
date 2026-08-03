import SwiftUI
import Charts

struct StatisticsView: View {
    @EnvironmentObject private var store: DeadlineStore

    var grouped: [(String, Double)] {
        Dictionary(grouping: store.deadlines, by: \.category)
            .map { ($0.key, $0.value.reduce(0) { $0 + $1.amount }) }
            .sorted { $0.1 > $1.1 }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("Spese per categoria").font(.title2.bold())
                    Chart(grouped, id: \.0) { item in
                        SectorMark(angle: .value("Totale", item.1), innerRadius: .ratio(0.58))
                            .foregroundStyle(by: .value("Categoria", item.0))
                    }
                    .frame(height: 280)
                    ForEach(grouped, id: \.0) { item in
                        HStack { Text(item.0); Spacer(); Text(item.1.formatted(.currency(code: "EUR"))).bold() }
                            .padding()
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
                    }
                }.padding()
            }
            .navigationTitle("Statistiche")
        }
    }
}
