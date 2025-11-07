import Foundation

public enum SampleData {
    public static let sampleWines: [Wine] = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate]

        let brunello = Wine(
            name: "Brunello di Montalcino",
            producer: "Biondi-Santi",
            varietal: "Sangiovese",
            region: "Tuscany, Italy",
            vintage: 2015,
            purchaseDate: formatter.date(from: "2021-11-20"),
            purchasePrice: 129.99,
            quantity: 6,
            cellarLocation: "Rack A3",
            tags: ["Italian", "Aging"],
            personalNotes: "Classic Brunello with plenty of structure.",
            rating: 95,
            drinkingWindow: .fromStrings(
                start: "2024-01-01",
                end: "2035-12-31",
                formatter: DateFormatter.shortISO8601
            )
        )

        let cabernet = Wine(
            name: "Napa Valley Cabernet",
            producer: "Caymus",
            varietal: "Cabernet Sauvignon",
            region: "Napa Valley, USA",
            vintage: 2019,
            purchaseDate: formatter.date(from: "2023-02-14"),
            purchasePrice: 79.99,
            quantity: 3,
            cellarLocation: "Rack B1",
            tags: ["California", "Ready to Drink"],
            personalNotes: "Rich and plush, great with grilled steak.",
            rating: 92,
            drinkingWindow: .fromStrings(
                start: "2023-05-01",
                end: "2029-12-31",
                formatter: DateFormatter.shortISO8601
            )
        )

        return [brunello, cabernet]
    }()
}

private extension DateFormatter {
    static var shortISO8601: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.calendar = Calendar(identifier: .iso8601)
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }
}
