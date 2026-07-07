import Foundation
import Combine

@MainActor
final class Store: ObservableObject {
    static let freeLimit = 10

    @Published var items: [Sighting] = []
    @Published var isPro: Bool = false

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("hivewatch_items.json")
        load()
    }

    var canAddMore: Bool {
        isPro || items.count < Store.freeLimit
    }

    func add(_ item: Sighting) {
        items.insert(item, at: 0)
        save()
    }

    func update(_ item: Sighting) {
        if let idx = items.firstIndex(where: { $0.id == item.id }) {
            items[idx] = item
            save()
        }
    }

    func delete(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
        save()
    }

    func delete(_ item: Sighting) {
        items.removeAll { $0.id == item.id }
        save()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode([Sighting].self, from: data) else {
            items = Store.seedData()
            save()
            return
        }
        items = decoded
    }

    func save() {
        guard let data = try? JSONEncoder().encode(items) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    static func seedData() -> [Sighting] {
        [
        Sighting(date: Date().addingTimeInterval(-86400), location: "Eave, back porch", speciesGuess: "Paper wasp", nestSize: "6 in"),
        Sighting(date: Date().addingTimeInterval(-172800), location: "Old oak stump", speciesGuess: "Bumble bee", nestSize: "3 in"),
        Sighting(date: Date().addingTimeInterval(-259200), location: "Shed corner", speciesGuess: "Yellowjacket", nestSize: "8 in")
        ]
    }
}
