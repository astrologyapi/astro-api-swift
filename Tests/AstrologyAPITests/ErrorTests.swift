import XCTest
@testable import AstrologyAPI

final class ErrorTests: XCTestCase {

    // MARK: - Error factory from HTTP status codes

    func testAuthenticationErrorOn401() {
        let err = AstrologyAPIError.from(statusCode: 401, data: Fixtures.errorResponse401)
        guard case .authenticationError(let message, let code) = err else {
            XCTFail("Expected authenticationError, got \(err)"); return
        }
        XCTAssertEqual(code, 401)
        XCTAssertFalse(message.isEmpty)
    }

    func testValidationErrorOn400() {
        let err = AstrologyAPIError.from(statusCode: 400, data: Data())
        guard case .validationError(_, let code, _) = err else {
            XCTFail("Expected validationError"); return
        }
        XCTAssertEqual(code, 400)
    }

    func testValidationErrorOn422() {
        let err = AstrologyAPIError.from(statusCode: 422, data: Data())
        guard case .validationError(_, let code, _) = err else {
            XCTFail("Expected validationError"); return
        }
        XCTAssertEqual(code, 422)
    }

    func testQuotaExceededOn402() {
        let err = AstrologyAPIError.from(statusCode: 402, data: Fixtures.errorResponse402)
        guard case .quotaExceededError(_, let code) = err else {
            XCTFail("Expected quotaExceededError"); return
        }
        XCTAssertEqual(code, 402)
    }

    func testRateLimitOn429WithRetryAfter() {
        let err = AstrologyAPIError.from(
            statusCode: 429,
            data: Fixtures.errorResponse429,
            retryAfter: 30.0
        )
        guard case .rateLimitError(_, let code, let after) = err else {
            XCTFail("Expected rateLimitError"); return
        }
        XCTAssertEqual(code, 429)
        XCTAssertEqual(after, 30.0)
    }

    func testRateLimitOn429WithoutRetryAfter() {
        let err = AstrologyAPIError.from(statusCode: 429, data: Fixtures.errorResponse429)
        guard case .rateLimitError(_, _, let after) = err else {
            XCTFail("Expected rateLimitError"); return
        }
        XCTAssertNil(after)
    }

    func testPlanRestrictedOn403() {
        let err = AstrologyAPIError.from(statusCode: 403, data: Data())
        guard case .planRestrictedError(_, let code) = err else {
            XCTFail("Expected planRestrictedError"); return
        }
        XCTAssertEqual(code, 403)
    }

    func testNotFoundOn404() {
        let err = AstrologyAPIError.from(statusCode: 404, data: Data())
        guard case .notFoundError(_, let code) = err else {
            XCTFail("Expected notFoundError"); return
        }
        XCTAssertEqual(code, 404)
    }

    func testServerErrorOn500() {
        let err = AstrologyAPIError.from(statusCode: 500, data: Data())
        guard case .serverError(_, let code, _) = err else {
            XCTFail("Expected serverError"); return
        }
        XCTAssertEqual(code, 500)
    }

    // MARK: - Status code accessor

    func testStatusCodeProperty() {
        XCTAssertEqual(
            AstrologyAPIError.from(statusCode: 401, data: Data()).statusCode, 401
        )
        XCTAssertNil(
            AstrologyAPIError.networkError(message: "No connection", underlying: URLError(.notConnectedToInternet)).statusCode
        )
    }

    // MARK: - LocalizedError descriptions

    func testErrorDescriptionIsNotEmpty() {
        let errors: [AstrologyAPIError] = [
            .authenticationError(message: "bad key", statusCode: 401),
            .validationError(message: "missing field", statusCode: 400, data: [:]),
            .quotaExceededError(message: "limit reached", statusCode: 402),
            .planRestrictedError(message: "upgrade needed", statusCode: 403),
            .rateLimitError(message: "slow down", statusCode: 429, retryAfter: 5),
            .notFoundError(message: "not found", statusCode: 404),
            .serverError(message: "oops", statusCode: 500, data: nil),
            .networkError(message: "offline", underlying: URLError(.notConnectedToInternet)),
            .decodingError(message: "bad json", underlying: URLError(.cannotParseResponse)),
        ]
        for error in errors {
            XCTAssertFalse(
                (error.errorDescription ?? "").isEmpty,
                "errorDescription should not be empty for \(error)"
            )
        }
    }

    // MARK: - Message extraction from API response body

    func testExtractsMessageFromAPIResponse() {
        let err = AstrologyAPIError.from(statusCode: 401, data: Fixtures.errorResponse401)
        XCTAssertTrue(
            err.errorDescription?.contains("Invalid API key") == true,
            "Should include the API message: \(err.errorDescription ?? "")"
        )
    }
}
