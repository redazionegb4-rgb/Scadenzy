import SwiftUI

struct AddDeadlineView: View {
    @EnvironmentObject private var store: DeadlineStore
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var category = "Abbonamento"
    @State private var amount = 0.0
    @State private var dueDate = Date()
    @State private var renewal: RenewalFrequency = .monthly
    @State private var reminderDays: Set<Int> = [7, 1, 0]
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Servizio") {
                    TextField("Nome del servizio", text: $title)
                    TextField("Categoria", text: $category)
                    TextField("Importo", value: $amount, format: .number).keyboardType(.decimalPad)
                }
                Section("Scadenza") {
                    DatePicker("Data", selection: $dueDate)
                    Picker("Rinnovo", selection: $renewal) { ForEach(RenewalFrequency.allCases) { Text($0.rawValue).tag($0) } }
                }
                Section("Promemoria") {
                    ForEach([30, 14, 7, 3, 1, 0], id: \.self) { day in
                        Toggle(day == 0 ? "Il giorno stesso" : "\(day) giorni prima", isOn: Binding(get: { reminderDays.contains(day) }, set: { enabled in
                            if enabled { reminderDays.insert(day) } else { reminderDays.remove(day) }
                        }))
                    }
                }
                Section("Note") { TextField("Note facoltative", text: $notes, axis: .vertical) }
            }
            .navigationTitle("Nuova scadenza")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Annulla") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salva") {
                        store.add(Deadline(title: title, category: category, amount: amount, dueDate: dueDate, renewal: renewal, reminderDays: reminderDays.sorted(), notes: notes))
                        dismiss()
                    }.disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
