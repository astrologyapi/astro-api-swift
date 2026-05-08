import Foundation

struct EncodedRequestBody {
    let data: Data
    let contentType: String
}

protocol HTTPRequestBodyConvertible {
    func encodedRequestBody() throws -> EncodedRequestBody
}

// MARK: - Configuration

/// SDK-wide configuration passed to ``AstrologyAPI``.
public struct AstrologyAPIConfiguration: Sendable {
    /// Your AstrologyAPI user ID.
    /// Falls back to the `ASTROLOGYAPI_USER_ID` environment variable.
    public let userId: String

    /// Your AstrologyAPI secret key.
    /// Falls back to the `ASTROLOGYAPI_API_KEY` environment variable.
    public let apiKey: String

    /// API version path component. Defaults to `"v1"`.
    public let version: String

    /// Language for interpretation text in responses. Defaults to `nil` (API default: English).
    public let language: Language?

    /// Default PDF branding merged into every PDF request. Defaults to `nil`.
    public let pdfBranding: PDFBranding?

    /// Maximum number of retry attempts for transient errors. Defaults to `3`.
    public let maxRetries: Int

    /// Custom URLSession. Defaults to `URLSession.shared`.
    public let urlSession: URLSession

    public init(
        userId: String? = nil,
        apiKey: String? = nil,
        version: String = "v1",
        language: Language? = nil,
        pdfBranding: PDFBranding? = nil,
        maxRetries: Int = 3,
        urlSession: URLSession = .shared
    ) {
        self.userId = userId
            ?? ProcessInfo.processInfo.environment["ASTROLOGYAPI_USER_ID"]
            ?? ""
        self.apiKey = apiKey
            ?? ProcessInfo.processInfo.environment["ASTROLOGYAPI_API_KEY"]
            ?? ""
        self.version = version
        self.language = language
        self.pdfBranding = pdfBranding
        self.maxRetries = maxRetries
        self.urlSession = urlSession
    }
}

// MARK: - Internal HTTP client

/// Low-level HTTP executor. All SDK traffic goes through here.
final class HTTPClient: Sendable {

    // Base URLs
    private static let jsonBase = "https://json.astrologyapi.com"
    private static let pdfBase  = "https://pdf.astrologyapi.com"

    let config: AstrologyAPIConfiguration

    init(config: AstrologyAPIConfiguration) {
        self.config = config
    }

    // MARK: JSON requests

    /// Sends a POST to a JSON endpoint, returning the raw decoded `[String: Any]`.
    func post(endpoint: String, body: Encodable) async throws -> [String: Any] {
        let data = try await rawPost(
            base: Self.jsonBase,
            endpoint: endpoint,
            body: body,
            isPDF: false
        )
        guard
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else {
            throw AstrologyAPIError.decodingError(
                message: "Expected a JSON object from \(endpoint)",
                underlying: DecodingError.dataCorrupted(
                    DecodingError.Context(
                        codingPath: [],
                        debugDescription: "Top-level value is not a dictionary."
                    )
                )
            )
        }
        return json
    }

