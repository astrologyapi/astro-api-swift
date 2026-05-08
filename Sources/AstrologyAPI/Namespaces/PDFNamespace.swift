import Foundation

/// PDF report generation — 8 endpoints, with optional white-label branding.
///
/// Access via ``AstrologyAPI/pdf``.
public final class PDFNamespace: Sendable {

    /// Vedic PDF reports sub-namespace.
    public let vedic: VedicPDFNamespace
    /// Western PDF reports sub-namespace.
    public let western: WesternPDFNamespace

    init(http: HTTPClient, defaultBranding: PDFBranding?) {
        vedic = VedicPDFNamespace(http: http, defaultBranding: defaultBranding)
        western = WesternPDFNamespace(http: http, defaultBranding: defaultBranding)
    }
}

// MARK: - Vedic PDF

public final class VedicPDFNamespace: Sendable {
    private let http: HTTPClient
    private let defaultBranding: PDFBranding?

    init(http: HTTPClient, defaultBranding: PDFBranding?) {
        self.http = http
        self.defaultBranding = defaultBranding
    }

    /// Mini Kundli (concise birth chart) PDF.
    public func getMiniKundli(
        _ data: BirthData,
        branding: PDFBranding? = nil
    ) async throws -> Data {
        try await http.postPDF(
            endpoint: "mini_horoscope_pdf",
            body: PDFFormBody(
                fields: PDFFieldBuilder.vedicSingle(
                    data: data,
                    branding: effectiveBranding(branding),
                    language: languageCode
                )
            )
        )
    }

    /// Basic horoscope PDF.
    public func getBasicHoroscope(
        _ data: BirthData,
        branding: PDFBranding? = nil
    ) async throws -> Data {
        try await http.postPDF(
            endpoint: "basic_horoscope_pdf",
            body: PDFFormBody(
                fields: PDFFieldBuilder.vedicSingle(
                    data: data,
                    branding: effectiveBranding(branding),
                    language: languageCode
                )
            )
        )
    }

    /// Professional horoscope PDF (full Vedic report).
    public func getProfessionalHoroscope(
        _ data: BirthData,
        branding: PDFBranding? = nil
    ) async throws -> Data {
        try await http.postPDF(
            endpoint: "pro_horoscope_pdf",
            body: PDFFormBody(
                fields: PDFFieldBuilder.vedicSingle(
                    data: data,
                    branding: effectiveBranding(branding),
                    language: languageCode
                )
            )
        )
    }

    /// Matchmaking / Kundli Milan PDF for a couple.
    public func getMatchMaking(
        _ data: MatchData,
        branding: PDFBranding? = nil
    ) async throws -> Data {
        try await http.postPDF(
            endpoint: "match_making_pdf",
            body: PDFFormBody(
                fields: PDFFieldBuilder.vedicMatch(
                    data: data,
                    branding: effectiveBranding(branding),
                    language: languageCode
                )
            )
        )
    }

    private var languageCode: String { http.config.language?.rawValue ?? "en" }

    private func effectiveBranding(_ override: PDFBranding?) -> PDFBranding? {
        override ?? defaultBranding
    }
}

// MARK: - Western PDF

public final class WesternPDFNamespace: Sendable {
    private let http: HTTPClient
    private let defaultBranding: PDFBranding?

    init(http: HTTPClient, defaultBranding: PDFBranding?) {
        self.http = http
        self.defaultBranding = defaultBranding
    }

    /// Western natal chart PDF.
    public func getNatalChart(
        _ data: BirthData,
        branding: PDFBranding? = nil
    ) async throws -> Data {
        try await http.postPDF(
            endpoint: "natal_horoscope_report/tropical",
            body: PDFFormBody(
                fields: PDFFieldBuilder.westernSingle(
                    data: data,
                    branding: effectiveBranding(branding),
                    language: languageCode
                )
            )
        )
    }

    /// Life forecast PDF.
    public func getLifeForecast(
        _ data: BirthData,
        branding: PDFBranding? = nil
    ) async throws -> Data {
        try await http.postPDF(
            endpoint: "life_forecast_report/tropical",
            body: PDFFormBody(
                fields: PDFFieldBuilder.westernSingle(
                    data: data,
                    branding: effectiveBranding(branding),
                    language: languageCode
                )
            )
        )
    }

    /// Solar return report PDF.
    public func getSolarReturn(
        _ data: BirthData,
        solarYear: Int? = nil,
        branding: PDFBranding? = nil
    ) async throws -> Data {
        try await http.postPDF(
            endpoint: "solar_return_report/tropical",
            body: PDFFormBody(
                fields: PDFFieldBuilder.westernSingle(
                    data: data,
                    branding: effectiveBranding(branding),
                    language: languageCode,
                    solarYear: solarYear
                )
            )
        )
    }

    /// Synastry (couple compatibility) PDF.
    public func getSynastry(
        _ data: CoupleBirthData,
        branding: PDFBranding? = nil
    ) async throws -> Data {
        try await http.postPDF(
            endpoint: "synastry_couple_report/tropical",
            body: PDFFormBody(
                fields: PDFFieldBuilder.westernCouple(
                    data: data,
                    branding: effectiveBranding(branding),
                    language: languageCode
                )
            )
        )
    }

    private var languageCode: String { http.config.language?.rawValue ?? "en" }

