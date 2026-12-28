import Foundation
import SwiftUI

enum CardRole: String, Codable, CaseIterable {
    case winCondition, spell, building, tank, support, airDefense, cycle

    var symbol: String {
        switch self {
        case .winCondition: return "target"
        case .spell: return "sparkles"
        case .building: return "building.2.fill"
        case .tank: return "shield.lefthalf.filled"
        case .support: return "person.3.fill"
        case .airDefense: return "wind"
        case .cycle: return "hare.fill"
        }
    }

    var color: Color {
        switch self {
        case .winCondition: return Color(red: 0.72, green: 0.24, blue: 0.18)
        case .spell: return Color(red: 0.43, green: 0.27, blue: 0.72)
        case .building: return Color(red: 0.28, green: 0.48, blue: 0.38)
        case .tank: return Color(red: 0.18, green: 0.40, blue: 0.70)
        case .support: return Color(red: 0.72, green: 0.42, blue: 0.16)
        case .airDefense: return Color(red: 0.15, green: 0.50, blue: 0.62)
        case .cycle: return Color(red: 0.55, green: 0.31, blue: 0.60)
        }
    }

    static func classify(name: String) -> CardRole {
        let n = name.lowercased()
        if ["rocket","fireball","arrows","zap","log","poison","lightning","freeze","earthquake","snowball","barbarian barrel","void","rage","tornado","mirror"].contains(where: n.contains) { return .spell }
        if ["cannon","tesla","inferno tower","bomb tower","mortar","x-bow","goblin cage","tombstone","furnace"].contains(where: n.contains) { return .building }
        if ["giant","golem","pekka","mega knight","lava hound","electro giant","royal giant","skeleton giant","elixir golem"].contains(where: n.contains) { return .tank }
        if ["balloon","hog rider","royal hogs","ram rider","battle ram","goblin barrel","graveyard","miner","wall breakers","three musketeers"].contains(where: n.contains) { return .winCondition }
        if ["archer","musketeer","wizard","witch","hunter","executioner","phoenix","baby dragon","inferno dragon","mega minion","minions","bats","flying machine","electro dragon"].contains(where: n.contains) { return .airDefense }
        if ["skeletons","ice spirit","electro spirit","fire spirit","heal spirit","goblins","spear goblins"].contains(where: n.contains) { return .cycle }
        return .support
    }
}

struct GameCard: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let elixirCost: Int
    let role: CardRole
    var level: Int
    var isUnlocked: Bool
}
