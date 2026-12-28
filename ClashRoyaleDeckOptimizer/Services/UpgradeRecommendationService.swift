import Foundation

struct UpgradeRecommendation: Identifiable {
    let id: String
    let cardName: String
    let currentLevel: Int
    let priority: Int
    let reason: String
}

struct UpgradeRecommendationService {
    func recommendations(cards: [GameCard], frequentlyUsedCardIDs: Set<String> = []) -> [UpgradeRecommendation] {
        cards
            .filter(\.isUnlocked)
            .map { card in
                let usageBonus = frequentlyUsedCardIDs.contains(card.id) ? 25 : 0
                let levelPriority = max(0, 16 - card.level) * 4
                let roleBonus = card.role == .winCondition ? 12 : (card.role == .spell ? 8 : 0)
                let priority = min(100, levelPriority + usageBonus + roleBonus)
                let reason = frequentlyUsedCardIDs.contains(card.id)
                    ? "Häufig genutzt und noch nicht auf Maximallevel."
                    : "Noch Level-Potenzial vorhanden."
                return UpgradeRecommendation(
                    id: card.id,
                    cardName: card.name,
                    currentLevel: card.level,
                    priority: priority,
                    reason: reason
                )
            }
            .filter { $0.priority > 0 }
            .sorted { $0.priority > $1.priority }
    }
}
