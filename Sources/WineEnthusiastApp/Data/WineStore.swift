import Combine
import Foundation

@MainActor
public final class WineStore: ObservableObject {
    @Published public private(set) var wines: [Wine]

    private let persistenceController: PersistenceController

    public init(
        wines: [Wine] = SampleData.sampleWines,
        persistenceController: PersistenceController = .shared
    ) {
        self.wines = wines.sorted(by: { $0.name < $1.name })
        self.persistenceController = persistenceController
        Task {
            await loadPersistedWines()
        }
    }

    public func addWine(_ wine: Wine) {
        wines.append(wine)
        persistWines()
    }

    public func updateWine(_ wine: Wine) {
        guard let index = wines.firstIndex(where: { $0.id == wine.id }) else { return }
        wines[index] = wine
        persistWines()
    }

    public func deleteWines(at offsets: IndexSet) {
        wines.remove(atOffsets: offsets)
        persistWines()
    }

    public func deleteWines(_ winesToDelete: [Wine]) {
        let ids = Set(winesToDelete.map(\.id))
        wines.removeAll { ids.contains($0.id) }
        persistWines()
    }

    public func adjustQuantity(for wine: Wine, delta: Int) {
        guard let index = wines.firstIndex(of: wine) else { return }
        wines[index].quantity = max(0, wines[index].quantity + delta)
        persistWines()
    }

    public func addTastingNote(_ note: TastingNote, to wine: Wine) {
        guard let index = wines.firstIndex(of: wine) else { return }
        wines[index].tastingNotes.insert(note, at: 0)
        persistWines()
    }

    public func deleteTastingNotes(at offsets: IndexSet, from wine: Wine) {
        guard let index = wines.firstIndex(of: wine) else { return }
        wines[index].tastingNotes.remove(atOffsets: offsets)
        persistWines()
    }

    public func winesFiltered(
        searchText: String,
        tags: Set<String>
    ) -> [Wine] {
        wines.filter { wine in
            let matchesSearch: Bool
            if searchText.isEmpty {
                matchesSearch = true
            } else {
                let haystack = "\(wine.name) \(wine.producer) \(wine.varietal) \(wine.region)".lowercased()
                matchesSearch = haystack.contains(searchText.lowercased())
            }

            let matchesTags = tags.isEmpty || !tags.isDisjoint(with: Set(wine.tags))
            return matchesSearch && matchesTags
        }
        .sorted(by: { lhs, rhs in
            if lhs.isReadyToDrink != rhs.isReadyToDrink {
                return lhs.isReadyToDrink && !rhs.isReadyToDrink
            }
            return lhs.name < rhs.name
        })
    }

    private func persistWines() {
        do {
            try persistenceController.save(wines)
        } catch {
            print("Failed to persist wines: \(error.localizedDescription)")
        }
    }

    private func loadPersistedWines() async {
        do {
            let persisted: [Wine] = try persistenceController.load([Wine].self)
            await MainActor.run {
                self.wines = persisted
            }
        } catch {
            // It's acceptable if no persisted file exists yet
        }
    }
}
