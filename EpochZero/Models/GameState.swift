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

    // Time (Default Jan 2017)
    var year: Int = 2017
    var month: Int = 1
    var day: Int = 15
    var timeStepDays: Int = 15
    var totalMonthsPlayed: Int = 0
    var socialPostCooldownDays: Int = 0

    // Financials & Stock Market
    var cash: Double = 900_000
    var valuation: Double = 4_000_000
    var founderEquity: Double = 1.0
    var fundingStage: FundingStage = .bootstrap
    var lastMonthlyRevenue: Double = 0
    var lastMonthlyExpense: Double = 0
    var valuationHistory: [Double] = [4_000_000]
    var stocks: [MarketStock] = MarketStock.initialMarket()

    // IPO & Public Capital Market State
    var isPublicCompany: Bool = false
    var ipoTicker: String = ""
    var ipoExchange: StockExchange = .nasdaq
    var companySharePrice: Double = 0.0
    var companyLastShareChangePct: Double = 0.0
    var ipoActionCooldownMonths: Int = 0

    // Artificial Analysis (AA) Dynamic Benchmark Suite (Auto-upgrades on Saturation!)
    var aaBenchmarkVersion: Int = 1
    var aaBenchmarkBaseElo: Double = 750.0

    // AI Safety, Morale & Government Regulatory Metrics
    var safetyAlignment: Double = 60.0
    var regulatoryPressure: Double = 12.0
    var teamMorale: Double = 78.0

    // Negotiation, Sanctions & Cooldowns
    var gpuNegotiatedDiscount: Double = 0.0
    var freeCloudCreditsUnits: Double = 0.0
    var enterpriseContractMonthly: Double = 0.0
    var negotiationCooldownMonths: Int = 0
    var devDayCooldownMonths: Int = 0
    var vcBlacklistMonths: Int = 0
    var nvidiaQuotaPenaltyMonths: Int = 0
    var apiSuspensionMonths: Int = 0

    // Engineering Infrastructure & Agent Harness (Levels 0-5)
    var harnessLevel: Int = 0
    var inferenceStackLevel: Int = 0
    var trainingInfraLevel: Int = 0
    var powerCapacityMW: Double = 0.25

    // R&D Center: Core Techs, Active Projects & Commercial AI Products
    var unlockedTechs: [CoreTechItem] = []
    var launchedProducts: [AIProductType] = []
    var activeArchResearch: ActiveArchResearch? = nil
    var activeTechResearch: ActiveTechResearch? = nil
    var unlockedHardwareTechs: [HardwareTechItem] = []
    var builtDataCenters: [DataCenterSite] = []
    var activeHardwareResearch: ActiveHardwareResearch? = nil
    var activeDCConstruction: ActiveDCConstruction? = nil
    var unlockedMultimodal: [MultimodalCapability] = []
    var activeMultimodalResearch: ActiveMultimodalResearch? = nil

    // 4-Stage Custom Self-Developed ASIC / TPU Chip
    var asicStage: ASICStage = .notStarted
    var asicStageMonthsLeft: Int = 0
    var asicTapeOutFailures: Int = 0

    var hasCustomASIC: Bool { asicStage == .massProduction }

    // Team, Monthly Talent Pool & Real-World Legend Talents
    var researchers: Int = 2
    var infraEngineers: Int = 1
    var productEngineers: Int = 1
    var starScientists: Int = 0
    var hiredLegends: [LegendTalent] = []
    var talentPoolResearcher: Int = 3
    var talentPoolInfra: Int = 3
    var talentPoolProduct: Int = 3

    // Compute Cluster & Supply Chain
    var gpuInventory: [String: Int] = [GPUType.gtx1080Ti.rawValue: 4]
    var monthlyGPUBought: [String: Int] = [:]
    var cloudRentedUnits: Double = 0
    var chipBanActive: Bool = false

    // Ecosystem, Social Feed & Deduplication
    var reputation: Double = 20
    var githubStars: Int = 2_000
    var vcHypeIndex: Double = 1.0
    var gpuMarketPriceMultiplier: Double = 1.0
    var socialFeed: [SocialPost] = []
    var recentSocialKeys: [String] = []
    var recentNewsKeys: [String] = []

    // Tech & 5-Stage Models
    var unlockedArchitectures: [ModelArchitecture] = [.lstm]
    var activeTraining: ActiveTrainingJob? = nil
    var pendingReleaseJob: ActiveTrainingJob? = nil
    var modelVault: [VaultedModel] = []
    var nextLaunchHypeBonus: Double = 0.0
    var prCooldownMonths: Int = 0
    var interviewCooldownMonths: Int = 0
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
        String(format: "%d.%02d.%02d", year, month, day)
    }

    var aaBenchmarkSuiteName: String {
        switch aaBenchmarkVersion {
        case 1: return "v1.0 · MMLU & HumanEval"
        case 2: return "v2.0 · GPQA & SWE-bench"
        case 3: return "v3.0 · HLE & ARC-AGI-2"
        case 4: return "v4.0 · FrontierMath & OSWorld"
        case 5: return "v5.0 · AutoScience & ARC-AGI-3"
        case 6: return "v6.0 · AGI-Horizon Live"
        default: return "v\(aaBenchmarkVersion).0 · ASI-Frontier Suite"
        }
    }

    var totalTeamCount: Int {
        researchers + infraEngineers + productEngineers + starScientists + hiredLegends.count
    }

    var totalStockPortfolioValue: Double {
        stocks.reduce(0.0) { $0 + $1.positionValue }
    }

    var orgEfficiency: Double {
        let n = Double(totalTeamCount)
        if n <= 20 { return 1.0 }
        let penalty = min(0.42, log2(n / 20.0) * 0.11)
        let moraleFactor = 0.78 + (teamMorale / 100.0) * 0.25
        return max(0.48, (1.0 - penalty) * moraleFactor)
    }

    var usedPowerMW: Double {
        var mw: Double = 0
        for gpu in GPUType.allCases {
            let count = gpuInventory[gpu.rawValue] ?? 0
            mw += Double(count) * gpu.powerMW
        }
        return mw
    }

    var remainingPowerMW: Double {
        max(0, powerCapacityMW - usedPowerMW)
    }

    var totalOwnedCompute: Double {
        var total: Double = 0
        for gpu in GPUType.allCases {
            let count = gpuInventory[gpu.rawValue] ?? 0
            total += Double(count) * gpu.computeUnits
        }
        return total
    }

    var legendComputeBonus: Double {
        min(1.65, hiredLegends.reduce(1.0) { $0 + $1.computeEfficiencyBonus * 0.65 })
    }

    var legendEloBonus: Int {
        min(95, hiredLegends.reduce(0) { $0 + Int(Double($1.eloBonus) * 0.65) })
    }

    var legendStarMultiplier: Double {
        min(2.4, hiredLegends.reduce(1.0) { $0 + $1.starMultiplierBonus * 0.75 })
    }

    var harnessEloBonus: Int {
        harnessLevel * 14 + (unlockedTechs.contains(.ropeYaRN) ? 8 : 0)
    }

    var inferenceCostMultiplier: Double {
        var mult = max(0.45, 1.0 - Double(inferenceStackLevel) * 0.11)
        if unlockedTechs.contains(.mlaKV) { mult *= 0.78 }
        if unlockedTechs.contains(.prefixCaching) { mult *= 0.82 }
        if unlockedTechs.contains(.w4a4Quant) { mult *= 0.75 }
        if unlockedHardwareTechs.contains(.hbm4Controller) { mult *= 0.85 }
        return max(0.22, mult)
    }

    var effectiveComputePerMonth: Double {
        let base = totalOwnedCompute + cloudRentedUnits + freeCloudCreditsUnits
        let infraBonus = 1.0 + 0.16 * log2(1.0 + Double(infraEngineers)) + Double(trainingInfraLevel) * 0.09
        let talentBonus = talents.contains(.computeAlchemist) ? 1.18 : 1.0
        let asicBonus = hasCustomASIC ? 1.45 : 1.0
        let flashBonus = unlockedTechs.contains(.flashAttention) ? 1.18 : 1.0
        let fp4Bonus = (unlockedTechs.contains(.fp4Kernels) ? 1.20 : 1.0) * (unlockedTechs.contains(.ptxCustomKernels) ? 1.12 : 1.0)
        var hwMult = 1.0
        if unlockedHardwareTechs.contains(.opticalInterconnect) { hwMult *= 1.18 }
        if unlockedHardwareTechs.contains(.cpoSiliconPhotonics) { hwMult *= 1.22 }
        if unlockedHardwareTechs.contains(.customNVL72Rack) { hwMult *= 1.20 }
        if unlockedHardwareTechs.contains(.waferScaleEngine) { hwMult *= 1.35 }
        if builtDataCenters.contains(.memphisColossus) { hwMult *= 1.12 }
        if builtDataCenters.contains(.stargateGigawatt) { hwMult *= 1.25 }
        return base * infraBonus * talentBonus * asicBonus * flashBonus * fp4Bonus * hwMult * legendComputeBonus * orgEfficiency
    }

    var inferenceUserCapacityK: Double {
        let availableCluster = activeTraining == nil ? effectiveComputePerMonth : effectiveComputePerMonth * 0.45
        let stackBoost = 1.0 + Double(inferenceStackLevel) * 0.30
        let pdBoost = (unlockedTechs.contains(.pdDisaggregated) ? 2.0 : 1.0) * (unlockedTechs.contains(.continuousBatching) ? 1.6 : 1.0)
        return max(12.0, availableCluster * 0.22 * stackBoost * pdBoost)
    }

    var bestPlayerElo: Int {
        let baseBest = releasedModels.map { $0.eloScore }.max() ?? 0
        return baseBest > 0 ? baseBest + harnessEloBonus : 0
    }

    var monthlySalaries: Double {
        let baseResearcher = 18_500.0
        let baseInfra = 17_000.0
        let baseProduct = 15_500.0
        let baseStar = 55_000.0
        let phdDiscount = (background == .phdDropout && totalMonthsPlayed < 18) ? 0.85 : 1.0
        let raw = Double(researchers) * baseResearcher
            + Double(infraEngineers) * baseInfra
            + Double(productEngineers) * baseProduct
            + Double(starScientists) * baseStar
        let legendPay = hiredLegends.reduce(0.0) { $0 + $1.monthlySalaryUSD }
        return raw * hq.salaryMultiplier * phdDiscount + legendPay
    }

    var monthlyComputeOverhead: Double {
        var power: Double = 0
        for gpu in GPUType.allCases {
            let count = gpuInventory[gpu.rawValue] ?? 0
            power += Double(count) * gpu.monthlyPowerCostUSD
        }
        var powerDiscount = 1.0
        if unlockedHardwareTechs.contains(.immersionCooling) { powerDiscount *= 0.72 }
        if builtDataCenters.contains(.icelandGeothermal) { powerDiscount *= 0.85 }
        if builtDataCenters.contains(.texasNuclearSMR) { powerDiscount *= 0.80 }
        power *= powerDiscount
        let dcLease = powerCapacityMW * 18_000.0 * powerDiscount
        let grayMarketMult = (chipBanActive && hq.affectedByUSChipBan) ? 2.4 : 1.0
        let cloudCost = cloudRentedUnits * 950.0 * gpuMarketPriceMultiplier * grayMarketMult
        let talentDiscount = talents.contains(.computeAlchemist) ? 0.85 : 1.0
        let asicDiscount = hasCustomASIC ? 0.68 : 1.0
        let inferenceCost = releasedModels.reduce(0.0) { sum, model in
            if model.license == .closedAPI {
                return sum + model.activeUsersK * 240.0 * model.scale.inferenceCostFactor * inferenceCostMultiplier
            }
            return sum + model.activeUsersK * 28.0 * inferenceCostMultiplier
        }
        return (power + dcLease + cloudCost + inferenceCost) * talentDiscount * asicDiscount
    }

    var estimatedMonthlyBurn: Double {
        let team = Double(totalTeamCount)
        let officeAndManagement = team * (2_400.0 + team * 22.0) * (hq == .singapore ? 0.88 : 1.0)
        return monthlySalaries + monthlyComputeOverhead + officeAndManagement
    }
}
