import SwiftUI

struct CategoryView: View {
    let category: Category
    @Environment(ThinkerService.self) private var thinkerService

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var categoryThinkers: [Thinker] {
        thinkerService.thinkers(in: category)
    }

    var body: some View {
        Group {
            if categoryThinkers.isEmpty {
                ContentUnavailableView(
                    "No Thinkers Yet",
                    systemImage: category.systemImage,
                    description: Text("Thinkers in \(category.displayName) are coming soon.")
                )
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(categoryThinkers) { thinker in
                            NavigationLink(value: thinker) {
                                ThinkerCardView(thinker: thinker)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationTitle(category.displayName)
    }
}
