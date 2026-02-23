import SwiftUI
import SwiftData

struct ChatView: View {
    @Environment(AuthService.self) private var authService
    @Environment(\.modelContext) private var modelContext

    let thinker: Thinker

    @State private var viewModel: ChatViewModel?
    @State private var inputText = ""
    @FocusState private var isInputFocused: Bool

    var body: some View {
        Group {
            if let viewModel {
                chatContent(viewModel: viewModel)
            } else {
                ProgressView()
            }
        }
        .navigationTitle(thinker.name)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            let vm = ChatViewModel(
                thinker: thinker,
                authService: authService,
                modelContext: modelContext
            )
            viewModel = vm
            await vm.load()
        }
    }

    // MARK: - Main Content

    @ViewBuilder
    private func chatContent(viewModel: ChatViewModel) -> some View {
        VStack(spacing: 0) {
            remainingBar(viewModel: viewModel)

            if viewModel.remainingMessages == 0 && viewModel.messages.count <= 1 {
                rateLimitWall
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.messages) { message in
                                MessageBubble(message: message)
                                    .id(message.persistentModelID)
                            }

                            if viewModel.isLoading && viewModel.streamingText.isEmpty {
                                TypingIndicator()
                                    .id("typing")
                            } else if !viewModel.streamingText.isEmpty {
                                StreamingBubble(text: viewModel.streamingText)
                                    .id("streaming")
                            }
                        }
                        .padding()
                    }
                    .onChange(of: viewModel.messages.count) {
                        withAnimation {
                            proxy.scrollTo(viewModel.messages.last?.persistentModelID)
                        }
                    }
                    .onChange(of: viewModel.streamingText) {
                        withAnimation { proxy.scrollTo("streaming") }
                    }
                    .onChange(of: viewModel.isLoading) {
                        if viewModel.isLoading {
                            withAnimation { proxy.scrollTo("typing") }
                        }
                    }
                }

                if let error = viewModel.errorMessage {
                    errorBanner(message: error)
                }

                inputBar(viewModel: viewModel)
            }
        }
    }

    // MARK: - Remaining Bar

    private func remainingBar(viewModel: ChatViewModel) -> some View {
        HStack {
            Image(systemName: "bubble.left.and.bubble.right")
                .font(.caption2)
            Text("\(viewModel.remainingMessages) messages remaining today")
                .font(.caption)
            Spacer()
        }
        .foregroundStyle(viewModel.remainingMessages <= 5 ? .orange : .secondary)
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    // MARK: - Rate Limit Wall

    private var rateLimitWall: some View {
        ContentUnavailableView {
            Label("Daily Limit Reached", systemImage: "clock.badge.xmark")
        } description: {
            Text("You've used all 20 messages for today.\nCome back tomorrow to continue the conversation.")
        }
    }

    // MARK: - Error Banner

    private func errorBanner(message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text(message)
                .font(.caption)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .glassEffect(.regular.tint(.orange), in: .rect(cornerRadius: 12))
        .padding(.horizontal)
        .padding(.bottom, 4)
    }

    // MARK: - Input Bar

    private func inputBar(viewModel: ChatViewModel) -> some View {
        HStack(spacing: 12) {
            TextField("Message \(thinker.name)...", text: $inputText, axis: .vertical)
                .lineLimit(1...5)
                .focused($isInputFocused)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .glassEffect(in: .rect(cornerRadius: 20))

            Button {
                let text = inputText
                inputText = ""
                Task { await viewModel.send(text) }
            } label: {
                Image(systemName: viewModel.isLoading ? "stop.circle.fill" : "arrow.up.circle.fill")
                    .font(.title2)
                    .contentTransition(.symbolEffect(.replace))
            }
            .disabled(inputText.trimmingCharacters(in: .whitespaces).isEmpty || viewModel.isLoading)
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
    }
}

// MARK: - Message Bubble

private struct MessageBubble: View {
    let message: ChatMessage

    var isUser: Bool { message.role == .user }

    var body: some View {
        HStack {
            if isUser { Spacer(minLength: 60) }

            Group {
                if isUser {
                    Text(message.content)
                        .font(.body)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Color.accentColor, in: .rect(cornerRadius: 18))
                } else {
                    Text(message.content)
                        .font(.body)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .glassEffect(in: .rect(cornerRadius: 18))
                }
            }
            .frame(maxWidth: .infinity, alignment: isUser ? .trailing : .leading)

            if !isUser { Spacer(minLength: 60) }
        }
    }
}

// MARK: - Streaming Bubble

private struct StreamingBubble: View {
    let text: String

    var body: some View {
        HStack {
            Text(text)
                .font(.body)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .glassEffect(in: .rect(cornerRadius: 18))
                .frame(maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 60)
        }
    }
}

// MARK: - Typing Indicator

private struct TypingIndicator: View {
    @State private var phase = 0

    var body: some View {
        HStack {
            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(.secondary)
                        .frame(width: 8, height: 8)
                        .scaleEffect(phase == i ? 1.3 : 0.8)
                        .animation(
                            .easeInOut(duration: 0.4)
                            .repeatForever()
                            .delay(Double(i) * 0.15),
                            value: phase
                        )
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .glassEffect(in: .rect(cornerRadius: 18))

            Spacer(minLength: 60)
        }
        .onAppear { phase = 2 }
    }
}
