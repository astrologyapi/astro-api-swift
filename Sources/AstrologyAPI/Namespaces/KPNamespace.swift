import Foundation

/// Krishnamurti Paddhati (KP) astrology system — 6 endpoints.
///
/// Access via ``AstrologyAPI/kp``.
public final class KPNamespace: Sendable {
    private let http: HTTPClient

    init(http: HTTPClient) { self.http = http }

    /// KP birth chart with house cusps and planetary positions.
    public func getBirthChart(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [Any] {
        try await http.postArray(endpoint: "kp_birth_chart", body: KPBirthRequest(data: data, ayanamsha: ayanamsha))
    }

    /// KP planetary positions.
    public func getPlanets(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [Any] {
        try await http.postArray(endpoint: "kp_planets", body: KPBirthRequest(data: data, ayanamsha: ayanamsha))
    }

    /// KP house cusp details.
    public func getHouseCusps(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [Any] {
        try await http.postArray(endpoint: "kp_house_cusps", body: KPBirthRequest(data: data, ayanamsha: ayanamsha))
    }

    /// KP house significators (which planets signify which houses).
    public func getHouseSignificator(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [Any] {
        try await http.postArray(endpoint: "kp_house_significator", body: KPBirthRequest(data: data, ayanamsha: ayanamsha))
    }

    /// KP planet significators.
    public func getPlanetSignificator(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [Any] {
        try await http.postArray(endpoint: "kp_planet_significator", body: KPBirthRequest(data: data, ayanamsha: ayanamsha))
    }

    /// KP horoscope interpretation.
    public func getHoroscope(
        _ data: BirthData,
        ayanamsha: String = "LAHIRI",
        aspects: Bool = true
    ) async throws -> [String: Any] {
        try await http.post(
            endpoint: "kp_horoscope",
            body: KPHoroscopeRequest(data: data, ayanamsha: ayanamsha, aspects: aspects)
        )
    }
}

private struct KPBirthRequest: Encodable {
    let data: BirthData
    let ayanamsha: String

    enum CodingKeys: String, CodingKey {
        case day, month, year, hour, min, lat, lon, tzone, ayanamsha
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(data.day, forKey: .day)
        try container.encode(data.month, forKey: .month)
        try container.encode(data.year, forKey: .year)
        try container.encode(data.hour, forKey: .hour)
        try container.encode(data.min, forKey: .min)
        try container.encode(data.lat, forKey: .lat)
        try container.encode(data.lon, forKey: .lon)
        try container.encode(data.tzone, forKey: .tzone)
        try container.encode(ayanamsha, forKey: .ayanamsha)
    }
}

private struct KPHoroscopeRequest: Encodable, HTTPRequestBodyConvertible {
    let data: BirthData
    let ayanamsha: String
    let aspects: Bool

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
            "aspects": aspects ? "true" : "false",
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

    enum CodingKeys: String, CodingKey {
        case day, month, year, hour, min, lat, lon, tzone
        case ayanamsha, aspects
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(data.day, forKey: .day)
        try container.encode(data.month, forKey: .month)
        try container.encode(data.year, forKey: .year)
        try container.encode(data.hour, forKey: .hour)
        try container.encode(data.min, forKey: .min)
        try container.encode(data.lat, forKey: .lat)
        try container.encode(data.lon, forKey: .lon)
        try container.encode(data.tzone, forKey: .tzone)
        try container.encode(aspects, forKey: .aspects)
        try container.encode(ayanamsha, forKey: .ayanamsha)
    }
}
