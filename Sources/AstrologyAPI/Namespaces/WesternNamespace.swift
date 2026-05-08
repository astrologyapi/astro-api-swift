import Foundation

/// Western (Tropical) astrology — 27 endpoints.
///
/// Access via ``AstrologyAPI/western``.
public final class WesternNamespace: Sendable {
    private let http: HTTPClient

    init(http: HTTPClient) { self.http = http }

    // MARK: - Core Charts

    /// Tropical planetary positions.
    public func getPlanets(_ data: BirthData) async throws -> [Any] {
        try await http.postArray(endpoint: "planets/tropical", body: data)
    }

    /// House cusps (default Placidus).
    public func getHouseCusps(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "house_cusps/tropical", body: data)
    }

    /// House cusps with a specific house system.
    public func getHouseCusps(system: HouseSystem, data: BirthData) async throws -> [String: Any] {
        try await http.post(
            endpoint: "house_cusps/tropical",
            body: WesternHouseCuspsRequest(data: data, houseType: system)
        )
    }

    /// Western horoscope overview.
    public func getHoroscope(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "western_horoscope", body: data)
    }

    /// Natal wheel chart (SVG/image).
    public func getNatalWheelChart(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "natal_wheel_chart", body: data)
    }

    /// Natal chart interpretation text.
    public func getNatalInterpretation(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "natal_chart_interpretation", body: data)
    }

    // MARK: - House & Cusp Reports

    /// House cusps report.
    public func getHouseCuspsReport(_ data: BirthData) async throws -> [Any] {
        try await http.postArray(endpoint: "house_cusps_report/tropical", body: data)
    }

    /// Natal house cusp interpretation.
    public func getNatalHouseCuspReport(_ data: BirthData) async throws -> [Any] {
        try await http.postArray(endpoint: "natal_house_cusp_report", body: data)
    }

    /// Ascendant report (Western).
    public func getAscendantReport(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "general_ascendant_report/tropical", body: data)
    }

    /// Sign report for a specific planet.
    public func getSignReport(planet: PlanetName, data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "general_sign_report/tropical/\(planet.rawValue)", body: data)
    }

    /// House report for a specific planet.
    public func getHouseReport(planet: PlanetName, data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "general_house_report/tropical/\(planet.rawValue)", body: data)
    }

    // MARK: - Moon

    /// Moon phase report.
    public func getMoonPhase(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "moon_phase_report", body: data)
    }

    /// Lunar metrics (void-of-course, apogee/perigee, etc.).
    public func getLunarMetrics(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "lunar_metrics", body: data)
    }

    // MARK: - Solar Return

    /// Solar return details for the current year.
    public func getSolarReturnDetails(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "solar_return_details", body: data)
    }

    /// Planets in the solar return chart.
    public func getSolarReturnPlanets(
        _ data: BirthData,
        solarYear: Int? = nil
    ) async throws -> [Any] {
        try await http.postArray(
            endpoint: "solar_return_planets",
            body: SolarReturnRequest(data: data, solarYear: resolvedSolarYear(solarYear))
        )
    }

    /// House cusps in the solar return chart.
    public func getSolarReturnHouseCusps(
        _ data: BirthData,
        solarYear: Int? = nil
    ) async throws -> [String: Any] {
        try await http.post(
            endpoint: "solar_return_house_cusps",
            body: SolarReturnRequest(data: data, solarYear: resolvedSolarYear(solarYear))
        )
    }

    /// Solar return planet report.
    public func getSolarReturnPlanetReport(
        _ data: BirthData,
        solarYear: Int? = nil
    ) async throws -> [Any] {
        try await http.postArray(
            endpoint: "solar_return_planet_report",
            body: SolarReturnRequest(data: data, solarYear: resolvedSolarYear(solarYear))
        )
    }

    /// Solar return planet aspects.
    public func getSolarReturnPlanetAspects(
        _ data: BirthData,
        solarYear: Int? = nil
    ) async throws -> [Any] {
        try await http.postArray(
            endpoint: "solar_return_planet_aspects",
            body: SolarReturnRequest(data: data, solarYear: resolvedSolarYear(solarYear))
        )
    }

    /// Solar return aspects report.
    public func getSolarReturnAspectsReport(
        _ data: BirthData,
        solarYear: Int? = nil
    ) async throws -> [Any] {
        try await http.postArray(
            endpoint: "solar_return_aspects_report",
            body: SolarReturnRequest(data: data, solarYear: resolvedSolarYear(solarYear))
        )
    }

    // MARK: - Personality & Reports

    /// Full personality report.
    public func getPersonality(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "personality_report/tropical", body: data)
    }

    /// Romantic personality profile.
    public func getRomanticPersonality(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "romantic_personality_report/tropical", body: data)
    }

    /// Friendship compatibility profile.
    public func getFriendship(_ data: CoupleBirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "friendship_report/tropical", body: data)
    }

    /// Romantic forecast report.
    public func getRomanticForecast(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "romantic_forecast_report/tropical", body: data)
    }

    /// Karma and destiny report.
    public func getKarmaDestiny(_ data: CoupleBirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "karma_destiny_report/tropical", body: data)
    }

    // MARK: - Compatibility

    /// Zodiac compatibility between two signs (no birth data required).
    public func getZodiacCompatibility(
        zodiac: ZodiacSign,
        partner: ZodiacSign
    ) async throws -> [String: Any] {
        struct Body: Encodable {}
        return try await http.post(
            endpoint: "zodiac_compatibility/\(zodiac.rawValue)/\(partner.rawValue)",
            body: Body()
        )
    }

    /// Synastry (inter-chart aspects) between two people.
    public func getSynastry(_ data: CoupleBirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "synastry_horoscope", body: data)
    }

    /// Composite chart for a couple.
    public func getComposite(_ data: CoupleBirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "composite_horoscope", body: data)
    }

    private func resolvedSolarYear(_ solarYear: Int?) -> Int {
        solarYear ?? Calendar(identifier: .gregorian).component(.year, from: Date())
    }
}

private struct SolarReturnRequest: Encodable {
    let data: BirthData
    let solarYear: Int

    enum CodingKeys: String, CodingKey {
        case day, month, year, hour, min, lat, lon, tzone
        case solarYear = "solar_year"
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
        try container.encode(solarYear, forKey: .solarYear)
    }
}

private struct WesternHouseCuspsRequest: Encodable {
    let data: BirthData
    let houseType: HouseSystem

    enum CodingKeys: String, CodingKey {
        case day, month, year, hour, min, lat, lon, tzone
        case houseType = "house_type"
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
        try container.encode(houseType.rawValue, forKey: .houseType)
    }
}
