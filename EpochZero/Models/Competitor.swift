import Foundation

struct Competitor: Codable, Identifiable {
    let id: String
    let name: String
    let hq: String
    let entryYear: Int
    let entryMonth: Int
    let prefersOpenSource: Bool
    var flagshipModel: String
    var arenaElo: Int
    var valuationBillions: Double
    var reputation: Double
    var monthlyGrowthRate: Double
    var isActive: Bool

    static func initialRoster() -> [Competitor] {
        [
            Competitor(
                id: "openai",
                name: "OpenAI",
                hq: "旧金山",
                entryYear: 2017,
                entryMonth: 1,
                prefersOpenSource: false,
                flagshipModel: "OpenAI Gym / Early RL",
                arenaElo: 840,
                valuationBillions: 0.15,
                reputation: 45,
                monthlyGrowthRate: 4.5,
                isActive: true
            ),
            Competitor(
                id: "google",
                name: "Google DeepMind",
                hq: "山景城 / 伦敦",
                entryYear: 2017,
                entryMonth: 1,
                prefersOpenSource: false,
                flagshipModel: "GNMT / AlphaGo",
                arenaElo: 885,
                valuationBillions: 12.0,
                reputation: 78,
                monthlyGrowthRate: 4.0,
                isActive: true
            ),
            Competitor(
                id: "meta",
                name: "Meta AI (FAIR)",
                hq: "门洛帕克",
                entryYear: 2017,
                entryMonth: 1,
                prefersOpenSource: true,
                flagshipModel: "fastText / PyTorch",
                arenaElo: 830,
                valuationBillions: 5.0,
                reputation: 60,
                monthlyGrowthRate: 3.6,
                isActive: true
            ),
            Competitor(
                id: "anthropic",
                name: "Anthropic",
                hq: "旧金山",
                entryYear: 2021,
                entryMonth: 1,
                prefersOpenSource: false,
                flagshipModel: "Claude Alpha",
                arenaElo: 1030,
                valuationBillions: 0.5,
                reputation: 50,
                monthlyGrowthRate: 5.2,
                isActive: false
            ),
            Competitor(
                id: "mistral",
                name: "Mistral AI",
                hq: "巴黎",
                entryYear: 2023,
                entryMonth: 5,
                prefersOpenSource: true,
                flagshipModel: "Mistral 7B",
                arenaElo: 1120,
                valuationBillions: 0.3,
                reputation: 45,
                monthlyGrowthRate: 4.6,
                isActive: false
            ),
            Competitor(
                id: "xai",
                name: "xAI",
                hq: "旧金山 / 孟菲斯",
                entryYear: 2023,
                entryMonth: 7,
                prefersOpenSource: false,
                flagshipModel: "Grok-1",
                arenaElo: 1135,
                valuationBillions: 1.5,
                reputation: 55,
                monthlyGrowthRate: 5.5,
                isActive: false
            ),
            Competitor(
                id: "deepseek",
                name: "DeepSeek",
                hq: "杭州",
                entryYear: 2023,
                entryMonth: 11,
                prefersOpenSource: true,
                flagshipModel: "DeepSeek LLM",
                arenaElo: 1145,
                valuationBillions: 0.8,
                reputation: 48,
                monthlyGrowthRate: 6.0,
                isActive: false
            )
        ]
    }
}
