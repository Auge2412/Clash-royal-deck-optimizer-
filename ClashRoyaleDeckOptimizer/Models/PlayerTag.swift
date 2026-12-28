import Foundation

enum PlayerTag {
    static func normalize(_ input: String) -> String {
        input.uppercased().filter { $0.isLetter || $0.isNumber }
    }

    static func isValid(_ input: String) -> Bool {
        let tag = normalize(input)
        return (3...15).contains(tag.count) &&
            tag.allSatisfy { "0289PYLQGRJCUV".contains($0) }
    }
}
