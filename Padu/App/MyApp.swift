import SwiftUI

@main struct MyApp: App {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false

    var body: some Scene {
        WindowGroup {
            if hasSeenOnboarding {
                MainTabView()
            } else {
                Onboarding {
                    hasSeenOnboarding = true
                }
            }
        }
    }
}
