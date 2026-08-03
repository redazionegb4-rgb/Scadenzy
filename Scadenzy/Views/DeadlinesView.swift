import SwiftUI

struct DeadlinesView: View {
    @EnvironmentObject private var store: DeadlineStore
    @State private var search = ""
    @State private var showAdd = false
    @State private var selected = "Tutte"
    private let filters = ["Tutte", "In arrivo", "Scadute", "Attive"]
    private var filtered: [Deadline] {
        store.deadlines.filter { item in
            let textOK = search.isEmpty || item.title.localizedCaseInsensitiveContains(search) || item.category.localizedCaseInsensitiveContains(search)
            let days = Calendar.current.dateComponents([.day], from: Date(), to: item.dueDate).day ?? 0
            let filterOK = selected == "Tutte" || (selected == "In arrivo" && days >= 0 && days <= 30) || (selected == "Scadute" && days < 0) || (selected == "Attive" && item.isActive)
            return textOK && filterOK
        }.sorted { $0.dueDate < $1.dueDate }
    }
    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        HStack { Text("Le mie scadenze").font(.system(size: 32, weight: .bold, design: .rounded)).foregroundStyle(.white); Spacer(); Button { showAdd = true } label: { Image(systemName: "plus").font(.headline).foregroundStyle(.white).frame(width: 44, height: 44).background(LinearGradient(colors: [Color.scPink, Color.scPrimary], startPoint: .topLeading, endPoint: .bottomTrailing), in: Circle()) } }
                        HStack { Image(systemName: "magnifyingglass").foregroundStyle(.white.opacity(0.55)); TextField("Cerca servizio o categoria", text: $search) }.padding(14).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18)).overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.8)))
                        ScrollView(.horizontal, showsIndicators: false) { HStack { ForEach(filters, id: \.self) { filter in Button(filter) { selected = filter }.font(.subheadline.bold()).foregroundStyle(selected == filter ? .white : .primary).padding(.horizontal, 17).padding(.vertical, 10).background(selected == filter ? AnyShapeStyle(LinearGradient(colors: [Color.scPrimary, Color.scPink], startPoint: .leading, endPoint: .trailing)) : AnyShapeStyle(.ultraThinMaterial), in: Capsule()) } } }
                        if filtered.isEmpty { GlassCard { ContentUnavailableView("Nessuna scadenza", systemImage: "calendar", description: Text("Prova a cambiare filtro o aggiungi un servizio.")) } }
                        ForEach(filtered) { item in DeadlineRow(item: item).contextMenu { Button(role: .destructive) { store.delete(ids: [item.id]) } label: { Label("Elimina", systemImage: "trash") } } }
                    }.padding(.horizontal, 18).padding(.top, 16).padding(.bottom, 110)
                }
            }.toolbar(.hidden, for: .navigationBar).sheet(isPresented: $showAdd) { AddDeadlineView() }
        }
    }
}
