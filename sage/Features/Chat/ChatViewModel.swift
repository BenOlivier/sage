import Foundation
import SwiftData
import Observation

@Observable
final class ChatViewModel {
    private(set) var messages: [ChatMessage] = []
    private(set) var streamingText: String = ""
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var remainingMessages: Int = 20

    private let thinker: Thinker
    private let chatService: ChatService
    private let modelContext: ModelContext

    init(thinker: Thinker, authService: AuthService, modelContext: ModelContext) {
        self.thinker = thinker
        self.chatService = ChatService(accessToken: authService.accessToken)
        self.modelContext = modelContext
    }

    // MARK: - Load

    func load() async {
        loadMessages()
        insertOpeningMessageIfNeeded()
        remainingMessages = await chatService.fetchRemainingMessages()
    }

    private func loadMessages() {
        let id = thinker.id
        let descriptor = FetchDescriptor<ChatMessage>(
            predicate: #Predicate { $0.thinkerId == id },
            sortBy: [SortDescriptor(\.timestamp)]
        )
        messages = (try? modelContext.fetch(descriptor)) ?? []
    }

    private func insertOpeningMessageIfNeeded() {
        guard messages.isEmpty else { return }

        let opening = ChatMessage(
            thinkerId: thinker.id,
            role: .assistant,
            content: thinker.systemPrompt.openingMessage
        )
        modelContext.insert(opening)
        messages = [opening]
        try? modelContext.save()
    }

    // MARK: - Send

    func send(_ text: String) async {
        guard !text.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        guard remainingMessages > 0 else {
            errorMessage = ChatError.rateLimitReached.errorDescription
            return
        }

        errorMessage = nil
        isLoading = true

        // Insert and persist the user message immediately
        let userMessage = ChatMessage(thinkerId: thinker.id, role: .user, content: text)
        modelContext.insert(userMessage)
        messages.append(userMessage)
        try? modelContext.save()

        // Build history (excluding opening message role, only real turns)
        let history = messages.dropLast().compactMap { msg -> MessagePayload? in
            guard msg.role == .user || (msg.role == .assistant && msg.content != thinker.systemPrompt.openingMessage) else { return nil }
            return MessagePayload(role: msg.role.rawValue, content: msg.content)
        }

        streamingText = ""
        var fullResponse = ""

        do {
            for try await chunk in chatService.sendMessage(
                thinker: thinker,
                message: text,
                history: history
            ) {
                streamingText += chunk
                fullResponse += chunk
            }

            let assistantMessage = ChatMessage(
                thinkerId: thinker.id,
                role: .assistant,
                content: fullResponse
            )
            modelContext.insert(assistantMessage)
            messages.append(assistantMessage)
            try? modelContext.save()

            remainingMessages = max(0, remainingMessages - 1)
        } catch {
            errorMessage = error.localizedDescription
        }

        streamingText = ""
        isLoading = false
    }
}