    /// Sends a POST to a JSON endpoint and decodes the response as `[Any]` (array).
    func postArray(endpoint: String, body: Encodable) async throws -> [Any] {
        let data = try await rawPost(
            base: Self.jsonBase,
            endpoint: endpoint,
            body: body,
            isPDF: false
        )
        guard
            let json = try? JSONSerialization.jsonObject(with: data) as? [Any]
        else {
            // Fall back: maybe it's a dict-wrapped array
            if let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                return [dict]
            }
            throw AstrologyAPIError.decodingError(
                message: "Expected a JSON array from \(endpoint)",
                underlying: DecodingError.dataCorrupted(
                    DecodingError.Context(codingPath: [], debugDescription: "Not an array.")
                )
            )
        }
        return json
    }

    // MARK: PDF requests

    /// Sends a POST to a PDF endpoint, returning raw `Data` (binary PDF).
    func postPDF(endpoint: String, body: Encodable) async throws -> Data {
        try await rawPost(
            base: Self.pdfBase,
            endpoint: endpoint,
            body: body,
            isPDF: true
        )
    }

    // MARK: Core

    private func rawPost(
        base: String,
        endpoint: String,
        body: Encodable,
        isPDF: Bool,
        attempt: Int = 1
    ) async throws -> Data {

        let urlString = "\(base)/\(config.version)/\(endpoint)"
        guard let url = URL(string: urlString) else {
            throw AstrologyAPIError.validationError(
                message: "Invalid URL: \(urlString)",
                statusCode: 0,
                data: [:]
            )
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(
            "astrologyapi-swift/\(SDKVersion.current)",
            forHTTPHeaderField: "User-Agent"
        )

        applyAuthentication(to: &request)

        if let language = config.language {
            request.setValue(language.rawValue, forHTTPHeaderField: "Accept-Language")
        }

        // Encode body
        do {
            let encodedBody = try encodeRequestBody(body)
            request.setValue(encodedBody.contentType, forHTTPHeaderField: "Content-Type")
            request.httpBody = encodedBody.data
        } catch {
            throw AstrologyAPIError.validationError(
                message: "Failed to encode request body: \(error.localizedDescription)",
                statusCode: 0,
                data: [:]
            )
        }

        // Execute
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await config.urlSession.data(for: request)
        } catch {
            // Network-level failures — retry if attempts remain
            if attempt <= config.maxRetries {
                try await Task.sleep(nanoseconds: backoffNanos(for: attempt))
                return try await rawPost(
                    base: base,
                    endpoint: endpoint,
                    body: body,
                    isPDF: isPDF,
                    attempt: attempt + 1
                )
            }
            throw AstrologyAPIError.networkError(
                message: error.localizedDescription,
                underlying: error
            )
        }

        guard let http = response as? HTTPURLResponse else {
            throw AstrologyAPIError.networkError(
                message: "Non-HTTP response received",
                underlying: URLError(.badServerResponse)
            )
        }

        let statusCode = http.statusCode

        switch statusCode {
        case 200 ..< 300:
            return data

        case 429:
            let retryAfter = retryAfterValue(from: http)
            throw AstrologyAPIError.from(
                statusCode: statusCode,
                data: data,
                retryAfter: retryAfter
            )

        case 500...:
            // Retry transient server errors
            if attempt <= config.maxRetries {
                try await Task.sleep(nanoseconds: backoffNanos(for: attempt))
                return try await rawPost(
                    base: base,
                    endpoint: endpoint,
                    body: body,
                    isPDF: isPDF,
                    attempt: attempt + 1
                )
            }
            throw AstrologyAPIError.from(statusCode: statusCode, data: data)

        default:
            throw AstrologyAPIError.from(statusCode: statusCode, data: data)
        }
    }

    // MARK: Helpers

    private func backoffNanos(for attempt: Int) -> UInt64 {
        // Exponential: 1s, 2s, 4s …
        let seconds = pow(2.0, Double(attempt - 1))
        return UInt64(seconds * 1_000_000_000)
    }

    private func retryAfterValue(from response: HTTPURLResponse) -> TimeInterval? {
        guard
            let raw = response.value(forHTTPHeaderField: "Retry-After"),
            let seconds = TimeInterval(raw)
        else { return nil }
        return seconds
    }

    private func applyAuthentication(to request: inout URLRequest) {
        if config.apiKey.contains("ak-") {
            request.setValue(config.apiKey, forHTTPHeaderField: "x-astrologyapi-key")
            return
        }

        let credentials = "\(config.userId):\(config.apiKey)"
        let encoded = Data(credentials.utf8).base64EncodedString()
        request.setValue("Basic \(encoded)", forHTTPHeaderField: "Authorization")
    }

    private func encodeRequestBody(_ body: Encodable) throws -> EncodedRequestBody {
        if let convertible = body as? HTTPRequestBodyConvertible {
            return try convertible.encodedRequestBody()
        }

        let encoder = JSONEncoder()
        let data = try encoder.encode(AnyEncodable(body))
        return EncodedRequestBody(data: data, contentType: "application/json")
    }
}

// MARK: - Type-erased Encodable helper

/// Wraps any `Encodable` value so it can be passed through a non-generic call chain.
private struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void

    init<T: Encodable>(_ value: T) {
        _encode = value.encode(to:)
    }

    func encode(to encoder: Encoder) throws {
        try _encode(encoder)
    }
}

// MARK: - SDK version constant

enum SDKVersion {
    static let current = "1.0.0"
}
