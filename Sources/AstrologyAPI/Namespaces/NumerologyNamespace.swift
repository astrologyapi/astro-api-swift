import Foundation

/// Numerology — Vedic & Western combined — 17 endpoints.
///
/// Access via ``AstrologyAPI/numerology``.
public final class NumerologyNamespace: Sendable {
    private let http: HTTPClient

    init(http: HTTPClient) { self.http = http }

    // MARK: - Vedic Numerology

    /// Complete numerology table (driver number, conductor, etc.).
    public func getTable(_ data: NumeroData) async throws -> [String: Any] {
        try await http.post(endpoint: "numero_table", body: data)
    }

    /// Detailed numerology report.
    public func getReport(_ data: NumeroData) async throws -> [String: Any] {
        try await http.post(endpoint: "numero_report", body: data)
    }

    /// Favourable time periods based on numerology.
    public func getFavTime(_ data: NumeroData) async throws -> [String: Any] {
        try await http.post(endpoint: "numero_fav_time", body: data)
    }

    /// Vastu suitability of a place based on numerology.
    public func getPlaceVastu(_ data: NumeroData) async throws -> [String: Any] {
        try await http.post(endpoint: "numero_place_vastu", body: data)
    }

    /// Recommended fasts (vrat) based on numerology.
    public func getFastsReport(_ data: NumeroData) async throws -> [String: Any] {
        try await http.post(endpoint: "numero_fasts_report", body: data)
    }

    /// Favourable deity / lord based on numerology.
    public func getFavLord(_ data: NumeroData) async throws -> [String: Any] {
        try await http.post(endpoint: "numero_fav_lord", body: data)
    }

    /// Favourable mantra based on numerology.
    public func getFavMantra(_ data: NumeroData) async throws -> [String: Any] {
        try await http.post(endpoint: "numero_fav_mantra", body: data)
    }

    /// Daily numerology prediction.
    public func getDailyPrediction(_ data: NumeroData) async throws -> [String: Any] {
        try await http.post(endpoint: "numero_prediction/daily", body: data)
    }

    // MARK: - Western Numerology

    /// Core numerological numbers (life path, expression, soul urge, personality).
    public func getNumerologicalNumbers(_ data: NumeroData) async throws -> [String: Any] {
        try await http.post(endpoint: "numerological_numbers", body: data)
    }

    /// Life path number and its interpretation.
    public func getLifepathNumber(_ data: NumeroData) async throws -> [String: Any] {
        try await http.post(endpoint: "lifepath_number", body: data)
    }

    /// Personality number and description.
    public func getPersonalityNumber(_ data: NumeroData) async throws -> [String: Any] {
        try await http.post(endpoint: "personality_number", body: data)
    }

    /// Expression (destiny) number.
    public func getExpressionNumber(_ data: NumeroData) async throws -> [String: Any] {
        try await http.post(endpoint: "expression_number", body: data)
    }

    /// Soul urge (heart's desire) number.
    public func getSoulUrgeNumber(_ data: NumeroData) async throws -> [String: Any] {
        try await http.post(endpoint: "soul_urge_number", body: data)
    }

    /// Challenge numbers (life obstacles).
    public func getChallengeNumbers(_ data: NumeroData) async throws -> [String: Any] {
        try await http.post(endpoint: "challenge_numbers", body: data)
    }

    /// Personal day forecast.
    public func getPersonalDay(_ data: NumeroData) async throws -> [String: Any] {
        try await http.post(endpoint: "personal_day_prediction", body: data)
    }

    /// Personal month forecast.
    public func getPersonalMonth(_ data: NumeroData) async throws -> [String: Any] {
        try await http.post(endpoint: "personal_month_prediction", body: data)
    }

    /// Personal year forecast.
    public func getPersonalYear(_ data: NumeroData) async throws -> [String: Any] {
        try await http.post(endpoint: "personal_year_prediction", body: data)
    }
}
