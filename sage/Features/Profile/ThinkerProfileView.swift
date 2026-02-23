import SwiftUI

struct ThinkerProfileView: View {
    let thinker: Thinker

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                headerSection
                bioSection
                coreIdeasSection
                quotesSection
                chatButton
            }
            .padding()
        }
        .navigationTitle(thinker.name)
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 12) {
            PortraitView(thinker: thinker, size: .profile)
                .frame(width: 120, height: 120)
                .clipShape(Circle())

            VStack(spacing: 4) {
                Text(thinker.name)
                    .font(.title.weight(.bold))
                Text(thinker.descriptor)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(thinker.years)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Bio

    private var bioSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Biography")
                .font(.title3.weight(.semibold))

            Text(thinker.bio)
                .font(.body)
                .lineSpacing(4)
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassEffect(in: .rect(cornerRadius: 16))
        }
    }

    // MARK: - Core Ideas

    private var coreIdeasSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Core Ideas")
                .font(.title3.weight(.semibold))

            ForEach(thinker.coreIdeas) { idea in
                VStack(alignment: .leading, spacing: 6) {
                    Text(idea.title)
                        .font(.headline)
                    Text(idea.body)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .lineSpacing(3)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassEffect(in: .rect(cornerRadius: 16))
            }
        }
    }

    // MARK: - Quotes

    private var quotesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quotes")
                .font(.title3.weight(.semibold))

            ForEach(thinker.quotes) { quote in
                VStack(alignment: .leading, spacing: 8) {
                    Text("\u{201C}\(quote.text)\u{201D}")
                        .font(.body.italic())
                        .lineSpacing(3)
                    Text("— \(quote.source)")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassEffect(in: .rect(cornerRadius: 16))
            }
        }
    }

    // MARK: - Chat Button

    private var chatButton: some View {
        NavigationLink(value: ChatDestination(thinker: thinker)) {
            Label("Chat with \(thinker.name)", systemImage: "bubble.left.and.bubble.right")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
        }
        .buttonStyle(.glassProminent)
        .padding(.top, 8)
    }
}
