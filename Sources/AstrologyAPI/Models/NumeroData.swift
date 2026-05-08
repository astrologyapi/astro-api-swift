import Foundation

/// Input data for numerology endpoints.
public struct NumeroData: Codable, Sendable {
    /// Day of birth (1–31).
    public let day: Int
    /// Month of birth (1–12).
    public let month: Int
    /// Four-digit birth year (e.g. 1990).
    public let year: Int
    /// Full name used for numerological calculation (optional for some endpoints).
    public let name: String?

    public init(day: Int, month: Int, year: Int, name: String? = nil) {
        self.day = day
        self.month = month
        self.year = year
        self.name = name
    }

    // MARK: Decoding — test-data JSON files store the field as "name"
    private enum DecodingKeys: String, CodingKey {
        case day, month, year, name
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: DecodingKeys.self)
        day   = try container.decode(Int.self,    forKey: .day)
        month = try container.decode(Int.self,    forKey: .month)
        year  = try container.decode(Int.self,    forKey: .year)
        name  = try container.decodeIfPresent(String.self, forKey: .name)
    }

    // MARK: Encoding — the live API expects these various key combinations for different endpoints
    private enum EncodingKeys: String, CodingKey {
        case day, month, year, name, date
        case fullNameUnderscore = "full_name"
        case fullNameSpace = "full name"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: EncodingKeys.self)
        try container.encode(day,   forKey: .day)
        try container.encode(day,   forKey: .date) // Redundant "date" field
        try container.encode(month, forKey: .month)
        try container.encode(year,  forKey: .year)
        if let name {
            try container.encode(name, forKey: .name)               // Literal "name"
            try container.encode(name, forKey: .fullNameUnderscore) // "full_name"
            try container.encode(name, forKey: .fullNameSpace)      // "full name"
        }
    }
}

extension NumeroData: HTTPRequestBodyConvertible {
    func encodedRequestBody() throws -> EncodedRequestBody {
        var fields: [String: String] = [
            "day": String(day),
            "month": String(month),
            "year": String(year),
            "date": String(day) // Redundant "date" field
        ]
        
        if let name {
            fields["name"] = name
            fields["full_name"] = name
            fields["full name"] = name
        }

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
