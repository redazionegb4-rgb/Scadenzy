import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: DeadlineStore

    var body: some View {
        Group {
            if store.hasCompletedOnboarding {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
    }
}
