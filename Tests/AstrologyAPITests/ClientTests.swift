import XCTest
@testable import AstrologyAPI

// MARK: - Mock URLProtocol

/// Intercepts all URLSession requests made during tests.
final class MockURLProtocol: URLProtocol {

    /// Shared response table: endpoint path suffix → (statusCode, Data, headers).
    nonisolated(unsafe) static var handlers: [(String) -> (Int, Data, [String: String])?] = []

    static func reset() { handlers.removeAll() }

    static func stub(
        containing substring: String,
        status: Int = 200,
        data: Data,
        headers: [String: String] = [:]
    ) {
        handlers.append { url in
            url.contains(substring) ? (status, data, headers) : nil
        }
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let urlString = request.url?.absoluteString ?? ""
        let (status, data, headers) = Self.handlers
            .lazy
            .compactMap { $0(urlString) }
            .first ?? (500, Data(), [:])

        var responseHeaders = headers
        if responseHeaders["Content-Type"] == nil {
            responseHeaders["Content-Type"] = "application/json"
        }

        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: status,
            httpVersion: "HTTP/1.1",
            headerFields: responseHeaders
        )!

        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: data)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

// MARK: - Test helpers

extension XCTestCase {

    /// Creates a URLSession backed by `MockURLProtocol` and a test `AstrologyAPI` client.
    func makeTestClient(
        apiKey: String = "test-key-123",
        language: Language? = nil
    ) -> AstrologyAPI {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: config)

        return AstrologyAPI(
            configuration: AstrologyAPIConfiguration(
                userId: "test-user",
                apiKey: apiKey,
                language: language,
                maxRetries: 0,   // no retries in unit tests
                urlSession: session
            )
        )
    }

    func capturedBody(from request: URLRequest?) -> Data? {
        if let body = request?.httpBody {
            return body
        }
        guard let stream = request?.httpBodyStream else {
            return nil
        }

        stream.open()
        defer { stream.close() }

        var data = Data()
        let bufferSize = 4096
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: bufferSize)
        defer { buffer.deallocate() }

        while stream.hasBytesAvailable {
            let count = stream.read(buffer, maxLength: bufferSize)
            if count <= 0 { break }
            data.append(buffer, count: count)
        }

        return data
    }
}

// MARK: - ClientTests

final class ClientTests: XCTestCase {

    override func setUp() {
        super.setUp()
        MockURLProtocol.reset()
    }

    // MARK: - Initialization

    func testClientInitialisesWithConfiguration() {
        let client = makeTestClient(apiKey: "my-key")
        XCTAssertEqual(client.configuration.apiKey, "my-key")
        XCTAssertEqual(client.configuration.version, "v1")
    }

    func testAllNamespacesAreAccessible() {
        let client = makeTestClient()
        // Ensure lazy properties initialize without crashing
        XCTAssertNotNil(client.vedic)
        XCTAssertNotNil(client.kp)
        XCTAssertNotNil(client.lalKitab)
        XCTAssertNotNil(client.western)
        XCTAssertNotNil(client.westernTransit)
        XCTAssertNotNil(client.horoscopes)
        XCTAssertNotNil(client.numerology)
        XCTAssertNotNil(client.tarot)
        XCTAssertNotNil(client.chinese)
        XCTAssertNotNil(client.pdf)
        XCTAssertNotNil(client.location)
    }

    // MARK: - Successful requests

    func testVedicGetBirthDetailsSuccess() async throws {
        MockURLProtocol.stub(
            containing: "birth_details",
            status: 200,
            data: Fixtures.birthDetailsResponse
        )

        let client = makeTestClient()
        let result = try await client.vedic.getBirthDetails(Fixtures.mumbai)

        XCTAssertEqual(result["sun_sign"] as? String, "Taurus")
        XCTAssertEqual(result["moon_sign"] as? String, "Scorpio")
    }

