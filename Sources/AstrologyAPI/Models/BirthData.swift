/// Birth data required by most AstrologyAPI endpoints.
public struct BirthData: Codable, Sendable {
    /// Day of birth (1–31).
    public let day: Int
    /// Month of birth (1–12).
    public let month: Int
    /// Four-digit birth year (e.g. 1990).
    public let year: Int
    /// Hour of birth in 24-hour format (0–23).
    public let hour: Int
    /// Minute of birth (0–59).
    public let min: Int
    /// Latitude of birth place (-90 to 90).
    public let lat: Double
    /// Longitude of birth place (-180 to 180).
    public let lon: Double
    /// Timezone offset from UTC (e.g. 5.5 for IST, -5.0 for EST).
    public let tzone: Double
    /// Optional display name used by select endpoints and PDF reports.
    public let name: String?
    /// Optional birthplace label used by select endpoints and PDF reports.
    public let place: String?
    /// Optional gender used by select endpoints and PDF reports.
    public let gender: String?

    public init(
        day: Int,
        month: Int,
        year: Int,
        hour: Int,
        min: Int,
        lat: Double,
        lon: Double,
        tzone: Double,
        name: String? = nil,
        place: String? = nil,
        gender: String? = nil
    ) {
        self.day = day
        self.month = month
        self.year = year
        self.hour = hour
        self.min = min
        self.lat = lat
        self.lon = lon
        self.tzone = tzone
        self.name = name
        self.place = place
        self.gender = gender
    }

    private enum CodingKeys: String, CodingKey {
        case day, month, year, hour, min, lat, lon, tzone, name, place, gender
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(day, forKey: .day)
        try container.encode(month, forKey: .month)
        try container.encode(year, forKey: .year)
        try container.encode(hour, forKey: .hour)
        try container.encode(min, forKey: .min)
        try container.encode(lat, forKey: .lat)
        try container.encode(lon, forKey: .lon)
        try container.encode(tzone, forKey: .tzone)
    }
}

/// Paired birth data for matchmaking / compatibility endpoints.
public struct MatchData: Codable, Sendable {
    public let male: BirthData
    public let female: BirthData
    public let name: String?
    public let partnerName: String?
    public let place: String?
    public let ayanamsha: String?

    public init(
        male: BirthData,
        female: BirthData,
        name: String? = nil,
        partnerName: String? = nil,
        place: String? = nil,
        ayanamsha: String? = "LAHIRI"
    ) {
        self.male = male
        self.female = female
        self.name = name
        self.partnerName = partnerName
        self.place = place
        self.ayanamsha = ayanamsha
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: DynamicCodingKey.self)
        for (key, value) in male.coreFields(prefix: "m_") {
            try container.encodeAny(value, forKey: DynamicCodingKey(key))
        }
        for (key, value) in female.coreFields(prefix: "f_") {
            try container.encodeAny(value, forKey: DynamicCodingKey(key))
        }
        if let ayanamsha {
            try container.encode(ayanamsha, forKey: DynamicCodingKey("ayanamsha"))
        }
    }

    private enum CodingKeys: String, CodingKey {
        case male, female, name, partnerName = "partner_name", place, ayanamsha
    }
}

/// Paired birth data for Western synastry / composite endpoints.
public struct CoupleBirthData: Codable, Sendable {
    public let person1: BirthData
    public let person2: BirthData
    public let name: String?
    public let partnerName: String?
    public let place: String?

    public init(
        person1: BirthData,
        person2: BirthData,
        name: String? = nil,
        partnerName: String? = nil,
        place: String? = nil
    ) {
        self.person1 = person1
        self.person2 = person2
        self.name = name
        self.partnerName = partnerName
        self.place = place
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: DynamicCodingKey.self)
        for (key, value) in person1.coreFields(prefix: "p_") {
            try container.encodeAny(value, forKey: DynamicCodingKey(key))
        }
        for (key, value) in person2.coreFields(prefix: "s_") {
            try container.encodeAny(value, forKey: DynamicCodingKey(key))
        }
    }

    private enum CodingKeys: String, CodingKey {
        case person1, person2, name, partnerName = "partner_name", place
    }
}

// MARK: - Internal helpers

extension BirthData {
    internal var coreFieldPairs: [(String, Any)] {
        [
            ("day", day),
            ("month", month),
            ("year", year),
            ("hour", hour),
            ("min", min),
            ("lat", lat),
            ("lon", lon),
            ("tzone", tzone),
        ]
    }

    internal func coreFields(prefix: String = "") -> [String: Any] {
        Dictionary(uniqueKeysWithValues: coreFieldPairs.map { ("\(prefix)\($0.0)", $0.1) })
    }
}

private struct DynamicCodingKey: CodingKey {
    let stringValue: String
    let intValue: Int? = nil

    init(_ stringValue: String) {
        self.stringValue = stringValue
    }

    init?(stringValue: String) {
        self.init(stringValue)
    }

    init?(intValue: Int) {
        return nil
    }
}

private extension KeyedEncodingContainer where Key == DynamicCodingKey {
    mutating func encodeAny(_ value: Any, forKey key: DynamicCodingKey) throws {
        switch value {
        case let value as String:
            try encode(value, forKey: key)
        case let value as Int:
            try encode(value, forKey: key)
        case let value as Double:
            try encode(value, forKey: key)
        case let value as Bool:
            try encode(value, forKey: key)
        default:
            break
        }
    }
}
