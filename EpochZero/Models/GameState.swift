import Foundation

struct MonthlyFinancialBreakdown {
    let modelAPIRevenue: Double
    let modelOpenRevenue: Double
    let subscriptionRevenue: Double
    let b2bLicensingRevenue: Double
    let commercialProductRevenue: Double
    let enterpriseContractRevenue: Double
    let hardwareRoyaltyRevenue: Double

    let salariesExpense: Double
    let powerAndDCExpense: Double
    let cloudRentExpense: Double
    let inferenceComputeExpense: Double
    let officeOverheadExpense: Double

    var totalRevenue: Double {
        modelAPIRevenue + modelOpenRevenue + subscriptionRevenue + b2bLicensingRevenue + commercialProductRevenue + enterpriseContractRevenue + hardwareRoyaltyRevenue
    }

    var totalExpense: Double {
        salariesExpense + powerAndDCExpense + cloudRentExpense + inferenceComputeExpense + officeOverheadExpense
    }

    var netFlow: Double {
        totalRevenue - totalExpense
    }
}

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
    var revenueHistory: [Double] = [0]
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
    var teaserDeadlineMonths: Int = 0
    var moraleBoostCooldownMonths: Int = 0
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
    var productLevels: [String: Int] = [:]
    var ablationBreakthroughBonusElo: Int = 0
    var ablationCooldownMonths: Int = 0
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

    // Real-World Commercial Ecosystem: C-End Subscriptions, B2B Model Licensing & SLA
    var subscription: SubscriptionPricingConfig = SubscriptionPricingConfig()
    var pendingClientInquiries: [ModelClientInquiry] = []
    var activeClientContracts: [ActiveClientContract] = []
    var totalB2BDealsSigned: Int = 0
    var emergencyScaleOutMonths: Int = 0

    // Empire Realism: M&A Acquisitions, Safety Investigations, ESOP Option Pool & Referrals
    var esopPoolPct: Double = 0.10
    var referralCooldownMonths: Int = 0
    var totalReferralsHired: Int = 0
    var totalESOPExpansions: Int = 0
    var acquiredStartupIds: [String] = []
    var acquiredCompetitorIds: [String] = []
    var activeInvestigation: SafetyInvestigation? = nil
    var resolvedInvestigationsCount: Int = 0
    var transparencyAuditCooldownMonths: Int = 0

    // Competitors & World
    var competitors: [Competitor] = Competitor.initialRoster()
    var newsFeed: [NewsFeedItem] = []
    var triggeredEventIds: [String] = []
    var openAICrisisWindowMonths: Int = 0

    // Career Records & Milestones
    var unlockedMilestones: [UnlockedMilestone] = []
    var peakValuation: Double = 4_000_000
    var peakElo: Int = 0
    var totalRevenueEarned: Double = 0
    var totalModelsTrained: Int = 0
    var totalPoachesSucceeded: Int = 0

    // End state
    var isBankrupt: Bool = false
    var achievedAGI: Bool = false
    var hasShownAGIVictory: Bool = false

    init() {}

    // Backward-compatible decoder so existing saves upgrade smoothly
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = GameState()
        isStarted = try c.decodeIfPresent(Bool.self, forKey: .isStarted) ?? d.isStarted
        companyName = try c.decodeIfPresent(String.self, forKey: .companyName) ?? d.companyName
        founderName = try c.decodeIfPresent(String.self, forKey: .founderName) ?? d.founderName
        origin = try c.decodeIfPresent(FounderOrigin.self, forKey: .origin) ?? d.origin
        background = try c.decodeIfPresent(FounderBackground.self, forKey: .background) ?? d.background
        hq = try c.decodeIfPresent(HQLocation.self, forKey: .hq) ?? d.hq
        talents = try c.decodeIfPresent([FounderTalent].self, forKey: .talents) ?? d.talents
        focus = try c.decodeIfPresent(CompanyFocus.self, forKey: .focus) ?? d.focus
        culture = try c.decodeIfPresent(CompanyCulture.self, forKey: .culture) ?? d.culture
        year = try c.decodeIfPresent(Int.self, forKey: .year) ?? d.year
        month = try c.decodeIfPresent(Int.self, forKey: .month) ?? d.month
        day = try c.decodeIfPresent(Int.self, forKey: .day) ?? d.day
        timeStepDays = try c.decodeIfPresent(Int.self, forKey: .timeStepDays) ?? d.timeStepDays
        totalMonthsPlayed = try c.decodeIfPresent(Int.self, forKey: .totalMonthsPlayed) ?? d.totalMonthsPlayed
        socialPostCooldownDays = try c.decodeIfPresent(Int.self, forKey: .socialPostCooldownDays) ?? d.socialPostCooldownDays
        cash = try c.decodeIfPresent(Double.self, forKey: .cash) ?? d.cash
        valuation = try c.decodeIfPresent(Double.self, forKey: .valuation) ?? d.valuation
        founderEquity = try c.decodeIfPresent(Double.self, forKey: .founderEquity) ?? d.founderEquity
        fundingStage = try c.decodeIfPresent(FundingStage.self, forKey: .fundingStage) ?? d.fundingStage
        lastMonthlyRevenue = try c.decodeIfPresent(Double.self, forKey: .lastMonthlyRevenue) ?? d.lastMonthlyRevenue
        lastMonthlyExpense = try c.decodeIfPresent(Double.self, forKey: .lastMonthlyExpense) ?? d.lastMonthlyExpense
        valuationHistory = try c.decodeIfPresent([Double].self, forKey: .valuationHistory) ?? d.valuationHistory
        revenueHistory = try c.decodeIfPresent([Double].self, forKey: .revenueHistory) ?? [lastMonthlyRevenue]
        stocks = try c.decodeIfPresent([MarketStock].self, forKey: .stocks) ?? d.stocks
        isPublicCompany = try c.decodeIfPresent(Bool.self, forKey: .isPublicCompany) ?? d.isPublicCompany
        ipoTicker = try c.decodeIfPresent(String.self, forKey: .ipoTicker) ?? d.ipoTicker
        ipoExchange = try c.decodeIfPresent(StockExchange.self, forKey: .ipoExchange) ?? d.ipoExchange
        companySharePrice = try c.decodeIfPresent(Double.self, forKey: .companySharePrice) ?? d.companySharePrice
        companyLastShareChangePct = try c.decodeIfPresent(Double.self, forKey: .companyLastShareChangePct) ?? d.companyLastShareChangePct
        ipoActionCooldownMonths = try c.decodeIfPresent(Int.self, forKey: .ipoActionCooldownMonths) ?? d.ipoActionCooldownMonths
        aaBenchmarkVersion = try c.decodeIfPresent(Int.self, forKey: .aaBenchmarkVersion) ?? d.aaBenchmarkVersion
        aaBenchmarkBaseElo = try c.decodeIfPresent(Double.self, forKey: .aaBenchmarkBaseElo) ?? d.aaBenchmarkBaseElo
        safetyAlignment = try c.decodeIfPresent(Double.self, forKey: .safetyAlignment) ?? d.safetyAlignment
        regulatoryPressure = try c.decodeIfPresent(Double.self, forKey: .regulatoryPressure) ?? d.regulatoryPressure
        teamMorale = try c.decodeIfPresent(Double.self, forKey: .teamMorale) ?? d.teamMorale
        gpuNegotiatedDiscount = try c.decodeIfPresent(Double.self, forKey: .gpuNegotiatedDiscount) ?? d.gpuNegotiatedDiscount
        freeCloudCreditsUnits = try c.decodeIfPresent(Double.self, forKey: .freeCloudCreditsUnits) ?? d.freeCloudCreditsUnits
        enterpriseContractMonthly = try c.decodeIfPresent(Double.self, forKey: .enterpriseContractMonthly) ?? d.enterpriseContractMonthly
        negotiationCooldownMonths = try c.decodeIfPresent(Int.self, forKey: .negotiationCooldownMonths) ?? d.negotiationCooldownMonths
        devDayCooldownMonths = try c.decodeIfPresent(Int.self, forKey: .devDayCooldownMonths) ?? d.devDayCooldownMonths
        teaserDeadlineMonths = try c.decodeIfPresent(Int.self, forKey: .teaserDeadlineMonths) ?? 0
        moraleBoostCooldownMonths = try c.decodeIfPresent(Int.self, forKey: .moraleBoostCooldownMonths) ?? 0
        vcBlacklistMonths = try c.decodeIfPresent(Int.self, forKey: .vcBlacklistMonths) ?? d.vcBlacklistMonths
        nvidiaQuotaPenaltyMonths = try c.decodeIfPresent(Int.self, forKey: .nvidiaQuotaPenaltyMonths) ?? d.nvidiaQuotaPenaltyMonths
        apiSuspensionMonths = try c.decodeIfPresent(Int.self, forKey: .apiSuspensionMonths) ?? d.apiSuspensionMonths
        harnessLevel = try c.decodeIfPresent(Int.self, forKey: .harnessLevel) ?? d.harnessLevel
        inferenceStackLevel = try c.decodeIfPresent(Int.self, forKey: .inferenceStackLevel) ?? d.inferenceStackLevel
        trainingInfraLevel = try c.decodeIfPresent(Int.self, forKey: .trainingInfraLevel) ?? d.trainingInfraLevel
        powerCapacityMW = try c.decodeIfPresent(Double.self, forKey: .powerCapacityMW) ?? d.powerCapacityMW
        unlockedTechs = try c.decodeIfPresent([CoreTechItem].self, forKey: .unlockedTechs) ?? d.unlockedTechs
        launchedProducts = try c.decodeIfPresent([AIProductType].self, forKey: .launchedProducts) ?? d.launchedProducts
        productLevels = try c.decodeIfPresent([String: Int].self, forKey: .productLevels) ?? [:]
        ablationBreakthroughBonusElo = try c.decodeIfPresent(Int.self, forKey: .ablationBreakthroughBonusElo) ?? 0
        ablationCooldownMonths = try c.decodeIfPresent(Int.self, forKey: .ablationCooldownMonths) ?? 0
        activeArchResearch = try c.decodeIfPresent(ActiveArchResearch.self, forKey: .activeArchResearch)
        activeTechResearch = try c.decodeIfPresent(ActiveTechResearch.self, forKey: .activeTechResearch)
        unlockedHardwareTechs = try c.decodeIfPresent([HardwareTechItem].self, forKey: .unlockedHardwareTechs) ?? d.unlockedHardwareTechs
        builtDataCenters = try c.decodeIfPresent([DataCenterSite].self, forKey: .builtDataCenters) ?? d.builtDataCenters
        activeHardwareResearch = try c.decodeIfPresent(ActiveHardwareResearch.self, forKey: .activeHardwareResearch)
        activeDCConstruction = try c.decodeIfPresent(ActiveDCConstruction.self, forKey: .activeDCConstruction)
        unlockedMultimodal = try c.decodeIfPresent([MultimodalCapability].self, forKey: .unlockedMultimodal) ?? d.unlockedMultimodal
        activeMultimodalResearch = try c.decodeIfPresent(ActiveMultimodalResearch.self, forKey: .activeMultimodalResearch)
        asicStage = try c.decodeIfPresent(ASICStage.self, forKey: .asicStage) ?? d.asicStage
        asicStageMonthsLeft = try c.decodeIfPresent(Int.self, forKey: .asicStageMonthsLeft) ?? d.asicStageMonthsLeft
        asicTapeOutFailures = try c.decodeIfPresent(Int.self, forKey: .asicTapeOutFailures) ?? d.asicTapeOutFailures
        researchers = try c.decodeIfPresent(Int.self, forKey: .researchers) ?? d.researchers
        infraEngineers = try c.decodeIfPresent(Int.self, forKey: .infraEngineers) ?? d.infraEngineers
        productEngineers = try c.decodeIfPresent(Int.self, forKey: .productEngineers) ?? d.productEngineers
        starScientists = try c.decodeIfPresent(Int.self, forKey: .starScientists) ?? d.starScientists
        hiredLegends = try c.decodeIfPresent([LegendTalent].self, forKey: .hiredLegends) ?? d.hiredLegends
        talentPoolResearcher = try c.decodeIfPresent(Int.self, forKey: .talentPoolResearcher) ?? d.talentPoolResearcher
        talentPoolInfra = try c.decodeIfPresent(Int.self, forKey: .talentPoolInfra) ?? d.talentPoolInfra
        talentPoolProduct = try c.decodeIfPresent(Int.self, forKey: .talentPoolProduct) ?? d.talentPoolProduct
        gpuInventory = try c.decodeIfPresent([String: Int].self, forKey: .gpuInventory) ?? d.gpuInventory
        monthlyGPUBought = try c.decodeIfPresent([String: Int].self, forKey: .monthlyGPUBought) ?? d.monthlyGPUBought
        cloudRentedUnits = try c.decodeIfPresent(Double.self, forKey: .cloudRentedUnits) ?? d.cloudRentedUnits
        chipBanActive = try c.decodeIfPresent(Bool.self, forKey: .chipBanActive) ?? d.chipBanActive
        reputation = try c.decodeIfPresent(Double.self, forKey: .reputation) ?? d.reputation
        githubStars = try c.decodeIfPresent(Int.self, forKey: .githubStars) ?? d.githubStars
        vcHypeIndex = try c.decodeIfPresent(Double.self, forKey: .vcHypeIndex) ?? d.vcHypeIndex
        gpuMarketPriceMultiplier = try c.decodeIfPresent(Double.self, forKey: .gpuMarketPriceMultiplier) ?? d.gpuMarketPriceMultiplier
        socialFeed = try c.decodeIfPresent([SocialPost].self, forKey: .socialFeed) ?? d.socialFeed
        recentSocialKeys = try c.decodeIfPresent([String].self, forKey: .recentSocialKeys) ?? d.recentSocialKeys
        recentNewsKeys = try c.decodeIfPresent([String].self, forKey: .recentNewsKeys) ?? d.recentNewsKeys
        unlockedArchitectures = try c.decodeIfPresent([ModelArchitecture].self, forKey: .unlockedArchitectures) ?? d.unlockedArchitectures
        activeTraining = try c.decodeIfPresent(ActiveTrainingJob.self, forKey: .activeTraining)
        pendingReleaseJob = try c.decodeIfPresent(ActiveTrainingJob.self, forKey: .pendingReleaseJob)
        modelVault = try c.decodeIfPresent([VaultedModel].self, forKey: .modelVault) ?? d.modelVault
        nextLaunchHypeBonus = try c.decodeIfPresent(Double.self, forKey: .nextLaunchHypeBonus) ?? d.nextLaunchHypeBonus
        prCooldownMonths = try c.decodeIfPresent(Int.self, forKey: .prCooldownMonths) ?? d.prCooldownMonths
        interviewCooldownMonths = try c.decodeIfPresent(Int.self, forKey: .interviewCooldownMonths) ?? d.interviewCooldownMonths
        releasedModels = try c.decodeIfPresent([ReleasedModel].self, forKey: .releasedModels) ?? d.releasedModels
        subscription = try c.decodeIfPresent(SubscriptionPricingConfig.self, forKey: .subscription) ?? SubscriptionPricingConfig()
        pendingClientInquiries = try c.decodeIfPresent([ModelClientInquiry].self, forKey: .pendingClientInquiries) ?? []
        activeClientContracts = try c.decodeIfPresent([ActiveClientContract].self, forKey: .activeClientContracts) ?? []
        totalB2BDealsSigned = try c.decodeIfPresent(Int.self, forKey: .totalB2BDealsSigned) ?? 0
        emergencyScaleOutMonths = try c.decodeIfPresent(Int.self, forKey: .emergencyScaleOutMonths) ?? 0
        esopPoolPct = try c.decodeIfPresent(Double.self, forKey: .esopPoolPct) ?? 0.10
        referralCooldownMonths = try c.decodeIfPresent(Int.self, forKey: .referralCooldownMonths) ?? 0
        totalReferralsHired = try c.decodeIfPresent(Int.self, forKey: .totalReferralsHired) ?? 0
        totalESOPExpansions = try c.decodeIfPresent(Int.self, forKey: .totalESOPExpansions) ?? 0
        acquiredStartupIds = try c.decodeIfPresent([String].self, forKey: .acquiredStartupIds) ?? []
        acquiredCompetitorIds = try c.decodeIfPresent([String].self, forKey: .acquiredCompetitorIds) ?? []
        activeInvestigation = try c.decodeIfPresent(SafetyInvestigation.self, forKey: .activeInvestigation)
        resolvedInvestigationsCount = try c.decodeIfPresent(Int.self, forKey: .resolvedInvestigationsCount) ?? 0
        transparencyAuditCooldownMonths = try c.decodeIfPresent(Int.self, forKey: .transparencyAuditCooldownMonths) ?? 0
        competitors = try c.decodeIfPresent([Competitor].self, forKey: .competitors) ?? d.competitors
        newsFeed = try c.decodeIfPresent([NewsFeedItem].self, forKey: .newsFeed) ?? d.newsFeed
        triggeredEventIds = try c.decodeIfPresent([String].self, forKey: .triggeredEventIds) ?? d.triggeredEventIds
        openAICrisisWindowMonths = try c.decodeIfPresent(Int.self, forKey: .openAICrisisWindowMonths) ?? d.openAICrisisWindowMonths
        unlockedMilestones = try c.decodeIfPresent([UnlockedMilestone].self, forKey: .unlockedMilestones) ?? []
        peakValuation = try c.decodeIfPresent(Double.self, forKey: .peakValuation) ?? valuation
        peakElo = try c.decodeIfPresent(Int.self, forKey: .peakElo) ?? (releasedModels.map { $0.eloScore }.max() ?? 0)
        totalRevenueEarned = try c.decodeIfPresent(Double.self, forKey: .totalRevenueEarned) ?? 0
        totalModelsTrained = try c.decodeIfPresent(Int.self, forKey: .totalModelsTrained) ?? (releasedModels.count + modelVault.count)
        totalPoachesSucceeded = try c.decodeIfPresent(Int.self, forKey: .totalPoachesSucceeded) ?? starScientists
        isBankrupt = try c.decodeIfPresent(Bool.self, forKey: .isBankrupt) ?? d.isBankrupt
        achievedAGI = try c.decodeIfPresent(Bool.self, forKey: .achievedAGI) ?? d.achievedAGI
        hasShownAGIVictory = try c.decodeIfPresent(Bool.self, forKey: .hasShownAGIVictory) ?? d.achievedAGI
    }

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
        if acquiredStartupIds.contains("acq_compiler_team") { mult *= 0.85 }
        return max(0.20, mult)
    }

    var effectiveComputePerMonth: Double {
        let base = totalOwnedCompute + cloudRentedUnits + freeCloudCreditsUnits
        let infraBonus = 1.0 + 0.16 * log2(1.0 + Double(infraEngineers)) + Double(trainingInfraLevel) * 0.09
        let talentBonus = talents.contains(.computeAlchemist) ? 1.18 : 1.0
        let asicBonus = hasCustomASIC ? 1.45 : 1.0
        let flashBonus = unlockedTechs.contains(.flashAttention) ? 1.18 : 1.0
        let fp4Bonus = (unlockedTechs.contains(.fp4Kernels) ? 1.20 : 1.0) * (unlockedTechs.contains(.ptxCustomKernels) ? 1.12 : 1.0)
        let clusterAcqBonus = acquiredStartupIds.contains("acq_cluster_os") ? 1.18 : 1.0
        var hwMult = 1.0
        if unlockedHardwareTechs.contains(.opticalInterconnect) { hwMult *= 1.18 }
        if unlockedHardwareTechs.contains(.cpoSiliconPhotonics) { hwMult *= 1.22 }
        if unlockedHardwareTechs.contains(.customNVL72Rack) { hwMult *= 1.20 }
        if unlockedHardwareTechs.contains(.waferScaleEngine) { hwMult *= 1.35 }
        if builtDataCenters.contains(.memphisColossus) { hwMult *= 1.12 }
        if builtDataCenters.contains(.stargateGigawatt) { hwMult *= 1.25 }
        return base * infraBonus * talentBonus * asicBonus * flashBonus * fp4Bonus * clusterAcqBonus * hwMult * legendComputeBonus * orgEfficiency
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
        let phdDiscount = (background == .phdDropout && totalMonthsPlayed < 18) ? 0.80 : 1.0
        let raw = Double(researchers) * baseResearcher
            + Double(infraEngineers) * baseInfra
            + Double(productEngineers) * baseProduct
            + Double(starScientists) * baseStar
        let legendPay = hiredLegends.reduce(0.0) { $0 + $1.monthlySalaryUSD }
        return raw * hq.salaryMultiplier * phdDiscount + legendPay
    }

    var powerDiscountMultiplier: Double {
        var powerDiscount = 1.0
        if unlockedHardwareTechs.contains(.immersionCooling) { powerDiscount *= 0.72 }
        if builtDataCenters.contains(.icelandGeothermal) { powerDiscount *= 0.85 }
        if builtDataCenters.contains(.texasNuclearSMR) { powerDiscount *= 0.80 }
        if acquiredStartupIds.contains("acq_power_dev") { powerDiscount *= 0.88 }
        return powerDiscount
    }

    var computeCostDiscountMultiplier: Double {
        let talentDiscount = talents.contains(.computeAlchemist) ? 0.85 : 1.0
        let asicDiscount = hasCustomASIC ? 0.68 : 1.0
        return talentDiscount * asicDiscount
    }

    var monthlyPowerAndDCExpense: Double {
        var power: Double = 0
        for gpu in GPUType.allCases {
            let count = gpuInventory[gpu.rawValue] ?? 0
            power += Double(count) * gpu.monthlyPowerCostUSD
        }
        let pd = powerDiscountMultiplier
        let dcLease = powerCapacityMW * 18_000.0 * pd
        return (power * pd + dcLease) * computeCostDiscountMultiplier
    }

    var monthlyCloudRentExpense: Double {
        let grayMarketMult = (chipBanActive && hq.affectedByUSChipBan) ? 2.4 : 1.0
        let cloudCost = cloudRentedUnits * 950.0 * gpuMarketPriceMultiplier * grayMarketMult
        return cloudCost * computeCostDiscountMultiplier
    }

    func monthlyInferenceCost(for model: ReleasedModel) -> Double {
        let raw: Double
        if model.license == .closedAPI {
            raw = model.activeUsersK * 240.0 * model.scale.inferenceCostFactor * inferenceCostMultiplier
        } else {
            raw = model.activeUsersK * 28.0 * inferenceCostMultiplier
        }
        return raw * computeCostDiscountMultiplier
    }

    var monthlyB2BLicensingRevenue: Double {
        activeClientContracts.reduce(0.0) { $0 + $1.monthlyFeeUSD }
    }

    var totalB2BComputeLoadK: Double {
        activeClientContracts.reduce(0.0) { $0 + $1.computeLoadK }
    }

    var totalSubscriptionComputeLoadK: Double {
        subscription.freeActiveUsersK * 0.20 + subscription.paidPlusUsersK * 0.55 + subscription.paidProUsersK * 2.2
    }

    var totalActiveInferenceDemandK: Double {
        let modelUsers = releasedModels.reduce(0.0) { $0 + $1.activeUsersK }
        return modelUsers + totalB2BComputeLoadK + totalSubscriptionComputeLoadK
    }

    var effectiveInferenceCapacityK: Double {
        inferenceUserCapacityK * (emergencyScaleOutMonths > 0 ? 1.55 : 1.0)
    }

    var liveSLAStatus: ServiceSLAStatus {
        if apiSuspensionMonths > 0 {
            return ServiceSLAStatus(uptimePct: 0.0, latencyMs: 9999, loadRatio: 2.0, level: .outage)
        }
        let cap = max(1.0, effectiveInferenceCapacityK)
        let demand = totalActiveInferenceDemandK
        let ratio = demand / cap
        let infraBonus = Double(inferenceStackLevel) * 0.04 + (unlockedTechs.contains(.pdDisaggregated) ? 0.12 : 0.0)
        let effRatio = max(0.0, ratio - infraBonus)
        if effRatio <= 0.88 {
            let uptime = min(99.99, max(99.90, 99.99 - effRatio * 0.08))
            let latency = max(65, Int(130.0 + effRatio * 95.0 - Double(inferenceStackLevel) * 14.0))
            return ServiceSLAStatus(uptimePct: uptime, latencyMs: latency, loadRatio: ratio, level: .operational)
        } else if effRatio <= 1.25 {
            let uptime = max(97.50, 99.85 - (effRatio - 0.88) * 5.2)
            let latency = Int(290.0 + (effRatio - 0.88) * 950.0)
            return ServiceSLAStatus(uptimePct: uptime, latencyMs: latency, loadRatio: ratio, level: .degraded)
        } else {
            let uptime = max(91.20, 97.40 - (effRatio - 1.25) * 6.5)
            let latency = min(3800, Int(850.0 + (effRatio - 1.25) * 1800.0))
            return ServiceSLAStatus(uptimePct: uptime, latencyMs: latency, loadRatio: ratio, level: .outage)
        }
    }

    var capTableBreakdown: (founderPct: Double, esopPct: Double, investorPct: Double) {
        let esop = min(0.25, max(0.0, esopPoolPct))
        let founder = min(max(0.05, founderEquity), max(0.05, 1.0 - esop))
        let investor = max(0.0, 1.0 - founder - esop)
        return (founder, esop, investor)
    }

    var monthlyInferenceExpense: Double {
        let modelsCost = releasedModels.reduce(0.0) { $0 + monthlyInferenceCost(for: $1) }
        let b2bServingCost = totalB2BComputeLoadK * 140.0 * inferenceCostMultiplier * computeCostDiscountMultiplier
        let scaleOutCost = emergencyScaleOutMonths > 0 ? 180_000.0 : 0.0
        return modelsCost + subscription.lastMonthlySubInferenceCost + b2bServingCost + scaleOutCost
    }

    var monthlyComputeOverhead: Double {
        monthlyPowerAndDCExpense + monthlyCloudRentExpense + monthlyInferenceExpense
    }

    var monthlyOfficeOverhead: Double {
        let team = Double(totalTeamCount)
        return team * (2_400.0 + team * 22.0) * (hq == .singapore ? 0.88 : 1.0)
    }

    var estimatedMonthlyBurn: Double {
        monthlySalaries + monthlyComputeOverhead + monthlyOfficeOverhead
    }

    var estimatedRunwayMonths: Double? {
        let net = lastMonthlyRevenue - estimatedMonthlyBurn
        guard net < -1 else { return nil }
        return max(0, cash / abs(net))
    }

    func productLevel(for prod: AIProductType) -> Int {
        max(1, min(4, productLevels[prod.id] ?? 1))
    }

    var totalRDTPSBonus: Double {
        let techTPS = unlockedTechs.reduce(0.0) { $0 + $1.tpsBonus }
        let hwTPS = unlockedHardwareTechs.reduce(0.0) { $0 + $1.tpsBonus }
        return techTPS + hwTPS + Double(inferenceStackLevel) * 18.0
    }

    var totalRDComputeMultiplier: Double {
        var mult = 1.0
        if unlockedTechs.contains(.flashAttention) { mult *= 1.18 }
        if unlockedTechs.contains(.fp4Kernels) { mult *= 1.20 }
        if unlockedTechs.contains(.ptxCustomKernels) { mult *= 1.12 }
        if unlockedHardwareTechs.contains(.opticalInterconnect) { mult *= 1.18 }
        if unlockedHardwareTechs.contains(.cpoSiliconPhotonics) { mult *= 1.22 }
        if unlockedHardwareTechs.contains(.customNVL72Rack) { mult *= 1.20 }
        if unlockedHardwareTechs.contains(.waferScaleEngine) { mult *= 1.35 }
        if builtDataCenters.contains(.memphisColossus) { mult *= 1.12 }
        if builtDataCenters.contains(.stargateGigawatt) { mult *= 1.25 }
        if hasCustomASIC { mult *= 1.45 }
        return mult
    }

    var activeRDCount: Int {
        var count = 0
        if activeArchResearch != nil { count += 1 }
        if activeTechResearch != nil { count += 1 }
        if activeMultimodalResearch != nil { count += 1 }
        if activeHardwareResearch != nil { count += 1 }
        if activeDCConstruction != nil { count += 1 }
        return count
    }

    func estimatedProductMonthlyRevenue(_ prod: AIProductType) -> Double {
        let bestEloRatio = max(0.35, min(1.8, Double(max(0, bestPlayerElo - 850)) / 500.0))
        let levelBonus = 1.0 + Double(productLevel(for: prod) - 1) * 0.35
        var mult = bestEloRatio * orgEfficiency * levelBonus
        if prod == .codingAgentIDE {
            let codeAcqBonus = acquiredStartupIds.contains("acq_code_ide") ? 0.25 : 0.0
            mult *= (1.0 + Double(harnessLevel) * 0.14 + (unlockedTechs.contains(.mcpSandbox) ? 0.22 : 0.0) + codeAcqBonus)
        } else if prod == .enterpriseSovereign {
            mult *= (0.6 + safetyAlignment / 100.0)
        }
        return prod.baseMonthlyRevenueUSD * mult
    }

    var financialBreakdown: MonthlyFinancialBreakdown {
        let apiRev = releasedModels.filter { $0.license == .closedAPI }.reduce(0.0) { $0 + $1.monthlyRevenue }
        let openRev = releasedModels.filter { $0.license != .closedAPI }.reduce(0.0) { $0 + $1.monthlyRevenue }
        let subRev = subscription.lastMonthlySubRevenue
        let b2bRev = monthlyB2BLicensingRevenue
        let prodRev = launchedProducts.reduce(0.0) { $0 + estimatedProductMonthlyRevenue($1) }
        let hwRev = (unlockedHardwareTechs.contains(.edgeNPUSoC) ? 520_000.0 : 0.0) + (acquiredStartupIds.contains("acq_robot_hardware") ? 450_000.0 : 0.0)
        return MonthlyFinancialBreakdown(
            modelAPIRevenue: apiRev,
            modelOpenRevenue: openRev,
            subscriptionRevenue: subRev,
            b2bLicensingRevenue: b2bRev,
            commercialProductRevenue: prodRev,
            enterpriseContractRevenue: enterpriseContractMonthly,
            hardwareRoyaltyRevenue: hwRev,
            salariesExpense: monthlySalaries,
            powerAndDCExpense: monthlyPowerAndDCExpense,
            cloudRentExpense: monthlyCloudRentExpense,
            inferenceComputeExpense: monthlyInferenceExpense,
            officeOverheadExpense: monthlyOfficeOverhead
        )
    }
}
