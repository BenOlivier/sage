import Foundation
import AuthenticationServices
import Observation

@Observable
final class AuthService {
    private(set) var accessToken: String?
    private(set) var refreshToken: String?
    private(set) var userId: String?
    var isAuthenticated: Bool { accessToken != nil }

    private enum Keys {
        static let accessToken = "sage_access_token"
        static let refreshToken = "sage_refresh_token"
        static let userId = "sage_user_id"
    }

    // MARK: - Session Restore

    func restoreSession() async {
        guard let storedRefresh = KeychainService.loadString(key: Keys.refreshToken) else {
            return
        }

        do {
            try await refreshSession(refreshToken: storedRefresh)
        } catch {
            clearSession()
        }
    }

    // MARK: - Sign in with Apple

    func signInWithApple(credential: ASAuthorizationAppleIDCredential) async throws {
        guard let identityToken = credential.identityToken,
              let tokenString = String(data: identityToken, encoding: .utf8) else {
            throw AuthError.missingToken
        }

        let body: [String: Any] = [
            "provider": "apple",
            "id_token": tokenString,
        ]

        let session = try await postAuth(
            path: "token",
            query: "grant_type=id_token",
            body: body
        )

        saveSession(session)
    }

    // MARK: - Email Sign Up

    func signUp(email: String, password: String) async throws {
        let body: [String: String] = [
            "email": email,
            "password": password,
        ]

        let session = try await postAuth(path: "signup", body: body)
        saveSession(session)
    }

    // MARK: - Email Sign In

    func signIn(email: String, password: String) async throws {
        let body: [String: String] = [
            "email": email,
            "password": password,
        ]

        let session = try await postAuth(
            path: "token",
            query: "grant_type=password",
            body: body
        )

        saveSession(session)
    }

    // MARK: - Sign Out

    func signOut() async {
        if let token = accessToken {
            var request = URLRequest(
                url: SupabaseConfig.authURL.appendingPathComponent("logout")
            )
            request.httpMethod = "POST"
            request.allHTTPHeaderFields = SupabaseConfig.authHeaders(accessToken: token)

            _ = try? await URLSession.shared.data(for: request)
        }

        clearSession()
    }

    // MARK: - Private Helpers

    private func refreshSession(refreshToken: String) async throws {
        let body = ["refresh_token": refreshToken]
        let session = try await postAuth(
            path: "token",
            query: "grant_type=refresh_token",
            body: body
        )
        saveSession(session)
    }

    private func postAuth(path: String, query: String? = nil, body: Any) async throws -> AuthSession {
        var urlComponents = URLComponents(
            url: SupabaseConfig.authURL.appendingPathComponent(path),
            resolvingAgainstBaseURL: false
        )!
        if let query {
            urlComponents.query = query
        }

        var request = URLRequest(url: urlComponents.url!)
        request.httpMethod = "POST"
        request.allHTTPHeaderFields = SupabaseConfig.authHeaders()
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AuthError.networkError
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            let message = (try? JSONDecoder().decode(ErrorResponse.self, from: data))?.errorDescription
                ?? "Status \(httpResponse.statusCode)"
            throw AuthError.serverError(message)
        }

        return try JSONDecoder().decode(AuthSession.self, from: data)
    }

    private func saveSession(_ session: AuthSession) {
        accessToken = session.accessToken
        refreshToken = session.refreshToken
        userId = session.user?.id

        KeychainService.saveString(key: Keys.accessToken, value: session.accessToken)
        if let refresh = session.refreshToken {
            KeychainService.saveString(key: Keys.refreshToken, value: refresh)
        }
        if let id = session.user?.id {
            KeychainService.saveString(key: Keys.userId, value: id)
        }
    }

    private func clearSession() {
        accessToken = nil
        refreshToken = nil
        userId = nil

        KeychainService.delete(key: Keys.accessToken)
        KeychainService.delete(key: Keys.refreshToken)
        KeychainService.delete(key: Keys.userId)
    }
}

// MARK: - Response Models

struct AuthSession: Codable {
    let accessToken: String
    let refreshToken: String?
    let user: AuthUser?

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case user
    }
}

struct AuthUser: Codable {
    let id: String
    let email: String?
}

private struct ErrorResponse: Codable {
    let errorDescription: String?

    enum CodingKeys: String, CodingKey {
        case errorDescription = "error_description"
    }
}

// MARK: - Errors

enum AuthError: LocalizedError {
    case missingToken
    case networkError
    case serverError(String)

    var errorDescription: String? {
        switch self {
        case .missingToken: "Missing authentication token"
        case .networkError: "Network error"
        case .serverError(let message): message
        }
    }
}
