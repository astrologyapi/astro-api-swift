import Foundation

/// Tarot card readings — 2 endpoints.
///
/// Access via ``AstrologyAPI/tarot``.
public final class TarotNamespace: Sendable {
    private let http: HTTPClient

    init(http: HTTPClient) { self.http = http }

    /// Daily tarot predictions.
    public func getPredictions(
        love: Int = 12,
        career: Int = 23,
        finance: Int = 45
    ) async throws -> [String: Any] {
        try await http.post(
            endpoint: "tarot_predictions",
            body: TarotPredictionRequest(love: love, career: career, finance: finance)
        )
    }

    /// Yes/No tarot oracle answer.
    public func getYesNo(tarotID: Int = 5) async throws -> [String: Any] {
        try await http.post(
            endpoint: "yes_no_tarot",
            body: TarotYesNoRequest(tarotID: tarotID)
        )
    }
}

private struct EmptyBody: Encodable {}

private struct TarotPredictionRequest: Encodable {
    let love: Int
    let career: Int
    let finance: Int
}

private struct TarotYesNoRequest: Encodable {
    let tarotID: Int

    enum CodingKeys: String, CodingKey {
        case tarotID = "tarot_id"
    }
}
