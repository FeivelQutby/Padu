import FirebaseCore
import SwiftUI

@main struct MyApp: App {
    private let container: AppContainer

    init() {
        FirebaseApp.configure()
        container = .live()
    }

    var body: some Scene {
        WindowGroup {
            RootView(container: container)
                .preferredColorScheme(.light)
        }
    }
}
