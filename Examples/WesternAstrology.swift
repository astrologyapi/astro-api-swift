/**
 AstrologyAPI Swift SDK — Western Astrology Examples
 =====================================================
 Demonstrates: tropical charts, solar return, synastry, transits, numerology, tarot.
 */

import AstrologyAPI

let client = AstrologyAPI(
    configuration: AstrologyAPIConfiguration(
        userId: "YOUR_USER_ID",
        apiKey:  "YOUR_API_KEY"
    )
)

let birthData = BirthData(
    day: 10, month: 5, year: 1990,
    hour: 19, min: 55,
    lat: 19.20, lon: 72.83,
    tzone: 5.5
)

Task {
    // --- Western core ---
    let planets = try await client.western.getPlanets(birthData)
    print("Tropical planets:", planets)

    let horoscope = try await client.western.getHoroscope(birthData)
    print("Western horoscope:", horoscope)

    let houseCusps = try await client.western.getHouseCusps(system: .placidus, data: birthData)
    print("House cusps (Placidus):", houseCusps)

    // --- Personality reports ---
    let personality = try await client.western.getPersonality(birthData)
    print("Personality report:", personality)

    // --- Solar return ---
    let solarReturn = try await client.western.getSolarReturnDetails(birthData)
    print("Solar return:", solarReturn)

    // --- Synastry ---
    let partnerData = BirthData(
        day: 15, month: 8, year: 1992,
        hour: 10, min: 20,
        lat: 28.61, lon: 77.21, tzone: 5.5
    )
    let synastry = try await client.western.getSynastry(
        CoupleBirthData(person1: birthData, person2: partnerData)
    )
    print("Synastry aspects:", synastry)

    // --- Transits ---
    let dailyTransits = try await client.westernTransit.getDaily(birthData)
    print("Today's transits:", dailyTransits)

    // --- Numerology ---
    let lifePathData = NumeroData(day: 10, month: 5, year: 1990, name: "John Doe")
    let lifePath = try await client.numerology.getLifepathNumber(lifePathData)
    print("Life path number:", lifePath["life_path_number"] ?? "?")

    let vedicTable = try await client.numerology.getTable(lifePathData)
    print("Vedic numerology table:", vedicTable)

    // --- Horoscopes ---
    let daily = try await client.horoscopes.getDaily(zodiac: .taurus)
    print("Taurus today:", daily["prediction"] ?? "?")

    let monthly = try await client.horoscopes.getMonthly(zodiac: .scorpio)
    print("Scorpio this month:", monthly)

    // --- Tarot ---
    let reading = try await client.tarot.getPredictions()
    print("Tarot reading:", reading)

    // --- Chinese zodiac ---
    let zodiac = try await client.chinese.getZodiac(birthData)
    print("Chinese zodiac:", zodiac["sign"] ?? "?")

    // --- Western PDF ---
    let pdf = try await client.pdf.western.getNatalChart(birthData)
    print("Natal chart PDF size:", pdf.count, "bytes")
}
