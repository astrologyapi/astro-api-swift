import XCTest
@testable import AstrologyAPI

final class ModelsTests: XCTestCase {

    // MARK: - BirthData encoding

    func testBirthDataEncodesCorrectly() throws {
        let data = Fixtures.mumbai
        let encoded = try JSONEncoder().encode(data)
        let json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: encoded) as? [String: Any]
        )

        XCTAssertEqual(json["day"] as? Int, 10)
        XCTAssertEqual(json["month"] as? Int, 5)
        XCTAssertEqual(json["year"] as? Int, 1990)
        XCTAssertEqual(json["hour"] as? Int, 19)
        XCTAssertEqual(json["min"] as? Int, 55)
        XCTAssertEqual((json["lat"] as? Double) ?? 0, 19.20, accuracy: 0.001)
        XCTAssertEqual((json["lon"] as? Double) ?? 0, 72.83, accuracy: 0.001)
        XCTAssertEqual((json["tzone"] as? Double) ?? 0, 5.5, accuracy: 0.001)
    }

    // MARK: - NumeroData encoding

    func testNumeroDataEncodesWithName() throws {
        let data = Fixtures.numeroData
        let encoded = try JSONEncoder().encode(data)
        let json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: encoded) as? [String: Any]
        )

        XCTAssertEqual(json["day"] as? Int, 10)
        XCTAssertEqual(json["name"] as? String, "John Doe")
    }

    func testNumeroDataOmitsNilName() throws {
        let data = NumeroData(day: 1, month: 1, year: 2000, name: nil)
        let encoded = try JSONEncoder().encode(data)
        let json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: encoded) as? [String: Any]
        )

        XCTAssertNil(json["name"], "name should not appear in JSON when nil")
    }

    // MARK: - PDFBranding encoding

    func testPDFBrandingUsesSnakeCaseKeys() throws {
        let branding = PDFBranding(
            logoUrl: "https://example.com/logo.png",
            companyName: "Test Corp",
            chartStyle: "north-indian"
        )
        let encoded = try JSONEncoder().encode(branding)
        let json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: encoded) as? [String: Any]
        )

        XCTAssertEqual(json["logo_url"] as? String, "https://example.com/logo.png")
        XCTAssertEqual(json["company_name"] as? String, "Test Corp")
        XCTAssertEqual(json["chart_style"] as? String, "north-indian")
        // Nil fields should be absent
        XCTAssertNil(json["domain_url"])
    }

    func testPDFBrandingAsDictionary() {
        let branding = PDFBranding(companyName: "Acme", domainUrl: "https://acme.com")
        let dict = branding.asDictionary()

        XCTAssertEqual(dict["company_name"], "Acme")
        XCTAssertEqual(dict["domain_url"], "https://acme.com")
        XCTAssertNil(dict["logo_url"])
    }

    // MARK: - Enum raw values

    func testChartIDRawValues() {
        XCTAssertEqual(ChartID.d1.rawValue,  "D1")
        XCTAssertEqual(ChartID.d9.rawValue,  "D9")
        XCTAssertEqual(ChartID.d60.rawValue, "D60")
    }

    func testZodiacSignRawValues() {
        XCTAssertEqual(ZodiacSign.aries.rawValue,   "aries")
        XCTAssertEqual(ZodiacSign.pisces.rawValue,  "pisces")
        XCTAssertEqual(ZodiacSign.scorpio.rawValue, "scorpio")
    }

    func testPlanetNameRawValues() {
        XCTAssertEqual(PlanetName.sun.rawValue,       "sun")
        XCTAssertEqual(PlanetName.ascendant.rawValue, "ascendant")
    }

    func testLanguageRawValues() {
        XCTAssertEqual(Language.english.rawValue, "en")
        XCTAssertEqual(Language.hindi.rawValue,   "hi")
        XCTAssertEqual(Language.tamil.rawValue,   "ta")
    }
}
