import SwiftUI
import UserNotifications

struct SettingsView: View {
    @EnvironmentObject private var store: DeadlineStore
    @EnvironmentObject private var prefs: AppPreferences
    @State private var alert: AppAlert?
    @State private var working = false
    @State private var showDelete = false
    @State private var exportURL: URL?

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        Text("Impostazioni")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.top, 12)

                        NavigationLink { ProfileSettingsView() } label: {
                            GlassCard {
                                HStack(spacing: 14) {
                                    ZStack {
                                        Circle().fill(.white.opacity(0.10)).frame(width: 50, height: 50)
                                        Image(systemName: "person.fill").font(.title2).foregroundStyle(.white.opacity(0.92))
                                    }
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(prefs.profileName.isEmpty ? "Il tuo profilo" : prefs.profileName).font(.headline).foregroundStyle(.white)
                                        Text("Account iCloud").font(.caption).foregroundStyle(.white.opacity(0.55))
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundStyle(.white.opacity(0.35))
                                }
                            }
                        }.buttonStyle(.plain)

                        settingsSection("GENERALE") {
                            NavigationLink { CategoriesSettingsView() } label: {
                                SettingRow(icon: "square.stack.3d.up.fill", color: Color.scPrimary, title: "Categorie", value: "\(prefs.categories.count)")
                            }
                            NavigationLink { ReminderSettingsView() } label: {
                                SettingRow(icon: "bell.fill", color: Color.scPink, title: "Promemoria", value: reminderText)
                            }
                            NavigationLink { CurrencySettingsView() } label: {
                                SettingRow(icon: "eurosign.circle.fill", color: Color.scCyan, title: "Valuta", value: prefs.currency)
                            }
                            NavigationLink { ThemeSettingsView() } label: {
                                SettingRow(icon: "circle.lefthalf.filled", color: .white, title: "Tema", value: prefs.theme)
                            }
                            NavigationLink { LanguageSettingsView() } label: {
                                SettingRow(icon: "globe", color: .white, title: "Lingua", value: prefs.language)
                            }
                        }

                        settingsSection("BACKUP E SICUREZZA") {
                            Button(action: backup) {
                                SettingRow(icon: "icloud.fill", color: Color.scCyan, title: "Backup iCloud", value: working ? "Attendi…" : "Esegui")
                            }.disabled(working)
                            Button(action: restore) {
                                SettingRow(icon: "arrow.counterclockwise.circle.fill", color: .white, title: "Ripristina backup")
                            }.disabled(working)
                            Button(action: prepareExport) {
                                SettingRow(icon: "square.and.arrow.up.fill", color: .white, title: "Esporta dati")
                            }
                            Toggle(isOn: $prefs.notificationsEnabled) {
                                HStack(spacing: 12) {
                                    Image(systemName: "bell.badge.fill").foregroundStyle(Color.scPink).frame(width: 24)
                                    Text("Notifiche attive").foregroundStyle(.white)
                                }
                            }
                            .tint(Color.scPrimary)
                            .padding(.horizontal, 15).frame(height: 52)
                            .onChange(of: prefs.notificationsEnabled) { enabled in
                                if enabled { NotificationService.shared.requestAuthorization() }
                            }
                        }

                        settingsSection("ALTRO") {
                            NavigationLink { InfoSupportView() } label: { SettingRow(icon: "questionmark.circle.fill", color: .white, title: "Info e supporto") }
                            Button { openRateApp() } label: { SettingRow(icon: "star.fill", color: .yellow, title: "Valuta l’app") }
                            NavigationLink { LegalTextView(title: "Privacy Policy", text: privacyText) } label: { SettingRow(icon: "shield.fill", color: .white, title: "Privacy Policy") }
                            NavigationLink { LegalTextView(title: "Termini di utilizzo", text: termsText) } label: { SettingRow(icon: "doc.text.fill", color: .white, title: "Termini di utilizzo") }
                        }

                        Button(role: .destructive) { showDelete = true } label: {
                            Label("Elimina tutti i dati", systemImage: "trash.fill")
                                .frame(maxWidth: .infinity).padding(15)
                                .background(Color.red.opacity(0.22), in: RoundedRectangle(cornerRadius: 16))
                                .foregroundStyle(.red).fontWeight(.bold)
                        }
                    }
                    .padding(.horizontal, 16).padding(.bottom, 110)
                }

                if working {
                    ProgressView().tint(.white).padding(24)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .alert(item: $alert) { item in
                Alert(title: Text(item.title), message: Text(item.message), dismissButton: .default(Text("OK")))
            }
            .confirmationDialog("Eliminare tutte le scadenze?", isPresented: $showDelete, titleVisibility: .visible) {
                Button("Elimina definitivamente", role: .destructive) {
                    store.delete(ids: Set(store.deadlines.map(\.id)))
                    alert = AppAlert(title: "Dati eliminati", message: "Tutte le scadenze sono state eliminate dal dispositivo.")
                }
                Button("Annulla", role: .cancel) {}
            }
            .sheet(isPresented: Binding(
                get: { exportURL != nil },
                set: { isPresented in
                    if !isPresented { exportURL = nil }
                }
            )) {
                if let url = exportURL {
                    ActivityView(items: [url])
                }
            }
        }
    }

    private var reminderText: String { prefs.defaultReminder == 0 ? "Oggi" : "\(prefs.defaultReminder) gg" }

    @ViewBuilder private func settingsSection<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.caption2.bold()).foregroundStyle(.white.opacity(0.45)).padding(.leading, 4)
            VStack(spacing: 0) { content() }
                .background(Color.scSurface2.opacity(0.96), in: RoundedRectangle(cornerRadius: 18))
                .clipShape(RoundedRectangle(cornerRadius: 18))
        }
    }

    private func backup() {
        working = true
        Task {
            do { try await store.backupToICloud(); alert = AppAlert(title: "Backup completato", message: "Le tue scadenze sono state salvate su iCloud.") }
            catch { alert = AppAlert(title: "Backup non riuscito", message: error.localizedDescription) }
            working = false
        }
    }

    private func restore() {
        working = true
        Task {
            do { try await store.restoreFromICloud(); alert = AppAlert(title: "Ripristino completato", message: "Il backup iCloud è stato ripristinato correttamente.") }
            catch { alert = AppAlert(title: "Ripristino non riuscito", message: error.localizedDescription) }
            working = false
        }
    }

    private func prepareExport() {
        do { exportURL = try store.exportBackup() }
        catch { alert = AppAlert(title: "Esportazione non riuscita", message: error.localizedDescription) }
    }

    private func openRateApp() {
        guard let url = URL(string: "https://apps.apple.com/app/id0000000000?action=write-review") else { return }
        UIApplication.shared.open(url)
    }

    private let privacyText = "Scadenzy conserva le scadenze localmente sul dispositivo e, quando richiesto, nel container iCloud personale dell’utente. I dati non vengono venduti, profilati o condivisi con terze parti. Le notifiche vengono programmate sul dispositivo."
    private let termsText = "Scadenzy è uno strumento di promemoria. L’utente è responsabile della correttezza di date, importi e informazioni inserite. Le notifiche non sostituiscono le comunicazioni ufficiali dei fornitori dei servizi."
}

