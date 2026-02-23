import Foundation
import Observation

@Observable
final class ThinkerService {
    private(set) var thinkers: [Thinker] = []

    func loadThinkers() {
        guard let urls = Bundle.main.urls(forResourcesWithExtension: "json", subdirectory: nil) else {
            return
        }

        let decoder = JSONDecoder()
        thinkers = urls.compactMap { url in
            guard let data = try? Data(contentsOf: url) else { return nil }
            return try? decoder.decode(Thinker.self, from: data)
        }
        .sorted { $0.name < $1.name }
    }

    func thinker(withId id: String) -> Thinker? {
        thinkers.first { $0.id == id }
    }

    func thinkers(in category: Category) -> [Thinker] {
        thinkers.filter { $0.category == category }
    }

    func search(_ query: String) -> [Thinker] {
        guard !query.isEmpty else { return thinkers }
        let lowered = query.lowercased()
        return thinkers.filter {
            $0.name.lowercased().contains(lowered) ||
            $0.descriptor.lowercased().contains(lowered) ||
            $0.category.displayName.lowercased().contains(lowered)
        }
    }
}
