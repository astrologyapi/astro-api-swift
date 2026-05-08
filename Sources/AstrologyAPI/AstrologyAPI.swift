import Foundation

/// The main entry point for the AstrologyAPI Swift SDK.
///
/// Create one instance per application and reuse it — it is fully `Sendable`
/// and safe to use from any Swift concurrency context.
///
/// ## Quick start
///
/// ```swift
/// import AstrologyAPI
///
/// let client = AstrologyAPI(
///     configuration: AstrologyAPIConfiguration(
///         userId: "your_user_id",
///         apiKey:  "your_api_key"
///     )
/// )
///
/// let birthData = BirthData(
///     day: 10, month: 5, year: 1990,
///     hour: 19, min: 55,
///     lat: 19.20, lon: 72.83, tzone: 5.5
/// )
///
/// let chart = try await client.vedic.getChart(.d1, data: birthData)
/// print(chart)
/// ```
///
/// ## Environment variable configuration
///
/// ```sh
/// export ASTROLOGYAPI_USER_ID="your_user_id"
/// export ASTROLOGYAPI_API_KEY="your_api_key"
/// ```
///
/// ```swift
/// let client = AstrologyAPI() // picks up env vars automatically
/// ```
public final class AstrologyAPI: Sendable {

    // MARK: - Configuration

    /// The configuration this client was initialised with.
    public let configuration: AstrologyAPIConfiguration

    // MARK: - Private HTTP layer (immutable after init → Sendable-safe)

    private let http: HTTPClient

    // MARK: - Namespaces (created eagerly at init — all immutable, all Sendable)

    /// Vedic (Parashari & Jaimini) astrology — 55 endpoints.
    public let vedic: VedicNamespace

    /// Krishnamurti Paddhati (KP) system — 6 endpoints.
    public let kp: KPNamespace

    /// Lal Kitab system — 5 endpoints.
    public let lalKitab: LalKitabNamespace

    /// Western (Tropical) astrology — 30 endpoints.
    public let western: WesternNamespace

    /// Western transit calculations — 5 endpoints.
    public let westernTransit: WesternTransitNamespace

    /// Daily / weekly / monthly sun-sign predictions — 8 endpoints.
    public let horoscopes: HoroscopesNamespace

    /// Numerology — Vedic & Western — 17 endpoints.
    public let numerology: NumerologyNamespace

    /// Tarot card readings — 2 endpoints.
    public let tarot: TarotNamespace

    /// Chinese zodiac — 2 endpoints.
    public let chinese: ChineseNamespace

    /// PDF report generation — 8 endpoints with optional white-label branding.
    public let pdf: PDFNamespace

    /// Geographic & timezone utilities — 2 endpoints.
    public let location: LocationNamespace

    // MARK: - Initialisers

    /// Creates an `AstrologyAPI` client with the supplied configuration.
    public init(configuration: AstrologyAPIConfiguration) {
        self.configuration = configuration
        let h = HTTPClient(config: configuration)
        self.http          = h
        self.vedic          = VedicNamespace(http: h)
        self.kp             = KPNamespace(http: h)
        self.lalKitab       = LalKitabNamespace(http: h)
        self.western        = WesternNamespace(http: h)
        self.westernTransit = WesternTransitNamespace(http: h)
        self.horoscopes     = HoroscopesNamespace(http: h)
        self.numerology     = NumerologyNamespace(http: h)
        self.tarot          = TarotNamespace(http: h)
        self.chinese        = ChineseNamespace(http: h)
        self.pdf            = PDFNamespace(http: h, defaultBranding: configuration.pdfBranding)
        self.location       = LocationNamespace(http: h)
    }

    /// Creates an `AstrologyAPI` client using environment variables for credentials.
    ///
    /// Reads `ASTROLOGYAPI_USER_ID` and `ASTROLOGYAPI_API_KEY` from the process environment.
    public convenience init() {
        self.init(configuration: AstrologyAPIConfiguration())
    }

    // MARK: - Escape hatch

    /// Sends a raw POST request to any endpoint not yet covered by a typed namespace.
    ///
    /// - Parameters:
    ///   - endpoint: The endpoint path, e.g. `"some_new_endpoint"`.
    ///   - body: An `Encodable` value to send as the JSON request body.
    ///   - usePDF: Set `true` to target the PDF base URL instead of the JSON one.
    /// - Returns: The raw `Data` response from the server.
    public func customRequest(
        endpoint: String,
        body: some Encodable,
        usePDF: Bool = false
    ) async throws -> Data {
        if usePDF {
            return try await http.postPDF(endpoint: endpoint, body: body)
        }
        let json = try await http.post(endpoint: endpoint, body: body)
        return try JSONSerialization.data(withJSONObject: json)
    }
}