    func testLocationGetGeoDetailsSuccess() async throws {
        let geo: Data = {
            let json: [[String: Any]] = [
                ["name": "Mumbai", "lat": 19.0760, "lon": 72.8777, "timezone": "Asia/Kolkata"]
            ]
            return try! JSONSerialization.data(withJSONObject: json)
        }()

        MockURLProtocol.stub(containing: "geo_details", status: 200, data: geo)

        let client = makeTestClient()
        let results = try await client.location.getGeoDetails(place: "Mumbai")

        XCTAssertFalse(results.isEmpty)
        if let first = results.first as? [String: Any] {
            XCTAssertEqual(first["name"] as? String, "Mumbai")
        }
    }

    func testLocationGetGeoDetailsIncludesMaxRows() async throws {
        final class CapturingProtocol: URLProtocol {
            nonisolated(unsafe) static var captured: URLRequest?

            override class func canInit(with request: URLRequest) -> Bool { true }
            override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

            override func startLoading() {
                Self.captured = request
                let response = HTTPURLResponse(
                    url: request.url!,
                    statusCode: 200,
                    httpVersion: nil,
                    headerFields: ["Content-Type": "application/json"]
                )!
                client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
                client?.urlProtocol(self, didLoad: Data("[]".utf8))
                client?.urlProtocolDidFinishLoading(self)
            }

            override func stopLoading() {}
        }

        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [CapturingProtocol.self]
        let session = URLSession(configuration: config)
        let client = AstrologyAPI(configuration: AstrologyAPIConfiguration(
            userId: "uid", apiKey: "ak-secret-key", maxRetries: 0, urlSession: session
        ))

        _ = try await client.location.getGeoDetails(place: "Mumbai", maxRows: 6)

        let body = try XCTUnwrap(capturedBody(from: CapturingProtocol.captured))
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: body) as? [String: Any])
        XCTAssertEqual(json["place"] as? String, "Mumbai")
        XCTAssertEqual(json["maxRows"] as? Int, 6)
    }

    func testHoroscopeGetDailySuccess() async throws {
        let response: Data = {
            let json: [String: Any] = ["date": "2026-04-05", "prediction": "A great day ahead."]
            return try! JSONSerialization.data(withJSONObject: json)
        }()

        MockURLProtocol.stub(containing: "sun_sign_prediction/daily/aries", status: 200, data: response)

        let client = makeTestClient()
        let result = try await client.horoscopes.getDaily(zodiac: .aries)
        XCTAssertEqual(result["prediction"] as? String, "A great day ahead.")
    }

    // MARK: - Error mapping

    func testThrowsAuthenticationErrorOn401() async {
        MockURLProtocol.stub(
            containing: "birth_details",
            status: 401,
            data: Fixtures.errorResponse401
        )

        let client = makeTestClient()
        do {
            _ = try await client.vedic.getBirthDetails(Fixtures.mumbai)
            XCTFail("Expected authenticationError to be thrown")
        } catch let error as AstrologyAPIError {
            guard case .authenticationError = error else {
                XCTFail("Wrong error type: \(error)"); return
            }
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }

    func testThrowsRateLimitErrorOn429() async {
        MockURLProtocol.stub(
            containing: "birth_details",
            status: 429,
            data: Fixtures.errorResponse429,
            headers: ["Retry-After": "60"]
        )

        let client = makeTestClient()
        do {
            _ = try await client.vedic.getBirthDetails(Fixtures.mumbai)
            XCTFail("Expected rateLimitError to be thrown")
        } catch let error as AstrologyAPIError {
            guard case .rateLimitError(_, _, let retryAfter) = error else {
                XCTFail("Wrong error type: \(error)"); return
            }
            XCTAssertEqual(retryAfter, 60.0)
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }

    func testThrowsQuotaExceededErrorOn402() async {
        MockURLProtocol.stub(
            containing: "planets",
            status: 402,
            data: Fixtures.errorResponse402
        )

        let client = makeTestClient()
        do {
            _ = try await client.vedic.getPlanets(Fixtures.mumbai)
            XCTFail("Expected quotaExceededError to be thrown")
        } catch let error as AstrologyAPIError {
            guard case .quotaExceededError = error else {
                XCTFail("Wrong error type: \(error)"); return
            }
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }

    // MARK: - Request correctness

    func testHeaderAuthIsUsedForAKPrefixedKeys() async throws {
        var capturedRequest: URLRequest?

        MockURLProtocol.handlers.append { url in
            (200, Fixtures.birthDetailsResponse, [:])
        }

        // Swizzle handler to capture the request
        final class CapturingProtocol: URLProtocol {
            nonisolated(unsafe) static var captured: URLRequest?

            override class func canInit(with request: URLRequest) -> Bool { true }
            override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

            override func startLoading() {
                Self.captured = request
                let response = HTTPURLResponse(
                    url: request.url!,
                    statusCode: 200,
                    httpVersion: nil,
                    headerFields: ["Content-Type": "application/json"]
                )!
                client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
                client?.urlProtocol(self, didLoad: Fixtures.birthDetailsResponse)
                client?.urlProtocolDidFinishLoading(self)
            }
            override func stopLoading() {}
        }

        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [CapturingProtocol.self]
        let session = URLSession(configuration: config)
        let client = AstrologyAPI(configuration: AstrologyAPIConfiguration(
            userId: "uid", apiKey: "ak-secret-key", maxRetries: 0, urlSession: session
        ))

        _ = try await client.vedic.getBirthDetails(Fixtures.mumbai)
        capturedRequest = CapturingProtocol.captured

        let apiKey = capturedRequest?.value(forHTTPHeaderField: "x-astrologyapi-key")
        XCTAssertEqual(apiKey, "ak-secret-key")
        XCTAssertNil(capturedRequest?.value(forHTTPHeaderField: "Authorization"))

        let ua = capturedRequest?.value(forHTTPHeaderField: "User-Agent") ?? ""
        XCTAssertTrue(ua.hasPrefix("astrologyapi-swift/"), "User-Agent should start with astrologyapi-swift/")
    }

    func testBasicAuthIsUsedForLegacyKeys() async throws {
        final class CapturingProtocol: URLProtocol {
            nonisolated(unsafe) static var captured: URLRequest?

            override class func canInit(with request: URLRequest) -> Bool { true }
            override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

            override func startLoading() {
                Self.captured = request
                let response = HTTPURLResponse(
                    url: request.url!,
                    statusCode: 200,
                    httpVersion: nil,
                    headerFields: ["Content-Type": "application/json"]
                )!
                client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
                client?.urlProtocol(self, didLoad: Fixtures.birthDetailsResponse)
                client?.urlProtocolDidFinishLoading(self)
            }

            override func stopLoading() {}
        }

        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [CapturingProtocol.self]
        let session = URLSession(configuration: config)
        let client = AstrologyAPI(configuration: AstrologyAPIConfiguration(
            userId: "uid", apiKey: "secret-key", maxRetries: 0, urlSession: session
        ))

        _ = try await client.vedic.getBirthDetails(Fixtures.mumbai)

        let auth = CapturingProtocol.captured?.value(forHTTPHeaderField: "Authorization")
        XCTAssertEqual(auth, "Basic \(Data("uid:secret-key".utf8).base64EncodedString())")
        XCTAssertNil(CapturingProtocol.captured?.value(forHTTPHeaderField: "x-astrologyapi-key"))
    }

    func testLanguageHeaderIsSentWhenConfigured() async throws {
        final class CapturingProtocol2: URLProtocol {
            nonisolated(unsafe) static var captured: URLRequest?
            override class func canInit(with request: URLRequest) -> Bool { true }
            override class func canonicalRequest(for r: URLRequest) -> URLRequest { r }
            override func startLoading() {
                Self.captured = request
                let r = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil,
                                        headerFields: ["Content-Type": "application/json"])!
                client?.urlProtocol(self, didReceive: r, cacheStoragePolicy: .notAllowed)
                client?.urlProtocol(self, didLoad: Fixtures.birthDetailsResponse)
                client?.urlProtocolDidFinishLoading(self)
            }
            override func stopLoading() {}
        }

        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [CapturingProtocol2.self]
        let session = URLSession(configuration: config)
        let client = AstrologyAPI(configuration: AstrologyAPIConfiguration(
            apiKey: "key", language: .hindi, maxRetries: 0, urlSession: session
        ))

        _ = try await client.vedic.getBirthDetails(Fixtures.mumbai)
        let lang = CapturingProtocol2.captured?.value(forHTTPHeaderField: "Accept-Language")
        XCTAssertEqual(lang, "hi")
    }

    func testWesternFriendshipUsesFlattenedCouplePayload() async throws {
        final class CapturingProtocol: URLProtocol {
            nonisolated(unsafe) static var captured: URLRequest?

            override class func canInit(with request: URLRequest) -> Bool { true }
            override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

            override func startLoading() {
                Self.captured = request
                let response = HTTPURLResponse(
                    url: request.url!,
                    statusCode: 200,
                    httpVersion: nil,
                    headerFields: ["Content-Type": "application/json"]
                )!
                client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
                client?.urlProtocol(self, didLoad: Fixtures.birthDetailsResponse)
                client?.urlProtocolDidFinishLoading(self)
            }

            override func stopLoading() {}
        }

        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [CapturingProtocol.self]
        let session = URLSession(configuration: config)
        let client = AstrologyAPI(configuration: AstrologyAPIConfiguration(
            userId: "uid", apiKey: "ak-secret-key", maxRetries: 0, urlSession: session
        ))

        _ = try await client.western.getFriendship(Fixtures.coupleData)

        let body = try XCTUnwrap(capturedBody(from: CapturingProtocol.captured))
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: body) as? [String: Any])
        XCTAssertNotNil(json["p_day"])
        XCTAssertNotNil(json["s_day"])
        XCTAssertNil(json["person1"])
        XCTAssertTrue(CapturingProtocol.captured?.url?.absoluteString.contains("friendship_report/tropical") == true)
    }

    func testKPHoroscopeIncludesAyanamshaAndAspects() async throws {
        final class CapturingProtocol: URLProtocol {
            nonisolated(unsafe) static var captured: URLRequest?

            override class func canInit(with request: URLRequest) -> Bool { true }
            override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

            override func startLoading() {
                Self.captured = request
                let response = HTTPURLResponse(
                    url: request.url!,
                    statusCode: 200,
                    httpVersion: nil,
                    headerFields: ["Content-Type": "application/json"]
                )!
                client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
                client?.urlProtocol(self, didLoad: Fixtures.birthDetailsResponse)
                client?.urlProtocolDidFinishLoading(self)
            }

            override func stopLoading() {}
        }

        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [CapturingProtocol.self]
        let session = URLSession(configuration: config)
        let client = AstrologyAPI(configuration: AstrologyAPIConfiguration(
            userId: "uid", apiKey: "ak-secret-key", maxRetries: 0, urlSession: session
        ))

        _ = try await client.kp.getHoroscope(Fixtures.mumbai, ayanamsha: "LAHIRI", aspects: true)

        XCTAssertEqual(
            CapturingProtocol.captured?.value(forHTTPHeaderField: "Content-Type"),
            "application/x-www-form-urlencoded"
        )

        let body = String(data: try XCTUnwrap(capturedBody(from: CapturingProtocol.captured)), encoding: .utf8) ?? ""
        XCTAssertTrue(body.contains("ayanamsha=LAHIRI"))
        XCTAssertTrue(body.contains("aspects=true"))
    }

    func testNakshatraReportIncludesGenderAndAyanamsha() async throws {
        final class CapturingProtocol: URLProtocol {
            nonisolated(unsafe) static var captured: URLRequest?

            override class func canInit(with request: URLRequest) -> Bool { true }
            override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

            override func startLoading() {
                Self.captured = request
                let response = HTTPURLResponse(
                    url: request.url!,
                    statusCode: 200,
                    httpVersion: nil,
                    headerFields: ["Content-Type": "application/json"]
                )!
                client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
                client?.urlProtocol(self, didLoad: Fixtures.birthDetailsResponse)
                client?.urlProtocolDidFinishLoading(self)
            }

            override func stopLoading() {}
        }

        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [CapturingProtocol.self]
        let session = URLSession(configuration: config)
        let client = AstrologyAPI(configuration: AstrologyAPIConfiguration(
            userId: "uid", apiKey: "ak-secret-key", maxRetries: 0, urlSession: session
        ))

        let birth = BirthData(
            day: 10,
            month: 5,
            year: 1990,
            hour: 19,
            min: 55,
            lat: 19.20,
            lon: 72.83,
            tzone: 5.5,
            gender: "male"
        )

        _ = try await client.vedic.getNakshatraReport(birth, ayanamsha: "LAHIRI")

        let body = try XCTUnwrap(capturedBody(from: CapturingProtocol.captured))
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: body) as? [String: Any])
        XCTAssertEqual(json["gender"] as? String, "male")
        XCTAssertEqual(json["ayanamsha"] as? String, "LAHIRI")
    }

    func testLalKitabPlanetsIncludesAyanamshaAndFormEncoding() async throws {
        final class CapturingProtocol: URLProtocol {
            nonisolated(unsafe) static var captured: URLRequest?

            override class func canInit(with request: URLRequest) -> Bool { true }
            override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

            override func startLoading() {
                Self.captured = request
                let response = HTTPURLResponse(
                    url: request.url!,
                    statusCode: 200,
                    httpVersion: nil,
                    headerFields: ["Content-Type": "application/json"]
                )!
                client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
                client?.urlProtocol(self, didLoad: Fixtures.birthDetailsResponse)
                client?.urlProtocolDidFinishLoading(self)
            }

            override func stopLoading() {}
        }

        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [CapturingProtocol.self]
        let session = URLSession(configuration: config)
        let client = AstrologyAPI(configuration: AstrologyAPIConfiguration(
            userId: "uid", apiKey: "ak-secret-key", maxRetries: 0, urlSession: session
        ))

        _ = try await client.lalKitab.getPlanets(Fixtures.mumbai)

        XCTAssertEqual(
            CapturingProtocol.captured?.value(forHTTPHeaderField: "Content-Type"),
            "application/x-www-form-urlencoded"
        )

        let body = String(data: try XCTUnwrap(capturedBody(from: CapturingProtocol.captured)), encoding: .utf8) ?? ""
        XCTAssertTrue(body.contains("ayanamsha=LAHIRI"))
        XCTAssertTrue(body.contains("day=10"))
    }

    func testWesternSolarReturnPDFUsesFormEncoding() async throws {
        final class CapturingProtocol: URLProtocol {
            nonisolated(unsafe) static var captured: URLRequest?

            override class func canInit(with request: URLRequest) -> Bool { true }
            override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

            override func startLoading() {
                Self.captured = request
                let response = HTTPURLResponse(
                    url: request.url!,
                    statusCode: 200,
                    httpVersion: nil,
                    headerFields: ["Content-Type": "application/pdf"]
                )!
                client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
                client?.urlProtocol(self, didLoad: Data("%PDF-1.4".utf8))
                client?.urlProtocolDidFinishLoading(self)
            }

            override func stopLoading() {}
        }

        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [CapturingProtocol.self]
        let session = URLSession(configuration: config)
        let client = AstrologyAPI(configuration: AstrologyAPIConfiguration(
            userId: "uid", apiKey: "ak-secret-key", language: .english, maxRetries: 0, urlSession: session
        ))

        let richBirth = BirthData(
            day: 10,
            month: 5,
            year: 1990,
            hour: 19,
            min: 55,
            lat: 19.20,
            lon: 72.83,
            tzone: 5.5,
            name: "Aarav Mehta",
            place: "Mumbai"
        )

        _ = try await client.pdf.western.getSolarReturn(richBirth, solarYear: 2026, branding: Fixtures.branding)

        XCTAssertEqual(
            CapturingProtocol.captured?.value(forHTTPHeaderField: "Content-Type"),
            "application/x-www-form-urlencoded"
        )
        let body = String(data: try XCTUnwrap(capturedBody(from: CapturingProtocol.captured)), encoding: .utf8) ?? ""
        XCTAssertTrue(body.contains("solar_year=2026"))
        XCTAssertTrue(body.contains("minute=55"))
        XCTAssertTrue(body.contains("latitude=19.2"))
        XCTAssertTrue(body.contains("name=Aarav%20Mehta") || body.contains("name=Aarav Mehta"))
    }
}
