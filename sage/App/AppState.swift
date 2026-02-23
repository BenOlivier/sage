import SwiftUI
import Observation

@Observable
final class AppState {
    var isAuthenticated = false
    var hasCompletedOnboarding: Bool {
        get { UserDefaults.standard.bool(forKey: "hasCompletedOnboarding") }
        set { UserDefaults.standard.set(newValue, forKey: "hasCompletedOnboarding") }
    }
    var remainingMessages: Int = 20
}
