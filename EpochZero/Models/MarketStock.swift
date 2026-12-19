import Foundation

struct MarketStock: Codable, Identifiable {
    let ticker: String
    let name: String
    var price: Double
    var lastChangePct: Double
    var sharesOwned: Double
    var floorPrice: Double
    var ceilingPrice: Double
    var anchorPrice: Double

    var id: String { ticker }

    var positionValue: Double {
        price * sharesOwned
    }

    static func initialMarket() -> [MarketStock] {
        [
            MarketStock(ticker: "NVDA", name: "NVIDIA", price: 26.0, lastChangePct: 0.0, sharesOwned: 0, floorPrice: 12.0, ceilingPrice: 320.0, anchorPrice: 140.0),
            MarketStock(ticker: "MSFT", name: "Microsoft", price: 64.0, lastChangePct: 0.0, sharesOwned: 0, floorPrice: 45.0, ceilingPrice: 780.0, anchorPrice: 420.0),
            MarketStock(ticker: "GOOGL", name: "Alphabet", price: 42.0, lastChangePct: 0.0, sharesOwned: 0, floorPrice: 30.0, ceilingPrice: 420.0, anchorPrice: 210.0),
            MarketStock(ticker: "META", name: "Meta Platforms", price: 130.0, lastChangePct: 0.0, sharesOwned: 0, floorPrice: 75.0, ceilingPrice: 980.0, anchorPrice: 540.0)
        ]
    }
}
