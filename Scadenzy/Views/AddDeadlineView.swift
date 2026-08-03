import SwiftUI

struct AddDeadlineView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: DeadlineStore
    @EnvironmentObject private var prefs: AppPreferences
    @State private var title = ""
    @State private var category = "Intrattenimento"
    @State private var amount = ""
    @State private var dueDate = Date()
    @State private var renewal: RenewalFrequency = .monthly
    @State private var reminder = 3
    @State private var notes = ""
    private var categories: [String] { prefs.categories }
    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        GlassCard { VStack(alignment: .leading, spacing: 14) { Label("Servizio", systemImage: "sparkles").font(.headline).foregroundStyle(Color.scPink); TextField("Es. Netflix, assicurazione auto…", text: $title).font(.title3.bold()); Divider(); Picker("Categoria", selection: $category) { ForEach(categories, id: \.self) { Text($0) } } } }
                        GlassCard { VStack(spacing: 14) { HStack { Label("Costo", systemImage: "eurosign.circle.fill").font(.headline).foregroundStyle(Color.scPink); Spacer(); TextField("0,00", text: $amount).keyboardType(.decimalPad).multilineTextAlignment(.trailing).font(.title2.bold()) }; Divider(); DatePicker("Prossima scadenza", selection: $dueDate, displayedComponents: .date); Divider(); Picker("Rinnovo", selection: $renewal) { ForEach(RenewalFrequency.allCases) { Text($0.rawValue).tag($0) } } } }
                        GlassCard { VStack(spacing: 14) { Picker("Ricordami", selection: $reminder) { Text("Il giorno stesso").tag(0); Text("1 giorno prima").tag(1); Text("3 giorni prima").tag(3); Text("7 giorni prima").tag(7); Text("14 giorni prima").tag(14); Text("30 giorni prima").tag(30) }; Divider(); TextField("Note facoltative", text: $notes, axis: .vertical).lineLimit(3...6) } }
                    }.padding(18)
                }
            }
            .navigationTitle("Nuova scadenza").foregroundStyle(.white).navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Annulla") { dismiss() } }; ToolbarItem(placement: .confirmationAction) { Button("Salva") { save() }.bold().disabled(title.trimmingCharacters(in: .whitespaces).isEmpty || Double(amount.replacingOccurrences(of: ",", with: ".")) == nil) } }
        }
    }
    private func save() {
        let value = Double(amount.replacingOccurrences(of: ",", with: ".")) ?? 0
        store.add(Deadline(title: title, category: category, amount: value, currencyCode: prefs.currency, dueDate: dueDate, renewal: renewal, reminderDays: [reminder], notes: notes))
        dismiss()
    }
}
