import Foundation

struct DeckEvaluation {
    let score: Int
    let averageElixir: Double
    let roleCoverage: Int
    let notes: [String]
}

struct DeckScoringService {
    func evaluate(_ cards: [GameCard]) -> DeckEvaluation? {
        guard cards.count == 8 else { return nil }

        let average = Double(cards.reduce(0) { $0 + $1.elixirCost }) / 8.0
        let roles = Set(cards.map(\.role))
        let levelPoints = cards.reduce(0) { $0 + $1.level }
        let elixirPenalty = Int(abs(average - 3.8) * 5)
        let score = max(0, min(100, levelPoints * 2 + roles.count * 5 - elixirPenalty))

        var notes: [String] = []
        if !cards.contains(where: { $0.role == .winCondition }) {
            notes.append("Es fehlt eine klare Win Condition.")
        }
        if !cards.contains(where: { $0.role == .spell }) {
            notes.append("Mindestens ein Zauber fehlt.")
        }
        if average > 4.5 {
            notes.append("Das Deck ist relativ teuer und könnte langsam rotieren.")
        }
        if notes.isEmpty {
            notes.append("Grundlegende Rollenabdeckung vorhanden. Synergien müssen separat geprüft werden.")
        }

        return DeckEvaluation(score: score, averageElixir: average, roleCoverage: roles.count, notes: notes)
    }
}
