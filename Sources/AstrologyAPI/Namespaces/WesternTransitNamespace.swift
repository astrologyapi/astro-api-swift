import Foundation

/// Western transit calculations — 5 endpoints.
///
/// Access via ``AstrologyAPI/westernTransit``.
public final class WesternTransitNamespace: Sendable {
    private let http: HTTPClient

    init(http: HTTPClient) { self.http = http }

    /// Monthly tropical transits.
    public func getMonthly(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "tropical_transits/monthly", body: data)
    }

    /// Daily tropical transits.
    public func getDaily(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "tropical_transits/daily", body: data)
    }

    /// Weekly tropical transits.
    public func getWeekly(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "tropical_transits/weekly", body: data)
    }

    /// Daily natal transits (aspects to natal planets).
    public func getNatalDaily(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "natal_transits/daily", body: data)
    }

    /// Weekly natal transits.
    public func getNatalWeekly(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "natal_transits/weekly", body: data)
    }
}
