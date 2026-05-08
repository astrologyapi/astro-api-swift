import Foundation

/// Lal Kitab astrology system — 5 endpoints.
///
/// Access via ``AstrologyAPI/lalKitab``.
public final class LalKitabNamespace: Sendable {
    private let http: HTTPClient

    init(http: HTTPClient) { self.http = http }

    /// Lal Kitab horoscope chart.
    public func getHoroscope(
        _ data: BirthData,
        ayanamsha: String = "LAHIRI"
    ) async throws -> [Any] {
        try await http.postArray(
            endpoint: "lalkitab_horoscope",
            body: LalKitabRequest(data: data, ayanamsha: ayanamsha)
        )
    }

    /// Lal Kitab planetary positions.
    public func getPlanets(
        _ data: BirthData,
        ayanamsha: String = "LAHIRI"
    ) async throws -> [Any] {
        try await http.postArray(
            endpoint: "lalkitab_planets",
            body: LalKitabRequest(data: data, ayanamsha: ayanamsha)
        )
    }

    /// Lal Kitab debts (rina) analysis.
    public func getDebts(
        _ data: BirthData,
        ayanamsha: String = "LAHIRI"
    ) async throws -> [Any] {
        try await http.postArray(
            endpoint: "lalkitab_debts",
            body: LalKitabRequest(data: data, ayanamsha: ayanamsha)
        )
    }

    /// Lal Kitab remedies for a given planet.
    public func getRemedies(
        planet: PlanetName,
        data: BirthData,
        ayanamsha: String = "LAHIRI"
    ) async throws -> [String: Any] {
        try await http.post(
            endpoint: "lalkitab_remedies/\(planet.rawValue)",
            body: LalKitabRequest(data: data, ayanamsha: ayanamsha)
        )
    }

    /// Lal Kitab house analysis.
    public func getHouses(
        _ data: BirthData,
        ayanamsha: String = "LAHIRI"
    ) async throws -> [Any] {
        try await http.postArray(
            endpoint: "lalkitab_houses",
            body: LalKitabRequest(data: data, ayanamsha: ayanamsha)
        )
    }
}

private struct LalKitabRequest: Encodable, HTTPRequestBodyConvertible {
    let data: BirthData
    let ayanamsha: String

    func encodedRequestBody() throws -> EncodedRequestBody {
        let fields = [
            "day": String(data.day),
            "month": String(data.month),
            "year": String(data.year),
            "hour": String(data.hour),
            "min": String(data.min),
            "lat": String(data.lat),
            "lon": String(data.lon),
            "tzone": String(data.tzone),
            "ayanamsha": ayanamsha,
        ]

        let body = fields
            .sorted { $0.key < $1.key }
            .map { key, value in
                let escapedKey = key.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? key
                let escapedValue = value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? value
                return "\(escapedKey)=\(escapedValue)"
            }
            .joined(separator: "&")

        return EncodedRequestBody(
            data: Data(body.utf8),
            contentType: "application/x-www-form-urlencoded"
        )
    }
}
