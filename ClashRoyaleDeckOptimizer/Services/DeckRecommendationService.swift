import Foundation

struct DeckRecommendation {
    let cards: [GameCard]
    let score: Int
    let averageElixir: Double
    let explanation: [String]
}

struct DeckRecommendationService {
    func recommend(from availableCards: [GameCard], playStyle: PlayStyle) -> DeckRecommendation? {
        let unlocked = availableCards.filter(\.isUnlocked)
        guard unlocked.count >= 8 else { return nil }

        let roleOrder: [CardRole]
        switch playStyle {
        case .defensive:
            roleOrder = [.winCondition, .building, .spell, .airDefense, .support, .tank, .cycle]
        case .balanced:
            roleOrder = [.winCondition, .spell, .support, .airDefense, .building, .cycle, .tank]
        case .aggressive:
            roleOrder = [.winCondition, .cycle, .support, .spell, .airDefense, .tank, .building]
        }

        var chosen: [GameCard] = []
        for role in roleOrder {
            if let best = unlocked
                .filter({ $0.role == role && !chosen.contains($0) })
                .max(by: { cardValue($0, style: playStyle) < cardValue($1, style: playStyle) }) {
                chosen.append(best)
            }
        }

        let remaining = unlocked
            .filter { !chosen.contains($0) }
            .sorted { cardValue($0, style: playStyle) > cardValue($1, style: playStyle) }

        for card in remaining where chosen.count < 8 {
            chosen.append(card)
        }

        guard chosen.count == 8 else { return nil }
        let average = Double(chosen.reduce(0) { $0 + $1.elixirCost }) / 8.0
        let roleCoverage = Set(chosen.map(\.role)).count
        let levelPoints = chosen.reduce(0) { $0 + $1.level }
        let pacePenalty = Int(abs(average - targetElixir(for: playStyle)) * 6)
        let score = max(0, min(100, levelPoints * 2 + roleCoverage * 5 - pacePenalty))

        var notes = ["Bewertet nach deinen Kartenleveln, Rollenabdeckung und gewähltem Spielstil."]
        if !chosen.contains(where: { $0.role == .winCondition }) {
            notes.append("Keine eindeutig erkannte Win Condition – Deckrollen im Kartendatensatz prüfen.")
        }
        if average > 4.6 {
            notes.append("Hohe durchschnittliche Elixierkosten: auf sichere Verteidigung und Elixiermanagement achten.")
        }
        return DeckRecommendation(cards: chosen, score: score, averageElixir: average, explanation: notes)
    }

    private func cardValue(_ card: GameCard, style: PlayStyle) -> Double {
        let level = Double(card.level) * 2.0
        let cost = Double(card.elixirCost)
        let costPreference: Double
        switch style {
        case .defensive: costPreference = cost <= 4 ? 2 : -1.5
        case .balanced: costPreference = -abs(cost - 3.5)
        case .aggressive: costPreference = cost <= 3 ? 3 : -cost * 0.4
        }
        return level + costPreference
    }

    private func targetElixir(for style: PlayStyle) -> Double {
        switch style {
        case .defensive: return 3.8
        case .balanced: return 3.5
        case .aggressive: return 3.2
        }
    }
}
