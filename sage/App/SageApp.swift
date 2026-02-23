import SwiftUI
import SwiftData

@main
struct SageApp: App {
    @State private var appState = AppState()
    @State private var thinkerService = ThinkerService()
    @State private var authService = AuthService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appState)
                .environment(thinkerService)
                .environment(authService)
                .task {
                    thinkerService.loadThinkers()
                    await authService.restoreSession()
                    if authService.isAuthenticated {
                        appState.isAuthenticated = true
                    }
                }
        }
        .modelContainer(for: ChatMessage.self)
    }
}
