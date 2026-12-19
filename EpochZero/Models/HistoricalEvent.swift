import Foundation

struct HistoricalEvent: Codable, Identifiable {
    let id: String
    let year: Int
    let month: Int
    let headline: String
    let source: String
    let summary: String
    let impactNote: String
    let vcHypeDelta: Double
    let gpuPriceMultiplier: Double?
    let unlockArchitecture: String?
    let triggerChipBan: Bool?
    let competitorBoosts: [String: Double]?
    let choices: [EventChoice]?
}

struct EventChoice: Codable, Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let cashDelta: Double
    let reputationDelta: Double
    let starsDelta: Int
    let researchersDelta: Int
    let hypeBonus: Double
}

struct NewsFeedItem: Codable, Identifiable {
    let id: UUID
    let year: Int
    let month: Int
    let tag: String
    let headline: String
    let detail: String
    let isBreaking: Bool

    init(id: UUID = UUID(), year: Int, month: Int, tag: String, headline: String, detail: String, isBreaking: Bool = false) {
        self.id = id
        self.year = year
        self.month = month
        self.tag = tag
        self.headline = headline
        self.detail = detail
        self.isBreaking = isBreaking
    }
}
