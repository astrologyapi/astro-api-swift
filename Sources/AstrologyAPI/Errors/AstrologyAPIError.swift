import Foundation

// MARK: - Base Error

/// The root error type thrown by all AstrologyAPI SDK methods.
public enum AstrologyAPIError: Error, LocalizedError, Sendable {

    /// The API key or user ID is invalid or missing.
    case authenticationError(message: String, statusCode: Int)

    /// One or more request parameters failed validation.
    case validationError(message: String, statusCode: Int, data: [String: String])

    /// Your monthly or daily API quota has been exhausted.
    case quotaExceededError(message: String, statusCode: Int)

    /// The requested endpoint is not available on your current plan.
    case planRestrictedError(message: String, statusCode: Int)

    /// Too many requests — honour `retryAfter` seconds before retrying.
    case rateLimitError(message: String, statusCode: Int, retryAfter: TimeInterval?)

    /// The requested resource or endpoint was not found.
    case notFoundError(message: String, statusCode: Int)

    /// An unexpected server-side error occurred (5xx).
    case serverError(message: String, statusCode: Int, data: Data?)

    /// A network-level error (no connectivity, timeout, TLS failure, etc.).
    case networkError(message: String, underlying: Error)

    /// The server returned a response that could not be decoded.
    case decodingError(message: String, underlying: Error)

    // MARK: LocalizedError

    public var errorDescription: String? {
        switch self {
        case .authenticationError(let m, _):       return "Authentication error: \(m)"
        case .validationError(let m, _, _):         return "Validation error: \(m)"
        case .quotaExceededError(let m, _):         return "Quota exceeded: \(m)"
        case .planRestrictedError(let m, _):        return "Plan restricted: \(m)"
        case .rateLimitError(let m, _, let after):
            if let after { return "Rate limited: \(m) — retry after \(Int(after))s" }
            return "Rate limited: \(m)"
        case .notFoundError(let m, _):              return "Not found: \(m)"
        case .serverError(let m, let code, _):      return "Server error \(code): \(m)"
        case .networkError(let m, _):               return "Network error: \(m)"
        case .decodingError(let m, _):              return "Decoding error: \(m)"
        }
    }

    /// The HTTP status code, if applicable.
    public var statusCode: Int? {
        switch self {
        case .authenticationError(_, let c):    return c
        case .validationError(_, let c, _):     return c
        case .quotaExceededError(_, let c):      return c
        case .planRestrictedError(_, let c):     return c
        case .rateLimitError(_, let c, _):       return c
        case .notFoundError(_, let c):           return c
        case .serverError(_, let c, _):          return c
        case .networkError, .decodingError:      return nil
        }
    }
}

// MARK: - Internal factory

extension AstrologyAPIError {

    /// Maps an HTTP response + body data into the appropriate typed error.
    static func from(
        statusCode: Int,
        data: Data,
        retryAfter: TimeInterval? = nil
    ) -> AstrologyAPIError {
        // Try to extract a human-readable message from the response body.
        let message = extractMessage(from: data) ?? HTTPURLResponse.localizedString(forStatusCode: statusCode)

        switch statusCode {
        case 400, 422:
            return .validationError(message: message, statusCode: statusCode, data: [:])
        case 401:
            return .authenticationError(message: message, statusCode: statusCode)
        case 402:
            return .quotaExceededError(message: message, statusCode: statusCode)
        case 403:
            return .planRestrictedError(message: message, statusCode: statusCode)
        case 404:
            return .notFoundError(message: message, statusCode: statusCode)
        case 429:
            return .rateLimitError(message: message, statusCode: statusCode, retryAfter: retryAfter)
        default:
            return .serverError(message: message, statusCode: statusCode, data: data)
        }
    }

    private static func extractMessage(from data: Data) -> String? {
        guard
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return nil }

        return (json["message"] as? String)
            ?? (json["error"] as? String)
            ?? (json["msg"] as? String)
    }
}
