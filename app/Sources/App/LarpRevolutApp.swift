import SwiftUI

@main
struct LarpRevolutApp: App {
    @StateObject private var state = LarpState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(state)
        }
    }
}
