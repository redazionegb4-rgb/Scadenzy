import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: DeadlineStore
    @State private var hasBackup = false
    @State private var isRestoring = false
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            LinearGradient(colors: [.purple, .blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()
                Image(systemName: "calendar.badge.clock")
                    .font(.system(size: 72, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(30)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 34, style: .continuous))

                Text("Scadenzy")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("Tutte le tue scadenze, i rinnovi e i costi in un unico posto.")
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.9))
                    .padding(.horizontal)

                Spacer()

                VStack(spacing: 12) {
                    if hasBackup {
                        Button {
                            isRestoring = true
                            Task {
                                do {
                                    try await store.restoreFromICloud()
                                    NotificationService.shared.requestAuthorization()
                                    store.hasCompletedOnboarding = true
                                } catch {
                                    errorMessage = error.localizedDescription
                                }
                                isRestoring = false
                            }
                        } label: {
                            Label(isRestoring ? "Ripristino…" : "Ripristina da iCloud", systemImage: "icloud.and.arrow.down")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(GlassButtonStyle(primary: true))
                        .disabled(isRestoring)
                    }

                    Button {
                        NotificationService.shared.requestAuthorization()
                        store.hasCompletedOnboarding = true
                    } label: {
                        Label(hasBackup ? "Configura come nuova" : "Inizia", systemImage: "arrow.right")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(GlassButtonStyle(primary: !hasBackup))
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 30)
            }
        }
        .task { hasBackup = await store.hasICloudBackup() }
        .alert("Impossibile ripristinare", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
            Button("OK") { errorMessage = nil }
        } message: { Text(errorMessage ?? "") }
    }
}

struct GlassButtonStyle: ButtonStyle {
    var primary: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .padding(.vertical, 16)
            .foregroundStyle(primary ? .white : .primary)
            .background(primary ? AnyShapeStyle(Color.black.opacity(0.32)) : AnyShapeStyle(.ultraThinMaterial), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}
