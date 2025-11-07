import Foundation

public struct TastingNote: Identifiable, Codable, Equatable, Hashable {
    public var id: UUID
    public var date: Date
    public var rating: Int?
    public var appearance: String
    public var aroma: String
    public var palate: String
    public var finish: String
    public var mood: String
    public var pairing: String
    public var summary: String

    public init(
        id: UUID = UUID(),
        date: Date = Date(),
        rating: Int? = nil,
        appearance: String = "",
        aroma: String = "",
        palate: String = "",
        finish: String = "",
        mood: String = "",
        pairing: String = "",
        summary: String = ""
    ) {
        self.id = id
        self.date = date
        self.rating = rating
        self.appearance = appearance
        self.aroma = aroma
        self.palate = palate
        self.finish = finish
        self.mood = mood
        self.pairing = pairing
        self.summary = summary
    }
}
