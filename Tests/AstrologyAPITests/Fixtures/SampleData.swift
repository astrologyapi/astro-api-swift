import Foundation
@testable import AstrologyAPI

// MARK: - Shared test fixtures (mirrors the standard data used across all SDKs)

enum Fixtures {

    /// Mumbai birth data — the canonical test fixture used across all AstrologyAPI SDKs.
    static let mumbai = BirthData(
        day: 10, month: 5, year: 1990,
        hour: 19, min: 55,
        lat: 19.20, lon: 72.83,
        tzone: 5.5
    )

    /// Delhi birth data — secondary test fixture.
    static let delhi = BirthData(
        day: 15, month: 8, year: 1990,
        hour: 14, min: 30,
        lat: 28.6139, lon: 77.2090,
        tzone: 5.5
    )

    /// Matchmaking fixture (male = Mumbai, female = Delhi).
    static let matchData = MatchData(male: mumbai, female: delhi)

    /// Couple data fixture for Western synastry.
    static let coupleData = CoupleBirthData(person1: mumbai, person2: delhi)

    /// Numerology fixture with a name.
    static let numeroData = NumeroData(day: 10, month: 5, year: 1990, name: "John Doe")

    /// Sample PDF branding for white-label tests.
    static let branding = PDFBranding(
        companyName: "Test Corp",
        domainUrl: "https://example.com",
        chartStyle: "north-indian"
    )

    // MARK: - Mock responses

    static let birthDetailsResponse: Data = {
        let json: [String: Any] = [
            "sun_sign": "Taurus",
            "moon_sign": "Scorpio",
            "ascendant": "Scorpio",
            "ruling_planet": "Venus"
        ]
        return try! JSONSerialization.data(withJSONObject: json)
    }()

    static let planetsResponse: Data = {
        let json: [String: Any] = [
            "planets": [
                ["name": "Sun", "sign": "Taurus", "degree": 19.57],
                ["name": "Moon", "sign": "Scorpio", "degree": 12.34]
            ]
        ]
        return try! JSONSerialization.data(withJSONObject: json)
    }()

    static let errorResponse401: Data = {
        let json = ["message": "Invalid API key provided."]
        return try! JSONSerialization.data(withJSONObject: json)
    }()

    static let errorResponse429: Data = {
        let json = ["message": "Rate limit exceeded. Please slow down."]
        return try! JSONSerialization.data(withJSONObject: json)
    }()

    static let errorResponse402: Data = {
        let json = ["message": "Monthly quota exhausted. Please upgrade your plan."]
        return try! JSONSerialization.data(withJSONObject: json)
    }()
}
