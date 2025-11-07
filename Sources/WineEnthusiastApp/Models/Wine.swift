import Foundation

public struct Wine: Identifiable, Codable, Equatable, Hashable {
    public struct DrinkingWindow: Codable, Equatable, Hashable {
        public var from: Date?
        public var to: Date?

        public init(from: Date? = nil, to: Date? = nil) {
            self.from = from
            self.to = to
        }
    }

    public var id: UUID
    public var name: String
    public var producer: String
    public var varietal: String
    public var region: String
    public var vintage: Int
    public var purchaseDate: Date?
    public var purchasePrice: Double?
    public var quantity: Int
    public var cellarLocation: String
    public var tags: [String]
    public var personalNotes: String
    public var rating: Int?
    public var drinkingWindow: DrinkingWindow
    public var tastingNotes: [TastingNote]

    public init(
        id: UUID = UUID(),
        name: String,
        producer: String,
        varietal: String,
        region: String,
        vintage: Int,
        purchaseDate: Date? = nil,
        purchasePrice: Double? = nil,
        quantity: Int = 1,
        cellarLocation: String = "",
        tags: [String] = [],
        personalNotes: String = "",
        rating: Int? = nil,
        drinkingWindow: DrinkingWindow = DrinkingWindow(),
        tastingNotes: [TastingNote] = []
    ) {
        self.id = id
        self.name = name
        self.producer = producer
        self.varietal = varietal
        self.region = region
        self.vintage = vintage
        self.purchaseDate = purchaseDate
        self.purchasePrice = purchasePrice
        self.quantity = quantity
        self.cellarLocation = cellarLocation
        self.tags = tags
        self.personalNotes = personalNotes
        self.rating = rating
        self.drinkingWindow = drinkingWindow
        self.tastingNotes = tastingNotes
    }
}

public extension Wine {
    var isReadyToDrink: Bool {
        guard let from = drinkingWindow.from else { return false }
        return Date() >= from
    }

    var isPastPeak: Bool {
        guard let to = drinkingWindow.to else { return false }
        return Date() > to
    }

    var averageTastingRating: Double? {
        let allRatings = tastingNotes.compactMap { $0.rating }
        guard !allRatings.isEmpty else { return nil }
        let total = allRatings.reduce(0, +)
        return Double(total) / Double(allRatings.count)
    }
}

public extension Wine.DrinkingWindow {
    static func fromStrings(start: String?, end: String?, formatter: DateFormatter) -> Wine.DrinkingWindow {
        let startDate = start.flatMap { formatter.date(from: $0) }
        let endDate = end.flatMap { formatter.date(from: $0) }
        return Wine.DrinkingWindow(from: startDate, to: endDate)
    }
}
