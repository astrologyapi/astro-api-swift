/**
 AstrologyAPI Swift SDK — Vedic Birth Chart Deep Dive
 ======================================================
 Demonstrates: birth details, divisional charts, dasha, doshas, panchang, matchmaking.
 */

import AstrologyAPI

let client = AstrologyAPI(
    configuration: AstrologyAPIConfiguration(
        userId: "YOUR_USER_ID",
        apiKey:  "YOUR_API_KEY",
        language: .english           // Change to .hindi, .tamil, etc. for localised text
    )
)

let birthData = BirthData(
    day: 10, month: 5, year: 1990,
    hour: 19, min: 55,
    lat: 19.20, lon: 72.83,
    tzone: 5.5
)

Task {
    // --- Birth details ---
    let details = try await client.vedic.getBirthDetails(birthData)
    print("Ascendant:", details["ascendant"] ?? "?")
    print("Ruling planet:", details["ruling_planet"] ?? "?")

    // --- Divisional charts ---
    let d1  = try await client.vedic.getChart(.d1,  data: birthData)  // Rasi
    let d9  = try await client.vedic.getChart(.d9,  data: birthData)  // Navamsa
    let d10 = try await client.vedic.getChart(.d10, data: birthData)  // Dashamsa (career)
    print("D1 chart keys:", Array(d1.keys).sorted())

    // --- Vimshottari Dasha ---
    let dasha = try await client.vedic.getCurrentDasha(birthData)
    print("Current dasha:", dasha)

    let majorDashas = try await client.vedic.getMajorDasha(birthData)
    print("Total major dasha periods:", majorDashas.count)

    // --- Doshas ---
    let kalsarpa = try await client.vedic.getKalsarpaDosha(birthData)
    print("Kalsarpa dosha present:", kalsarpa["present"] ?? "?")

    let sadhesati = try await client.vedic.getSadhesatiStatus(birthData)
    print("Sadhesati status:", sadhesati)

    // --- Remedies ---
    let gems = try await client.vedic.getGemSuggestion(birthData)
    print("Gem suggestions:", gems)

    // --- Panchang ---
    let panchang = try await client.vedic.getBasicPanchang(birthData)
    print("Today's tithi:", panchang["tithi"] ?? "?")

    // --- Matchmaking ---
    let partnerData = BirthData(
        day: 15, month: 8, year: 1992,
        hour: 10, min: 20,
        lat: 28.61, lon: 77.21,
        tzone: 5.5
    )
    let matchData = MatchData(male: birthData, female: partnerData)
    let compatibility = try await client.vedic.getDetailedMatchReport(matchData)
    print("Compatibility:", compatibility["total_points"] ?? "?", "/ 36")

    // --- Vedic PDF (white-label) ---
    let pdfData = try await client.pdf.vedic.getProfessionalHoroscope(
        birthData,
        branding: PDFBranding(
            companyName: "My Astro App",
            logoUrl: "https://example.com/logo.png",
            chartStyle: "north-indian"
        )
    )
    print("PDF size:", pdfData.count, "bytes")
    // In a real app: write pdfData to a file or display in a PDFView
}
