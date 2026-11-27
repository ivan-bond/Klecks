import SwiftUI

@main
struct KlecksApp: App {
    @StateObject private var store = GameStore()

    var body: some Scene {
        WindowGroup {
            Group {
                if store.d.onboarded {
                    RootView()
                } else {
                    OnboardingView()
                }
            }
            .environmentObject(store)
            .tint(Theme.green)
        }
    }
}
