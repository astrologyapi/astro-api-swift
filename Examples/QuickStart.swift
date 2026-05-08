/**
 AstrologyAPI Swift SDK — Quick Start
 =====================================
 This file shows the minimal steps to call your first endpoint.
 Run it as a Swift script or paste into an Xcode playground.
 */

import AstrologyAPI

// 1. Create the client (credentials can also come from env vars)
let client = AstrologyAPI(
    configuration: AstrologyAPIConfiguration(
        userId: "YOUR_USER_ID",
        apiKey:  "YOUR_API_KEY"
    )
)

// 2. Define birth data
let birthData = BirthData(
    day: 10, month: 5, year: 1990,
    hour: 19, min: 55,
    lat: 19.20, lon: 72.83,
    tzone: 5.5                     // IST = UTC+5:30
)

// 3. Fetch a Vedic birth chart (D1 = Rasi / Lagna chart)
Task {
    do {
        let chart = try await client.vedic.getChart(.d1, data: birthData)
        print("D1 chart:", chart)

        let birthDetails = try await client.vedic.getBirthDetails(birthData)
        print("Sun sign:", birthDetails["sun_sign"] ?? "?")
        print("Moon sign:", birthDetails["moon_sign"] ?? "?")
        print("Ascendant:", birthDetails["ascendant"] ?? "?")

        // 4. Fetch today's horoscope for a sun sign
        let horoscope = try await client.horoscopes.getDaily(zodiac: .taurus)
        print("Today's Taurus horoscope:", horoscope["prediction"] ?? "?")

    } catch let error as AstrologyAPIError {
        switch error {
        case .authenticationError(let msg, _):
            print("Check your API key:", msg)
        case .rateLimitError(let msg, _, let retryAfter):
            print("Slow down — retry in \(retryAfter ?? 60)s:", msg)
        default:
            print("Error:", error.localizedDescription)
        }
    }
}
