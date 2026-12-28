import Foundation

protocol PlayerAPIService {
    func loadPlayer(tag: String) async throws -> PlayerProfile
}

enum PlayerAPIError: LocalizedError {
    case invalidTag
    case invalidServerURL
    case httpStatus(Int)
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .invalidTag:
            return "Der Spieler-Tag ist ungültig."
        case .invalidServerURL:
            return "Die Serveradresse ist nicht korrekt eingerichtet."
        case .httpStatus(let code):
            return "Der Server hat einen Fehler gemeldet (HTTP \(code))."
        case .decodingFailed:
            return "Die Serverantwort konnte nicht gelesen werden."
        }
    }
}

/// Calls our own backend. The Supercell API key must stay on that server,
/// never inside the public iOS app.
struct HTTPPlayerAPIService: PlayerAPIService {
    let baseURL: URL
    private let session: URLSession

    init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
    }

    func loadPlayer(tag: String) async throws -> PlayerProfile {
        let normalizedTag = PlayerTag.normalize(tag)
        guard PlayerTag.isValid(normalizedTag) else {
            throw PlayerAPIError.invalidTag
        }

        let encodedTag = normalizedTag.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? normalizedTag
        let url = baseURL
            .appendingPathComponent("api")
            .appendingPathComponent("players")
            .appendingPathComponent(encodedTag)

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw PlayerAPIError.httpStatus(-1)
        }
        guard (200...299).contains(http.statusCode) else {
            throw PlayerAPIError.httpStatus(http.statusCode)
        }

        do {
            return try JSONDecoder().decode(PlayerProfile.self, from: data)
        } catch {
            throw PlayerAPIError.decodingFailed
        }
    }
}
