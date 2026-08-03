import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: DeadlineStore
    @State private var message: String?

    var body: some View {
        NavigationStack {
            List {
                Section("Backup iCloud") {
                    Button {
                        Task {
                            do {
                                try await store.backupToICloud()
                                message = "Backup salvato correttamente su iCloud."
                            } catch { message = error.localizedDescription }
                        }
                    } label: { Label("Esegui backup adesso", systemImage: "icloud.and.arrow.up") }

                    Button {
                        Task {
                            do {
                                try await store.restoreFromICloud()
                                message = "Backup ripristinato correttamente."
                            } catch { message = error.localizedDescription }
                        }
                    } label: { Label("Ripristina da iCloud", systemImage: "icloud.and.arrow.down") }
                }
                Section("Notifiche") {
                    Button { NotificationService.shared.requestAuthorization() } label: { Label("Abilita notifiche", systemImage: "bell.badge") }
                }
                Section("App") { LabeledContent("Versione", value: "1.0") }
            }
            .navigationTitle("Impostazioni")
        }
        .alert("Scadenzy", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button("OK") { message = nil }
        } message: { Text(message ?? "") }
    }
}
