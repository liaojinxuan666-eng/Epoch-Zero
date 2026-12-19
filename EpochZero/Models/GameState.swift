import Foundation

struct GameState: Codable {
    // Setup & Identity
    var isStarted: Bool = false
    var companyName: String = "DeepHorizon AI"
    var founderName: String = "Alex"
    var origin: FounderOrigin = .china
    var background: FounderBackground = .bigTechResearcher
    var hq: HQLocation = .siliconValley
    var talents: [FounderTalent] = [.archIntuition, .computeAlchemist]

    // High-Freedom Dynamic Company Policies
    var focus: CompanyFocus = .generalAGI
    var culture: CompanyCulture = .siliconBalanced

    // Time (Default Jan 2017 — 5 months before Attention Is All You Need)
    var year: Int = 2017
    var month: Int = 1
    var totalMonthsPlayed: Int = 0

    // Financials
    var cash: Double = 900_000
    var valuation: Double = 4_000_000
    var founderEquity: Double = 1.0
    var fundingStage: FundingStage = .bootstrap
    var lastMonthlyRevenue: Double = 0
    var lastMonthlyExpense: Double = 0
    var valuationHistory: [Double] = [4_000_000]

    // Negotiation & Strategic Buffs
    var gpuNegotiatedDiscount: Double = 0.0 // e.g., 0.15 = 15% off NVIDIA GPUs
    var freeCloudCreditsUnits: Double = 0.0 // Bonus free cloud compute from Cloud Giant deal
    var enterpriseContractMonthly: Double = 0.0 // Recurring B2B enterprise contracts won via negotiation
    var negotiationCooldownMonths: Int = 0

    // Custom Self-Developed ASIC Chip (Break free from NVIDIA & Export Ban!)
    var asicResearchProgress: Double = 0.0 // 0.0 to 1.0
    var hasCustomASIC: Bool = false

    // Team
    var researchers: Int = 2
    var infraEngineers: Int = 1
    var productEngineers: Int = 1
    var starScientists: Int = 0

    // Compute Cluster
    var gpuInventory: [String: Int] = [GPUType.gtx1080Ti.rawValue: 4]
    var cloudRentedUnits: Double = 0
    var chipBanActive: Bool = false

    // Ecosystem & Market
    var reputation: Double = 20
    var githubStars: Int = 2_000
    var vcHypeIndex: Double = 1.0
    var gpuMarketPriceMultiplier: Double = 1.0

    // Tech & Models
    var unlockedArchitectures: [ModelArchitecture] = [.lstm]
    var activeTraining: ActiveTrainingJob? = nil
    var pendingReleaseJob: ActiveTrainingJob? = nil
    var releasedModels: [ReleasedModel] = []

    // Competitors & World
    var competitors: [Competitor] = Competitor.initialRoster()
    var newsFeed: [NewsFeedItem] = []
    var triggeredEventIds: [String] = []
    var openAICrisisWindowMonths: Int = 0

    // End state
    var isBankrupt: Bool = false
    var achievedAGI: Bool = false

    var dateString: String {
        String(format: "%d年%02d月", year, month)
    }

    var totalTeamCount: Int {
        researchers + infraEngineers + productEngineers + starScientists
    }

    var totalOwnedCompute: Double {
        var total: Double = 0
        for gpu in GPUType.allCases {
            let count = gpuInventory[gpu.rawValue] ?? 0
            total += Double(count) * gpu.computeUnits
        }
        return total
    }

    var effectiveComputePerMonth: Double {
        let base = totalOwnedCompute + cloudRentedUnits + freeCloudCreditsUnits
        let infraBonus = 1.0 + Double(infraEngineers) * 0.04
        let talentBonus = talents.contains(.computeAlchemist) ? 1.25 : 1.0
        let asicBonus = hasCustomASIC ? 1.45 : 1.0
        return base * infraBonus * talentBonus * asicBonus
    }

    var bestPlayerElo: Int {
        releasedModels.map { $0.eloScore }.max() ?? 0
    }

    var monthlySalaries: Double {
        let baseResearcher = 14_500.0
        let baseInfra = 13_500.0
        let baseProduct = 12_000.0
        let baseStar = 42_000.0
        let phdDiscount = (background == .phdDropout && totalMonthsPlayed < 24) ? 0.80 : 1.0
        let raw = Double(researchers) * baseResearcher
            + Double(infraEngineers) * baseInfra
            + Double(productEngineers) * baseProduct
            + Double(starScientists) * baseStar
        return raw * hq.salaryMultiplier * phdDiscount
    }

    var monthlyComputeOverhead: Double {
        var power: Double = 0
        for gpu in GPUType.allCases {
            let count = gpuInventory[gpu.rawValue] ?? 0
            power += Double(count) * gpu.monthlyPowerCostUSD
        }
        let cloudCost = cloudRentedUnits * 650.0 * gpuMarketPriceMultiplier
        let talentDiscount = talents.contains(.computeAlchemist) ? 0.80 : 1.0
        let asicDiscount = hasCustomASIC ? 0.65 : 1.0
        let inferenceCost = releasedModels.reduce(0.0) { sum, model in
            if model.license == .closedAPI {
                return sum + model.activeUsersK * 140.0 * model.scale.inferenceCostFactor
            }
            return sum + model.activeUsersK * 15.0
        }
        return (power + cloudCost + inferenceCost) * talentDiscount * asicDiscount
    }

    var estimatedMonthlyBurn: Double {
        let officeAndOps = Double(totalTeamCount) * 1_800.0 * (hq == .singapore ? 0.85 : 1.0)
        return monthlySalaries + monthlyComputeOverhead + officeAndOps
    }
}