    private func effectiveBranding(_ override: PDFBranding?) -> PDFBranding? {
        override ?? defaultBranding
    }
}

// MARK: - Encoded form body

private struct PDFFormBody: Encodable, HTTPRequestBodyConvertible {
    let fields: [String: String]

    func encodedRequestBody() throws -> EncodedRequestBody {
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

// MARK: - Field mapping

private enum PDFFieldBuilder {
    static func vedicSingle(
        data: BirthData,
        branding: PDFBranding?,
        language: String
    ) -> [String: String] {
        var fields = [
            "day": String(data.day),
            "month": String(data.month),
            "year": String(data.year),
            "hour": String(data.hour),
            "min": String(data.min),
            "lat": String(data.lat),
            "lon": String(data.lon),
            "tzone": String(data.tzone),
            "language": language,
        ]
        if let gender = data.gender { fields["gender"] = gender }
        if let place = data.place { fields["place"] = place }
        mergeBranding(into: &fields, branding: branding)
        return fields
    }

    static func vedicMatch(
        data: MatchData,
        branding: PDFBranding?,
        language: String
    ) -> [String: String] {
        var fields = personFields(
            for: data.male,
            prefix: "m_",
            firstNameKey: "m_first_name",
            lastNameKey: "m_last_name",
            minuteKey: "m_minute",
            latitudeKey: "m_latitude",
            longitudeKey: "m_longitude",
            timezoneKey: "m_timezone",
            placeKey: "m_place"
        )
        personFields(
            for: data.female,
            prefix: "f_",
            firstNameKey: "f_first_name",
            lastNameKey: "f_last_name",
            minuteKey: "f_minute",
            latitudeKey: "f_latitude",
            longitudeKey: "f_longitude",
            timezoneKey: "f_timezone",
            placeKey: "f_place"
        ).forEach { fields[$0.key] = $0.value }

        fields["language"] = language
        fields["ashtakoot"] = "1"
        fields["papasyam"] = "1"
        fields["dashakoot"] = "1"
        mergeBranding(into: &fields, branding: branding)
        return fields
    }

    static func westernSingle(
        data: BirthData,
        branding: PDFBranding?,
        language: String,
        solarYear: Int? = nil
    ) -> [String: String] {
        var fields = [
            "day": String(data.day),
            "month": String(data.month),
            "year": String(data.year),
            "hour": String(data.hour),
            "minute": String(data.min),
            "latitude": String(data.lat),
            "longitude": String(data.lon),
            "timezone": String(data.tzone),
            "language": language,
        ]
        if let name = data.name { fields["name"] = name }
        if let place = data.place { fields["place"] = place }
        if let solarYear { fields["solar_year"] = String(solarYear) }
        mergeBranding(into: &fields, branding: branding)
        return fields
    }

    static func westernCouple(
        data: CoupleBirthData,
        branding: PDFBranding?,
        language: String
    ) -> [String: String] {
        var fields = personFields(
            for: data.person1,
            prefix: "p_",
            firstNameKey: "p_first_name",
            lastNameKey: "p_last_name",
            minuteKey: "p_minute",
            latitudeKey: "p_latitude",
            longitudeKey: "p_longitude",
            timezoneKey: "p_timezone",
            placeKey: "p_place"
        )
        personFields(
            for: data.person2,
            prefix: "s_",
            firstNameKey: "s_first_name",
            lastNameKey: "s_last_name",
            minuteKey: "s_minute",
            latitudeKey: "s_latitude",
            longitudeKey: "s_longitude",
            timezoneKey: "s_timezone",
            placeKey: "s_place"
        ).forEach { fields[$0.key] = $0.value }

        fields["language"] = language
        mergeBranding(into: &fields, branding: branding)
        return fields
    }

    private static func personFields(
        for data: BirthData,
        prefix: String,
        firstNameKey: String,
        lastNameKey: String,
        minuteKey: String,
        latitudeKey: String,
        longitudeKey: String,
        timezoneKey: String,
        placeKey: String
    ) -> [String: String] {
        let name = splitName(data.name)
        var fields = [
            "\(prefix)day": String(data.day),
            "\(prefix)month": String(data.month),
            "\(prefix)year": String(data.year),
            "\(prefix)hour": String(data.hour),
            minuteKey: String(data.min),
            latitudeKey: String(data.lat),
            longitudeKey: String(data.lon),
            timezoneKey: String(data.tzone),
            firstNameKey: name.firstName,
            lastNameKey: name.lastName,
        ]
        if let place = data.place {
            fields[placeKey] = place
        }
        return fields
    }

    private static func mergeBranding(
        into fields: inout [String: String],
        branding: PDFBranding?
    ) {
        guard let branding else { return }
        for (key, value) in branding.asDictionary() {
            if key == "chart_style" {
                fields[key] = value.uppercased()
            } else {
                fields[key] = value
            }
        }
    }

    private static func splitName(_ raw: String?) -> (firstName: String, lastName: String) {
        let fallback = ("AstrologyAPI", "QA")
        guard let raw else { return fallback }
        let parts = raw
            .split(separator: " ")
            .map(String.init)
            .filter { !$0.isEmpty }

        guard let first = parts.first else { return fallback }
        if parts.count == 1 { return (first, "") }
        return (first, parts.dropFirst().joined(separator: " "))
    }
}
