import Foundation
import SwiftData

@Model
final class ChatMessage {
    var thinkerId: String
    var role: MessageRole
    var content: String
    var timestamp: Date

    init(thinkerId: String, role: MessageRole, content: String, timestamp: Date = .now) {
        self.thinkerId = thinkerId
        self.role = role
        self.content = content
        self.timestamp = timestamp
    }
}

enum MessageRole: String, Codable {
    case user
    case assistant
}
