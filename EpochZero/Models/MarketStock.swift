import Foundation

struct MarketStock: Codable, Identifiable {
    let ticker: String
    let name: String
    var price: Double
    var lastChangePct: Double
    var sharesOwned: Double
    var avgCost: Double
    var floorPrice: Double
    var ceilingPrice: Double
    var anchorPrice: Double

    var id: String { ticker }

    var positionValue: Double {
        price * sharesOwned
    }

    var unrealizedProfit: Double {
        guard sharesOwned > 0, avgCost > 0 else { return 0 }
        return (price - avgCost) * sharesOwned
    }

    var unrealizedProfitPct: Double {
        guard sharesOwned > 0, avgCost > 0 else { return 0 }
        return ((price - avgCost) / avgCost) * 100.0
    }

    enum CodingKeys: String, CodingKey {
        case ticker, name, price, lastChangePct, sharesOwned, avgCost, floorPrice, ceilingPrice, anchorPrice
    }

    init(
        ticker: String,
        name: String,
        price: Double,
        lastChangePct: Double,
        sharesOwned: Double,
        avgCost: Double = 0,
        floorPrice: Double,
        ceilingPrice: Double,
        anchorPrice: Double
    ) {
        self.ticker = ticker
        self.name = name
        self.price = price
        self.lastChangePct = lastChangePct
        self.sharesOwned = sharesOwned
        self.avgCost = avgCost
        self.floorPrice = floorPrice
        self.ceilingPrice = ceilingPrice
        self.anchorPrice = anchorPrice
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        ticker = try c.decode(String.self, forKey: .ticker)
        name = try c.decode(String.self, forKey: .name)
        price = try c.decode(Double.self, forKey: .price)
        lastChangePct = try c.decode(Double.self, forKey: .lastChangePct)
        sharesOwned = try c.decode(Double.self, forKey: .sharesOwned)
        avgCost = try c.decodeIfPresent(Double.self, forKey: .avgCost) ?? price
        floorPrice = try c.decode(Double.self, forKey: .floorPrice)
        ceilingPrice = try c.decode(Double.self, forKey: .ceilingPrice)
        anchorPrice = try c.decode(Double.self, forKey: .anchorPrice)
    }

    static func initialMarket(forYear year: Int = 2017) -> [MarketStock] {
        let nvdaPrice: Double = year >= 2022 ? 68.0 : (year >= 2020 ? 46.0 : 26.0)
        let msftPrice: Double = year >= 2022 ? 255.0 : (year >= 2020 ? 185.0 : 64.0)
        let googlPrice: Double = year >= 2022 ? 105.0 : (year >= 2020 ? 74.0 : 42.0)
        let metaPrice: Double = year >= 2022 ? 165.0 : (year >= 2020 ? 228.0 : 130.0)
        let tsmPrice: Double = year >= 2022 ? 82.0 : (year >= 2020 ? 58.0 : 30.0)
        let amdPrice: Double = year >= 2022 ? 78.0 : (year >= 2020 ? 54.0 : 12.0)

        return [
            MarketStock(ticker: "NVDA", name: "NVIDIA", price: nvdaPrice, lastChangePct: 0.0, sharesOwned: 0, floorPrice: 12.0, ceilingPrice: 360.0, anchorPrice: 145.0),
            MarketStock(ticker: "TSM", name: "TSMC (台积电)", price: tsmPrice, lastChangePct: 0.0, sharesOwned: 0, floorPrice: 20.0, ceilingPrice: 340.0, anchorPrice: 165.0),
            MarketStock(ticker: "MSFT", name: "Microsoft", price: msftPrice, lastChangePct: 0.0, sharesOwned: 0, floorPrice: 45.0, ceilingPrice: 780.0, anchorPrice: 420.0),
            MarketStock(ticker: "GOOGL", name: "Alphabet", price: googlPrice, lastChangePct: 0.0, sharesOwned: 0, floorPrice: 30.0, ceilingPrice: 420.0, anchorPrice: 210.0),
            MarketStock(ticker: "META", name: "Meta Platforms", price: metaPrice, lastChangePct: 0.0, sharesOwned: 0, floorPrice: 75.0, ceilingPrice: 980.0, anchorPrice: 540.0),
            MarketStock(ticker: "AMD", name: "AMD", price: amdPrice, lastChangePct: 0.0, sharesOwned: 0, floorPrice: 8.0, ceilingPrice: 290.0, anchorPrice: 135.0)
        ]
    }
}
