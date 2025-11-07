import XCTest
@testable import WineEnthusiastApp

final class WineModelTests: XCTestCase {
    func testEncodingAndDecodingWine() throws {
        let note = TastingNote(
            date: ISO8601DateFormatter().date(from: "2023-12-01T00:00:00Z")!,
            rating: 94,
            appearance: "Garnet core",
            aroma: "Blackberry, cedar",
            palate: "Rich and full",
            finish: "Long",
            mood: "Celebratory",
            pairing: "Ribeye",
            summary: "Drinking beautifully"
        )

        let wine = Wine(
            name: "Test Wine",
            producer: "Test Producer",
            varietal: "Cabernet Sauvignon",
            region: "Napa Valley",
            vintage: 2018,
            purchaseDate: ISO8601DateFormatter().date(from: "2022-01-01T00:00:00Z"),
            purchasePrice: 99.99,
            quantity: 3,
            cellarLocation: "Rack C1",
            tags: ["California", "Cabernet"],
            personalNotes: "Lay down for a few years.",
            rating: 93,
            drinkingWindow: .init(
                from: ISO8601DateFormatter().date(from: "2024-01-01T00:00:00Z"),
                to: ISO8601DateFormatter().date(from: "2030-12-31T00:00:00Z")
            ),
            tastingNotes: [note]
        )

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let data = try encoder.encode(wine)
        let decoded = try decoder.decode(Wine.self, from: data)

        XCTAssertEqual(decoded, wine)
        XCTAssertEqual(decoded.tastingNotes.first?.summary, "Drinking beautifully")
        XCTAssertEqual(decoded.drinkingWindow.from, wine.drinkingWindow.from)
    }
}
