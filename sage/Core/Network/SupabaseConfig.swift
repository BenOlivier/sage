import Foundation

enum SupabaseConfig {
    // TODO: Replace with your Supabase project values
    static let url = URL(string: "https://YOUR_PROJECT.supabase.co")!
    static let anonKey = "YOUR_ANON_KEY"

    static var authURL: URL { url.appendingPathComponent("auth/v1") }
    static var functionsURL: URL { url.appendingPathComponent("functions/v1") }

    static func authHeaders(accessToken: String? = nil) -> [String: String] {
        var headers = [
            "apikey": anonKey,
            "Content-Type": "application/json",
        ]
        if let token = accessToken {
            headers["Authorization"] = "Bearer \(token)"
        }
        return headers
    }
}
