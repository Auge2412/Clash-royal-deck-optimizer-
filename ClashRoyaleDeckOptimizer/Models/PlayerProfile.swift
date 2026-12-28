import Foundation

struct PlayerProfile: Codable, Equatable {
    var playerTag: String
    var displayName: String?
    var trophies: Int?
    var cardLevels: [String: Int]
    var cards: [APIPlayerCard]?

    var gameCards: [GameCard] {
        if let cards, !cards.isEmpty {
            return cards.map { item in
                GameCard(id: String(item.id), name: item.name, elixirCost: max(1, min(9, item.elixirCost ?? 3)), role: CardRole.classify(name: item.name), level: item.level, isUnlocked: true)
            }
        }
        return cardLevels.map { key, level in
            GameCard(id: key, name: "Karte " + key, elixirCost: 3, role: .support, level: level, isUnlocked: true)
        }.sorted { $0.name < $1.name }
    }

    init(playerTag: String, displayName: String? = nil, trophies: Int? = nil, cardLevels: [String: Int] = [:], cards: [APIPlayerCard]? = nil) {
        self.playerTag = PlayerTag.normalize(playerTag)
        self.displayName = displayName
        self.trophies = trophies
        self.cardLevels = cardLevels
        self.cards = cards
    }
}

struct APIPlayerCard: Codable, Equatable {
    let id: Int
    let name: String
    let level: Int
    let maxLevel: Int?
    let elixirCost: Int?
}
