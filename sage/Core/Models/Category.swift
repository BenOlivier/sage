import Foundation

enum Category: String, Codable, CaseIterable, Identifiable {
    case philosophy
    case businessInvesting = "business-investing"
    case technologyScience = "technology-science"
    case literatureIdeas = "literature-ideas"
    case psychologyMind = "psychology-mind"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .philosophy: "Philosophy"
        case .businessInvesting: "Business & Investing"
        case .technologyScience: "Technology & Science"
        case .literatureIdeas: "Literature & Ideas"
        case .psychologyMind: "Psychology & Mind"
        }
    }

    var systemImage: String {
        switch self {
        case .philosophy: "books.vertical"
        case .businessInvesting: "chart.line.uptrend.xyaxis"
        case .technologyScience: "cpu"
        case .literatureIdeas: "text.book.closed"
        case .psychologyMind: "brain.head.profile"
        }
    }
}
