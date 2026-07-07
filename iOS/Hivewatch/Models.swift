import Foundation

struct Sighting: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var date: Date = Date()
    var location: String
    var speciesGuess: String
    var nestSize: String
}
