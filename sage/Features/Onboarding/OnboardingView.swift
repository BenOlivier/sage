import SwiftUI

struct OnboardingView: View {
    @Environment(AppState.self) private var appState
    @State private var currentPage = 0

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                OnboardingPage(
                    systemImage: "brain.head.profile",
                    title: "Meet History's Greatest Minds",
                    description: "Browse thinkers across philosophy, science, literature, psychology, and business — from Marcus Aurelius to Ada Lovelace."
                )
                .tag(0)

                OnboardingPage(
                    systemImage: "text.quote",
                    title: "Explore Their Ideas",
                    description: "Read biographies, discover core ideas, and explore famous quotes from each thinker."
                )
                .tag(1)

                OnboardingPage(
                    systemImage: "bubble.left.and.bubble.right",
                    title: "Have a Conversation",
                    description: "Chat with any thinker and receive responses in their authentic voice, worldview, and style — powered by AI."
                )
                .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))

            VStack(spacing: 16) {
                if currentPage < 2 {
                    Button("Continue") {
                        withAnimation {
                            currentPage += 1
                        }
                    }
                    .buttonStyle(.glassProminent)
                } else {
                    Button("Get Started") {
                        appState.hasCompletedOnboarding = true
                    }
                    .buttonStyle(.glassProminent)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }
}

// MARK: - Onboarding Page

private struct OnboardingPage: View {
    let systemImage: String
    let title: String
    let description: String

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: systemImage)
                .font(.system(size: 64))
                .foregroundStyle(.tint)

            Text(title)
                .font(.title.bold())
                .multilineTextAlignment(.center)

            Text(description)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Spacer()
            Spacer()
        }
    }
}
