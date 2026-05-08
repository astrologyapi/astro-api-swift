import Foundation

/// Vedic (Parashari & Jaimini) astrology — 53 endpoints.
///
/// Access via ``AstrologyAPI/vedic``.
public final class VedicNamespace: Sendable {
    private let http: HTTPClient

    init(http: HTTPClient) { self.http = http }

    // MARK: - Birth Data

    /// Basic birth details: sun sign, moon sign, ascendant, ruling planet, etc.
    public func getBirthDetails(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "birth_details", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Detailed astrology details including varna, vashya, yoni, gana, nadi, and more.
    public func getAstroDetails(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "astro_details", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Ayanamsha value for the birth date.
    public func getAyanamsha(_ data: BirthData) async throws -> [Any] {
        try await http.postArray(endpoint: "ayanamsha", body: data)
    }

    // MARK: - Planets

    /// Planetary positions at the time of birth.
    public func getPlanets(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [Any] {
        try await http.postArray(endpoint: "planets", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Extended planetary data including retrograde, nakshatra, and pada.
    public func getExtendedPlanets(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [Any] {
        try await http.postArray(endpoint: "planets/extended", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Ashtak-varga points for a specific planet.
    public func getPlanetAshtak(
        planet: PlanetName = .sun,
        data: BirthData,
        ayanamsha: String = "LAHIRI"
    ) async throws -> [String: Any] {
        try await http.post(
            endpoint: "planet_ashtak/\(planet.rawValue)",
            body: AyanamshaRequest(data: data, ayanamsha: ayanamsha)
        )
    }

    /// Sarvashtakavarga — cumulative Ashtak-varga table.
    public func getSarvashtak(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "sarvashtak", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    // MARK: - Horoscope Charts

    /// SVG/JSON chart data for a divisional chart.
    /// - Parameter chartID: e.g. `.d1` for Rasi chart, `.d9` for Navamsa.
    public func getChart(_ chartID: ChartID, data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [Any] {
        try await http.postArray(endpoint: "horo_chart/\(chartID.rawValue)", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Chart image (SVG) for the given divisional chart.
    /// - Parameters:
    ///   - chartType: Divisional chart type string (e.g. `"D1"`). Defaults to the chartID value.
    ///   - imageType: Image format, e.g. `"png"` or `"svg"`.
    ///   - planetColor: Hex colour for planet glyphs.
    ///   - extended: Pass `true` to include extended data in the chart.
    ///   - signColor: Hex colour for sign labels.
    ///   - lineColor: Hex colour for chart lines.
    public func getChartImage(
        _ chartID: ChartID,
        data: BirthData,
        ayanamsha: String = "LAHIRI",
        chartType: String? = nil,
        imageType: String? = nil,
        planetColor: String? = nil,
        extended: Bool? = nil,
        signColor: String? = nil,
        lineColor: String? = nil
    ) async throws -> [String: Any] {
        try await http.post(
            endpoint: "horo_chart_image/\(chartID.rawValue)",
            body: ChartImageRequest(
                data: data,
                ayanamsha: ayanamsha,
                chartType: chartType,
                imageType: imageType,
                planetColor: planetColor,
                extended: extended,
                signColor: signColor,
                lineColor: lineColor
            )
        )
    }

    /// Extended horoscope chart with house-wise planet positions.
    public func getExtendedChart(
        _ data: BirthData,
        chartID: ChartID = .d1,
        ayanamsha: String = "LAHIRI"
    ) async throws -> [Any] {
        try await http.postArray(
            endpoint: "horo_chart_extended/\(chartID.rawValue)",
            body: AyanamshaRequest(data: data, ayanamsha: ayanamsha)
        )
    }

    // MARK: - Vimshottari Dasha

    /// Currently running Vimshottari Dasha-Antara-Pratyantar.
    public func getCurrentDasha(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "current_vdasha", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Current dasha with sub-period details.
    public func getCurrentDashaSub(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "current_vdasha_all", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// All major Vimshottari Dasha periods.
    public func getMajorDasha(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [Any] {
        try await http.postArray(endpoint: "major_vdasha", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Sub-dasha periods for a given major dasha period.
    /// - Parameter md: Major dasha period identifier (e.g. `"sun"`, `"moon"`).
    public func getSubDasha(md: DashaMajorPeriod, data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [Any] {
        try await http.postArray(endpoint: "sub_vdasha/\(md)", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Sub-sub-dasha (Pratyantar) periods for given MD and AD.
    /// - Parameters:
    ///   - md: Major dasha period identifier.
    ///   - ad: Antardasha period identifier.
    public func getSubSubDasha(md: DashaMajorPeriod, ad: DashaAntarPeriod, data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [Any] {
        try await http.postArray(endpoint: "sub_sub_vdasha/\(md)/\(ad)", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Sub-sub-sub-dasha (Sookshma) periods for a given MD and AD.
    public func getSubSubSubDasha(
        md: DashaMajorPeriod,
        ad: DashaAntarPeriod,
        pd: String = "mars",
        data: BirthData,
        ayanamsha: String = "LAHIRI"
    ) async throws -> [Any] {
        try await http.postArray(
            endpoint: "sub_sub_sub_vdasha/\(md)/\(ad)/\(pd)",
            body: AyanamshaRequest(data: data, ayanamsha: ayanamsha)
        )
    }

    // MARK: - Char Dasha

    /// Currently running Char Dasha.
    public func getCurrentCharDasha(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "current_chardasha", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Current Char Dasha with sub-periods.
    public func getCurrentCharDashaSub(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "current_chardasha", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// All major Char Dasha periods.
    public func getMajorCharDasha(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [Any] {
        try await http.postArray(endpoint: "major_chardasha", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Sub-Char Dasha for a given major period.
    public func getSubCharDasha(md: DashaMajorPeriod, data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "sub_chardasha/\(md)", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    // MARK: - Yogini Dasha

    /// Currently running Yogini Dasha.
    public func getCurrentYoginiDasha(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "current_yogini_dasha", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Current Yogini Dasha with sub-periods.
    public func getCurrentYoginiDashaSub(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "current_yogini_dasha", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// All major Yogini Dasha periods.
    public func getMajorYoginiDasha(_ data: BirthData) async throws -> [Any] {
        try await http.postArray(endpoint: "major_yogini_dasha", body: data)
    }

    /// Sub-Yogini Dasha periods.
    public func getSubYoginiDasha(_ data: BirthData) async throws -> [Any] {
        try await http.postArray(endpoint: "sub_yogini_dasha", body: data)
    }

    // MARK: - Doshas

    /// Kalsarpa dosha analysis.
    public func getKalsarpaDosha(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "kalsarpa_details", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Sadhesati (Saturn 7.5 years) current status.
    public func getSadhesatiStatus(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "sadhesati_current_status", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Sadhesati life-time details.
    public func getSadhesatiLifeDetails(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [Any] {
        try await http.postArray(endpoint: "sadhesati_life_details", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Pitra dosha report.
    public func getPitraDosha(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "pitra_dosha_report", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    // MARK: - Remedies

    /// Gemstone suggestions based on birth chart.
    public func getGemSuggestion(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "basic_gem_suggestion", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Puja (ritual) suggestions.
    public func getPujaSuggestion(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "puja_suggestion", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Rudraksha bead recommendations.
    public func getRudrakshaSuggestion(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "rudraksha_suggestion", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Remedies for the ongoing Sadhesati period.
    public func getSadhesatiRemedies(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "sadhesati_remedies", body: data)
    }

    // MARK: - Panchang

    /// Daily Panchang (tithi, nakshatra, yoga, karana, etc.).
    public func getBasicPanchang(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "basic_panchang", body: data)
    }

    /// Panchang from sunrise.
    public func getBasicPanchangSunrise(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "basic_panchang/sunrise", body: data)
    }

    /// Advanced Panchang with additional auspicious/inauspicious timings.
    public func getAdvancedPanchang(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "advanced_panchang", body: data)
    }

    /// Planet-specific Panchang.
    public func getPlanetPanchang(_ data: BirthData) async throws -> [Any] {
        try await http.postArray(endpoint: "planet_panchang", body: data)
    }

    // MARK: - Muhurta

    /// Hora muhurta timings for the day.
    public func getHoraMuhurta(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "hora_muhurta", body: data)
    }

    /// Chaughadiya muhurta timings.
    public func getChaughadiyaMuhurta(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "chaughadiya_muhurta", body: data)
    }

    // MARK: - Matchmaking

    /// Ashta-koota compatibility points.
    public func getAshtakootPoints(_ data: MatchData) async throws -> [String: Any] {
        try await http.post(endpoint: "match_ashtakoot_points", body: data)
    }

    /// Dasha-koota compatibility points.
    public func getDashakootPoints(_ data: MatchData) async throws -> [String: Any] {
        try await http.post(endpoint: "match_dashakoot_points", body: data)
    }

    /// Planet-wise compatibility details.
    public func getMatchPlanetDetails(_ data: MatchData) async throws -> [String: Any] {
        try await http.post(endpoint: "match_planet_details", body: data)
    }

    /// Manglik report for the couple.
    public func getMatchManglikReport(_ data: MatchData) async throws -> [String: Any] {
        try await http.post(endpoint: "match_manglik_report", body: data)
    }

    /// Composite compatibility percentage.
    public func getMatchPercentage(_ data: MatchData) async throws -> [String: Any] {
        try await http.post(endpoint: "match_percentage", body: data)
    }

    /// Summary matchmaking report.
    public func getMatchReport(_ data: MatchData) async throws -> [String: Any] {
        try await http.post(endpoint: "match_making_report", body: data)
    }

    /// Detailed matchmaking report with full analysis.
    public func getDetailedMatchReport(_ data: MatchData) async throws -> [String: Any] {
        try await http.post(endpoint: "match_making_detailed_report", body: data)
    }

    // MARK: - Varshaphal (Solar Return)

    /// Varshaphal year details.
    public func getVarshaphalDetails(
        _ data: BirthData,
        varshaphalYear: Int? = nil,
        ayanamsha: String = "LAHIRI",
        yearCount: Int? = nil
    ) async throws -> [String: Any] {
        try await http.post(
            endpoint: "varshaphal_details",
            body: VarshaphalRequest(
                data: data,
                varshaphalYear: resolvedVarshaphalYear(
                    birthYear: data.year,
                    varshaphalYear: varshaphalYear,
                    yearCount: yearCount
                ),
                ayanamsha: ayanamsha
            )
        )
    }

    /// Varshaphal annual chart.
    public func getVarshaphalYearChart(
        _ data: BirthData,
        varshaphalYear: Int? = nil,
        ayanamsha: String = "LAHIRI",
        yearCount: Int? = nil
    ) async throws -> [String: Any] {
        try await http.post(
            endpoint: "varshaphal_year_chart",
            body: VarshaphalRequest(
                data: data,
                varshaphalYear: resolvedVarshaphalYear(
                    birthYear: data.year,
                    varshaphalYear: varshaphalYear,
                    yearCount: yearCount
                ),
                ayanamsha: ayanamsha
            )
        )
    }

    /// Varshaphal monthly chart.
    public func getVarshaphalMonthChart(
        _ data: BirthData,
        varshaphalYear: Int? = nil,
        ayanamsha: String = "LAHIRI",
        yearCount: Int? = nil
    ) async throws -> [Any] {
        try await http.postArray(
            endpoint: "varshaphal_month_chart",
            body: VarshaphalRequest(
                data: data,
                varshaphalYear: resolvedVarshaphalYear(
                    birthYear: data.year,
                    varshaphalYear: varshaphalYear,
                    yearCount: yearCount
                ),
                ayanamsha: ayanamsha
            )
        )
    }

    /// Varshaphal planetary positions.
    public func getVarshaphalPlanets(
        _ data: BirthData,
        varshaphalYear: Int? = nil,
        ayanamsha: String = "LAHIRI",
        yearCount: Int? = nil
    ) async throws -> [Any] {
        try await http.postArray(
            endpoint: "varshaphal_planets",
            body: VarshaphalRequest(
                data: data,
                varshaphalYear: resolvedVarshaphalYear(
                    birthYear: data.year,
                    varshaphalYear: varshaphalYear,
                    yearCount: yearCount
                ),
                ayanamsha: ayanamsha
            )
        )
    }

    /// Varshaphal yogas (planetary combinations).
    public func getVarshaphalYogas(
        _ data: BirthData,
        varshaphalYear: Int? = nil,
        ayanamsha: String = "LAHIRI",
        yearCount: Int? = nil
    ) async throws -> [Any] {
        try await http.postArray(
            endpoint: "varshaphal_yoga",
            body: VarshaphalRequest(
                data: data,
                varshaphalYear: resolvedVarshaphalYear(
                    birthYear: data.year,
                    varshaphalYear: varshaphalYear,
                    yearCount: yearCount
                ),
                ayanamsha: ayanamsha
            )
        )
    }

    /// Varshaphal Mudda dasha.
    public func getVarshaphalDasha(
        _ data: BirthData,
        varshaphalYear: Int? = nil,
        ayanamsha: String = "LAHIRI",
        yearCount: Int? = nil
    ) async throws -> [Any] {
        try await http.postArray(
            endpoint: "varshaphal_mudda_dasha",
            body: VarshaphalRequest(
                data: data,
                varshaphalYear: resolvedVarshaphalYear(
                    birthYear: data.year,
                    varshaphalYear: varshaphalYear,
                    yearCount: yearCount
                ),
                ayanamsha: ayanamsha
            )
        )
    }

    // MARK: - Reports

    /// Ascendant (lagna) interpretive report.
    public func getAscendantReport(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "general_ascendant_report", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Nakshatra interpretive report.
    public func getNakshatraReport(
        _ data: BirthData,
        ayanamsha: String = "LAHIRI"
    ) async throws -> [String: Any] {
        try await http.post(
            endpoint: "general_nakshatra_report",
            body: NakshatraReportRequest(data: data, ayanamsha: ayanamsha)
        )
    }

    /// House-specific report for a given planet.
    public func getHouseReport(planet: PlanetName, data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "general_house_report/\(planet.rawValue)", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Rashi (sign) report for a given planet.
    public func getRashiReport(planet: PlanetName, data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "general_rashi_report/\(planet.rawValue)", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Daily nakshatra prediction.
    public func getDailyNakshatraPrediction(_ data: BirthData) async throws -> [String: Any] {
        try await http.post(endpoint: "daily_nakshatra_prediction", body: data)
    }

    // MARK: - Biorhythm

    /// Biorhythm data based on birth date.
    public func getBiorhythm(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "biorhythm", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Moon biorhythm data.
    public func getMoonBiorhythm(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "moon_biorhythm", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    /// Ghat Chakra (unfavourable periods) calculation.
    public func getGhatChakra(_ data: BirthData, ayanamsha: String = "LAHIRI") async throws -> [String: Any] {
        try await http.post(endpoint: "ghat_chakra", body: AyanamshaRequest(data: data, ayanamsha: ayanamsha))
    }

    private func resolvedVarshaphalYear(
        birthYear: Int,
        varshaphalYear: Int?,
        yearCount: Int?
    ) -> Int {
        if let varshaphalYear {
            return varshaphalYear
        }
        if let yearCount {
            return birthYear + yearCount
        }
        return Calendar(identifier: .gregorian).component(.year, from: Date())
    }
}

private struct VarshaphalRequest: Encodable {
    let data: BirthData
    let varshaphalYear: Int
    let ayanamsha: String

    enum CodingKeys: String, CodingKey {
        case day, month, year, hour, min, lat, lon, tzone
        case varshaphalYear = "varshaphal_year"
        case ayanamsha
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
        try container.encode(varshaphalYear, forKey: .varshaphalYear)
        try container.encode(ayanamsha, forKey: .ayanamsha)
    }
}

private struct NakshatraReportRequest: Encodable {
    let data: BirthData
    let ayanamsha: String

    enum CodingKeys: String, CodingKey {
        case day, month, year, hour, min, lat, lon, tzone
        case gender, ayanamsha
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
        if let gender = data.gender {
            try container.encode(gender, forKey: .gender)
        }
        try container.encode(ayanamsha, forKey: .ayanamsha)
    }
}

// MARK: - Ayanamsha-wrapped birth request

private struct AyanamshaRequest: Encodable {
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

// MARK: - Chart image request (with optional visual parameters)

private struct ChartImageRequest: Encodable {
    let data: BirthData
    let ayanamsha: String
    let chartType: String?
    let imageType: String?
    let planetColor: String?
    let extended: Bool?
    let signColor: String?
    let lineColor: String?

    enum CodingKeys: String, CodingKey {
        case day, month, year, hour, min, lat, lon, tzone, ayanamsha
        case chartType   = "chartType"
        case imageType   = "image_type"
        case planetColor = "planetColor"
        case extended    = "extended"
        case signColor   = "signColor"
        case lineColor   = "lineColor"
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(data.day,   forKey: .day)
        try container.encode(data.month, forKey: .month)
        try container.encode(data.year,  forKey: .year)
        try container.encode(data.hour,  forKey: .hour)
        try container.encode(data.min,   forKey: .min)
        try container.encode(data.lat,   forKey: .lat)
        try container.encode(data.lon,   forKey: .lon)
        try container.encode(data.tzone, forKey: .tzone)
        try container.encode(ayanamsha,  forKey: .ayanamsha)
        if let chartType   { try container.encode(chartType,   forKey: .chartType) }
        if let imageType   { try container.encode(imageType,   forKey: .imageType) }
        if let planetColor { try container.encode(planetColor, forKey: .planetColor) }
        if let extended    { try container.encode(extended,    forKey: .extended) }
        if let signColor   { try container.encode(signColor,   forKey: .signColor) }
        if let lineColor   { try container.encode(lineColor,   forKey: .lineColor) }
    }
}
