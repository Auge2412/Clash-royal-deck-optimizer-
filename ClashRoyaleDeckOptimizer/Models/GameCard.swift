import Foundation

enum CardRole: String, Codable, CaseIterable {
    case winCondition
    case spell
    case building
    case tank
    case support
    case airDefense
    case cycle
}

struct GameCard: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let elixirCost: Int
    let role: CardRole
    var level: Int
    var isUnlocked: Bool
}
