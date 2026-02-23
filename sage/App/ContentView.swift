import SwiftUI

struct ContentView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        // TODO: Re-enable onboarding and auth gating
        // if !appState.hasCompletedOnboarding {
        //     OnboardingView()
        // } else if !appState.isAuthenticated {
        //     SignInView()
        // } else { ... }
        TabView {
            Tab("Home", systemImage: "house") {
                NavigationStack {
                    HomeView()
                        .navigationDestination(for: Category.self) { category in
                            CategoryView(category: category)
                        }
                        .navigationDestination(for: Thinker.self) { thinker in
                            ThinkerProfileView(thinker: thinker)
                        }
                        .navigationDestination(for: ChatDestination.self) { dest in
                            ChatView(thinker: dest.thinker)
                        }
                }
            }
            Tab("Search", systemImage: "magnifyingglass") {
                NavigationStack {
                    SearchView()
                        .navigationDestination(for: Thinker.self) { thinker in
                            ThinkerProfileView(thinker: thinker)
                        }
                        .navigationDestination(for: ChatDestination.self) { dest in
                            ChatView(thinker: dest.thinker)
                        }
                }
            }
        }
    }
}
