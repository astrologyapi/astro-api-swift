import Foundation

/// Geographic & timezone utilities — 2 endpoints.
///
/// Access via ``AstrologyAPI/location``.
public final class LocationNamespace: Sendable {
    private let http: HTTPClient

    init(http: HTTPClient) { self.http = http }

    /// Search for geographic coordinates for a place name.
    ///
    /// - Parameter place: City or place name (e.g. `"Mumbai"`).
    /// - Parameter maxRows: Maximum number of matches to return. Defaults to `6`.
    /// - Returns: Array of matching places with latitude, longitude, and timezone.
    public func getGeoDetails(place: String, maxRows: Int = 6) async throws -> [Any] {
        struct Body: Encodable {
            let place: String
            let maxRows: Int
        }

        return try await http.postArray(
            endpoint: "geo_details",
            body: Body(place: place, maxRows: maxRows)
        )
    }

    /// Timezone (with DST adjustment) for a given date and coordinates.
    public func getTimezone(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "timezone_with_dst", body: data)
    }
}
