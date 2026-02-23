import Foundation

struct ChatService {
    private let accessToken: String?

    init(accessToken: String?) {
        self.accessToken = accessToken
    }

    // MARK: - Send Message (Streaming)

    func sendMessage(
        thinker: Thinker,
        message: String,
        history: [MessagePayload]
    ) -> AsyncThrowingStream<String, Error> {
        AsyncThrowingStream { continuation in
            Task {
                do {
                    let url = SupabaseConfig.functionsURL.appendingPathComponent("chat")
                    var request = URLRequest(url: url)
                    request.httpMethod = "POST"
                    request.allHTTPHeaderFields = SupabaseConfig.authHeaders(accessToken: accessToken)

                    let body: [String: Any] = [
                        "thinkerId": thinker.id,
                        "message": message,
                        "conversationHistory": history.map {
                            ["role": $0.role, "content": $0.content]
                        },
                        "systemPrompt": [
                            "identity": thinker.systemPrompt.identity,
                            "worldview": thinker.systemPrompt.worldview,
                            "voiceStyle": thinker.systemPrompt.voiceStyle,
                            "knowledgeBoundary": thinker.systemPrompt.knowledgeBoundary,
                        ],
                    ]

                    request.httpBody = try JSONSerialization.data(withJSONObject: body)

                    let (bytes, response) = try await URLSession.shared.bytes(for: request)

                    guard let http = response as? HTTPURLResponse else {
                        throw ChatError.networkError
                    }

                    if http.statusCode == 429 {
                        throw ChatError.rateLimitReached
                    }

                    guard (200...299).contains(http.statusCode) else {
                        throw ChatError.serverError("Status \(http.statusCode)")
                    }

                    // Parse Anthropic SSE stream
                    for try await line in bytes.lines {
                        guard line.hasPrefix("data: ") else { continue }
                        let jsonString = String(line.dropFirst(6))
                        guard jsonString != "[DONE]" else { break }

                        if let data = jsonString.data(using: .utf8),
                           let event = try? JSONDecoder().decode(SSEEvent.self, from: data),
                           let text = event.delta?.text,
                           !text.isEmpty
                        {
                            continuation.yield(text)
                        }
                    }

                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }

    // MARK: - Fetch Remaining Messages

    func fetchRemainingMessages() async -> Int {
        guard let accessToken else { return 0 }

        let url = SupabaseConfig.functionsURL.appendingPathComponent("usage")
        var request = URLRequest(url: url)
        request.allHTTPHeaderFields = SupabaseConfig.authHeaders(accessToken: accessToken)

        guard let (data, _) = try? await URLSession.shared.data(for: request),
              let response = try? JSONDecoder().decode(UsageResponse.self, from: data)
        else { return 0 }

        return response.remaining
    }
}

// MARK: - Payload Types

struct MessagePayload {
    let role: String
    let content: String
}

// MARK: - SSE Decoding

private struct SSEEvent: Decodable {
    let type: String?
    let delta: SSEDelta?
}

private struct SSEDelta: Decodable {
    let type: String?
    let text: String?
}

private struct UsageResponse: Decodable {
    let remaining: Int
}

// MARK: - Errors

enum ChatError: LocalizedError {
    case networkError
    case rateLimitReached
    case serverError(String)

    var errorDescription: String? {
        switch self {
        case .networkError: "Network error. Please try again."
        case .rateLimitReached: "You've reached your 20 messages for today. Come back tomorrow."
        case .serverError(let msg): msg
        }
    }
}
