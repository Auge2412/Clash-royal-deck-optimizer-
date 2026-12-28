import Foundation

enum PlayStyle: String, CaseIterable, Identifiable {
    case defensive
    case balanced
    case aggressive

    var id: String { rawValue }

    var title: String {
        switch self {
        case .defensive: return "Defensiv"
        case .balanced: return "Ausgewogen"
        case .aggressive: return "Aggressiv"
        }
    }
}
