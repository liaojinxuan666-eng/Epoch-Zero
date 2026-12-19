import Foundation

struct MarketStock: Codable, Identifiable {
    let ticker: String
    let name: String
    var price: Double
    var lastChangePct: Double
    var sharesOwned: Double

    var id: String { ticker }

    var positionValue: Double {
        price * sharesOwned
    }

    static func initialMarket() -> [MarketStock] {
        [
            MarketStock(ticker: "NVDA", name: "NVIDIA", price: 26.0, lastChangePct: 0.0, sharesOwned: 0),
            MarketStock(ticker: "MSFT", name: "Microsoft", price: 64.0, lastChangePct: 0.0, sharesOwned: 0),
            MarketStock(ticker: "GOOGL", name: "Alphabet", price: 42.0, lastChangePct: 0.0, sharesOwned: 0),
            MarketStock(ticker: "META", name: "Meta Platforms", price: 130.0, lastChangePct: 0.0, sharesOwned: 0)
        ]
    }
}
