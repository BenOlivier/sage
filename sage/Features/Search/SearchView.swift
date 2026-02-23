import SwiftUI

struct SearchView: View {
    @Environment(ThinkerService.self) private var thinkerService
    @State private var searchText = ""

    private var results: [Thinker] {
        thinkerService.search(searchText)
    }

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ScrollView {
            if results.isEmpty {
                ContentUnavailableView.search(text: searchText)
                    .padding(.top, 60)
            } else {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(results) { thinker in
                        NavigationLink(value: thinker) {
                            ThinkerCardView(thinker: thinker)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Search")
        .searchable(text: $searchText, prompt: "Thinkers, categories...")
    }
}
