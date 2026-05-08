import Foundation

/// Daily / monthly sun-sign horoscope predictions — 6 endpoints.
///
/// Access via ``AstrologyAPI/horoscopes``.
public final class HoroscopesNamespace: Sendable {
    private let http: HTTPClient

    init(http: HTTPClient) { self.http = http }

    /// Today's sun-sign horoscope for a given zodiac.
    /// - Parameter timezone: Optional IANA timezone string (e.g. `"Asia/Kolkata"`).
    public func getDaily(zodiac: ZodiacSign, timezone: String? = nil) async throws -> [String: Any] {
        try await http.post(
            endpoint: "sun_sign_prediction/daily/\(zodiac.rawValue)",
            body: TimezoneBody(timezone: timezone)
        )
    }

    /// Tomorrow's (next day) sun-sign prediction.
    public func getNext(zodiac: ZodiacSign) async throws -> [String: Any] {
        try await http.post(
            endpoint: "sun_sign_prediction/daily/next/\(zodiac.rawValue)",
            body: EmptyBody()
        )
    }

    /// Yesterday's (previous day) sun-sign prediction.
    public func getPrevious(zodiac: ZodiacSign) async throws -> [String: Any] {
        try await http.post(
            endpoint: "sun_sign_prediction/daily/previous/\(zodiac.rawValue)",
            body: EmptyBody()
        )
    }

    /// Consolidated daily sun-sign prediction (multiple life areas).
    /// - Parameter timezone: Optional IANA timezone string (e.g. `"Asia/Kolkata"`).
    public func getDailyConsolidated(zodiac: ZodiacSign, timezone: String? = nil) async throws -> [String: Any] {
        try await http.post(
            endpoint: "sun_sign_consolidated/daily/\(zodiac.rawValue)",
            body: TimezoneBody(timezone: timezone)
        )
    }

    /// Monthly horoscope prediction.
    /// - Parameter timezone: Optional IANA timezone string (e.g. `"Asia/Kolkata"`).
    public func getMonthly(zodiac: ZodiacSign, timezone: String? = nil) async throws -> [String: Any] {
        try await http.post(
            endpoint: "horoscope_prediction/monthly/\(zodiac.rawValue)",
            body: TimezoneBody(timezone: timezone)
        )
    }

    /// Daily nakshatra prediction (requires birth data).
    public func getDailyNakshatra(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "daily_nakshatra_prediction", body: data)
    }
}

// MARK: - Internal helpers

/// An empty JSON object `{}` for endpoints that take no body parameters.
private struct EmptyBody: Encodable {}

/// Sends `{"timezone": "..."}` when a timezone is provided, or `{}` when nil.
private struct TimezoneBody: Encodable {
    let timezone: String?

    private enum CodingKeys: String, CodingKey { case timezone }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        if let timezone {
            try container.encode(timezone, forKey: .timezone)
        }
    }
}
