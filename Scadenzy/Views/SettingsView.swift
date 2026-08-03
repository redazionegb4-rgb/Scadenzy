import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: DeadlineStore
    @State private var message = ""
    @State private var working = false
    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        Text("Impostazioni").font(.system(size: 32, weight: .bold, design: .rounded))
                        GlassCard {
                            HStack(spacing: 14) {
                                Image(systemName: "icloud.fill").font(.title2).foregroundStyle(.white).frame(width: 54, height: 54).background(LinearGradient(colors: [Color.scCyan, .blue], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 18))
                                VStack(alignment: .leading, spacing: 4) { Text("Backup iCloud").font(.headline); Text("Proteggi e recupera tutte le scadenze").font(.caption).foregroundStyle(.secondary) }
                            }
                            Divider().padding(.vertical, 8)
                            Button { backup() } label: { Label("Esegui backup adesso", systemImage: "arrow.up.circle.fill").frame(maxWidth: .infinity).padding(13).background(LinearGradient(colors: [Color.scPrimary, Color.scPink], startPoint: .leading, endPoint: .trailing), in: RoundedRectangle(cornerRadius: 16)).foregroundStyle(.white).fontWeight(.bold) }.disabled(working)
                            Button { restore() } label: { Label("Ripristina da iCloud", systemImage: "arrow.down.circle.fill").frame(maxWidth: .infinity).padding(13).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16)).fontWeight(.semibold) }.disabled(working)
                        }
                        settingsGroup("Notifiche", icon: "bell.fill", rows: ["Promemoria delle scadenze", "Avvisi pagamenti imminenti"])
                        settingsGroup("App", icon: "paintbrush.fill", rows: ["Aspetto automatico", "Valuta: Euro (€)", "Lingua: Italiano"])
                        GlassCard { VStack(alignment: .leading, spacing: 12) { Label("Informazioni", systemImage: "info.circle.fill").font(.headline).foregroundStyle(Color.scPrimary); HStack { Text("Versione"); Spacer(); Text("1.0").foregroundStyle(.secondary) }; HStack { Text("Scadenze salvate"); Spacer(); Text("\(store.deadlines.count)").foregroundStyle(.secondary) } } }
                    }.padding(18).padding(.bottom, 110)
                }
                if working { ProgressView().padding(22).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20)) }
            }.toolbar(.hidden, for: .navigationBar).alert("Scadenzy", isPresented: Binding(get: { !message.isEmpty }, set: { if !$0 { message = "" } })) { Button("OK") { message = "" } } message: { Text(message) }
        }
    }
    private func settingsGroup(_ title: String, icon: String, rows: [String]) -> some View { GlassCard { VStack(alignment: .leading, spacing: 14) { Label(title, systemImage: icon).font(.headline).foregroundStyle(Color.scPrimary); ForEach(rows, id: \.self) { row in Divider(); HStack { Text(row); Spacer(); Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.tertiary) } } } } }
    private func backup() { working = true; Task { do { try await store.backupToICloud(); message = "Backup iCloud completato." } catch { message = "Backup non riuscito: \(error.localizedDescription)" }; working = false } }
    private func restore() { working = true; Task { do { try await store.restoreFromICloud(); message = "Backup ripristinato correttamente." } catch { message = "Ripristino non riuscito: \(error.localizedDescription)" }; working = false } }
}
