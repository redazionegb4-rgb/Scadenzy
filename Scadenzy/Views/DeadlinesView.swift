import SwiftUI

struct DeadlinesView: View {
    @EnvironmentObject private var store: DeadlineStore
    @State private var showAdd = false
    @State private var search = ""

    private var filtered: [Deadline] {
        guard !search.isEmpty else { return store.deadlines }
        return store.deadlines.filter {
            $0.title.localizedCaseInsensitiveContains(search) ||
            $0.category.localizedCaseInsensitiveContains(search)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filtered) { item in
                    DeadlineRow(item: item)
                        .listRowBackground(Color.clear)
                }
                .onDelete(perform: deleteFilteredItems)
            }
            .listStyle(.plain)
            .searchable(text: $search, prompt: "Cerca servizio")
            .navigationTitle("Scadenze")
            .toolbar {
                Button {
                    showAdd = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Aggiungi scadenza")
            }
            .sheet(isPresented: $showAdd) {
                AddDeadlineView()
            }
        }
    }

    private func deleteFilteredItems(at offsets: IndexSet) {
        let idsToDelete = offsets.map { filtered[$0].id }
        store.delete(ids: Set(idsToDelete))
    }
}
