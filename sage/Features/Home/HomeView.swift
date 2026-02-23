import SwiftUI

struct HomeView: View {
    @Environment(ThinkerService.self) private var thinkerService

    private var featuredThinker: Thinker? {
        thinkerService.thinkers.first
    }

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if thinkerService.thinkers.isEmpty {
                    loadingSection
                } else {
                    featuredSection
                }
                categoriesSection
            }
            .padding()
        }
        .navigationTitle("Sage")
    }

    private var loadingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Featured Thinker")
                .font(.title3.weight(.semibold))

            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.secondarySystemBackground))
                .frame(height: 260)
                .glassEffect(in: .rect(cornerRadius: 20))
        }
    }

    @ViewBuilder
    private var featuredSection: some View {
        if let thinker = featuredThinker {
            VStack(alignment: .leading, spacing: 12) {
                Text("Featured Thinker")
                    .font(.title3.weight(.semibold))

                NavigationLink(value: thinker) {
                    FeaturedThinkerCard(thinker: thinker)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Categories")
                .font(.title3.weight(.semibold))

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(Category.allCases) { category in
                    NavigationLink(value: category) {
                        CategoryCard(category: category)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

// MARK: - Featured Thinker Card

private struct FeaturedThinkerCard: View {
    let thinker: Thinker

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            PortraitView(thinker: thinker, size: .card)
                .frame(height: 260)
                .clipped()

            VStack(alignment: .leading, spacing: 4) {
                Text(thinker.name)
                    .font(.title2.weight(.bold))
                Text(thinker.descriptor)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial)
        }
        .glassEffect(in: .rect(cornerRadius: 20))
    }
}

// MARK: - Category Card

private struct CategoryCard: View {
    let category: Category

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: category.systemImage)
                .font(.title2)
            Text(category.displayName)
                .font(.subheadline.weight(.medium))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 100)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 16))
    }
}
