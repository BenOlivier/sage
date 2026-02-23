import Foundation

struct Thinker: Codable, Identifiable, Hashable {
    static func == (lhs: Thinker, rhs: Thinker) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    let id: String
    let name: String
    let category: Category
    let years: String
    let descriptor: String
    let bio: String
    let coreIdeas: [CoreIdea]
    let quotes: [Quote]
    let systemPrompt: SystemPrompt
}

struct CoreIdea: Codable, Identifiable {
    var id: String { title }
    let title: String
    let body: String
}

struct Quote: Codable, Identifiable {
    var id: String { text }
    let text: String
    let source: String
}

struct SystemPrompt: Codable {
    let identity: String
    let worldview: String
    let voiceStyle: String
    let knowledgeBoundary: String
    let openingMessage: String
}
