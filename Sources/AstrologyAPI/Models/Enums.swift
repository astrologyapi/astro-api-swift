// MARK: - Chart IDs

/// Divisional chart identifiers for Vedic astrology.
public enum ChartID: String, Sendable {
    case d1  = "D1"
    case d2  = "D2"
    case d3  = "D3"
    case d4  = "D4"
    case d5  = "D5"
    case d7  = "D7"
    case d9  = "D9"
    case d10 = "D10"
    case d12 = "D12"
    case d16 = "D16"
    case d20 = "D20"
    case d24 = "D24"
    case d27 = "D27"
    case d30 = "D30"
    case d40 = "D40"
    case d45 = "D45"
    case d60 = "D60"
}

// MARK: - Planet Names

/// Planet identifiers used in house/sign report endpoints.
public enum PlanetName: String, Sendable {
    case sun       = "sun"
    case moon      = "moon"
    case mars      = "mars"
    case mercury   = "mercury"
    case jupiter   = "jupiter"
    case venus     = "venus"
    case saturn    = "saturn"
    case rahu      = "rahu"
    case ketu      = "ketu"
    case ascendant = "ascendant"
}

// MARK: - Zodiac Signs

/// Western/Vedic zodiac sign identifiers.
public enum ZodiacSign: String, Sendable {
    case aries       = "aries"
    case taurus      = "taurus"
    case gemini      = "gemini"
    case cancer      = "cancer"
    case leo         = "leo"
    case virgo       = "virgo"
    case libra       = "libra"
    case scorpio     = "scorpio"
    case sagittarius = "sagittarius"
    case capricorn   = "capricorn"
    case aquarius    = "aquarius"
    case pisces      = "pisces"
}

// MARK: - Dasha Major Period identifiers
// Used as path parameters in sub-dasha endpoints.
public typealias DashaMajorPeriod = String
public typealias DashaAntarPeriod = String

// MARK: - Response Language

/// Language codes for API interpretation text.
/// Pass via ``AstrologyAPIConfiguration/language``.
public enum Language: String, Sendable {
    case english   = "en"
    case hindi     = "hi"
    case telugu    = "te"
    case tamil     = "ta"
    case malayalam = "ml"
    case kannada   = "kn"
    case marathi   = "mr"
    case bengali   = "bn"
    case gujarati  = "gu"
    case odia      = "or"
    case punjabi   = "pa"
}

// MARK: - House System

/// Western house systems for tropical calculations.
public enum HouseSystem: String, Sendable {
    case placidus      = "placidus"
    case koch          = "koch"
    case equal         = "equal"
    case wholeSigns    = "whole_sign"
    case regiomontanus = "regiomontanus"
    case campanus      = "campanus"
    case porphyrius    = "porphyrius"
    case morinus       = "morinus"
}

// MARK: - Chart Style (PDF)

/// Chart drawing style for PDF reports.
public enum ChartStyle: String, Sendable {
    case northIndian = "north-indian"
    case southIndian = "south-indian"
    case eastIndian  = "east-indian"
}
