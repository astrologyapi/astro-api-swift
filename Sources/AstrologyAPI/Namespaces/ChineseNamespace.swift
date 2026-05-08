import Foundation

/// Chinese zodiac system — 2 endpoints.
///
/// Access via ``AstrologyAPI/chinese``.
public final class ChineseNamespace: Sendable {
    private let http: HTTPClient

    init(http: HTTPClient) { self.http = http }

    /// Chinese zodiac sign and traits based on birth year.
    public func getZodiac(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "chinese_zodiac", body: data)
    }

    /// Chinese zodiac year forecast.
    public func getYearForecast(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "chinese_year_forecast", body: data)
    }
}