struct AppAlert: Identifiable { let id = UUID(); let title: String; let message: String }

struct SettingRow: View {
    let icon: String; let color: Color; let title: String
    var value: String? = nil; var showChevron = true
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(color).frame(width: 24)
            Text(title).foregroundStyle(.white)
            Spacer()
            if let value { Text(value).foregroundStyle(.white.opacity(0.5)).font(.subheadline) }
            if showChevron { Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.white.opacity(0.25)) }
        }
        .padding(.horizontal, 15).frame(height: 52).contentShape(Rectangle())
        .overlay(alignment: .bottom) { Rectangle().fill(.white.opacity(0.06)).frame(height: 0.5).padding(.leading, 50) }
    }
}

struct ProfileSettingsView: View {
    @EnvironmentObject var prefs: AppPreferences
    var body: some View {
        Form {
            Section("Profilo") { TextField("Nome", text: $prefs.profileName).textInputAutocapitalization(.words) }
            Section { Text("Il nome viene usato solamente nel saluto della Home.").font(.footnote).foregroundStyle(.secondary) }
        }.navigationTitle("Profilo")
    }
}

struct ThemeSettingsView: View {
    @EnvironmentObject var prefs: AppPreferences
    let items = ["Sistema", "Chiaro", "Scuro"]
    var body: some View { selectionList(title: "Tema", items: items, selection: $prefs.theme) }
}

