import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: DeadlineStore
    @State private var showAdd = false

    private var upcoming: [Deadline] { store.deadlines.filter { $0.dueDate >= Calendar.current.startOfDay(for: Date()) }.prefix(5).map { $0 } }
    private var monthlyTotal: Double { store.deadlines.filter { Calendar.current.isDate($0.dueDate, equalTo: Date(), toGranularity: .month) }.reduce(0) { $0 + $1.amount } }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [Color.purple.opacity(0.22), Color.blue.opacity(0.13), Color.clear], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 18) {
                        HStack {
                            VStack(alignment: .leading, spacing: 5) {
                                Text("Le tue scadenze")
                                    .font(.largeTitle.bold())
                                Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button { showAdd = true } label: {
                                Image(systemName: "plus")
                                    .font(.title2.bold())
                                    .padding(14)
                                    .background(.ultraThinMaterial, in: Circle())
                            }
                        }

                        HStack(spacing: 14) {
                            SummaryCard(title: "Questo mese", value: monthlyTotal.formatted(.currency(code: "EUR")), icon: "eurosign.circle.fill")
                            SummaryCard(title: "Attive", value: "\(store.deadlines.filter(\.isActive).count)", icon: "bell.badge.fill")
                        }

                        VStack(alignment: .leading, spacing: 14) {
                            Text("Prossime")
                                .font(.title2.bold())
                            if upcoming.isEmpty {
                                ContentUnavailableView("Nessuna scadenza", systemImage: "calendar.badge.checkmark", description: Text("Aggiungi il tuo primo servizio."))
                            } else {
                                ForEach(upcoming) { item in DeadlineRow(item: item) }
                            }
                        }
                        .padding(18)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                    }
                    .padding()
                }
            }
            .sheet(isPresented: $showAdd) { AddDeadlineView() }
        }
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let icon: String
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Image(systemName: icon).font(.title2)
            Text(value).font(.title2.bold()).minimumScaleFactor(0.7)
            Text(title).font(.subheadline).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
    }
}

struct DeadlineRow: View {
    let item: Deadline
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "bolt.fill")
                .frame(width: 46, height: 46)
                .background(Color.purple.opacity(0.15), in: RoundedRectangle(cornerRadius: 16))
            VStack(alignment: .leading) {
                Text(item.title).font(.headline)
                Text(item.dueDate.formatted(date: .abbreviated, time: .omitted)).foregroundStyle(.secondary)
            }
            Spacer()
            Text(item.amount.formatted(.currency(code: item.currencyCode))).bold()
        }
    }
}
