import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: DeadlineStore
    @State private var hasBackup = false
    @State private var checking = true
    @State private var restoring = false
    @State private var errorMessage = ""
    var body: some View {
        ZStack {
            AppBackground()
            ScrollView {
                VStack(spacing: 24) {
                    Spacer(minLength: 35)
                    ZStack {
                        Circle().fill(LinearGradient(colors: [Color.scPink, Color.scPrimary, Color.scCyan], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(width: 126, height: 126).shadow(color: Color.scPrimary.opacity(0.35), radius: 30, y: 15)
                        Image(systemName: "calendar.badge.clock").font(.system(size: 53, weight: .semibold)).foregroundStyle(.white)
                    }
                    VStack(spacing: 9) { Text("Benvenuto in Scadenzy").font(.system(size: 32, weight: .bold, design: .rounded)).multilineTextAlignment(.center); Text("Tutti i tuoi servizi, pagamenti e rinnovi in un unico posto.").font(.title3).foregroundStyle(.secondary).multilineTextAlignment(.center) }
                    GlassCard {
                        VStack(spacing: 18) {
                            feature("bell.badge.fill", "Promemoria intelligenti", "Ricevi un avviso prima di ogni scadenza", [Color.scOrange, Color.scPink])
                            Divider(); feature("chart.bar.fill", "Spese sotto controllo", "Visualizza costi mensili e categorie", [Color.scCyan, .blue])
                            Divider(); feature("icloud.fill", "Backup iCloud", "Ritrova tutto anche dopo una reinstallazione", [Color.scPrimary, Color.scPink])
                        }
                    }
                    if checking { ProgressView("Controllo backup iCloud…") }
                    if hasBackup {
                        Button { restore() } label: { Label(restoring ? "Ripristino…" : "Ripristina il mio backup", systemImage: "icloud.and.arrow.down.fill").frame(maxWidth: .infinity).padding(17).background(LinearGradient(colors: [Color.scCyan, .blue], startPoint: .leading, endPoint: .trailing), in: RoundedRectangle(cornerRadius: 20)).foregroundStyle(.white).font(.headline) }.disabled(restoring)
                    }
                    Button { store.hasCompletedOnboarding = true } label: { Text(hasBackup ? "Inizia senza ripristinare" : "Inizia ora").frame(maxWidth: .infinity).padding(17).background(LinearGradient(colors: [Color.scPrimary, Color.scPink], startPoint: .leading, endPoint: .trailing), in: RoundedRectangle(cornerRadius: 20)).foregroundStyle(.white).font(.headline) }
                }.padding(22).padding(.bottom, 30)
            }
        }.task { hasBackup = await store.hasICloudBackup(); checking = false }.alert("Ripristino", isPresented: Binding(get: { !errorMessage.isEmpty }, set: { if !$0 { errorMessage = "" } })) { Button("OK") { } } message: { Text(errorMessage) }
    }
    private func feature(_ icon: String, _ title: String, _ subtitle: String, _ colors: [Color]) -> some View { HStack(spacing: 14) { Image(systemName: icon).foregroundStyle(.white).frame(width: 46, height: 46).background(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 15)); VStack(alignment: .leading, spacing: 3) { Text(title).font(.headline); Text(subtitle).font(.caption).foregroundStyle(.secondary) }; Spacer() } }
    private func restore() { restoring = true; Task { do { try await store.restoreFromICloud(); store.hasCompletedOnboarding = true } catch { errorMessage = error.localizedDescription }; restoring = false } }
}
