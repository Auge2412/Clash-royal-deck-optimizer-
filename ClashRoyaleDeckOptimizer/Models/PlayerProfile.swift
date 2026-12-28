import Foundation

struct PlayerProfile: Codable, Equatable {
    var playerTag: String
    var displayName: String?
    var trophies: Int?
    var cardLevels: [String: Int]

    init(playerTag: String, displayName: String? = nil, trophies: Int? = nil, cardLevels: [String: Int] = [:]) {
        self.playerTag = PlayerTag.normalize(playerTag)
        self.displayName = displayName
        self.trophies = trophies
        self.cardLevels = cardLevels
    }
}