struct CurrencySettingsView: View {
    @EnvironmentObject var prefs: AppPreferences
    let items = ["EUR", "USD", "GBP", "CHF"]
    var body: some View { selectionList(title: "Valuta", items: items, selection: $prefs.currency) }
}

struct LanguageSettingsView: View {
    @EnvironmentObject var prefs: AppPreferences
    let items = ["Italiano"]
    var body: some View { selectionList(title: "Lingua", items: items, selection: $prefs.language) }
}

struct ReminderSettingsView: View {
    @EnvironmentObject var prefs: AppPreferences
    let items = [0, 1, 3, 7, 14, 30]
    var body: some View {
        List(items, id: \.self) { day in
            Button {
                prefs.defaultReminder = day
                NotificationService.shared.requestAuthorization()
            } label: {
                HStack {
                    Text(day == 0 ? "Il giorno stesso" : "\(day) giorni prima")
                    Spacer()
                    if prefs.defaultReminder == day { Image(systemName: "checkmark").foregroundStyle(Color.scPrimary) }
                }
            }.foregroundStyle(.primary)
        }.navigationTitle("Promemoria")
    }
}

struct CategoriesSettingsView: View {
    @EnvironmentObject var prefs: AppPreferences
    @State private var newCategory = ""
    var body: some View {
        List {
            Section("Nuova categoria") {
                HStack {
                    TextField("Nome categoria", text: $newCategory)
                    Button("Aggiungi") {
                        let value = newCategory.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !value.isEmpty && !prefs.categories.contains(value) { prefs.categories.append(value); newCategory = "" }
                    }.disabled(newCategory.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            Section("Categorie") {
                ForEach(prefs.categories, id: \.self) { category in Label(category, systemImage: CategoryStyle.forName(category).icon) }
                    .onDelete { prefs.categories.remove(atOffsets: $0) }
                    .onMove { prefs.categories.move(fromOffsets: $0, toOffset: $1) }
            }
        }.navigationTitle("Categorie").toolbar { EditButton() }
    }
}

struct InfoSupportView: View {
    var body: some View {
        List {
            Section("Scadenzy") { LabeledContent("Versione", value: "1.0"); LabeledContent("Build", value: "5") }
            Section("Assistenza") {
                Link(destination: URL(string: "mailto:support@scadenzy.app")!) { Label("Scrivi all’assistenza", systemImage: "envelope.fill") }
            }
        }.navigationTitle("Info e supporto")
    }
}

struct LegalTextView: View {
    let title: String; let text: String
    var body: some View { ScrollView { Text(text).frame(maxWidth: .infinity, alignment: .leading).padding() }.navigationTitle(title).navigationBarTitleDisplayMode(.inline) }
}

private func selectionList(title: String, items: [String], selection: Binding<String>) -> some View {
    List(items, id: \.self) { item in
        Button { selection.wrappedValue = item } label: {
            HStack { Text(item); Spacer(); if selection.wrappedValue == item { Image(systemName: "checkmark").foregroundStyle(Color.scPrimary) } }
        }.foregroundStyle(.primary)
    }.navigationTitle(title)
}

struct ActivityView: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController { UIActivityViewController(activityItems: items, applicationActivities: nil) }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
