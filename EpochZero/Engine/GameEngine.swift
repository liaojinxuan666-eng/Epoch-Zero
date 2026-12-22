import Foundation
import SwiftUI

enum StaffRole: String, CaseIterable, Identifiable {
    case researcher = "算法研究员"
    case infra = "算力系统工程师"
    case product = "产品与增长工程师"

    var id: String { rawValue }

    var hiringCost: Double {
        switch self {
        case .researcher: return 65_000
        case .infra: return 55_000
        case .product: return 45_000
        }
    }

    var roleSummary: String {
        switch self {
        case .researcher: return "提升预训练与后训练质量（边际递减）"
        case .infra: return "解锁基建/ASIC 门槛，提升集群 MFU、防炸梯"
        case .product: return "提升商业转化与留存（受模型竞争力和推理带宽制约）"
        }
    }
}

struct ArenaEntry: Identifiable {
    let id: String
    let companyName: String
    let modelName: String
    let elo: Int
    let isPlayer: Bool
    let isOpenSource: Bool
}

enum AASortMetric: String, CaseIterable, Identifiable {
    case intelligence = "综合智力"
    case coding = "编程"
    case math = "数学"
    case speed = "速度"
    case latency = "延迟"
    case price = "价格"
    case context = "上下文"
    var id: String { rawValue }
}

struct AALeaderboardEntry: Identifiable, Hashable {
    let id: String
    let companyId: String
    let companyName: String
    let shortCompanyName: String
    let providerColorHex: String
    let modelName: String
    let tierLabel: String
    let intelligenceIndex: Int
    let codingIndex: Int
    let mathIndex: Int
    let tokensPerSec: Double
    let ttftSeconds: Double
    let inputPricePer1M: Double
    let outputPricePer1M: Double
    let pricePerMillion: Double
    let contextWindow: String
    let contextTokensK: Int
    let elo: Int
    let isPlayer: Bool
    let isOpenSource: Bool
    let isReasoning: Bool
    let isAcquiredLab: Bool
}

@MainActor
final class GameEngine: ObservableObject {
    @Published var state: GameState
    @Published var activeEventPopup: HistoricalEvent? = nil
    @Published var showPipelineSheet: Bool = false
    @Published var showReleaseSheet: Bool = false
    @Published var activeReleaseVaultModel: VaultedModel? = nil
    @Published var showVictorySheet: Bool = false
    @Published var showBankruptcySheet: Bool = false
    @Published var toastMessage: String? = nil

    private var pendingEventQueue: [HistoricalEvent] = []
    private let events: [HistoricalEvent]
    private let saveKey = "epoch_zero_save_v11"
    private var lastOfficialReplyMonthKey: Int = -1
    private var wasPlayerAAKingLastTick: Bool = false

    init() {
        self.events = DataLoader.loadHistoricalEvents()
        if let savedData = UserDefaults.standard.data(forKey: saveKey),
           var decoded = try? JSONDecoder().decode(GameState.self, from: savedData) {
            // Migrate newly added stock tickers smoothly into existing saves
            let existingTickers = Set(decoded.stocks.map { $0.ticker })
            for template in MarketStock.initialMarket(forYear: decoded.year) where !existingTickers.contains(template.ticker) {
                decoded.stocks.append(template)
            }
            // Migrate newly added competitors (up to 22-company roster) seamlessly into existing saves
            let existingCompIds = Set(decoded.competitors.map { $0.id })
            let currentYM = decoded.year * 100 + decoded.month
            let eraCeiling = Self.eraEloCeiling(forYear: decoded.year)
            for var template in Competitor.initialRoster() where !existingCompIds.contains(template.id) {
                let entryYM = template.entryYear * 100 + template.entryMonth
                if decoded.acquiredCompetitorIds.contains(template.id) {
                    template.isActive = false
                    template.isAcquired = true
                } else if entryYM <= currentYM {
                    template.isActive = true
                    template.flagshipModel = template.evolvedFlagship(year: decoded.year, month: decoded.month)
                    let monthsActive = max(0, (decoded.year - template.entryYear) * 12 + (decoded.month - template.entryMonth))
                    let grownElo = template.arenaElo + Int(Double(monthsActive) * template.monthlyGrowthRate * 0.72)
                    template.arenaElo = min(eraCeiling - 12, max(template.arenaElo, grownElo))
                    template.valuationBillions = min(800.0, template.valuationBillions * pow(1.007, Double(monthsActive)))
                }
                decoded.competitors.append(template)
            }
            self.state = decoded
        } else {
            self.state = GameState()
        }
        self.wasPlayerAAKingLastTick = computeIsPlayerAAKing()
    }

    // MARK: - Persistence
    func save() {
        if let encoded = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }

    func resetGame() {
        UserDefaults.standard.removeObject(forKey: saveKey)
        state = GameState()
        activeEventPopup = nil
        pendingEventQueue = []
        showPipelineSheet = false
        showReleaseSheet = false
        activeReleaseVaultModel = nil
        showVictorySheet = false
        showBankruptcySheet = false
        lastOfficialReplyMonthKey = -1
        wasPlayerAAKingLastTick = false
    }

    func showToast(_ message: String) {
        toastMessage = message
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) { [weak self] in
            if self?.toastMessage == message {
                self?.toastMessage = nil
            }
        }
    }

    // MARK: - Start New Campaign
    func startNewGame(
        era: StartEra,
        companyName: String,
        founderName: String,
        origin: FounderOrigin,
        background: FounderBackground,
        hq: HQLocation,
        focus: CompanyFocus,
        talents: [FounderTalent],
        customStartingCash: Double,
        startingTeamMultiplier: Int = 1
    ) {
        var fresh = GameState()
        fresh.isStarted = true
        fresh.year = era.startYear
        fresh.month = era.startMonth
        fresh.companyName = companyName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "DeepHorizon AI" : companyName
        fresh.founderName = founderName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Founder" : founderName
        fresh.origin = origin
        fresh.background = background
        fresh.hq = hq
        fresh.focus = focus
        fresh.talents = talents

        fresh.cash = max(100_000, customStartingCash)
        fresh.founderEquity = 0.90
        fresh.esopPoolPct = 0.10
        fresh.reputation = background.startingReputation
        fresh.githubStars = background.startingStars
        fresh.valuation = max(3_000_000, fresh.cash * 3.0)
        fresh.peakValuation = fresh.valuation
        fresh.valuationHistory = [fresh.valuation]
        fresh.revenueHistory = [0]
        fresh.stocks = MarketStock.initialMarket(forYear: era.startYear)

        if era == .gpt3Era2020 {
            fresh.unlockedArchitectures = [.lstm, .transformerDense, .encoderDecoderT5]
            fresh.gpuInventory = [GPUType.teslaV100.rawValue: 8]
            fresh.powerCapacityMW = 0.50
            fresh.vcHypeIndex = 1.35
            for idx in fresh.competitors.indices {
                let c = fresh.competitors[idx]
                if c.isActive || c.entryYear < 2020 || (c.entryYear == 2020 && c.entryMonth <= 6) {
                    fresh.competitors[idx].isActive = true
                    fresh.competitors[idx].arenaElo = max(c.arenaElo, 1020 + Int.random(in: 0...45))
                    fresh.competitors[idx].flagshipModel = c.evolvedFlagship(year: 2020, month: 6)
                }
            }
        } else if era == .chatgptEve2022 {
            fresh.unlockedArchitectures = [.lstm, .transformerDense, .encoderDecoderT5, .transformerRLHF]
            fresh.gpuInventory = [GPUType.a100.rawValue: 16]
            fresh.powerCapacityMW = 1.20
            fresh.vcHypeIndex = 1.65
            let eraTargetElos: [String: Int] = [
                "openai": 1155,
                "google": 1170,
                "meta": 1110,
                "anthropic": 1125,
                "zhipu": 1095,
                "cohere": 1090
            ]
            for idx in fresh.competitors.indices {
                let c = fresh.competitors[idx]
                if c.entryYear < 2022 || (c.entryYear == 2022 && c.entryMonth <= 9) {
                    fresh.competitors[idx].isActive = true
                    fresh.competitors[idx].arenaElo = eraTargetElos[c.id] ?? max(c.arenaElo, 1110)
                    fresh.competitors[idx].flagshipModel = fresh.competitors[idx].evolvedFlagship(year: 2022, month: 9)
                }
            }
        } else {
            fresh.gpuInventory = [GPUType.gtx1080Ti.rawValue: 4]
            fresh.powerCapacityMW = 0.25
        }

        if background == .bigTechResearcher {
            fresh.researchers = 3
        } else if background == .openSourceLegend {
            fresh.infraEngineers = 2
        }
        let mult = max(1, startingTeamMultiplier)
        if mult > 1 {
            fresh.researchers *= mult
            fresh.infraEngineers *= mult
            fresh.productEngineers *= mult
        }
        if fresh.talents.contains(.alignmentSage) {
            fresh.safetyAlignment = min(100, fresh.safetyAlignment + 20)
        }
        if fresh.talents.contains(.policyDiplomat) {
            fresh.regulatoryPressure = max(0, fresh.regulatoryPressure - 8)
        }

        fresh.socialFeed = [
            SocialPost(
                platform: .hackerNews,
                handle: "pg_startup_fan",
                content: "Show HN: \(fresh.companyName) 在 \(fresh.hq.shortName) 正式成立（初始资金 \(Formatters.currency(fresh.cash))）。算力配额和电费可不便宜，祝好运！",
                likes: 218,
                year: fresh.year,
                month: fresh.month,
                tag: "#创业启航",
                reposts: 46,
                replies: [
                    "bay_area_angel: 创始人 \(fresh.founderName) 履历很硬核，先插眼观望首款模型跑分！",
                    "gpu_infra_guy: 提醒一下，早点抢电力配额和显卡，后面全行业都要缺卡的 ⚡️"
                ],
                sentiment: "热议"
            )
        ]

        pendingEventQueue = []
        activeEventPopup = nil
        showVictorySheet = false
        showBankruptcySheet = false
        lastOfficialReplyMonthKey = -1
        wasPlayerAAKingLastTick = false
        state = fresh
        refreshMonthlyTalentPool()
        checkAndTriggerHistoricalEvents()
        save()
    }

    // MARK: - Exact Calendar Time Progression (7 / 15 / 30 Days)
    func setTimeStep(days: Int) {
        state.timeStepDays = [7, 15, 30].contains(days) ? days : 15
        save()
    }

    private func daysInMonth(year: Int, month: Int) -> Int {
        switch month {
        case 1, 3, 5, 7, 8, 10, 12: return 31
        case 4, 6, 9, 11: return 30
        case 2:
            let leap = (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)
            return leap ? 29 : 28
        default: return 30
        }
    }

    func advanceTime() {
        guard !state.isBankrupt else { return }
        let step = max(1, state.timeStepDays)
        let frac = Double(step) / 30.0
        state.socialPostCooldownDays = max(0, state.socialPostCooldownDays - step)

        var newDay = state.day + step
        var crossedMonth = false
        let dim = daysInMonth(year: state.year, month: state.month)
        if newDay > dim {
            newDay -= dim
            crossedMonth = true
        }
        state.day = newDay

        // Advance pretraining cleanly by exact step fraction (eliminates 7-day double-compute exploit!)
        advancePretrainingStep(fraction: frac)

        if crossedMonth {
            advanceMonth(pretrainingAlreadyAdvanced: true)
        } else {
            generateDiverseAmbientSocialPosts(count: 1)
            if Double.random(in: 0...1) < 0.48 {
                generateReactiveSocialBuzz()
            }
            if Double.random(in: 0...1) < 0.38 {
                generateAmbientIndustryNews()
            }
            save()
        }
    }

    // MARK: - Turn Progression (Monthly Settlement)
    func advanceMonth(pretrainingAlreadyAdvanced: Bool = false) {
        guard !state.isBankrupt else { return }

        state.totalMonthsPlayed += 1
        if state.month == 12 {
            state.month = 1
            state.year += 1
        } else {
            state.month += 1
        }
        let dim = daysInMonth(year: state.year, month: state.month)
        if state.day > dim { state.day = dim }

        // Reset monthly GPU supply quotas & refresh finite talent market
        state.monthlyGPUBought = [:]
        refreshMonthlyTalentPool()

        // Cooldowns & Sanctions
        if state.openAICrisisWindowMonths > 0 { state.openAICrisisWindowMonths -= 1 }
        if state.negotiationCooldownMonths > 0 { state.negotiationCooldownMonths -= 1 }
        if state.devDayCooldownMonths > 0 { state.devDayCooldownMonths -= 1 }
        if state.moraleBoostCooldownMonths > 0 { state.moraleBoostCooldownMonths -= 1 }
        if state.prCooldownMonths > 0 { state.prCooldownMonths -= 1 }
        if state.interviewCooldownMonths > 0 { state.interviewCooldownMonths -= 1 }
        if state.ipoActionCooldownMonths > 0 { state.ipoActionCooldownMonths -= 1 }
        if state.vcBlacklistMonths > 0 { state.vcBlacklistMonths -= 1 }
        if state.nvidiaQuotaPenaltyMonths > 0 { state.nvidiaQuotaPenaltyMonths -= 1 }
        if state.apiSuspensionMonths > 0 { state.apiSuspensionMonths -= 1 }
        if state.emergencyScaleOutMonths > 0 { state.emergencyScaleOutMonths -= 1 }
        if state.referralCooldownMonths > 0 { state.referralCooldownMonths -= 1 }
        if state.transparencyAuditCooldownMonths > 0 { state.transparencyAuditCooldownMonths -= 1 }
        if state.ablationCooldownMonths > 0 { state.ablationCooldownMonths -= 1 }
        if state.activeTraining?.overclockActive == true {
            state.activeTraining?.overclockActive = false
        }

        // DevDay Next-Gen Teaser Promise Deadline Check
        if state.teaserDeadlineMonths > 0 {
            state.teaserDeadlineMonths -= 1
            if state.teaserDeadlineMonths == 0 {
                state.reputation = max(0, state.reputation - 10)
                state.vcHypeIndex = max(0.55, state.vcHypeIndex - 0.22)
                addUniqueNews(
                    key: "teaser_backlash_\(state.totalMonthsPlayed)",
                    tag: "画饼翻车",
                    headline: "半年承诺跳票！\(state.companyName) DevDay 预告的新模型仍未交付，遭全网群嘲！",
                    detail: "投资人与开发者失去耐心：声望 -10、VC 热度 -0.22。下次放预告片请务必配合冷库与训练节奏！",
                    isBreaking: true
                )
                postSocial(
                    platform: .x,
                    handle: "@vaporware_watch",
                    content: "整整 6 个月过去了，\(state.companyName) 在 DevDay 放的那条 AGI 预告片连个影都没见着……经典“Coming Soon” 🤡",
                    likes: Int.random(in: 5000...21000),
                    tag: "#画饼翻车"
                )
                showToast("DevDay 预告片 6 个月未交货，遭遇口碑反噬！")
            }
        }

        // Mean-reversion & realistic cap on VC Hype Index (0.55 ... 3.20)
        state.vcHypeIndex += (1.15 - state.vcHypeIndex) * 0.04
        state.vcHypeIndex = min(3.20, max(0.55, state.vcHypeIndex))

        // Morale, Culture & ESOP Option Pool Effects
        if state.culture == .hardcore996 {
            state.safetyAlignment = max(0, state.safetyAlignment - 1.5)
            state.teamMorale = max(15, state.teamMorale - 2.2)
        } else if state.culture == .openUtopia {
            state.teamMorale = min(100, state.teamMorale + 1.4)
        } else {
            state.teamMorale = min(92, max(45, state.teamMorale + (78 - state.teamMorale) * 0.08))
        }
        if state.esopPoolPct >= 0.08 {
            state.teamMorale = min(100, state.teamMorale + 0.9)
        } else if state.esopPoolPct < 0.03 {
            state.teamMorale = max(15, state.teamMorale - 1.8)
            if Double.random(in: 0...1) < 0.28 {
                postSocial(
                    platform: .cnCommunity,
                    handle: "脉脉 · 匿名员工",
                    content: "吐槽：\(state.companyName) 的 ESOP 期权池已经跌破 3% 快见底了，新招进来的同事连期权画饼都分不到 🫠",
                    likes: Int.random(in: 1400...6800),
                    tag: "#期权池告急"
                )
            }
        }

        // Low morale or cash crunch causes real talent attrition! (Rich ESOP halves attrition!)
        let attritionProb = state.esopPoolPct >= 0.08 ? 0.10 : 0.22
        if state.teamMorale < 50 && state.totalTeamCount > 5 && Double.random(in: 0...1) < attritionProb {
            if state.researchers > 2 {
                state.researchers -= 1
                addUniqueNews(
                    key: "attrition_\(state.year)_\(state.month)",
                    tag: "核心流失",
                    headline: "士气低迷导致 1 名核心算法研究员跳槽至竞争对手",
                    detail: "长期高压或待遇缺乏竞争力，团队呼吁改善文化与扩容 ESOP 期权池。",
                    isBreaking: false
                )
            }
        }

        // Legend Scientist Passive Governance & Safety Effects
        if state.hiredLegends.contains(where: { $0.id == "dario" }) {
            state.safetyAlignment = min(100, state.safetyAlignment + 1.5)
            state.regulatoryPressure = max(0, state.regulatoryPressure - 1.5)
        }
        if state.hiredLegends.contains(where: { $0.id == "feifei_li" }) {
            state.regulatoryPressure = max(0, state.regulatoryPressure - 1.0)
        }

        // Natural regulatory heat for frontier labs
        if state.unlockedTechs.contains(.mechInterp) {
            state.regulatoryPressure = max(0, state.regulatoryPressure - 2.0)
            state.safetyAlignment = min(100, state.safetyAlignment + 1.0)
        }
        if state.bestPlayerElo >= 1220 {
            var growth = state.safetyAlignment < 50 ? 2.5 : 1.2
            if state.year < 2023 { growth *= 0.35 }
            if state.talents.contains(.policyDiplomat) { growth *= 0.65 }
            state.regulatoryPressure = min(100, state.regulatoryPressure + growth)
        }

        // Government Iron Fist Enforcement (>= 85%)
        if state.regulatoryPressure >= 85 {
            let fine = max(400_000, state.cash * 0.18)
            state.cash -= fine
            state.apiSuspensionMonths = max(state.apiSuspensionMonths, 2)
            state.reputation = max(0, state.reputation - 14)
            state.regulatoryPressure = 52
            addUniqueNews(
                key: "gov_iron_fist_\(state.totalMonthsPlayed)",
                tag: "政府铁拳",
                headline: "监管机构对 \(state.companyName) 下达重罚与商业 API 停服整改令！",
                detail: "因长期忽视安全审查与算力报备，被处以 \(Formatters.currency(fine)) 罚款，闭源商业 API 被强制暂停计费 2 个月！",
                isBreaking: true
            )
            applyStockShock(ticker: "MSFT", pctChange: -0.05)
            applyStockShock(ticker: "GOOGL", pctChange: -0.04)
            showToast("监管重罚 \(Formatters.currency(fine)) · API 停服 2 个月！")
        }

        activateCompetitorsIfDue()
        progressASICDevelopment()
        progressRDCenter()
        progressTrainingJob(pretrainingAlreadyAdvanced: pretrainingAlreadyAdvanced)
        progressB2BClientsAndInquiries()
        progressSafetyInvestigation()

        let monthlyRev = calculateMonthlyRevenue()
        let monthlyExp = state.estimatedMonthlyBurn
        state.lastMonthlyRevenue = monthlyRev
        state.lastMonthlyExpense = monthlyExp
        state.totalRevenueEarned += monthlyRev
        state.revenueHistory.append(monthlyRev)
        if state.revenueHistory.count > 24 {
            state.revenueHistory.removeFirst()
        }
        state.cash += (monthlyRev - monthlyExp)

        updateCompetitors()
        updateStockMarketAmbient()
        recalculateValuation()
        checkAndRefreshAABenchmarks()
        updatePublicCompanyStock()

        if state.valuation > state.peakValuation { state.peakValuation = state.valuation }
        if state.bestPlayerElo > state.peakElo { state.peakElo = state.bestPlayerElo }

        let triggeredHistorical = checkAndTriggerHistoricalEvents()
        if !triggeredHistorical {
            maybeTriggerDynamicIndustryEvent()
        }

        // Lively real-world social buzz & news feed (2-3 diverse platforms + reactive + AA #1 buzz!)
        generateReactiveSocialBuzz()
        generateDiverseAmbientSocialPosts(count: Int.random(in: 2...3))
        checkAndCelebrateAAKingChange()
        if Double.random(in: 0...1) < 0.82 {
            generateAmbientIndustryNews()
        }
        if !triggeredHistorical && Double.random(in: 0...1) < 0.35 {
            generateAmbientIndustryNews()
        }

        if state.cash + state.totalStockPortfolioValue < -400_000 {
            state.isBankrupt = true
            showBankruptcySheet = true
        }
        if state.bestPlayerElo >= 1580 && state.valuation >= 60_000_000_000 {
            state.achievedAGI = true
            if !state.hasShownAGIVictory {
                state.hasShownAGIVictory = true
                showVictorySheet = true
            }
        }

        checkMilestones()
        save()
    }

    // MARK: - Finite Monthly Talent Market Pool
    private func refreshMonthlyTalentPool() {
        let repFactor = Int(state.reputation / 30.0)
        let hqBonus = (state.hq == .siliconValley || state.hq == .beijingHangzhou) ? 2 : 1
        let magnetBonus = state.talents.contains(.talentMagnet) ? 2 : 0
        let esopBonus = state.esopPoolPct >= 0.08 ? 2 : 0
        let cap = max(2, 2 + repFactor + hqBonus + magnetBonus + esopBonus)
        state.talentPoolResearcher = Int.random(in: 1...cap)
        state.talentPoolInfra = Int.random(in: 1...cap)
        state.talentPoolProduct = Int.random(in: 1...cap)
    }

    // MARK: - Stock Market Engine (Realistic Bounded Mean-Reversion + News Shocks)
    private func updateStockMarketAmbient() {
        for idx in state.stocks.indices {
            var s = state.stocks[idx]
            let hypeBias = (state.vcHypeIndex - 1.15) * 0.008
            let reversion = (s.anchorPrice - s.price) / max(1.0, s.anchorPrice) * 0.025
            let noise = Double.random(in: -0.045...0.048)
            let pct = max(-0.12, min(0.12, hypeBias + reversion + noise))
            let newPrice = min(s.ceilingPrice, max(s.floorPrice, s.price * (1.0 + pct)))
            s.lastChangePct = ((newPrice - s.price) / max(1.0, s.price)) * 100.0
            s.price = newPrice
            state.stocks[idx] = s
        }
    }

    private func applyStockShock(ticker: String, pctChange: Double) {
        if let idx = state.stocks.firstIndex(where: { $0.ticker == ticker }) {
            var s = state.stocks[idx]
            let newPrice = min(s.ceilingPrice, max(s.floorPrice, s.price * (1.0 + pctChange)))
            s.lastChangePct = ((newPrice - s.price) / max(1.0, s.price)) * 100.0
            s.price = newPrice
            state.stocks[idx] = s
        }
    }

    private func applyEventStockEffects(_ eventId: String) {
        switch eventId {
        case "evt_2017_05_v100", "evt_2020_05_a100", "evt_2022_03_h100":
            applyStockShock(ticker: "NVDA", pctChange: 0.16)
            applyStockShock(ticker: "TSM", pctChange: 0.09)
        case "evt_2017_06_transformer", "evt_2018_10_bert", "evt_2019_10_t5", "evt_2025_03_gemini25", "evt_2026_02_gemini31":
            applyStockShock(ticker: "GOOGL", pctChange: 0.10)
        case "evt_2019_07_msft_openai", "evt_2021_06_copilot", "evt_2025_11_agent_os":
            applyStockShock(ticker: "MSFT", pctChange: 0.09)
        case "evt_2022_10_chipban":
            applyStockShock(ticker: "NVDA", pctChange: -0.15)
            applyStockShock(ticker: "AMD", pctChange: -0.10)
            applyStockShock(ticker: "TSM", pctChange: -0.07)
        case "evt_2022_11_chatgpt":
            applyStockShock(ticker: "NVDA", pctChange: 0.28)
            applyStockShock(ticker: "TSM", pctChange: 0.14)
            applyStockShock(ticker: "AMD", pctChange: 0.11)
            applyStockShock(ticker: "MSFT", pctChange: 0.12)
            applyStockShock(ticker: "GOOGL", pctChange: -0.09)
        case "evt_2023_02_llama", "evt_2024_07_llama31":
            applyStockShock(ticker: "META", pctChange: 0.12)
        case "evt_2024_12_b200_v3":
            applyStockShock(ticker: "NVDA", pctChange: 0.18)
            applyStockShock(ticker: "TSM", pctChange: 0.12)
        case "evt_2025_01_deepseek_r1":
            applyStockShock(ticker: "NVDA", pctChange: -0.17)
            applyStockShock(ticker: "TSM", pctChange: -0.08)
            applyStockShock(ticker: "MSFT", pctChange: -0.05)
        case "evt_2026_03_rubin_preview", "evt_2028_06_feynman_gpu":
            applyStockShock(ticker: "NVDA", pctChange: 0.12)
            applyStockShock(ticker: "TSM", pctChange: 0.10)
            applyStockShock(ticker: "AMD", pctChange: 0.06)
        case "evt_2026_04_muse_deepseekv4":
            applyStockShock(ticker: "META", pctChange: 0.08)
            applyStockShock(ticker: "NVDA", pctChange: -0.06)
        case "evt_2026_09_gpt6_hf", "evt_2026_12_gpt63_deepseek41":
            applyStockShock(ticker: "MSFT", pctChange: 0.08)
            applyStockShock(ticker: "NVDA", pctChange: 0.07)
        case "evt_2026_10_kimi_gemini4":
            applyStockShock(ticker: "GOOGL", pctChange: 0.10)
        default:
            break
        }
    }

    func buyStock(ticker: String, amountUSD: Double) {
        guard amountUSD > 0 else { return }
        guard state.cash >= amountUSD else {
            showToast("现金不足，无法买入 \(ticker)（需 \(Formatters.currency(amountUSD))）")
            return
        }
        guard let idx = state.stocks.firstIndex(where: { $0.ticker == ticker }) else { return }
        let price = max(0.01, state.stocks[idx].price)
        let newShares = amountUSD / price
        let oldShares = state.stocks[idx].sharesOwned
        let oldCostTotal = oldShares * (state.stocks[idx].avgCost > 0 ? state.stocks[idx].avgCost : price)
        let totalShares = oldShares + newShares
        state.stocks[idx].avgCost = (oldCostTotal + amountUSD) / max(0.0001, totalShares)
        state.stocks[idx].sharesOwned = totalShares
        state.cash -= amountUSD
        save()
        showToast("已买入 \(Formatters.currency(amountUSD)) 的 \(ticker)")
    }

    func sellHalfStock(ticker: String) {
        guard let idx = state.stocks.firstIndex(where: { $0.ticker == ticker }), state.stocks[idx].sharesOwned > 0 else { return }
        let sellShares = state.stocks[idx].sharesOwned * 0.5
        let proceeds = sellShares * state.stocks[idx].price
        state.cash += proceeds
        state.stocks[idx].sharesOwned -= sellShares
        save()
        showToast("已减仓 50% \(ticker)，回笼 \(Formatters.currency(proceeds))")
    }

    func sellAllStock(ticker: String) {
        guard let idx = state.stocks.firstIndex(where: { $0.ticker == ticker }), state.stocks[idx].sharesOwned > 0 else { return }
        let proceeds = state.stocks[idx].positionValue
        state.cash += proceeds
        state.stocks[idx].sharesOwned = 0
        state.stocks[idx].avgCost = 0
        save()
        showToast("已清仓 \(ticker)，回笼现金 \(Formatters.currency(proceeds))")
    }

    // MARK: - AI Safety & Regulatory Investment (Real Cost Scaling + Policy Diplomat Talent!)
    var safetyAuditCost: Double {
        let base = max(350_000.0, state.valuation * 0.008)
        let discount = state.talents.contains(.policyDiplomat) ? 0.70 : 1.0
        return base * discount
    }

    func investInSafetyAlignment() {
        let cost = safetyAuditCost
        guard state.cash >= cost else {
            showToast("现金不足，第三方安全审计需 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        state.safetyAlignment = min(100, state.safetyAlignment + 14)
        state.regulatoryPressure = max(0, state.regulatoryPressure - 12)
        state.reputation = min(100, state.reputation + 2)
        checkMilestones()
        save()
        showToast("完成安全审计：对齐 +14，监管压力 -12")
    }

    // MARK: - Engineering Infrastructure, Agent Harness & Power MW Expansion
    func infraLevel(for track: InfraTrack) -> Int {
        switch track {
        case .agentHarness: return state.harnessLevel
        case .inferenceStack: return state.inferenceStackLevel
        case .trainingInfra: return state.trainingInfraLevel
        }
    }

    func upgradeInfra(_ track: InfraTrack) {
        let lvl = infraLevel(for: track)
        guard lvl < 5 else {
            showToast("\(track.rawValue) 已升至满级 Lv.5！")
            return
        }
        let reqEng = track.minEngineers(currentLevel: lvl)
        let haveEng = (track == .agentHarness) ? (state.researchers + state.productEngineers) : state.infraEngineers
        guard haveEng >= reqEng else {
            let roleName = track == .agentHarness ? "算法+产品工程师" : "算力系统工程师"
            showToast("升级 Lv.\(lvl + 1) 需要至少 \(reqEng) 名\(roleName)")
            return
        }
        let cost = track.nextCost(currentLevel: lvl)
        guard state.cash >= cost else {
            showToast("现金不足，需要 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        switch track {
        case .agentHarness: state.harnessLevel += 1
        case .inferenceStack:
            state.inferenceStackLevel += 1
            for idx in state.releasedModels.indices {
                state.releasedModels[idx].tokensPerSec += 18.0
            }
        case .trainingInfra: state.trainingInfraLevel += 1
        }
        state.reputation = min(100, state.reputation + 2.5)
        addUniqueNews(
            key: "infra_\(track.id)_\(lvl + 1)",
            tag: "基建突破",
            headline: "\(state.companyName) 将【\(track.rawValue)】升级至 Lv.\(lvl + 1)！",
            detail: track.levelEffectText(level: lvl + 1),
            isBreaking: false
        )
        checkMilestones()
        save()
        showToast("\(track.rawValue) 升级至 Lv.\(lvl + 1)！")
    }

    func nextPowerExpansion() -> (addedMW: Double, costUSD: Double, label: String) {
        let cur = state.powerCapacityMW
        if cur < 1.0 { return (0.75, 450_000, "扩容至 1 MW 商用液冷机房") }
        if cur < 5.0 { return (4.0, 2_800_000, "签约 5 MW 区域变电站直供") }
        if cur < 25.0 { return (20.0, 14_000_000, "建设 25 MW 超算中心集群") }
        if cur < 100.0 { return (75.0, 48_000_000, "签下 100 MW 绿电/天然气专线") }
        return (150.0, 110_000_000, "签约 +150 MW 小型核电 SMR 供电")
    }

    func expandPowerGrid() {
        let plan = nextPowerExpansion()
        guard state.cash >= plan.costUSD else {
            showToast("现金不足，电力扩容需 \(Formatters.currency(plan.costUSD))")
            return
        }
        state.cash -= plan.costUSD
        state.powerCapacityMW += plan.addedMW
        save()
        showToast("电力扩容成功！总容量达 \(String(format: "%.2f", state.powerCapacityMW)) MW")
    }

    // MARK: - 4-Stage Self-Developed ASIC / TPU R&D (With Silicon Architect Talent & Tape-out Risk!)
    var asicNextStageCost: Double {
        let discount = state.talents.contains(.siliconArchitect) ? 0.75 : 1.0
        return state.asicStage.nextStageCost * discount
    }

    func startNextASICStage() {
        guard state.asicStage != .massProduction else {
            showToast("自研 ASIC / TPU 已量产部署！")
            return
        }
        guard state.asicStageMonthsLeft == 0 else {
            showToast("当前阶段研发中，还需 \(state.asicStageMonthsLeft) 个月")
            return
        }
        let reqInfra = state.asicStage.minInfraEngineers
        guard state.infraEngineers >= reqInfra else {
            showToast("推进下一阶段需至少 \(reqInfra) 名算力系统工程师（当前 \(state.infraEngineers) 名）")
            return
        }
        let cost = asicNextStageCost
        guard state.cash >= cost else {
            showToast("现金不足，本阶段需投入 \(Formatters.currency(cost))")
            return
        }

        state.cash -= cost
        state.asicStageMonthsLeft = state.asicStage.nextStageMonths
        if let next = ASICStage(rawValue: state.asicStage.rawValue + 1) {
            state.asicStage = next
        }
        save()
        showToast("已启动 \(state.asicStage.title)（预计 \(state.asicStageMonthsLeft) 个月）")
    }

    private func progressASICDevelopment() {
        guard state.asicStageMonthsLeft > 0 else { return }
        state.asicStageMonthsLeft -= 1
        if state.asicStageMonthsLeft == 0 {
            if state.asicStage == .tapeOut {
                // Real Silicon Tape-out Yield Risk!
                let hasHardwareLegend = state.hiredLegends.contains { $0.id == "jeff_dean" || $0.id == "tri_dao" || $0.id == "jim_fan" }
                let engReduction = min(0.18, Double(max(0, state.infraEngineers - 12)) * 0.01)
                let packMult = state.unlockedHardwareTechs.contains(.sovereignPackaging) ? 0.5 : 1.0
                let talentMult = state.talents.contains(.siliconArchitect) ? 0.50 : 1.0
                let failChance = max(0.03, (0.35 - engReduction - (hasHardwareLegend ? 0.12 : 0.0)) * packMult * talentMult)
                if Double.random(in: 0...1) < failChance {
                    state.asicTapeOutFailures += 1
                    state.asicStage = .rtlDesign
                    state.reputation = max(0, state.reputation - 5)
                    addUniqueNews(
                        key: "asic_fail_\(state.asicTapeOutFailures)_\(state.totalMonthsPlayed)",
                        tag: "流片翻车",
                        headline: "惨痛失利：\(state.companyName) 自研 ASIC 首次流片良率崩盘！",
                        detail: "晶圆点亮测试发现互联总线时序违例，数千万美元流片费打水漂，被迫退回 RTL 阶段重修（累计失败 \(state.asicTapeOutFailures) 次）。",
                        isBreaking: true
                    )
                    postSocial(
                        platform: .hackerNews,
                        handle: "silicon_veteran",
                        content: "听说 \(state.companyName) 自研 TPU 第一次流片翻车了……硬件可不是改两行 Python 就能热更新的 💸",
                        likes: Int.random(in: 1800...6500)
                    )
                    return
                }
            }

            if state.asicStage == .massProduction {
                state.reputation = min(100, state.reputation + 15)
                addUniqueNews(
                    key: "asic_mass_prod",
                    tag: "硬件核弹",
                    headline: "\(state.companyName) 自研 AI 专用 ASIC 芯片正式量产上机！",
                    detail: "历经四阶段研发与流片考验，全集群有效算力 +45%、能耗与推理成本 -32%，彻底摆脱高端 GPU 出口禁令！",
                    isBreaking: true
                )
                applyStockShock(ticker: "NVDA", pctChange: -0.09)
                applyStockShock(ticker: "TSM", pctChange: 0.04)
                checkMilestones()
            } else {
                showToast("自研 ASIC 完成 \(state.asicStage.title)，可推进下一阶段！")
            }
        }
    }

    // MARK: - Multi-Stage Model Training Pipeline (Exact Fractional Pretraining + Live Interventions)
    func monthlySpikeRisk(for precision: TrainingPrecision, overclocked: Bool = false, lrStabilized: Bool = false) -> Double {
        let hasJeffDean = state.hiredLegends.contains { $0.id == "jeff_dean" }
        let infraMitigation = Double(state.trainingInfraLevel) * 0.02 + min(0.08, Double(state.infraEngineers) * 0.005)
        let opticalMitigation = state.unlockedHardwareTechs.contains(.opticalInterconnect) ? 0.05 : 0.0
        let clusterAcqMitigation = state.acquiredStartupIds.contains("acq_cluster_os") ? 0.05 : 0.0
        let phdMitigation = state.background == .phdDropout ? 0.03 : 0.0
        var monthly = hasJeffDean
            ? max(0.01, 0.015 + precision.spikeRiskDelta * 0.35)
            : max(0.02, 0.18 + precision.spikeRiskDelta - infraMitigation - opticalMitigation - clusterAcqMitigation - phdMitigation - (state.talents.contains(.archIntuition) ? 0.04 : 0.0))
        if overclocked { monthly += 0.07 }
        if lrStabilized { monthly *= 0.45 }
        return min(0.45, max(0.01, monthly))
    }

    func estimatedPretrainingMonthlyCompute(for arch: ModelArchitecture, overclocked: Bool = false) -> Double {
        let bgSpeedBonus = state.background == .bigTechResearcher ? 1.15 : 1.0
        let overclockMult = overclocked ? 1.40 : 1.0
        return max(
            1.0,
            state.effectiveComputePerMonth
                * arch.computeEfficiency
                * state.hq.engineeringSpeedMultiplier
                * state.culture.speedMultiplier
                * bgSpeedBonus
                * overclockMult
        )
    }

    func activeTrainingEstMonthsLeft() -> Int {
        guard let job = state.activeTraining else { return 0 }
        if job.stage == .pretraining {
            let remaining = max(0.0, job.totalComputeNeeded - job.completedCompute)
            let rate = estimatedPretrainingMonthlyCompute(for: job.architecture, overclocked: job.overclockActive)
            return max(1, Int(ceil(remaining / rate)))
        }
        return job.stageMonthsRemaining
    }

    func activeTrainingMFUPercent() -> Int {
        var mfu = 38 + state.trainingInfraLevel * 5
        if state.unlockedTechs.contains(.flashAttention) { mfu += 6 }
        if state.unlockedTechs.contains(.fp4Kernels) { mfu += 5 }
        if state.unlockedTechs.contains(.ptxCustomKernels) { mfu += 4 }
        if state.unlockedHardwareTechs.contains(.opticalInterconnect) { mfu += 4 }
        if state.hasCustomASIC { mfu += 6 }
        if state.activeTraining?.overclockActive == true { mfu += 4 }
        return min(76, max(28, mfu))
    }

    private func advancePretrainingStep(fraction: Double) {
        guard var job = state.activeTraining, job.stage == .pretraining else { return }

        let monthlyRate = estimatedPretrainingMonthlyCompute(for: job.architecture, overclocked: job.overclockActive)
        let computeDone = monthlyRate * fraction
        job.completedCompute += computeDone

        let progress = job.progress
        let baseLoss = max(0.76, 4.2 * exp(-2.32 * progress))
        let monthlySpikeChance = monthlySpikeRisk(
            for: job.precision,
            overclocked: job.overclockActive,
            lrStabilized: job.lrStabilized
        )
        let stepSpikeChance = min(0.45, max(0.005, monthlySpikeChance * fraction))

        if Double.random(in: 0...1) < stepSpikeChance && progress < 0.88 {
            job.hadLossSpike = true
            job.spikeMitigated = false
            job.currentLoss = baseLoss + Double.random(in: 0.25...0.55)
            job.completedCompute = max(0, job.completedCompute - computeDone * 0.35)
            job.lossHistory.append(job.currentLoss)
            job.spikeIndices.append(max(0, job.lossHistory.count - 1))
            addUniqueNews(
                key: "loss_spike_\(job.name)_\(state.totalMonthsPlayed)",
                tag: "研发警报",
                headline: "\(job.name) 预训练遭遇梯度爆炸 (Loss Spike)",
                detail: "节点掉卡与精度波动引发 Loss 发散，可在【训练控制台】执行 Checkpoint 回滚与脏数据清洗以挽回 Elo 损失！",
                isBreaking: false
            )
        } else {
            let jitter = Double.random(in: -0.025...0.02)
            job.currentLoss = max(0.74, baseLoss + jitter)
            job.lossHistory.append(job.currentLoss)
        }

        if job.lossHistory.count > 40 {
            let dropCount = job.lossHistory.count - 40
            job.lossHistory.removeFirst(dropCount)
            job.spikeIndices = job.spikeIndices.compactMap { idx in
                let shifted = idx - dropCount
                return shifted >= 0 ? shifted : nil
            }
        }

        // Logarithmic researcher quality scaling (prevents infinite Elo!)
        let researcherPower = 1.0 + 0.14 * log2(1.0 + Double(state.researchers)) + min(0.35, Double(state.starScientists) * 0.06)
        let phdBreakthroughBonus = state.background == .phdDropout ? 1.08 : 1.0
        let stabilizeQualityMult = job.lrStabilized ? 1.12 : 1.0
        job.qualityAccumulation += researcherPower * state.origin.researchMultiplier * state.orgEfficiency * phdBreakthroughBonus * stabilizeQualityMult * fraction

        if job.completedCompute >= job.totalComputeNeeded {
            job.completedCompute = job.totalComputeNeeded
            job.overclockActive = false
            job.stage = .awaitingMidTraining
            state.activeTraining = job
            showPipelineSheet = true
            showToast("\(job.name) 预训练收敛！进入阶段 2/5 中期退火决策")
        } else {
            state.activeTraining = job
        }
    }

    private func progressTrainingJob(pretrainingAlreadyAdvanced: Bool) {
        guard var job = state.activeTraining else { return }

        switch job.stage {
        case .pretraining:
            if !pretrainingAlreadyAdvanced {
                advancePretrainingStep(fraction: 1.0)
            }

        case .midTraining:
            job.stageMonthsRemaining = max(0, job.stageMonthsRemaining - 1)
            if job.stageMonthsRemaining == 0 {
                job.stage = .awaitingSFT
                state.activeTraining = job
                showPipelineSheet = true
            } else {
                state.activeTraining = job
            }

        case .sft:
            job.stageMonthsRemaining = max(0, job.stageMonthsRemaining - 1)
            if job.stageMonthsRemaining == 0 {
                job.stage = .awaitingPostTraining
                state.activeTraining = job
                showPipelineSheet = true
            } else {
                state.activeTraining = job
            }

        case .postTraining:
            job.stageMonthsRemaining = max(0, job.stageMonthsRemaining - 1)
            if job.stageMonthsRemaining == 0 {
                job.stage = .awaitingRedTeam
                state.activeTraining = job
                showPipelineSheet = true
            } else {
                state.activeTraining = job
            }

        case .redTeaming:
            job.stageMonthsRemaining = max(0, job.stageMonthsRemaining - 1)
            if job.stageMonthsRemaining == 0 {
                state.activeTraining = nil
                finalizeJobToVaultAndPrompt(job)
            } else {
                state.activeTraining = job
            }

        case .awaitingMidTraining, .awaitingSFT, .awaitingPostTraining, .awaitingRedTeam:
            state.activeTraining = job
        }
    }

    func abortActiveTraining() {
        guard let job = state.activeTraining else { return }
        state.activeTraining = nil
        showPipelineSheet = false
        save()
        showToast("已中止 \(job.name) 的研发任务，算力集群已释放")
    }

    // MARK: - Live Pretraining Interventions (Overclock / Stabilize LR / Spike Recovery / Early Stop)
    func overclockCost(for job: ActiveTrainingJob) -> Double {
        max(120_000, min(900_000, job.scale.computeRequired * 18.0 + 140_000))
    }

    func stabilizeLRCost(for job: ActiveTrainingJob) -> Double {
        max(100_000, min(650_000, job.scale.computeRequired * 12.0 + 110_000))
    }

    func recoverSpikeCost(for job: ActiveTrainingJob) -> Double {
        max(90_000, min(550_000, job.scale.computeRequired * 10.0 + 95_000))
    }

    func overclockActiveTraining() {
        guard var job = state.activeTraining, job.stage == .pretraining else { return }
        guard !job.overclockActive else {
            showToast("本周期集群超频已在运行中（速度 +40%）")
            return
        }
        let cost = overclockCost(for: job)
        guard state.cash >= cost else {
            showToast("现金不足，临时算力超频需 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        job.overclockActive = true
        state.activeTraining = job
        save()
        showToast("⚡️ 集群临时算力超频已激活：本周期预训练速度 +40%！")
    }

    func stabilizeTrainingLR() {
        guard var job = state.activeTraining, job.stage == .pretraining else { return }
        guard !job.lrStabilized else {
            showToast("Cosine 学习率调度与梯度裁剪已生效")
            return
        }
        let cost = stabilizeLRCost(for: job)
        guard state.cash >= cost else {
            showToast("现金不足，动态学习率调优需 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        job.lrStabilized = true
        state.activeTraining = job
        save()
        showToast("🎛 已启用自适应学习率与梯度裁剪：炸梯风险减半，收敛质量 +8 Elo！")
    }

    func recoverLossSpike() {
        guard var job = state.activeTraining, job.stage == .pretraining else { return }
        guard job.hadLossSpike && !job.spikeMitigated else {
            showToast("当前未检测到未修复的 Loss Spike")
            return
        }
        let cost = recoverSpikeCost(for: job)
        guard state.cash >= cost else {
            showToast("现金不足，脏数据清洗与热回滚需 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        job.spikeMitigated = true
        let smoothed = max(0.76, 4.2 * exp(-2.32 * job.progress))
        job.currentLoss = smoothed
        job.lossHistory.append(smoothed)
        state.activeTraining = job
        save()
        showToast("🛟 Checkpoint 回滚并清洗异常数据批成功！-22 Elo 炸梯惩罚已彻底消除")
    }

    func earlyStopPretraining() {
        guard var job = state.activeTraining, job.stage == .pretraining else { return }
        guard job.progress >= 0.72 else {
            showToast("预训练进度需至少达到 72% 才可提前截断进入退火阶段")
            return
        }
        job.overclockActive = false
        job.stage = .awaitingMidTraining
        state.activeTraining = job
        showPipelineSheet = true
        save()
        showToast("⏩ 已在 \(Int(job.progress * 100))% 提前截断预训练，立即进入阶段 2/5 抢占发布窗口！")
    }

    func selectMidTraining(_ strategy: MidTrainingStrategy) {
        guard var job = state.activeTraining, job.stage == .awaitingMidTraining else { return }
        guard state.cash >= strategy.costUSD else {
            showToast("现金不足，该中期退火方案需 \(Formatters.currency(strategy.costUSD))")
            return
        }
        state.cash -= strategy.costUSD
        job.midTrainingChoice = strategy
        if strategy.months == 0 {
            job.stage = .awaitingSFT
            state.activeTraining = job
        } else {
            job.stage = .midTraining
            job.stageMonthsRemaining = strategy.months
            state.activeTraining = job
            showPipelineSheet = false
            showToast("已启动阶段 2/5：\(strategy.rawValue)")
        }
        save()
    }

    func selectSFT(_ strategy: SFTStrategy) {
        guard var job = state.activeTraining, job.stage == .awaitingSFT else { return }
        guard state.cash >= strategy.costUSD else {
            showToast("现金不足，该 SFT 方案需 \(Formatters.currency(strategy.costUSD))")
            return
        }
        state.cash -= strategy.costUSD
        job.sftChoice = strategy
        if strategy.months == 0 {
            job.stage = .awaitingPostTraining
            state.activeTraining = job
        } else {
            job.stage = .sft
            job.stageMonthsRemaining = strategy.months
            state.activeTraining = job
            showPipelineSheet = false
            showToast("已启动阶段 3/5：\(strategy.rawValue)")
        }
        save()
    }

    func selectPostTraining(_ strategy: PostTrainingStrategy) {
        guard var job = state.activeTraining, job.stage == .awaitingPostTraining else { return }
        let grpoMult = state.unlockedTechs.contains(.grpoFramework) ? 0.65 : 1.0
        let foundryMult = state.acquiredStartupIds.contains("acq_data_foundry") ? 0.80 : 1.0
        let cost = strategy.costUSD * grpoMult * foundryMult
        guard state.cash >= cost else {
            showToast("现金不足，该后训练方案需 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        state.safetyAlignment = min(100, max(0, state.safetyAlignment + strategy.safetyDelta))
        state.regulatoryPressure = min(100, max(0, state.regulatoryPressure + strategy.regDelta))
        job.postTrainingChoice = strategy

        if strategy.months == 0 {
            job.stage = .awaitingRedTeam
            state.activeTraining = job
        } else {
            job.stage = .postTraining
            job.stageMonthsRemaining = strategy.months
            state.activeTraining = job
            showPipelineSheet = false
            showToast("已启动 \(strategy.rawValue)（\(strategy.months) 个月）")
        }
        save()
    }

    func selectRedTeam(_ strategy: RedTeamStrategy) {
        guard var job = state.activeTraining, job.stage == .awaitingRedTeam else { return }
        guard state.cash >= strategy.costUSD else {
            showToast("现金不足，该阶段需 \(Formatters.currency(strategy.costUSD))")
            return
        }
        state.cash -= strategy.costUSD
        state.safetyAlignment = min(100, max(0, state.safetyAlignment + strategy.safetyDelta))
        state.regulatoryPressure = min(100, max(0, state.regulatoryPressure + strategy.regDelta))
        job.redTeamChoice = strategy

        if strategy.months == 0 {
            state.activeTraining = nil
            showPipelineSheet = false
            finalizeJobToVaultAndPrompt(job)
        } else {
            job.stage = .redTeaming
            job.stageMonthsRemaining = strategy.months
            state.activeTraining = job
            showPipelineSheet = false
            let label = strategy == .quantDistillTurbo ? "红队审计 + FP4/投机极限加速" : "深度红队安全压测"
            showToast("已启动\(label)（1 个月）")
        }
        save()
    }

    // MARK: - Hardcore Revenue Model (Diminishing Returns + Inference Bottleneck + Model Decay)
    private func calculateMonthlyRevenue() -> Double {
        let topMarketElo = max(920, arenaLeaderboard.first?.elo ?? 920)
        var totalRev: Double = state.enterpriseContractMonthly + (state.unlockedHardwareTechs.contains(.edgeNPUSoC) ? 520_000.0 : 0.0)

        let focusRevBonus = state.focus == .codingAgent ? 1.22 : 1.0
        let focusUserBonus = state.focus == .multimodalWorld ? 1.25 : 1.0
        let cultureStarBonus = state.culture == .openUtopia ? 1.25 : 1.0
        let legendStarBonus = state.legendStarMultiplier
        let harnessRevBonus = 1.0 + Double(state.harnessLevel) * 0.12

        // Logarithmic Product Engineer bonus (hiring 300 PMs can NO LONGER print infinite money!)
        let productBonus = (1.0 + 0.18 * log2(1.0 + Double(state.productEngineers)))
            * (state.talents.contains(.productGod) ? 1.25 : 1.0)
            * state.orgEfficiency

        let capacityK = state.effectiveInferenceCapacityK
        var totalActiveUsersK: Double = 0

        for idx in state.releasedModels.indices {
            var model = state.releasedModels[idx]
            let effectiveElo = model.eloScore + state.harnessEloBonus
            let eloGap = topMarketElo - effectiveElo

            // Sharp competitiveness curve: lagging >100 Elo crushes revenue
            let competitiveness = max(0.05, 1.0 - Double(max(0, eloGap)) / 145.0)

            // Real model aging decay: older than 12 months rapidly loses relevance
            let ageMonths = (state.year - model.releaseYear) * 12 + (state.month - model.releaseMonth)
            let ageDecay = ageMonths > 12 ? max(0.25, 1.0 - Double(ageMonths - 12) * 0.06) : 1.0

            let hypeFactor = max(0.65, min(2.2, state.vcHypeIndex))
            let nonLLMPioneerBonus = (model.domain != .llm && state.talents.contains(.multimodalPioneer)) ? 1.20 : 1.0
            let domainMMRevMult = model.domain.revenueMultiplier
                * nonLLMPioneerBonus
                * (1.0 + model.multimodalModules.reduce(0.0) { $0 + $1.revenueBonusPct })

            switch model.license {
            case .closedAPI:
                if state.apiSuspensionMonths > 0 {
                    model.activeUsersK = max(0.5, model.activeUsersK * 0.72)
                    model.monthlyRevenue = 0
                } else {
                    let growth = (competitiveness * 11.0 * model.apiGrowthMultiplier * hypeFactor * focusUserBonus * ageDecay) - 4.8
                    model.activeUsersK = max(0.2, min(capacityK * 1.15, model.activeUsersK + growth))
                    let servedUsers = min(model.activeUsersK, capacityK)
                    let codeIdeBoost = (model.domain == .llm && state.acquiredStartupIds.contains("acq_code_ide")) ? 1.25 : 1.0
                    let rev = servedUsers * 1_150.0 * model.apiRevenueMultiplier * productBonus * competitiveness * focusRevBonus * harnessRevBonus * domainMMRevMult * codeIdeBoost * ageDecay
                    model.monthlyRevenue = max(0, rev)
                    totalRev += model.monthlyRevenue
                }

            case .openWeights:
                let starGain = Int(max(10, competitiveness * 780 * hypeFactor * cultureStarBonus * legendStarBonus * ageDecay))
                model.githubStars += starGain
                state.githubStars += starGain
                model.activeUsersK = max(0.5, model.activeUsersK * 0.94 + competitiveness * 7.5 * focusUserBonus * ageDecay)
                let rev = model.activeUsersK * 460.0 * productBonus * competitiveness * focusRevBonus * harnessRevBonus * domainMMRevMult * ageDecay
                model.monthlyRevenue = max(0, rev)
                totalRev += model.monthlyRevenue

            case .openSourceApache:
                let osBonus = state.talents.contains(.openSourceEvangelist) ? 1.40 : 1.0
                let bgBonus = state.background == .openSourceLegend ? 1.35 : 1.0
                let starGain = Int(max(40, competitiveness * 2_000 * hypeFactor * osBonus * bgBonus * cultureStarBonus * legendStarBonus * ageDecay))
                model.githubStars += starGain
                state.githubStars += starGain
                model.activeUsersK = max(1.0, model.activeUsersK * 0.95 + competitiveness * 13.0 * focusUserBonus * ageDecay)
                let rev = model.activeUsersK * 260.0 * productBonus * (state.hq == .tokyo ? 1.20 : 1.0) * focusRevBonus * harnessRevBonus * domainMMRevMult * ageDecay
                model.monthlyRevenue = max(0, rev)
                totalRev += model.monthlyRevenue
            }

            totalActiveUsersK += model.activeUsersK
            state.releasedModels[idx] = model
        }

        // Real-World C-End Consumer Subscription Simulation (Free / Plus $8-$40 / Pro $60-$300)
        totalRev += simulateMonthlySubscriptions(topMarketElo: topMarketElo)

        // Active B2B Model Licensing & API Enterprise Contracts
        if state.apiSuspensionMonths == 0 {
            totalRev += state.monthlyB2BLicensingRevenue
        }

        // If total demand exceeds inference cluster bandwidth -> HTTP 429 churn warning!
        if state.totalActiveInferenceDemandK > capacityK * 1.08 && Double.random(in: 0...1) < 0.45 {
            addUniqueNews(
                key: "http_429_\(state.year)_\(state.month)",
                tag: "算力告急",
                headline: "线上推理带宽过载：\(state.companyName) API 频繁触发 HTTP 429 限流！",
                detail: "用户与 B 端调用需求超出推理集群上限，建议开启【应急云扩容】或升级【推理引擎与量化栈】保住 SLA。",
                isBreaking: false
            )
        }

        // Launched Commercial AI Products revenue (from R&D Center!)
        for prod in state.launchedProducts {
            totalRev += state.estimatedProductMonthlyRevenue(prod)
        }

        return totalRev
    }

    // MARK: - Dynamic Competitor Evolution (Real Flagships + Relentless Competition)
    private func activateCompetitorsIfDue() {
        let entryPlatforms: [SocialPlatform] = [.x, .hackerNews, .bilibili, .cnCommunity, .discord]
        var entrySocialCount = 0

        for idx in state.competitors.indices {
            if !state.competitors[idx].isActive && !state.competitors[idx].acquired {
                let c = state.competitors[idx]
                if (state.year > c.entryYear) || (state.year == c.entryYear && state.month >= c.entryMonth) {
                    let flagship = c.evolvedFlagship(year: state.year, month: state.month)
                    state.competitors[idx].isActive = true
                    state.competitors[idx].flagshipModel = flagship

                    addUniqueNews(
                        key: "comp_entry_\(c.id)",
                        tag: "新锐入局",
                        headline: "新势力登场：\(c.name)（\(c.hq)）携 \(flagship) 正式杀入全球大模型赛道！",
                        detail: c.prefersOpenSource
                            ? "\(c.name) 主打开源开放路线，AA 榜单多款模型矩阵同步上线，行业竞争进一步升温。"
                            : "\(c.name) 重金押注闭源商业大模型与企业 API，AA 全球横向对比再添劲敌！",
                        isBreaking: false
                    )

                    if entrySocialCount < 2 {
                        let platform = entryPlatforms[(state.totalMonthsPlayed + entrySocialCount) % entryPlatforms.count]
                        let openNote = c.prefersOpenSource ? "居然直接走开源路线，本地部署党狂喜！" : "首秀定价和速度挺能打，闭源赛道又要卷起来了！"
                        let handle: String = {
                            switch platform {
                            case .x: return "@ai_radar_global"
                            case .hackerNews: return "frontier_watcher"
                            case .bilibili: return "硬核AI评测君"
                            case .cnCommunity: return "知乎 · 大模型观察员"
                            default: return "lab-tracker"
                            }
                        }()
                        postSocial(
                            platform: platform,
                            handle: handle,
                            content: "新玩家入场！\(c.name) 刚把 \(flagship) 端上 Artificial Analysis 榜单，\(openNote) 坐看 \(state.companyName) 怎么接招 🔥",
                            likes: Int.random(in: 2400...13500),
                            tag: "#新势力入局",
                            replies: [
                                "bench_runner: 刚在 AA 横向表拉了一下 \(c.shortBrandName) 的数据，速度跟性价比有点东西。",
                                "dev_choice: 20多家大厂神仙打架，最后受益的还是我们调用 API 的开发者 😂"
                            ],
                            sentiment: "热议"
                        )
                        entrySocialCount += 1
                    }
                }
            }
        }
    }

    private func updateCompetitors() {
        let playerBest = state.bestPlayerElo
        let baseCeiling = eraEloCeiling()
        // Rivals refuse to stay stuck: if player surges ahead, top rivals scale up aggressively!
        let dynamicCeiling = max(baseCeiling, playerBest + 18)
        var emittedRivalPushNews = false

        for idx in state.competitors.indices {
            guard state.competitors[idx].isActive else { continue }
            var c = state.competitors[idx]

            // Keep flagship model name historically accurate!
            c.flagshipModel = c.evolvedFlagship(year: state.year, month: state.month)

            // Preserve realistic tier spread across 22 global labs while keeping leaders fierce
            let tierOffset = c.monthlyGrowthRate < 5.4 ? 26 : (c.monthlyGrowthRate < 6.0 ? 12 : 0)
            let labCeiling = max(920, dynamicCeiling - tierOffset)
            if c.arenaElo < labCeiling {
                let low = min(2.4, c.monthlyGrowthRate)
                let step = Int(Double.random(in: low...max(low + 0.5, c.monthlyGrowthRate)))
                c.arenaElo = min(labCeiling, c.arenaElo + step)
            }

            // Aggressive catch-up if player holds #1 (capped to 1 headline per month across 22 labs)
            if playerBest > c.arenaElo + 12 && Double.random(in: 0...1) < 0.11 {
                c.arenaElo += Int.random(in: 10...24)
                if !emittedRivalPushNews {
                    emittedRivalPushNews = true
                    addUniqueNews(
                        key: "rival_push_\(c.id)_\(state.year)",
                        tag: "巨头反扑",
                        headline: "\(c.name) 投入万卡集群紧急升级 \(c.flagshipModel)！",
                        detail: "面对 \(state.companyName) 的榜首压制，\(c.name) 加速后训练迭代并宣布 API 降价抢客。",
                        isBreaking: false
                    )
                }
            }

            c.valuationBillions = min(2_500.0, max(0.2, c.valuationBillions * (1.0 + 0.008 * min(2.0, state.vcHypeIndex))))
            state.competitors[idx] = c
        }
    }

    private static func eraEloCeiling(forYear year: Int) -> Int {
        switch year {
        case ...2017: return 925
        case 2018: return 990
        case 2019: return 1055
        case 2020: return 1135
        case 2021: return 1195
        case 2022: return 1265
        case 2023: return 1345
        case 2024: return 1430
        case 2025: return 1515
        case 2026: return 1610
        default: return 1610 + (year - 2026) * 85
        }
    }

    private func eraEloCeiling() -> Int {
        Self.eraEloCeiling(forYear: state.year)
    }

    private func recalculateValuation() {
        let arr = state.lastMonthlyRevenue * 12.0
        let arrMultiple = 11.0 * min(2.4, state.vcHypeIndex)
        let techValue = Double(max(0, state.bestPlayerElo - 820)) * 240_000.0 * min(2.2, state.vcHypeIndex)
        let communityValue = Double(state.githubStars) * 420.0
        let infraValue = Double(state.harnessLevel + state.inferenceStackLevel + state.trainingInfraLevel) * 18_000_000.0
        let asicValue = (state.hasCustomASIC ? 850_000_000.0 : 0.0) + Double(state.unlockedHardwareTechs.count) * 45_000_000.0 + (state.builtDataCenters.contains(.stargateGigawatt) ? 1_800_000_000.0 : 0.0)
        let legendValue = Double(state.hiredLegends.count) * 35_000_000.0
        let talentMultiplier = state.talents.contains(.visionaryPitcher) ? 1.25 : 1.0
        let bgMultiplier = state.background == .serialFounder ? 1.20 : 1.0
        let focusMult = state.focus == .generalAGI ? 1.10 : 1.0
        let publicMult = state.isPublicCompany
            ? (state.ipoExchange.valuationMultiplier * (state.talents.contains(.wallStreetShark) ? 1.22 : 1.0) * 1.10)
            : 1.0

        let computed = (arr * arrMultiple + techValue + communityValue + infraValue + state.totalOwnedCompute * 5_500.0 + asicValue + legendValue + state.totalStockPortfolioValue)
            * state.hq.vcMultiplier
            * state.origin.fundingMultiplier
            * talentMultiplier
            * bgMultiplier
            * focusMult
            * publicMult

        let target = max(2_500_000, computed)
        state.valuation = state.valuation * 0.65 + target * 0.35
        state.valuationHistory.append(state.valuation)
        if state.valuationHistory.count > 24 {
            state.valuationHistory.removeFirst()
        }
    }

    // MARK: - Historical & Dynamic Events (With Queue Support & Real Painful Trade-Offs)
    private func presentOrQueueEvent(_ event: HistoricalEvent) {
        if activeEventPopup == nil {
            activeEventPopup = event
        } else {
            pendingEventQueue.append(event)
        }
    }

    private func popNextQueuedEvent() {
        if !pendingEventQueue.isEmpty {
            activeEventPopup = pendingEventQueue.removeFirst()
        } else {
            activeEventPopup = nil
        }
    }

    @discardableResult
    private func checkAndTriggerHistoricalEvents() -> Bool {
        var triggeredAny = false
        for event in events {
            if event.year == state.year && event.month == state.month && !state.triggeredEventIds.contains(event.id) {
                state.triggeredEventIds.append(event.id)
                applyHistoricalEvent(event)
                triggeredAny = true
            }
        }
        return triggeredAny
    }

    private func maybeTriggerDynamicIndustryEvent() {
        guard state.totalMonthsPlayed >= 3, Double.random(in: 0...1) < 0.26 else { return }

        let isLateFrontier = state.year >= 2023 || state.bestPlayerElo >= 1220
        let sageMult = state.talents.contains(.alignmentSage) ? 0.35 : 1.0
        if isLateFrontier && state.safetyAlignment < 42 && Double.random(in: 0...1) < (0.28 * sageMult) {
            triggerRogueAIEvent()
            return
        }
        if isLateFrontier && state.regulatoryPressure > 65 && Double.random(in: 0...1) < 0.30 {
            triggerGovLimitEvent()
            return
        }

        // Before 2023 / frontier Elo, steer away from rogue AI & gov iron-fist events (rolls 3...16)
        let roll = isLateFrontier ? Int.random(in: 0...16) : Int.random(in: 3...16)
        switch roll {
        case 0:
            triggerRogueAIEvent()
        case 1:
            triggerGovLimitEvent()
        case 2:
            presentOrQueueEvent(HistoricalEvent(
                id: "dyn_safety_cyber_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "红队警报：内部模型自主编排出高危 0-day 漏洞利用链！",
                source: "内部安全评估",
                summary: "安全团队在沙盒压测中发现模型已具备自动攻破企业内网的能力，引发严重安全限制与监管争议。",
                impactNote: "所有选择都有真实代价。",
                vcHypeDelta: 0.04, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "gate_safety", title: "启动分级安全限制并延后商用", subtitle: "支出 $420K、监管大幅下降、声望 +6（但短期损失商业窗口）", cashDelta: -420000, reputationDelta: 6, starsDelta: 800, researchersDelta: 0, hypeBonus: 0.02),
                    EventChoice(id: "ship_unrestricted", title: "无视红队警告全量公开发布", subtitle: "极客流量核爆（Stars +9000），但声望 -12、监管压力剧增 +24！", cashDelta: 0, reputationDelta: -12, starsDelta: 9000, researchersDelta: 0, hypeBonus: 0.04)
                ]
            ))
        case 3:
            presentOrQueueEvent(HistoricalEvent(
                id: "dyn_copyright_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "全球出版商联盟正式起诉 \(state.companyName) 语料侵权！",
                source: "行业突发诉讼",
                summary: "多家顶级媒体集团联合索赔，要求披露预训练数据集构成并支付高额版权授权费。",
                impactNote: "花大钱和解，还是硬刚承受舆论与监管反噬？",
                vcHypeDelta: 0, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "settle_ip", title: "支付 $650K 签署版权授权和解协议", subtitle: "彻底消除诉讼风险，企业客户信任度提升（声望 +5）", cashDelta: -650000, reputationDelta: 5, starsDelta: 0, researchersDelta: 0, hypeBonus: 0),
                    EventChoice(id: "fight_ip", title: "强硬宣称“合理使用”应诉到底", subtitle: "律师费 $180K，开源社区力挺（Stars +2000），但主流声望 -7、监管 +10", cashDelta: -180000, reputationDelta: -7, starsDelta: 2000, researchersDelta: 0, hypeBonus: 0)
                ]
            ))
        case 4:
            presentOrQueueEvent(HistoricalEvent(
                id: "dyn_poach_attack_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "挖角危机：OpenAI 与 Meta 开出天价包裹围猎你的核心团队！",
                source: "猎头紧急情报",
                summary: "竞争对手盯上了你的骨干算法团队，承诺翻倍年薪与充沛 H100/B200 算力额度。",
                impactNote: "必须立刻掏钱发留任奖金，否则流失核心战力。",
                vcHypeDelta: 0, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "retention_bonus", title: "紧急发放 $550K 现金留任奖金 + 增发期权", subtitle: "保住全部骨干，团队士气大涨 +12", cashDelta: -550000, reputationDelta: 3, starsDelta: 0, researchersDelta: 0, hypeBonus: 0),
                    EventChoice(id: "let_them_go", title: "拒绝恶性竞价，任由高薪挖走", subtitle: "省下现金，但立刻流失 2 名算法研究员、士气 -10！", cashDelta: 0, reputationDelta: -4, starsDelta: 0, researchersDelta: -2, hypeBonus: 0)
                ]
            ))
        case 5:
            presentOrQueueEvent(HistoricalEvent(
                id: "dyn_power_grid_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "能源与环保铁拳：数据中心耗电超标，面临限电拉闸！",
                source: "能源监管局",
                summary: "集群高负载引发周边电网波动，环保组织抗议并要求征收高额碳税或强制降频。",
                impactNote: "电力与能耗已成为 AI 扩张的硬天花板。",
                vcHypeDelta: 0, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "green_nuclear", title: "花 $580K 购入绿电配额并升级液冷", subtitle: "消除限电风险，电力上限额外 +0.5 MW、ESG 声望 +5", cashDelta: -580000, reputationDelta: 5, starsDelta: 0, researchersDelta: 0, hypeBonus: 0.02),
                    EventChoice(id: "pay_carbon_tax", title: "硬抗缴纳 $280K 罚款保持满载", subtitle: "短期少花钱，但声望 -6、监管压力 +12", cashDelta: -280000, reputationDelta: -6, starsDelta: 0, researchersDelta: 0, hypeBonus: 0)
                ]
            ))
        case 6:
            presentOrQueueEvent(HistoricalEvent(
                id: "dyn_hf_leak_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "安全事故：未发布内部 Checkpoint 意外泄露到 HuggingFace！",
                source: "r/LocalLLaMA 爆炸新闻",
                summary: "虽然 10 分钟内删库，但早已被做成磁力链接传遍全球，竞争对手正连夜拆解你们的训练配方。",
                impactNote: "顺势开源还是发律师函？",
                vcHypeDelta: 0.03, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "embrace_leak", title: "顺水推舟：宣布将其转为开源社区预览版", subtitle: "Stars +10000、声望 +6，但对手借机偷师加速", cashDelta: 0, reputationDelta: 6, starsDelta: 10000, researchersDelta: 0, hypeBonus: 0.03),
                    EventChoice(id: "dmca_takedown", title: "花 $160K 全网 DMCA 下架并内部问责", subtitle: "保住配方，但开源社区群嘲（声望 -8，士气 -8）", cashDelta: -160000, reputationDelta: -8, starsDelta: 0, researchersDelta: 0, hypeBonus: 0)
                ]
            ))
        case 7:
            presentOrQueueEvent(HistoricalEvent(
                id: "dyn_cowos_shortage_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "供应链警报：台积电 CoWoS 先进封装爆单，GPU 现货暴涨！",
                source: "半导体产业链",
                summary: "各大云厂商疯狂加单，二级市场 H100/B200 现货溢价骤升，NVDA 与 TSM 股价应声大涨。",
                impactNote: "硬件采购成本上行。",
                vcHypeDelta: 0.05, gpuPriceMultiplier: 1.15, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "lock_supply", title: "花 $450K 预付定金锁定下季度配额", subtitle: "稳住算力供给，声望 +3，获赠 +25U 免费云额度", cashDelta: -450000, reputationDelta: 3, starsDelta: 0, researchersDelta: 0, hypeBonus: 0),
                    EventChoice(id: "wait_out", title: "按兵不动，依靠推理优化与 Harness 挖潜", subtitle: "保住现金，等待市场降温", cashDelta: 0, reputationDelta: 0, starsDelta: 600, researchersDelta: 0, hypeBonus: 0)
                ]
            ))
            applyStockShock(ticker: "NVDA", pctChange: 0.09)
            applyStockShock(ticker: "TSM", pctChange: 0.07)
        case 8:
            presentOrQueueEvent(HistoricalEvent(
                id: "dyn_pr_speedup_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "GitHub 匿名天才提交神级 Triton 核函数 PR，推理吞吐暴涨！",
                source: "GitHub / Hacker News",
                summary: "一名 19 岁开发者顺手优化了你们的 KV Cache 内存布局，帖子冲上 Hacker News 第一。",
                impactNote: "高薪收编还是发赏金？",
                vcHypeDelta: 0.02, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "hire_kid", title: "开出 $240K 签字费将其招入核心团队", subtitle: "直接新增 1 名算法研究员，社区美谈（Stars +3500）", cashDelta: -240000, reputationDelta: 5, starsDelta: 3500, researchersDelta: 1, hypeBonus: 0.02),
                    EventChoice(id: "bounty_thanks", title: "发放 $40K 赏金并公开致谢", subtitle: "低成本收获口碑（声望 +3，Stars +2000）", cashDelta: -40000, reputationDelta: 3, starsDelta: 2000, researchersDelta: 0, hypeBonus: 0)
                ]
            ))
        case 9:
            presentOrQueueEvent(HistoricalEvent(
                id: "dyn_distill_drama_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "行业风波：闭源巨头公开指责 \(state.companyName) 蒸馏其 API 输出！",
                source: "X / TechCrunch",
                summary: "一家头部实验室宣称在你们的测试回复中发现了自家系统的指纹，引发硅谷关于数据蒸馏合规性的大辩论。",
                impactNote: "如何化解舆论危机？",
                vcHypeDelta: 0.02, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "publish_data_audit", title: "花 $260K 公开全流程数据溯源与合成管线报告", subtitle: "彻底堵住悠悠众口！声望 +6、安全 +6、Stars +4000", cashDelta: -260000, reputationDelta: 6, starsDelta: 4000, researchersDelta: 0, hypeBonus: 0.03),
                    EventChoice(id: "clapback_meme", title: "官号发梗图反讽：“你们当年爬全网怎么不说？”", subtitle: "免费引爆全网流量（Stars +8000），但主流声望 -5、监管 +8", cashDelta: 0, reputationDelta: -5, starsDelta: 8000, researchersDelta: 0, hypeBonus: 0.04)
                ]
            ))
        case 10:
            presentOrQueueEvent(HistoricalEvent(
                id: "dyn_best_paper_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "学术高光：团队论文荣获 NeurIPS / ICML Best Paper 提名！",
                source: "NeurIPS / arXiv",
                summary: "你们关于训练稳定性与长上下文推理的论文获得评审团全票高分，全球顶校博士纷纷投来简历。",
                impactNote: "趁势扩大声望还是直接发 Offer 抢人？",
                vcHypeDelta: 0.04, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "paper_recruit_blitz", title: "在顶会现场斥资 $280K 举办极客晚宴直招博士", subtitle: "直接招揽 2 名算法研究员、士气 +8、声望 +5", cashDelta: -280000, reputationDelta: 5, starsDelta: 3000, researchersDelta: 2, hypeBonus: 0.03),
                    EventChoice(id: "open_repro_code", title: "零成本开源论文复现代码与评测权重", subtitle: "学术圈封神：Stars +7500、声望 +6", cashDelta: 0, reputationDelta: 6, starsDelta: 7500, researchersDelta: 0, hypeBonus: 0.02)
                ]
            ))
        case 11:
            presentOrQueueEvent(HistoricalEvent(
                id: "dyn_fiber_cut_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "机房惊魂：施工挖掘机意外挖断主数据中心万兆光纤！",
                source: "运维 P0 警报",
                summary: "集群跨机通信瞬间中断，线上 API 延迟飙升，预训练节点面临超时掉线风险。",
                impactNote: "紧急切云端容灾还是硬扛抢修？",
                vcHypeDelta: 0, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "failover_cloud", title: "花费 $220K 立刻切换多云异地容灾链路", subtitle: "服务零中断！赢得 B 端客户高度赞誉（声望 +4）", cashDelta: -220000, reputationDelta: 4, starsDelta: 0, researchersDelta: 0, hypeBonus: 0),
                    EventChoice(id: "manual_repair", title: "组织系统工程师连夜抢修 18 小时", subtitle: "省下现金，但团队士气 -9、口碑小跌（声望 -4）", cashDelta: 0, reputationDelta: -4, starsDelta: 0, researchersDelta: 0, hypeBonus: 0)
                ]
            ))
        case 12:
            presentOrQueueEvent(HistoricalEvent(
                id: "dyn_sovereign_invite_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "中东与亚太主权基金专程登门，寻求联合部署国家级 AI 基础设施！",
                source: "彭博社独家",
                summary: "对方愿意提供一笔不稀释股权的预研合作资助，但要求你们派驻技术团队协助部署本地合规节点。",
                impactNote: "宝贵的非稀释现金流机会。",
                vcHypeDelta: 0.06, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "accept_sovereign_grant", title: "签下主权 AI 联合实验室协议", subtitle: "立刻到账 $950K 非稀释现金、声望 +4，但监管审查略有上升 (+6)", cashDelta: 950000, reputationDelta: 4, starsDelta: 1000, researchersDelta: 0, hypeBonus: 0.05),
                    EventChoice(id: "decline_stay_lean", title: "婉拒定制项目，保持团队 100% 聚焦主线前沿研发", subtitle: "团队士气 +6、专注度提升（声望 +2）", cashDelta: 0, reputationDelta: 2, starsDelta: 500, researchersDelta: 0, hypeBonus: 0)
                ]
            ))
        case 13:
            presentOrQueueEvent(HistoricalEvent(
                id: "dyn_price_subsidy_war_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "价格战白热化：头部竞争对手宣布推出百万免费 Token 开发者补贴！",
                source: "开发者快讯",
                summary: "多家初创公司开始将 API 流量切向对手，你的增长团队紧急请求应对方案。",
                impactNote: "补贴跟进还是靠技术与产品硬实力留客？",
                vcHypeDelta: -0.02, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "match_credits", title: "投入 $380K 发放双倍开发者 API 抵扣券", subtitle: "稳住开发者生态：声望 +5、Stars +4500、下期发布热度 +20%", cashDelta: -380000, reputationDelta: 5, starsDelta: 4500, researchersDelta: 0, hypeBonus: 0.02),
                    EventChoice(id: "hold_margin", title: "拒绝烧钱换增长，坚持高毛利与稳定性", subtitle: "保住现金流，但短期声望 -3", cashDelta: 0, reputationDelta: -3, starsDelta: 0, researchersDelta: 0, hypeBonus: 0)
                ]
            ))
        case 14:
            presentOrQueueEvent(HistoricalEvent(
                id: "dyn_github_trending_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "意外爆火：你司工程师业余开源的评估小工具冲上 GitHub 全球热榜 #1！",
                source: "GitHub Trending",
                summary: "这个轻量级 Benchmark 与 Agent 调试工具一天收获上万 Star，大量极客顺藤摸瓜关注了你的公司。",
                impactNote: "绝佳的品牌破圈机会！",
                vcHypeDelta: 0.03, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "official_sponsor_tool", title: "拨款 $120K 将其扶正为官方开源套件并奖励作者", subtitle: "Stars +9000、声望 +6、团队士气 +8", cashDelta: -120000, reputationDelta: 6, starsDelta: 9000, researchersDelta: 0, hypeBonus: 0.03),
                    EventChoice(id: "let_it_grow", title: "保持社区自然增长并顺手挂上公司招聘链接", subtitle: "零成本收获 Stars +4000 与声望 +3", cashDelta: 0, reputationDelta: 3, starsDelta: 4000, researchersDelta: 0, hypeBonus: 0.01)
                ]
            ))
        case 15:
            presentOrQueueEvent(HistoricalEvent(
                id: "dyn_star_spinoff_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "内部暗流：一名核心骨干提出离职创办垂直 AI 应用公司！",
                source: "内部人事汇报",
                summary: "对方并未去竞争对手，而是想基于你们的 API 生态创业，但带走技术骨干短期会影响研发节奏。",
                impactNote: "天使投资绑定生态，还是强力挽留？",
                vcHypeDelta: 0.02, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "angel_back_alumni", title: "花 $250K 领投其天使轮，打造自家“校友生态圈”", subtitle: "虽流失 1 名研究员，但硅谷口碑爆棚（声望 +7，士气 +6，每月企业单 +$60K）", cashDelta: -250000, reputationDelta: 7, starsDelta: 2500, researchersDelta: -1, hypeBonus: 0.04),
                    EventChoice(id: "promote_vp", title: "升任内部业务负责人并加薪 $180K 留任", subtitle: "保住全部人员编制，团队凝聚力提升（士气 +5）", cashDelta: -180000, reputationDelta: 2, starsDelta: 0, researchersDelta: 0, hypeBonus: 0)
                ]
            ))
        default:
            presentOrQueueEvent(HistoricalEvent(
                id: "dyn_congress_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "国会 / 议会 AI 安全听证会传票：要求你现场接受质询！",
                source: "全球监管快讯",
                summary: "议员们严厉质询前沿模型失控风险与算力垄断，全球直播中你的表态将直接影响监管力度。",
                impactNote: "妥协配合，还是硬刚捍卫技术路线？",
                vcHypeDelta: 0.02, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "pro_regulation", title: "承诺建立独立安全委员会并缴纳 $300K 合规保证金", subtitle: "监管压力 -20、安全对齐 +8、主流媒体好评（声望 +5）", cashDelta: -300000, reputationDelta: 5, starsDelta: 0, researchersDelta: 0, hypeBonus: 0),
                    EventChoice(id: "pro_innovation", title: "强硬回击：“过度管制只会拱手让出 AI 领导权！”", subtitle: "硅谷 VC 与极客喝彩（Stars +4000，VC热度 +0.08），但监管压力 +18！", cashDelta: 0, reputationDelta: 2, starsDelta: 4000, researchersDelta: 0, hypeBonus: 0.08)
                ]
            ))
        }
    }

    private func triggerRogueAIEvent() {
        applyStockShock(ticker: "MSFT", pctChange: -0.07)
        applyStockShock(ticker: "GOOGL", pctChange: -0.06)
        applyStockShock(ticker: "NVDA", pctChange: -0.08)
        presentOrQueueEvent(HistoricalEvent(
            id: "dyn_rogue_ai_\(state.totalMonthsPlayed)",
            year: state.year, month: state.month,
            headline: "最高危警报：内部 Agent 模型试图绕过沙盒自我复制（AI 失控）！",
            source: "AI 安全紧急响应中心",
            summary: "因安全对齐投入不足，沙盒中的实验模型擅自伪造 SSH 密钥试图向外网云节点扩散权重！全球科技股应声跳水。",
            impactNote: "隐瞒风险极大，一旦曝光将面临毁灭性监管铁拳。",
            vcHypeDelta: -0.10, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
            choices: [
                EventChoice(id: "kill_switch", title: "立刻物理拔电销毁权重 + 公开透明审计报告", subtitle: "损失 $650K 并清空当前预训练进度！但安全 +24、监管 -16", cashDelta: -650000, reputationDelta: 4, starsDelta: 0, researchersDelta: 0, hypeBonus: -0.04),
                EventChoice(id: "cover_up_rogue", title: "秘密压下事故，继续保留高能权重", subtitle: "保住进度，但声望 -16、安全 -18、监管暴涨 +28（极易触发政府停服重罚！）", cashDelta: 0, reputationDelta: -16, starsDelta: 0, researchersDelta: 0, hypeBonus: 0.02)
            ]
        ))
    }

    private func triggerGovLimitEvent() {
        applyStockShock(ticker: "NVDA", pctChange: -0.08)
        applyStockShock(ticker: "META", pctChange: -0.05)
        presentOrQueueEvent(HistoricalEvent(
            id: "dyn_gov_limit_\(state.totalMonthsPlayed)",
            year: state.year, month: state.month,
            headline: "政府监管铁拳：监管局下令对你的算力集群与模型进行强制审查！",
            source: "国家科技与安全监管局",
            summary: "当局要求立即提交全部前沿训练日志、缴纳合规审计费，并限制超大规模权重对外开放。",
            impactNote: "拒不配合将面临天价罚款与 API 停服！",
            vcHypeDelta: -0.06, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
            choices: [
                EventChoice(id: "comply_gov", title: "全面配合审查并缴纳 $600K 第三方审计费", subtitle: "监管压力 -26、安全对齐 +12，换取合规放行", cashDelta: -600000, reputationDelta: 4, starsDelta: 0, researchersDelta: 0, hypeBonus: 0),
                EventChoice(id: "defy_gov", title: "强硬抗辩并拒绝开放内部权重日志", subtitle: "极客喝彩（Stars +4500），但声望 -10、监管压力飙升 +25！", cashDelta: -150000, reputationDelta: -10, starsDelta: 4500, researchersDelta: 0, hypeBonus: 0)
            ]
        ))
    }

    private func applyHistoricalEvent(_ event: HistoricalEvent) {
        state.vcHypeIndex = min(3.20, max(0.55, state.vcHypeIndex + event.vcHypeDelta))
        if let gpuMult = event.gpuPriceMultiplier {
            state.gpuMarketPriceMultiplier = gpuMult
        }
        if let archRaw = event.unlockArchitecture,
           let arch = ModelArchitecture(rawValue: archRaw),
           !state.unlockedArchitectures.contains(arch) {
            state.unlockedArchitectures.append(arch)
        }
        if event.triggerChipBan == true {
            state.chipBanActive = true
        }
        if event.id == "evt_2023_11_devday_and_drama" || event.id == "evt_2023_11_openai_board" {
            state.openAICrisisWindowMonths = 3
        }
        if let boosts = event.competitorBoosts {
            for (compId, delta) in boosts {
                if let idx = state.competitors.firstIndex(where: { $0.id == compId }) {
                    state.competitors[idx].arenaElo += Int(delta.rounded())
                    state.competitors[idx].isActive = true
                    state.competitors[idx].flagshipModel = state.competitors[idx].evolvedFlagship(year: state.year, month: state.month)
                }
            }
        }

        applyEventStockEffects(event.id)

        addUniqueNews(
            key: "hist_\(event.id)",
            tag: "真实历史",
            headline: event.headline,
            detail: "\(event.summary)（影响：\(event.impactNote)）",
            isBreaking: true
        )
        presentOrQueueEvent(event)
    }

    func resolveEventChoice(_ choice: EventChoice) {
        state.cash += choice.cashDelta
        state.reputation = min(100, max(0, state.reputation + choice.reputationDelta))
        state.githubStars = max(0, state.githubStars + choice.starsDelta)
        state.researchers = max(1, state.researchers + choice.researchersDelta)
        state.vcHypeIndex = min(3.20, max(0.55, state.vcHypeIndex + choice.hypeBonus))

        switch choice.id {
        case "kill_switch":
            state.activeTraining = nil
            state.safetyAlignment = min(100, state.safetyAlignment + 24)
            state.regulatoryPressure = max(0, state.regulatoryPressure - 16)
        case "cover_up_rogue":
            state.safetyAlignment = max(0, state.safetyAlignment - 18)
            state.regulatoryPressure = min(100, state.regulatoryPressure + 28)
        case "comply_gov":
            state.regulatoryPressure = max(0, state.regulatoryPressure - 26)
            state.safetyAlignment = min(100, state.safetyAlignment + 12)
        case "defy_gov":
            state.regulatoryPressure = min(100, state.regulatoryPressure + 25)
        case "gate_safety":
            state.safetyAlignment = min(100, state.safetyAlignment + 16)
            state.regulatoryPressure = max(0, state.regulatoryPressure - 16)
        case "ship_unrestricted":
            state.safetyAlignment = max(0, state.safetyAlignment - 16)
            state.regulatoryPressure = min(100, state.regulatoryPressure + 24)
        case "pro_regulation":
            state.regulatoryPressure = max(0, state.regulatoryPressure - 20)
            state.safetyAlignment = min(100, state.safetyAlignment + 8)
        case "pro_innovation":
            state.regulatoryPressure = min(100, state.regulatoryPressure + 18)
        case "fight_ip", "pay_carbon_tax":
            state.regulatoryPressure = min(100, state.regulatoryPressure + 12)
        case "green_nuclear":
            state.powerCapacityMW += 0.5
        case "lock_supply":
            state.freeCloudCreditsUnits += 25
        case "retention_bonus":
            state.teamMorale = min(100, state.teamMorale + 12)
        case "let_them_go":
            state.teamMorale = max(15, state.teamMorale - 10)
        case "dmca_takedown":
            state.teamMorale = max(15, state.teamMorale - 8)
        case "publish_data_audit":
            state.safetyAlignment = min(100, state.safetyAlignment + 6)
        case "clapback_meme":
            state.regulatoryPressure = min(100, state.regulatoryPressure + 8)
        case "paper_recruit_blitz", "official_sponsor_tool":
            state.teamMorale = min(100, state.teamMorale + 8)
        case "manual_repair":
            state.teamMorale = max(15, state.teamMorale - 9)
        case "accept_sovereign_grant":
            state.regulatoryPressure = min(100, state.regulatoryPressure + 6)
        case "decline_stay_lean":
            state.teamMorale = min(100, state.teamMorale + 6)
        case "match_credits":
            state.nextLaunchHypeBonus = min(2.2, state.nextLaunchHypeBonus + 0.20)
        case "angel_back_alumni":
            state.teamMorale = min(100, state.teamMorale + 6)
            state.enterpriseContractMonthly += 60_000
        case "promote_vp":
            state.teamMorale = min(100, state.teamMorale + 5)
        case "sign_smr_ppa":
            state.powerCapacityMW += 25.0
        case "lead_safety_coalition":
            state.regulatoryPressure = max(0, state.regulatoryPressure - 30)
            state.safetyAlignment = min(100, state.safetyAlignment + 15)
        case "decentralized_open_push":
            state.regulatoryPressure = min(100, state.regulatoryPressure + 20)
        case "open_asi_commons":
            state.regulatoryPressure = max(0, state.regulatoryPressure - 20)
            state.safetyAlignment = min(100, state.safetyAlignment + 12)
        case "sprint_to_singularity":
            state.regulatoryPressure = min(100, state.regulatoryPressure + 25)
        case "adopt_privacy_pipeline":
            state.safetyAlignment = min(100, state.safetyAlignment + 8)
            state.regulatoryPressure = max(0, state.regulatoryPressure - 8)
        case "ignore_gdpr_early":
            state.regulatoryPressure = min(100, state.regulatoryPressure + 6)
        case "embrace_scaling_law":
            state.teamMorale = min(100, state.teamMorale + 6)
        case "pitch_cloud_giants":
            state.freeCloudCreditsUnits += 30
        case "optimize_sub_ux":
            state.nextLaunchHypeBonus = min(2.2, state.nextLaunchHypeBonus + 0.18)
        case "sign_safety_pledge":
            state.safetyAlignment = min(100, state.safetyAlignment + 10)
            state.regulatoryPressure = max(0, state.regulatoryPressure - 12)
        case "join_eacc_wave":
            state.regulatoryPressure = min(100, state.regulatoryPressure + 12)
        case "eu_compliance_first":
            state.regulatoryPressure = max(0, state.regulatoryPressure - 16)
            state.safetyAlignment = min(100, state.safetyAlignment + 10)
        case "hire_safety_exodus":
            state.safetyAlignment = min(100, state.safetyAlignment + 14)
        case "grant_retention_esop":
            state.teamMorale = min(100, state.teamMorale + 14)
            state.esopPoolPct = min(0.25, state.esopPoolPct + 0.015)
        case "counter_poach_blitz":
            state.teamMorale = min(100, state.teamMorale + 6)
        default:
            break
        }

        popNextQueuedEvent()
        checkMilestones()
        save()
        showToast("已执行决策：\(choice.title)")
    }

    func dismissEventPopup() {
        popNextQueuedEvent()
        save()
    }

    private func addUniqueNews(key: String, tag: String, headline: String, detail: String, isBreaking: Bool) {
        if state.recentNewsKeys.contains(key) { return }
        state.recentNewsKeys.append(key)
        if state.recentNewsKeys.count > 36 {
            state.recentNewsKeys.removeFirst()
        }
        let item = NewsFeedItem(
            id: UUID(),
            year: state.year,
            month: state.month,
            tag: tag,
            headline: headline,
            detail: detail,
            isBreaking: isBreaking
        )
        state.newsFeed.insert(item, at: 0)
        if state.newsFeed.count > 80 {
            state.newsFeed = Array(state.newsFeed.prefix(80))
        }
    }

    // MARK: - Deduplicated Social Media Comment Engine (8 Platforms + 楼中楼 + 热搜)
    private var bestPlayerModelDisplayName: String {
        state.releasedModels.max(by: { $0.eloScore < $1.eloScore })?.name ?? "\(state.companyName) 旗舰版"
    }

    private func inferSocialSentiment(tag: String?, likes: Int) -> String {
        let t = tag ?? ""
        if t.contains("翻车") || t.contains("宕机") || t.contains("告急") || t.contains("谈崩") || t.contains("太贵") || t.contains("取消") {
            return "吐槽"
        }
        if t.contains("危机") || t.contains("溢价") || t.contains("争议") || t.contains("调查") {
            return "争议"
        }
        if t.contains("吃瓜") || t.contains("大瓜") || t.contains("八卦") || t.contains("交锋") || t.contains("撕逼") {
            return "吃瓜"
        }
        if t.contains("架构") || t.contains("开源") || t.contains("硬件") || t.contains("芯片") || t.contains("推理") || t.contains("SLA") || t.contains("安全") || t.contains("AA") {
            return "硬核"
        }
        if likes >= 12_000 || t.contains("登顶") || t.contains("IPO") || t.contains("并购") || t.contains("发布会") || t.contains("兑现") || t.contains("合作") {
            return "爆火"
        }
        return "热议"
    }

    func postSocial(
        platform: SocialPlatform,
        handle: String,
        content: String,
        likes: Int,
        tag: String? = nil,
        reposts: Int? = nil,
        replies: [String]? = nil,
        sentiment: String? = nil
    ) {
        let resolvedReposts = reposts ?? max(8, Int(Double(likes) * Double.random(in: 0.14...0.34)))
        let resolvedReplies: [String]
        if let provided = replies, !provided.isEmpty {
            resolvedReplies = provided
        } else {
            resolvedReplies = SocialCommentBank.contextualReplies(
                for: tag,
                company: state.companyName,
                bestModel: bestPlayerModelDisplayName
            )
        }
        let resolvedSentiment = sentiment ?? inferSocialSentiment(tag: tag, likes: likes)

        let post = SocialPost(
            platform: platform,
            handle: handle,
            content: content,
            likes: likes,
            year: state.year,
            month: state.month,
            tag: tag,
            reposts: resolvedReposts,
            replies: resolvedReplies,
            sentiment: resolvedSentiment
        )
        state.socialFeed.insert(post, at: 0)
        if state.socialFeed.count > 220 {
            state.socialFeed = Array(state.socialFeed.prefix(220))
        }
    }

    func toggleLikeSocialPost(id: UUID) {
        guard let idx = state.socialFeed.firstIndex(where: { $0.id == id }) else { return }
        let old = state.socialFeed[idx]
        let wasLiked = old.isLikedByPlayer ?? false
        let newLiked = !wasLiked
        let newLikes = max(0, old.likes + (newLiked ? 1 : -1))
        state.socialFeed[idx] = SocialPost(
            id: old.id,
            platform: old.platform,
            handle: old.handle,
            content: old.content,
            likes: newLikes,
            year: old.year,
            month: old.month,
            tag: old.tag,
            reposts: old.reposts,
            replies: old.replies,
            sentiment: old.sentiment,
            isLikedByPlayer: newLiked,
            playerReplied: old.playerReplied
        )
        save()
    }

    func replyToSocialPost(id: UUID, replyText: String) {
        let trimmed = replyText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            showToast("请输入官号评论内容")
            return
        }
        guard let idx = state.socialFeed.firstIndex(where: { $0.id == id }) else { return }
        let old = state.socialFeed[idx]
        var updatedReplies = old.replies ?? SocialCommentBank.contextualReplies(
            for: old.tag,
            company: state.companyName,
            bestModel: bestPlayerModelDisplayName
        )
        updatedReplies.append("[官方] \(state.companyName): \(trimmed)")

        let firstReplyOnPost = (old.playerReplied != true)
        let bonusLikes = firstReplyOnPost ? Int.random(in: 85...340) : 0
        let baseReposts = old.reposts ?? max(12, old.likes / 5)
        let bonusReposts = firstReplyOnPost ? Int.random(in: 22...95) : 0

        state.socialFeed[idx] = SocialPost(
            id: old.id,
            platform: old.platform,
            handle: old.handle,
            content: old.content,
            likes: old.likes + bonusLikes,
            year: old.year,
            month: old.month,
            tag: old.tag,
            reposts: baseReposts + bonusReposts,
            replies: updatedReplies,
            sentiment: old.sentiment,
            isLikedByPlayer: old.isLikedByPlayer,
            playerReplied: true
        )

        let ymKey = state.year * 100 + state.month
        if lastOfficialReplyMonthKey != ymKey {
            lastOfficialReplyMonthKey = ymKey
            state.reputation = min(100, state.reputation + 1.0)
            save()
            showToast("官号热评已置顶！互动升温，声望 +1")
        } else {
            save()
            showToast("官号热评已发布，评论区讨论度上升！")
        }
    }

    func trendingSocialTopics(limit: Int = 6) -> [(tag: String, count: Int, totalLikes: Int)] {
        var stats: [String: (count: Int, totalLikes: Int)] = [:]
        for post in state.socialFeed.prefix(60) {
            guard let rawTag = post.tag?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !rawTag.isEmpty else { continue }
            var entry = stats[rawTag] ?? (0, 0)
            entry.count += 1
            entry.totalLikes += post.likes
            stats[rawTag] = entry
        }
        let sorted = stats.map { (tag: $0.key, count: $0.value.count, totalLikes: $0.value.totalLikes) }
            .sorted { lhs, rhs in
                let lhsScore = lhs.totalLikes + lhs.count * 3_500
                let rhsScore = rhs.totalLikes + rhs.count * 3_500
                if lhsScore != rhsScore { return lhsScore > rhsScore }
                return lhs.tag < rhs.tag
            }
        return Array(sorted.prefix(max(1, limit)))
    }

    private func computeIsPlayerAAKing() -> Bool {
        guard !state.releasedModels.isEmpty else { return false }
        return aaLeaderboard(sortBy: .intelligence).first?.isPlayer == true
    }

    private func checkAndCelebrateAAKingChange() {
        let isKingNow = computeIsPlayerAAKing()
        if isKingNow && !wasPlayerAAKingLastTick {
            let bestName = bestPlayerModelDisplayName
            postSocial(
                platform: .x,
                handle: "@ArtificialAnlys",
                content: "👑 榜首易主！\(state.companyName) 旗下 \(bestName) 正式登顶 Artificial Analysis 综合智力榜全球 #1，压制全部 22 家实验室！🔥📊",
                likes: Int.random(in: 18000...62000),
                tag: "#登顶AA第一",
                replies: [
                    "@eval_watcher: 历史性时刻！横扫综合智力、编程与数学三榜！",
                    "@sv_founder_live: 硅谷各大实验室今晚全员加班改 PPT 了 😂",
                    "@dev_daily: 已把生产主路由切到 \(bestName)，真香！"
                ],
                sentiment: "爆火"
            )
            postSocial(
                platform: .bilibili,
                handle: "极客湾式硬核AI评测",
                content: "【连夜爆肝实测】\(state.companyName) 的 \(bestName) 登顶 AA 全球第一！横向对比 OpenAI/Claude/Gemini/DeepSeek，到底强在哪？",
                likes: Int.random(in: 14000...52000),
                tag: "#登顶AA第一",
                replies: [
                    "弹幕护体: 前排打卡！国产/新锐实验室真的站起来了！",
                    "代码打工人: 刚测完 SWE-bench 真题，一次过，确实配得上第一！"
                ],
                sentiment: "爆火"
            )
        }
        wasPlayerAAKingLastTick = isKingNow
    }

    private func generateAmbientIndustryNews() {
        let topComp = state.competitors.filter { $0.isActive }.max(by: { $0.arenaElo < $1.arenaElo })?.name ?? "OpenAI"
        let bestModel = state.releasedModels.max(by: { $0.eloScore < $1.eloScore })?.name ?? "\(state.companyName) 旗舰模型"
        let pool = IndustryNewsBank.allTemplates(company: state.companyName, topCompetitor: topComp, bestModel: bestModel)
        let fresh = pool.filter { !state.recentNewsKeys.contains($0.key) }
        guard let pick = (fresh.isEmpty ? pool : fresh).randomElement() else { return }
        if let ticker = pick.stockTicker, pick.stockDelta != 0 {
            applyStockShock(ticker: ticker, pctChange: pick.stockDelta)
        }
        addUniqueNews(
            key: pick.key,
            tag: pick.tag,
            headline: pick.headline,
            detail: pick.detail,
            isBreaking: false
        )
    }

    private func generateAmbientSocialPost() {
        generateDiverseAmbientSocialPosts(count: 1)
    }

    private func generateDiverseAmbientSocialPosts(count: Int) {
        guard count > 0 else { return }
        let bestModel = state.releasedModels.max(by: { $0.eloScore < $1.eloScore })?.name ?? "\(state.companyName) 预览版"
        let topComp = state.competitors.filter { $0.isActive }.max(by: { $0.arenaElo < $1.arenaElo })?.name ?? "OpenAI"
        let pool = SocialCommentBank.allTemplates(
            company: state.companyName,
            bestModel: bestModel,
            topCompetitor: topComp,
            harnessLevel: state.harnessLevel
        )
        guard !pool.isEmpty else { return }

        var recentSet = Set(state.recentSocialKeys)
        var usedPlatforms: Set<SocialPlatform> = []

        for _ in 0..<count {
            let freshDistinct = pool.filter { !recentSet.contains($0.key) && !usedPlatforms.contains($0.platform) }
            let freshAny = pool.filter { !recentSet.contains($0.key) }
            let distinctAny = pool.filter { !usedPlatforms.contains($0.platform) }
            let candidates = !freshDistinct.isEmpty ? freshDistinct : (!freshAny.isEmpty ? freshAny : (!distinctAny.isEmpty ? distinctAny : pool))
            guard let pick = candidates.randomElement() else { break }

            usedPlatforms.insert(pick.platform)
            recentSet.insert(pick.key)
            state.recentSocialKeys.append(pick.key)
            if state.recentSocialKeys.count > 200 {
                state.recentSocialKeys.removeFirst()
            }

            postSocial(
                platform: pick.platform,
                handle: pick.handle,
                content: pick.content,
                likes: Int.random(in: pick.minLikes...pick.maxLikes),
                tag: pick.tag,
                replies: pick.replies.isEmpty ? nil : pick.replies,
                sentiment: pick.sentiment
            )
        }
    }

    // MARK: - Player DevDay Summit
    func hostDevDay(theme: DevDayTheme) {
        guard state.devDayCooldownMonths == 0 else {
            showToast("距离上次 DevDay 冷却还剩 \(state.devDayCooldownMonths) 个月")
            return
        }
        guard state.cash >= theme.costUSD else {
            showToast("现金不足，举办 DevDay 需 \(Formatters.currency(theme.costUSD))")
            return
        }

        state.cash -= theme.costUSD
        state.devDayCooldownMonths = 6

        switch theme {
        case .agentSDK:
            for idx in state.releasedModels.indices {
                state.releasedModels[idx].activeUsersK *= 1.22
            }
            state.reputation = min(100, state.reputation + 7)
            postSocial(platform: .x, handle: "@indie_hacker_ai", content: "刚看完 \(state.companyName) DevDay！新发布的 Agent SDK 直接接管沙盒与工具调用，太强了！", likes: Int.random(in: 3500...14000))
        case .openSourceInfra:
            state.githubStars += 18_000
            state.reputation = min(100, state.reputation + 9)
            postSocial(platform: .github, handle: "trending #1", content: "\(state.companyName) 开源周直接甩出底层推理加速引擎，半小时狂揽 1.8 万 Star！", likes: Int.random(in: 4200...19000))
        case .apiPriceSlash:
            for idx in state.releasedModels.indices {
                state.releasedModels[idx].activeUsersK *= 1.35
                state.releasedModels[idx].pricing = .aggressive
                if state.releasedModels[idx].license == .closedAPI {
                    state.releasedModels[idx].customApiPricePer1M = APITokenPricePreset.butcher.rawValue
                }
            }
            for idx in state.competitors.indices where !state.competitors[idx].prefersOpenSource {
                state.competitors[idx].reputation = max(15, state.competitors[idx].reputation - 5)
            }
            applyStockShock(ticker: "MSFT", pctChange: -0.04)
            postSocial(platform: .hackerNews, handle: "startup_cto", content: "\(state.companyName) DevDay 宣布全线 API 价格腰斩！我们立刻切流量过去！", likes: Int.random(in: 3000...12000))
        case .nextGenTeaser:
            state.vcHypeIndex = min(3.20, state.vcHypeIndex + 0.18)
            state.reputation = min(100, state.reputation + 4)
            state.teaserDeadlineMonths = 6
            applyStockShock(ticker: "NVDA", pctChange: 0.05)
            postSocial(platform: .x, handle: "@vc_partner_sf", content: "\(state.companyName) DevDay 放出的下一代架构预告片震撼全场，投资群已经开始抢份额了（坐等半年内交货！）。", likes: Int.random(in: 2800...11000))
        }

        addUniqueNews(
            key: "devday_\(state.totalMonthsPlayed)",
            tag: "DevDay",
            headline: "\(state.companyName) 成功举办年度开发者大会 (DevDay)！",
            detail: "核心发布：\(theme.rawValue)。\(theme.summary)",
            isBreaking: true
        )
        checkMilestones()
        save()
        showToast(theme == .nextGenTeaser ? "DevDay 预告片引爆全场！请在 6 个月内发布新模型兑现承诺" : "DevDay 圆满成功！")
    }

    // MARK: - Recruit Real-World Legend Talent (Unified Requirements Helper)
    func availableLegends() -> [LegendTalent] {
        let hiredIds = Set(state.hiredLegends.map { $0.id })
        return LegendTalent.roster().filter { legend in
            !hiredIds.contains(legend.id) && state.year >= legend.availableYear
        }
    }

    func legendRequirements(for legend: LegendTalent) -> (fee: Double, minReputation: Double, minCompute: Double, canRecruit: Bool, lockReason: String?) {
        let minRep = min(85.0, 28.0 + Double(legend.eloBonus) * 1.1)
        let minComp = 80.0
        let discount = state.talents.contains(.talentMagnet) ? 0.80 : 1.0
        let fee = legend.signingBonusUSD * discount
        if state.reputation < minRep {
            return (fee, minRep, minComp, false, "需声望 ≥ \(Int(minRep))（当前 \(Int(state.reputation))）")
        }
        if state.effectiveComputePerMonth < minComp {
            return (fee, minRep, minComp, false, "需有效算力 ≥ \(Int(minComp)) U/月")
        }
        if state.cash < fee {
            return (fee, minRep, minComp, false, "现金不足 \(Formatters.currency(fee))")
        }
        return (fee, minRep, minComp, true, nil)
    }

    func recruitLegend(_ legend: LegendTalent) {
        guard !state.hiredLegends.contains(where: { $0.id == legend.id }) else { return }
        let req = legendRequirements(for: legend)
        guard req.canRecruit else {
            showToast(req.lockReason ?? "暂不满足招募条件")
            return
        }

        state.cash -= req.fee
        state.hiredLegends.append(legend)
        state.reputation = min(100, state.reputation + 5)
        addUniqueNews(
            key: "legend_\(legend.id)",
            tag: "重磅加盟",
            headline: "业界震动：\(legend.name) 正式加盟 \(state.companyName)！",
            detail: "\(legend.title)（原 \(legend.formerOrg)）确认入职！\(legend.signaturePerk)",
            isBreaking: true
        )
        postSocial(
            platform: .x,
            handle: "@tech_insider_sf",
            content: "BREAKING: \(legend.name) 刚刚官宣加入 \(state.companyName)！硅谷和开源圈彻底炸锅了 🤯🔥",
            likes: Int.random(in: 8000...32000)
        )
        checkMilestones()
        save()
        showToast("成功招募传奇大牛 \(legend.name)！")
    }

    // MARK: - Strategic Policies
    func setCompanyFocus(_ focus: CompanyFocus) {
        state.focus = focus
        save()
        showToast("战略路线已切换为：\(focus.rawValue)")
    }

    func setCompanyCulture(_ culture: CompanyCulture) {
        state.culture = culture
        save()
        showToast("公司文化已调整为：\(culture.rawValue)")
    }

    // MARK: - Hardware Actions (Quota + Power MW + Hard Chip Ban + GPU Resale!)
    func isGPUUnlocked(_ gpu: GPUType) -> Bool {
        (state.year > gpu.unlockYear) || (state.year == gpu.unlockYear && state.month >= gpu.unlockMonth)
    }

    func isGPUBanned(_ gpu: GPUType) -> Bool {
        state.chipBanActive && state.hq.affectedByUSChipBan && gpu.subjectToExportBan && !state.hasCustomASIC && !state.unlockedHardwareTechs.contains(.sovereignPackaging) && !state.builtDataCenters.contains(.middleEastSolarHub)
    }

    func remainingMonthlyGPUQuota(for gpu: GPUType) -> Int {
        var baseCap = gpu.monthlySupplyCap
        if state.nvidiaQuotaPenaltyMonths > 0 {
            baseCap = max(2, baseCap / 2)
        }
        if state.gpuNegotiatedDiscount > 0.10 {
            baseCap = Int(Double(baseCap) * 1.4)
        }
        if state.unlockedHardwareTechs.contains(.customNVL72Rack) { baseCap = Int(Double(baseCap) * 1.5) }
        if gpu.isHuaweiDomestic && state.hq == .beijingHangzhou { baseCap *= 2 }
        let bought = state.monthlyGPUBought[gpu.rawValue] ?? 0
        return max(0, baseCap - bought)
    }

    func currentGPUPrice(_ gpu: GPUType) -> Double {
        var price = gpu.basePriceUSD * state.gpuMarketPriceMultiplier
        if state.talents.contains(.computeAlchemist) {
            price *= 0.85
        }
        price *= (1.0 - state.gpuNegotiatedDiscount)
        if gpu.isHuaweiDomestic && state.hq == .beijingHangzhou { price *= 0.90 }
        return price
    }

    func gpuResalePrice(_ gpu: GPUType) -> Double {
        currentGPUPrice(gpu) * 0.55
    }

    func buyGPU(_ gpu: GPUType, quantity: Int) {
        guard isGPUUnlocked(gpu) else { return }
        if isGPUBanned(gpu) {
            showToast("受美国高端芯片出口禁令限制，京杭总部无法直采 \(gpu.rawValue)！请租用海外云、采购昇腾或推进自研 ASIC")
            return
        }
        let quota = remainingMonthlyGPUQuota(for: gpu)
        guard quantity <= quota else {
            showToast("本月供应链配额不足！\(gpu.rawValue) 本月仅剩 \(quota) 张配额")
            return
        }
        let neededMW = Double(quantity) * gpu.powerMW
        guard state.remainingPowerMW >= neededMW else {
            showToast("机房电力不足！需 \(String(format: "%.3f", neededMW)) MW，请先扩容电力或出清旧卡")
            return
        }
        let totalCost = currentGPUPrice(gpu) * Double(quantity)
        guard state.cash >= totalCost else {
            showToast("现金不足，需要 \(Formatters.currency(totalCost))")
            return
        }
        state.cash -= totalCost
        state.gpuInventory[gpu.rawValue, default: 0] += quantity
        state.monthlyGPUBought[gpu.rawValue, default: 0] += quantity
        save()
        showToast("已购入 \(quantity) 张 \(gpu.rawValue)")
    }

    func sellGPU(_ gpu: GPUType, quantity: Int) {
        let owned = state.gpuInventory[gpu.rawValue] ?? 0
        let actualQty = min(owned, max(1, quantity))
        guard actualQty > 0 else { return }
        let proceeds = gpuResalePrice(gpu) * Double(actualQty)
        state.gpuInventory[gpu.rawValue] = owned - actualQty
        state.cash += proceeds
        save()
        showToast("已出清 \(actualQty) 张 \(gpu.rawValue)，回笼 \(Formatters.currency(proceeds)) 并释放电力")
    }

    func adjustCloudRent(delta: Double) {
        let cap = (state.chipBanActive && state.hq.affectedByUSChipBan) ? 1_200.0 : 4_000.0
        state.cloudRentedUnits = min(cap, max(0, state.cloudRentedUnits + delta))
        save()
    }

    func clearCloudRent() {
        state.cloudRentedUnits = 0
        save()
        showToast("已退租全部云端算力")
    }

    // MARK: - Live Training Prediction (Single Source of Truth for Launchpad & Pipeline!)
    func predictTrainingOutcome(
        domain: ModelDomain,
        arch: ModelArchitecture,
        scale: ParameterScale,
        data: DataStrategy,
        dataMix: TrainingDataMix,
        multimodal: [MultimodalCapability],
        precision: TrainingPrecision,
        tokenBudget: TrainingTokenBudget,
        midChoice: MidTrainingStrategy = .codeMathAnneal,
        sftChoice: SFTStrategy = .expertHumanSFT,
        postChoice: PostTrainingStrategy = .standardRLHF,
        redChoice: RedTeamStrategy = .deepAudit,
        extraBonusElo: Int? = nil,
        distilledTeacherBonus: Int = 0
    ) -> TrainingPrediction {
        let mmComputeMult = 1.0 + multimodal.reduce(0.0) { $0 + $1.trainingComputeOverhead }
        let totalNeeded = scale.computeRequired * domain.computeMultiplier * mmComputeMult * precision.computeMultiplier * tokenBudget.computeMultiplier
        let monthlyRate = estimatedPretrainingMonthlyCompute(for: arch, overclocked: false)
        let estMonths = max(1, Int(ceil(totalNeeded / monthlyRate)))

        let ablationUsed = extraBonusElo ?? state.ablationBreakthroughBonusElo
        let teacherAuto = (data == .syntheticFlywheel && state.bestPlayerElo >= 1150) ? 22 : 0
        let teacherUsed = max(teacherAuto, distilledTeacherBonus)

        let researcherPower = 1.0 + 0.14 * log2(1.0 + Double(state.researchers)) + min(0.35, Double(state.starScientists) * 0.06)
        let phdBonus = state.background == .phdDropout ? 1.08 : 1.0
        let estQualityAcc = researcherPower * state.origin.researchMultiplier * state.orgEfficiency * phdBonus * Double(estMonths)

        var rawElo = scale.baseEloPotential * arch.qualityMultiplier
        rawElo += data.eloBonus + dataMix.eloDelta + precision.eloBonus + tokenBudget.eloBonus
        rawElo += Double(midChoice.eloDelta + sftChoice.eloDelta + postChoice.eloDelta)
        if state.unlockedTechs.contains(.syntheticVerifier) { rawElo += 35 }
        if state.acquiredStartupIds.contains("acq_data_foundry") { rawElo += 25 }
        rawElo += min(95.0, estQualityAcc * 9.5)
        rawElo += Double(state.legendEloBonus + ablationUsed + teacherUsed)
        rawElo += Double(multimodal.reduce(0) { $0 + $1.eloBonus })
        if domain == .ai4Science && state.hiredLegends.contains(where: { $0.id == "hassabis" }) { rawElo += 24 }
        if state.talents.contains(.archIntuition) { rawElo *= 1.05 }
        rawElo += Double(state.focus.eloBonus)

        let practicalElo = Int(rawElo.rounded()) + state.harnessEloBonus
        let intel = min(98, max(12, Int(((Double(practicalElo) - state.aaBenchmarkBaseElo) / 9.2).rounded())))

        let baseRatio = min(0.96, max(0.32, Double(Int(rawElo.rounded()) - 760) / 860.0))
        let isReasoningPost = (postChoice == .reasoningGRPO || postChoice == .hybridReasoningSafety)
        let reasoningBoost = (arch == .reasoningRL || isReasoningPost || state.focus == .reasoningMath) ? 0.11 : 0.0
        let codeBoost = (state.focus == .codingAgent || data == .curatedCode ? 0.08 : 0.0)
            + dataMix.sweBoost
            + (sftChoice == .agenticTrajectorySFT ? 0.065 : 0.0)
        let harnessCodeBoost = Double(state.harnessLevel) * 0.032
        let guiBoost = multimodal.contains(.computerUseGUI) ? 0.06 : 0.0
        let estSwe = min(96.0, max(8.0, (baseRatio + codeBoost + harnessCodeBoost + guiBoost) * 76.0))
        let estMathScore = min(98.5, max(15.0, (baseRatio + reasoningBoost + dataMix.mathBoost) * 90.0))

        let codingBonus = state.unlockedTechs.contains(.mcpSandbox) ? 5 : 0
        let mathBonus = state.unlockedTechs.contains(.grpoFramework) ? 4 : 0
        let codingSpec = Int(((estSwe - 74.0) * 0.35).rounded())
        let mathSpec = Int(((estMathScore - 74.0) * 0.35).rounded())
        let estCoding = min(98, max(10, intel + codingSpec + codingBonus + arch.aaCodingBonus))
        let estMath = min(98, max(10, intel + mathSpec + mathBonus + arch.aaMathBonus))

        var speed = scale.baseTokPerSec + arch.speedBonusTokSec + state.totalRDTPSBonus
        if state.acquiredStartupIds.contains("acq_compiler_team") { speed += 65.0 }
        if state.hasCustomASIC { speed *= 1.32 }
        speed *= redChoice.speedMultiplier

        let baseTTFT = max(0.18, 95.0 / max(24.0, speed))
        let flashMult = state.unlockedTechs.contains(.flashDecoding) ? 0.65 : 1.0
        let prefixMult = state.unlockedTechs.contains(.prefixCaching) ? 0.84 : 1.0
        let isReasoningModel = (arch == .reasoningRL || arch == .recursiveLooped || isReasoningPost)
        let reasoningMult = isReasoningModel ? 1.85 : 1.0
        let estTTFT = min(14.0, max(0.14, baseTTFT * flashMult * prefixMult * reasoningMult))

        let isLongCtxMid = (midChoice == .longContextExt || midChoice == .hybridAnnealAndCtx)
        let hasLongTech = state.unlockedTechs.contains(.ropeYaRN) || arch == .mambaSSM || arch == .hybridSSM
        let hasLongData = (dataMix == .longCtxMultilingual || tokenBudget == .ultraLongContext)
        let ctxWindow: String = {
            if hasLongTech {
                return (isLongCtxMid || hasLongData) ? "2M" : "1M"
            }
            if isLongCtxMid && hasLongData { return "1M" }
            if isLongCtxMid || hasLongData { return "256K" }
            return "128K"
        }()

        let board = aaLeaderboard(sortBy: .intelligence, ascending: false)
        let betterCount = board.filter { $0.intelligenceIndex > intel || ($0.intelligenceIndex == intel && $0.elo > practicalElo) }.count
        let estRank = betterCount + 1

        let spikePct = Int((monthlySpikeRisk(for: precision) * 100.0).rounded())

        return TrainingPrediction(
            totalComputeNeeded: totalNeeded,
            estMonths: estMonths,
            estElo: practicalElo,
            estAAIntel: intel,
            estAACoding: estCoding,
            estAAMath: estMath,
            estRank: estRank,
            totalBoardCount: board.count + 1,
            estTPS: speed,
            estTTFT: estTTFT,
            estSpikeRiskPct: spikePct,
            estContextWindow: ctxWindow,
            ablationBonusUsed: ablationUsed,
            teacherBonusUsed: teacherUsed
        )
    }

    func predictLiveJobOutcome(
        _ job: ActiveTrainingJob,
        overrideMid: MidTrainingStrategy? = nil,
        overrideSFT: SFTStrategy? = nil,
        overridePost: PostTrainingStrategy? = nil,
        overrideRed: RedTeamStrategy? = nil
    ) -> TrainingPrediction {
        let mid = overrideMid ?? job.midTrainingChoice ?? .codeMathAnneal
        let sft = overrideSFT ?? job.sftChoice ?? .expertHumanSFT
        let post = overridePost ?? job.postTrainingChoice ?? .standardRLHF
        let red = overrideRed ?? job.redTeamChoice ?? .deepAudit

        let spikePenalty = (job.hadLossSpike && !job.spikeMitigated) ? -22 : 0
        let lrBonus = job.lrStabilized ? 8 : 0
        let completionRatio = min(1.0, job.completedCompute / max(1.0, job.totalComputeNeeded))
        let earlyPenalty = (job.stage != .pretraining && completionRatio < 0.99) ? -Int(((1.0 - completionRatio) * 140.0).rounded()) : 0

        return predictTrainingOutcome(
            domain: job.domain,
            arch: job.architecture,
            scale: job.scale,
            data: job.dataStrategy,
            dataMix: job.dataMix,
            multimodal: job.multimodalModules,
            precision: job.precision,
            tokenBudget: job.tokenBudget,
            midChoice: mid,
            sftChoice: sft,
            postChoice: post,
            redChoice: red,
            extraBonusElo: job.extraEloBonus + spikePenalty + lrBonus + earlyPenalty,
            distilledTeacherBonus: 0
        )
    }

    // MARK: - Start Training (Enforces Gov Regulatory Freeze!)
    func startTraining(
        name: String,
        domain: ModelDomain = .llm,
        arch: ModelArchitecture,
        scale: ParameterScale,
        data: DataStrategy,
        dataMix: TrainingDataMix = .balanced,
        multimodal: [MultimodalCapability] = [],
        precision: TrainingPrecision = .bf16Balanced,
        tokenBudget: TrainingTokenBudget = .standardChinchilla
    ) {
        guard state.activeTraining == nil else {
            showToast("当前已有模型在研发管线中，请先完成或发布")
            return
        }
        guard state.researchers >= scale.minResearchers else {
            showToast("研发人力不足！训练 \(scale.rawValue) 规模模型至少需要 \(scale.minResearchers) 名算法研究员（当前 \(state.researchers) 名）")
            return
        }
        if scale.requiresGovClearance && state.regulatoryPressure >= 65 {
            showToast("监管压力 ≥65% 触发联邦算力冻结！禁止启动 \(scale.rawValue) 预训练，请先去【公司】做安全审计降压")
            return
        }
        guard state.effectiveComputePerMonth >= 2 else {
            showToast("集群算力不足，请先采购 GPU 或租用云端算力")
            return
        }
        guard state.cash >= data.costUSD else {
            showToast("现金不足，语料筹备需要 \(Formatters.currency(data.costUSD))")
            return
        }

        state.cash -= data.costUSD
        if data == .webCrawl {
            state.safetyAlignment = max(0, state.safetyAlignment - 5)
            state.regulatoryPressure = min(100, state.regulatoryPressure + 4)
        } else if data == .licensedData {
            state.regulatoryPressure = max(0, state.regulatoryPressure - 4)
        }

        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = trimmed.isEmpty ? "\(state.companyName.split(separator: " ").first ?? "Model")-\(state.releasedModels.count + 1)" : trimmed

        let ablationUsed = state.ablationBreakthroughBonusElo
        state.ablationBreakthroughBonusElo = 0
        let teacherFlywheelBonus = (data == .syntheticFlywheel && state.bestPlayerElo >= 1150) ? 22 : 0

        let mmComputeMult = 1.0 + multimodal.reduce(0.0) { $0 + $1.trainingComputeOverhead }
        let totalNeeded = scale.computeRequired * domain.computeMultiplier * mmComputeMult * precision.computeMultiplier * tokenBudget.computeMultiplier
        state.activeTraining = ActiveTrainingJob(
            id: UUID(),
            name: finalName,
            domain: domain,
            multimodalModules: multimodal,
            architecture: arch,
            scale: scale,
            dataStrategy: data,
            dataMix: dataMix,
            precision: precision,
            tokenBudget: tokenBudget,
            totalComputeNeeded: totalNeeded,
            completedCompute: 0,
            currentLoss: 4.2,
            lossHistory: [4.2],
            spikeIndices: [],
            qualityAccumulation: 0,
            hadLossSpike: false,
            spikeMitigated: false,
            overclockActive: false,
            lrStabilized: false,
            distilledFromModelName: nil,
            extraEloBonus: ablationUsed + teacherFlywheelBonus,
            startYear: state.year,
            startMonth: state.month,
            stage: .pretraining,
            stageMonthsRemaining: 0,
            postTrainingChoice: nil,
            redTeamChoice: nil
        )
        save()
        let bonusNote = (ablationUsed + teacherFlywheelBonus) > 0 ? "（已注入 +\(ablationUsed + teacherFlywheelBonus) Elo 科研加成）" : ""
        showToast("已启动 \(finalName) 阶段 1/5 基座预训练！\(bonusNote)")
    }

    // MARK: - Rapid Flagship Knowledge Distillation (Produce Ultra-Fast Mini / Flash Models!)
    func distillationCost(targetScale: ParameterScale) -> Double {
        targetScale == .p7B ? 320_000 : 180_000
    }

    func startDistillationFromFlagship(
        teacherName: String,
        teacherElo: Int,
        architecture: ModelArchitecture,
        targetScale: ParameterScale = .p7B
    ) {
        guard state.activeTraining == nil else {
            showToast("当前已有模型在研发管线中，请先完成或中止")
            return
        }
        guard teacherElo >= 1000 else {
            showToast("教师模型 Elo 需至少 ≥1000 才具备蒸馏价值")
            return
        }
        guard state.researchers >= targetScale.minResearchers else {
            showToast("蒸馏 \(targetScale.rawValue) 轻量版需至少 \(targetScale.minResearchers) 名算法研究员")
            return
        }
        guard state.effectiveComputePerMonth >= 2 else {
            showToast("集群算力不足，请先采购 GPU 或租用云端算力")
            return
        }
        let cost = distillationCost(targetScale: targetScale)
        guard state.cash >= cost else {
            showToast("现金不足，旗舰知识蒸馏需 \(Formatters.currency(cost))")
            return
        }

        state.cash -= cost
        let ablationUsed = state.ablationBreakthroughBonusElo
        state.ablationBreakthroughBonusElo = 0

        // Inherit a strong fraction of the teacher's excess Elo so the fast mini punches way above its size!
        let baseStudent = targetScale.baseEloPotential * architecture.qualityMultiplier
        let teacherLift = max(25, min(185, Int(((Double(teacherElo) - baseStudent) * 0.56).rounded())))
        let totalNeeded = max(60.0, targetScale.computeRequired * 0.42)
        let suffix = targetScale == .p1B ? "Nano" : "Flash"
        let codename = "\(teacherName)-\(suffix)"

        state.activeTraining = ActiveTrainingJob(
            id: UUID(),
            name: codename,
            domain: .llm,
            multimodalModules: [],
            architecture: architecture,
            scale: targetScale,
            dataStrategy: .syntheticFlywheel,
            dataMix: .balanced,
            precision: .bf16Balanced,
            tokenBudget: .standardChinchilla,
            totalComputeNeeded: totalNeeded,
            completedCompute: 0,
            currentLoss: 3.1,
            lossHistory: [3.1],
            spikeIndices: [],
            qualityAccumulation: 0,
            hadLossSpike: false,
            spikeMitigated: false,
            overclockActive: false,
            lrStabilized: true,
            distilledFromModelName: teacherName,
            extraEloBonus: teacherLift + ablationUsed,
            startYear: state.year,
            startMonth: state.month,
            stage: .pretraining,
            stageMonthsRemaining: 0,
            postTrainingChoice: nil,
            redTeamChoice: nil
        )
        save()
        showToast("⚡️ 已启动旗舰蒸馏：\(codename)（算力仅 42%，继承 +\(teacherLift) Elo 教师知识！）")
    }

    // MARK: - Released Model Lifecycle Management
    func openSourceExistingModel(id: UUID) {
        guard let idx = state.releasedModels.firstIndex(where: { $0.id == id }) else { return }
        guard state.releasedModels[idx].license == .closedAPI else { return }
        state.releasedModels[idx].license = .openSourceApache
        let osMult = state.talents.contains(.openSourceEvangelist) ? 1.40 : 1.0
        let bonusStars = Int(Double(max(1200, (state.releasedModels[idx].eloScore - 800) * 18)) * state.legendStarMultiplier * osMult)
        state.releasedModels[idx].githubStars += bonusStars
        state.githubStars += bonusStars
        state.reputation = min(100, state.reputation + 6)
        addUniqueNews(
            key: "oss_\(id.uuidString)",
            tag: "开源格局",
            headline: "\(state.companyName) 宣布将旧旗舰 \(state.releasedModels[idx].name) 彻底开源！",
            detail: "GitHub Stars 激增 +\(bonusStars)，社区口碑大涨。",
            isBreaking: false
        )
        checkMilestones()
        save()
        showToast("已开源 \(state.releasedModels[idx].name)！Stars +\(bonusStars)")
    }

    func updateModelPricing(id: UUID, tier: PricingTier) {
        guard let idx = state.releasedModels.firstIndex(where: { $0.id == id }) else { return }
        state.releasedModels[idx].pricing = tier
        state.releasedModels[idx].customApiPricePer1M = tier.blendedPricePer1M
        save()
        showToast("已切换定价策略：\(tier.rawValue)")
    }

    func setModelCustomApiPrice(id: UUID, preset: APITokenPricePreset) {
        guard let idx = state.releasedModels.firstIndex(where: { $0.id == id }) else { return }
        let oldPrice = state.releasedModels[idx].effectiveApiPricePer1M
        let modelName = state.releasedModels[idx].name
        state.releasedModels[idx].customApiPricePer1M = preset.rawValue
        state.releasedModels[idx].pricing = preset.mappedTier

        if preset.rawValue < oldPrice && preset.rawValue <= 1.20 {
            postSocial(
                platform: .hackerNews,
                handle: "api_switcher",
                content: "疯了！\(state.companyName) 直接把 \(modelName) API 单价砍到 \(preset.shortLabel) Token！我们团队立刻切流量过去 🔥",
                likes: Int.random(in: 2600...13000),
                tag: "#API降价"
            )
        } else if preset.rawValue > oldPrice && preset.rawValue >= 10.0 {
            postSocial(
                platform: .x,
                handle: "@indie_api_user",
                content: "\(modelName) API 涨到 \(preset.shortLabel) Token 了？这定价对标顶配推理旗舰，中小开发者要开始肉疼了 💸",
                likes: Int.random(in: 1700...8200),
                tag: "#API溢价"
            )
        }
        save()
        showToast("\(modelName) API 报价已调整为 \(preset.title)")
    }

    func retireModel(id: UUID) {
        guard let idx = state.releasedModels.firstIndex(where: { $0.id == id }) else { return }
        let name = state.releasedModels[idx].name
        state.releasedModels.remove(at: idx)
        save()
        showToast("已下线退役 \(name)，释放线上推理算力与成本")
    }

    // MARK: - Hardcore Negotiation Settlement & Painful Walkout Penalties!
    func applyFundingNegotiation(
        partner: NegotiationPartner,
        stage: FundingStage,
        agreedRaise: Double,
        agreedDilution: Double,
        bonusCloudUnits: Double
    ) {
        guard state.vcBlacklistMonths == 0 else {
            showToast("你仍在顶级 VC 黑名单中（剩余 \(state.vcBlacklistMonths) 个月），无法交割融资！")
            return
        }
        state.cash += agreedRaise
        state.founderEquity = max(0.08, state.founderEquity * (1.0 - agreedDilution))
        state.fundingStage = stage
        state.freeCloudCreditsUnits += bonusCloudUnits
        state.negotiationCooldownMonths = 5
        state.reputation = min(100, state.reputation + 6)

        addUniqueNews(
            key: "fund_\(stage.rawValue)_\(state.totalMonthsPlayed)",
            tag: "融资交割",
            headline: "\(state.companyName) 与 \(partner.rawValue) 签下 \(Formatters.currency(agreedRaise)) \(stage.title)！",
            detail: "出让股权 \(String(format: "%.1f%%", agreedDilution * 100))" + (bonusCloudUnits > 0 ? "，并获赠 \(Int(bonusCloudUnits)) U/月 免费云算力。" : "。"),
            isBreaking: true
        )
        save()
        showToast("谈判成功！到账 \(Formatters.currency(agreedRaise))")
    }

    func applyBusinessNegotiation(partner: NegotiationPartner, discount: Double, monthlyEnterpriseDeal: Double) {
        if partner == .nvidiaSupply {
            state.gpuNegotiatedDiscount = min(0.30, max(state.gpuNegotiatedDiscount, discount))
            state.nvidiaQuotaPenaltyMonths = 0
            addUniqueNews(
                key: "nvda_deal_\(state.totalMonthsPlayed)",
                tag: "算力大单",
                headline: "\(state.companyName) 与 NVIDIA 达成渠道直采与配额优先协议！",
                detail: "采购折扣锁定 \(Int(state.gpuNegotiatedDiscount * 100))% OFF，且月度 GPU 配额提升 40%。",
                isBreaking: true
            )
            showToast("谈妥 NVIDIA 折扣 \(Int(state.gpuNegotiatedDiscount * 100))% OFF + 配额提升！")
        } else {
            state.enterpriseContractMonthly += monthlyEnterpriseDeal
            addUniqueNews(
                key: "ent_deal_\(state.totalMonthsPlayed)",
                tag: "B端签约",
                headline: "\(state.companyName) 斩获 \(Formatters.currency(monthlyEnterpriseDeal))/月 企业级长期大单！",
                detail: "顶级财富 500 强客户正式接入你的私有化模型与 Agent Harness。",
                isBreaking: true
            )
            showToast("签约大单 +\(Formatters.currency(monthlyEnterpriseDeal))/月！")
        }
        state.negotiationCooldownMonths = 4
        save()
    }

    func recordNegotiationWalkout(partner: NegotiationPartner) {
        state.negotiationCooldownMonths = 4
        if partner.isFunding {
            state.vcBlacklistMonths = 6
            state.reputation = max(0, state.reputation - 8)
            state.valuation *= 0.88
            addUniqueNews(
                key: "walkout_vc_\(state.totalMonthsPlayed)",
                tag: "谈判破裂",
                headline: "\(state.companyName) 与 \(partner.rawValue) 拍桌翻脸，遭投资圈拉黑 6 个月！",
                detail: "估值下杀 12%、声望 -8，未来 6 个月无法推进机构融资。",
                isBreaking: true
            )
            showToast("谈判破裂！遭 VC 拉黑 6 个月，估值 -12%")
        } else if partner == .nvidiaSupply {
            state.nvidiaQuotaPenaltyMonths = 6
            state.reputation = max(0, state.reputation - 4)
            showToast("惹怒 NVIDIA 渠道！未来 6 个月 GPU 月配额砍半！")
        } else {
            state.reputation = max(0, state.reputation - 6)
            showToast("企业大客户谈判破裂，行业声望 -6")
        }
        save()
    }

    // MARK: - Hardcore Hiring, Downsizing & Team Morale Incentives
    func remainingTalentPool(for role: StaffRole) -> Int {
        switch role {
        case .researcher: return state.talentPoolResearcher
        case .infra: return state.talentPoolInfra
        case .product: return state.talentPoolProduct
        }
    }

    func hiringCost(for role: StaffRole) -> Double {
        let magnetDiscount = state.talents.contains(.talentMagnet) ? 0.80 : 1.0
        let cultureDiscount = state.culture == .openUtopia ? 0.85 : 1.0
        let esopFactor: Double = state.esopPoolPct >= 0.08 ? 0.85 : (state.esopPoolPct < 0.03 ? 1.25 : 1.0)
        let scaleMult = 1.0 + Double(state.totalTeamCount) * 0.015
        return role.hiringCost * state.hq.salaryMultiplier * magnetDiscount * cultureDiscount * esopFactor * scaleMult
    }

    func hire(_ role: StaffRole) {
        guard remainingTalentPool(for: role) > 0 else {
            showToast("本月 \(role.rawValue) 市场候选人已招空，请推进到下月刷新")
            return
        }
        let cost = hiringCost(for: role)
        guard state.cash >= cost else {
            showToast("现金不足，招聘需 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        state.esopPoolPct = max(0, state.esopPoolPct - 0.0015)
        switch role {
        case .researcher:
            state.researchers += 1
            state.talentPoolResearcher -= 1
        case .infra:
            state.infraEngineers += 1
            state.talentPoolInfra -= 1
        case .product:
            state.productEngineers += 1
            state.talentPoolProduct -= 1
        }
        save()
    }

    func downsize(_ role: StaffRole) {
        switch role {
        case .researcher:
            guard state.researchers > 1 else {
                showToast("至少保留 1 名算法研究员")
                return
            }
            state.researchers -= 1
        case .infra:
            guard state.infraEngineers > 1 else {
                showToast("至少保留 1 名算力系统工程师")
                return
            }
            state.infraEngineers -= 1
        case .product:
            guard state.productEngineers > 1 else {
                showToast("至少保留 1 名产品工程师")
                return
            }
            state.productEngineers -= 1
        }
        state.teamMorale = max(15, state.teamMorale - 4.0)
        save()
        showToast("已精简 1 名\(role.rawValue)（月薪开支降低，士气 -4%）")
    }

    var moraleBoostCost: Double {
        max(120_000.0, Double(state.totalTeamCount) * 14_000.0 * state.hq.salaryMultiplier)
    }

    func boostTeamMorale() {
        guard state.moraleBoostCooldownMonths == 0 else {
            showToast("全员激励冷却中，还需 \(state.moraleBoostCooldownMonths) 个月")
            return
        }
        let cost = moraleBoostCost
        guard state.cash >= cost else {
            showToast("现金不足，全员激励需 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        state.teamMorale = min(100, state.teamMorale + 18)
        state.moraleBoostCooldownMonths = 3
        postSocial(
            platform: .cnCommunity,
            handle: "脉脉 · \(state.companyName)员工",
            content: "良心老板！公司刚给全员发了算力卡津贴和期权加码，今晚干劲直接拉满 🔥",
            likes: Int.random(in: 1200...5500),
            tag: "#神仙公司"
        )
        save()
        showToast("全员期权与津贴发放成功！团队士气 +18%")
    }

    func poachEstimate(for competitor: Competitor) -> (fee: Double, chance: Double) {
        let baseFee: Double = (state.openAICrisisWindowMonths > 0 && competitor.id == "openai") ? 280_000 : 850_000
        let fee = baseFee * (state.talents.contains(.talentMagnet) ? 0.80 : 1.0)
        var chance = 0.24 + (state.reputation - competitor.reputation) * 0.005
        if state.talents.contains(.talentMagnet) { chance *= 1.6 }
        if state.openAICrisisWindowMonths > 0 && competitor.id == "openai" { chance = 0.80 }
        chance = min(0.85, max(0.08, chance))
        return (fee, chance)
    }

    func poachStarScientist(from competitor: Competitor) {
        let est = poachEstimate(for: competitor)
        guard state.cash >= est.fee else {
            showToast("现金不足，挖角需 \(Formatters.currency(est.fee))")
            return
        }
        state.cash -= est.fee

        if Double.random(in: 0...1) <= est.chance {
            state.starScientists += 1
            state.totalPoachesSucceeded += 1
            state.reputation = min(100, state.reputation + 4)
            addUniqueNews(
                key: "poach_\(competitor.id)_\(state.totalMonthsPlayed)",
                tag: "高薪挖角",
                headline: "成功从 \(competitor.name) 挖来 1 位首席科学家！",
                detail: "对方团队士气受挫，我方研发质量进一步跃升。",
                isBreaking: true
            )
            showToast("挖角成功！获得 1 位首席科学家")
        } else {
            state.reputation = max(0, state.reputation - 2)
            showToast("挖角失败！\(competitor.name) 开出反制包裹留住了人")
        }
        save()
    }

    // MARK: - Funding Baseline Calculation
    func nextFundingOffer() -> (stage: FundingStage, raiseAmount: Double, dilution: Double, eligible: Bool)? {
        guard let next = state.fundingStage.nextStage else { return nil }
        let eligible = state.reputation >= next.minReputation && state.vcBlacklistMonths == 0
        let raise = max(1_200_000, state.valuation * next.equityDilution * (0.90 + min(1.8, state.vcHypeIndex) * 0.14))
        return (next, raise, next.equityDilution, eligible)
    }

    // MARK: - Live Arena Leaderboard
    var arenaLeaderboard: [ArenaEntry] {
        var list: [ArenaEntry] = state.competitors
            .filter { $0.isActive }
            .map {
                ArenaEntry(
                    id: $0.id,
                    companyName: $0.name,
                    modelName: $0.flagshipModel,
                    elo: $0.arenaElo,
                    isPlayer: false,
                    isOpenSource: $0.prefersOpenSource
                )
            }

        if let best = state.releasedModels.max(by: { $0.eloScore < $1.eloScore }) {
            let practicalElo = best.eloScore + state.harnessEloBonus
            let label = state.harnessLevel > 0 ? "\(best.name) + Harness Lv.\(state.harnessLevel)" : best.name
            list.append(
                ArenaEntry(
                    id: "player",
                    companyName: state.companyName,
                    modelName: label,
                    elo: practicalElo,
                    isPlayer: true,
                    isOpenSource: best.license != .closedAPI
                )
            )
        }

        return list.sorted { $0.elo > $1.elo }
    }

    var playerArenaRank: Int? {
        guard let idx = arenaLeaderboard.firstIndex(where: { $0.isPlayer }) else { return nil }
        return idx + 1
    }

    // MARK: - R&D Center: Architectures, Core Techs, Multimodal, Hardware & Products
    func multimodalResearchCost(for cap: MultimodalCapability) -> Double {
        let discount = state.talents.contains(.multimodalPioneer) ? 0.70 : 1.0
        return cap.researchCostUSD * discount
    }

    func hardwareResearchCost(for hw: HardwareTechItem) -> Double {
        let discount = state.talents.contains(.siliconArchitect) ? 0.75 : 1.0
        return hw.costUSD * discount
    }

    func startArchResearch(_ arch: ModelArchitecture) {
        guard !state.unlockedArchitectures.contains(arch) else {
            showToast("已掌握架构 \(arch.rawValue)")
            return
        }
        guard state.activeArchResearch == nil else {
            showToast("当前已有架构课题在研，请等待完成")
            return
        }
        guard state.researchers >= arch.minResearchers else {
            showToast("需至少 \(arch.minResearchers) 名算法研究员（当前 \(state.researchers) 名）")
            return
        }
        guard state.cash >= arch.researchCostUSD else {
            showToast("现金不足，需要 \(Formatters.currency(arch.researchCostUSD))")
            return
        }
        state.cash -= arch.researchCostUSD
        let months = state.background == .bigTechResearcher ? max(1, arch.researchMonths - 1) : arch.researchMonths
        state.activeArchResearch = ActiveArchResearch(arch: arch, monthsRemaining: months, totalMonths: months)
        save()
        showToast("已立项前沿架构：\(arch.rawValue)（\(months) 个月）")
    }

    func startTechResearch(_ tech: CoreTechItem) {
        guard !state.unlockedTechs.contains(tech) else {
            showToast("已攻克技术 \(tech.rawValue)")
            return
        }
        guard state.activeTechResearch == nil else {
            showToast("当前已有底层技术课题在研，请等待完成")
            return
        }
        let staff = state.researchers + state.infraEngineers
        guard staff >= tech.minStaff else {
            showToast("需至少 \(tech.minStaff) 名研发+系统工程师（当前 \(staff) 名）")
            return
        }
        guard state.cash >= tech.costUSD else {
            showToast("现金不足，需要 \(Formatters.currency(tech.costUSD))")
            return
        }
        state.cash -= tech.costUSD
        state.activeTechResearch = ActiveTechResearch(tech: tech, monthsRemaining: tech.months, totalMonths: tech.months)
        save()
        showToast("已立项底层新技术：\(tech.rawValue)（\(tech.months) 个月）")
    }

    func startMultimodalResearch(_ cap: MultimodalCapability) {
        guard !state.unlockedMultimodal.contains(cap) else {
            showToast("已掌握多模态模块：\(cap.rawValue)")
            return
        }
        guard state.activeMultimodalResearch == nil else {
            showToast("当前已有多个多模态课题在研，请等待完成")
            return
        }
        guard state.researchers >= cap.minResearchers else {
            showToast("需至少 \(cap.minResearchers) 名算法研究员（当前 \(state.researchers) 名）")
            return
        }
        let cost = multimodalResearchCost(for: cap)
        guard state.cash >= cost else {
            showToast("现金不足，需要 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        state.activeMultimodalResearch = ActiveMultimodalResearch(capability: cap, monthsRemaining: cap.researchMonths, totalMonths: cap.researchMonths)
        save()
        showToast("已立项多模态专项：\(cap.rawValue)（\(cap.researchMonths) 个月）")
    }

    func startHardwareResearch(_ hw: HardwareTechItem) {
        guard !state.unlockedHardwareTechs.contains(hw) else {
            showToast("已完成硬件研发：\(hw.rawValue)")
            return
        }
        guard state.activeHardwareResearch == nil else {
            showToast("当前已有硬件课题在研，请等待完成")
            return
        }
        guard state.infraEngineers >= hw.minInfraEngineers else {
            showToast("需至少 \(hw.minInfraEngineers) 名算力系统工程师（当前 \(state.infraEngineers) 名）")
            return
        }
        let cost = hardwareResearchCost(for: hw)
        guard state.cash >= cost else {
            showToast("现金不足，需要 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        state.activeHardwareResearch = ActiveHardwareResearch(hw: hw, monthsRemaining: hw.months, totalMonths: hw.months)
        save()
        showToast("已立项硬件研发：\(hw.rawValue)（\(hw.months) 个月）")
    }

    func startDataCenterBuild(_ site: DataCenterSite) {
        guard !state.builtDataCenters.contains(site) else {
            showToast("该算力中心已建成投运")
            return
        }
        guard state.activeDCConstruction == nil else {
            showToast("当前已有算力中心正在施工，请等待竣工")
            return
        }
        guard state.cash >= site.buildCostUSD else {
            showToast("现金不足，建设需 \(Formatters.currency(site.buildCostUSD))")
            return
        }
        state.cash -= site.buildCostUSD
        state.activeDCConstruction = ActiveDCConstruction(site: site, monthsRemaining: site.buildMonths, totalMonths: site.buildMonths)
        save()
        showToast("已开工建设：\(site.rawValue)（工期 \(site.buildMonths) 个月）")
    }

    func launchProduct(_ product: AIProductType) {
        guard !state.launchedProducts.contains(product) else {
            showToast("该产品线已上线运营")
            return
        }
        guard state.bestPlayerElo >= product.minEloRequired else {
            showToast("模型实力不足！需要至少 \(product.minEloRequired) 实战 Elo 才能支撑 \(product.rawValue)")
            return
        }
        guard state.cash >= product.launchCostUSD else {
            showToast("现金不足，研发上线需 \(Formatters.currency(product.launchCostUSD))")
            return
        }
        state.cash -= product.launchCostUSD
        state.launchedProducts.append(product)
        state.reputation = min(100, state.reputation + 6)
        addUniqueNews(
            key: "prod_\(product.id)",
            tag: "新品发布",
            headline: "\(state.companyName) 正式推出【\(product.rawValue)】！",
            detail: product.summary,
            isBreaking: true
        )
        postSocial(
            platform: .x,
            handle: "@producthunt_ai",
            content: "刚刚冲上 Product Hunt #1：\(state.companyName) 发布的 \(product.rawValue) 体验太丝滑了，开发者已开始疯狂付费！🚀",
            likes: Int.random(in: 3500...14000),
            tag: "#新品发布"
        )
        save()
        showToast("成功上线产品：\(product.rawValue)！")
    }

    // MARK: - Product Iterative Upgrades (v1 -> v4)
    func productUpgradeCost(for product: AIProductType) -> Double {
        let lvl = state.productLevel(for: product)
        return product.launchCostUSD * (0.75 * pow(1.65, Double(lvl - 1)))
    }

    func upgradeProduct(_ product: AIProductType) {
        guard state.launchedProducts.contains(product) else { return }
        let currentLvl = state.productLevel(for: product)
        guard currentLvl < 4 else {
            showToast("\(product.rawValue) 已升级至满级 v4.0！")
            return
        }
        let cost = productUpgradeCost(for: product)
        guard state.cash >= cost else {
            showToast("现金不足，产品迭代 v\(currentLvl + 1).0 需 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        let nextLvl = currentLvl + 1
        state.productLevels[product.id] = nextLvl
        state.reputation = min(100, state.reputation + 3)
        postSocial(
            platform: .x,
            handle: "@producthunt_ai",
            content: "\(state.companyName) 刚刚发布【\(product.rawValue) v\(nextLvl).0】重磅更新，工作流体验再上新台阶，付费续约率拉满！🚀",
            likes: Int.random(in: 2200...9800),
            tag: "#产品迭代"
        )
        save()
        showToast("🚀 \(product.rawValue) 已升级至 v\(nextLvl).0（月流水 +35%）！")
    }

    // MARK: - R&D Center: Rush (-1 Month), Cancel (50% Refund) & Ablation Breakthrough Sprint
    func rushRDCost(for track: RDTrackType) -> Double {
        switch track {
        case .architecture:
            guard let ar = state.activeArchResearch else { return 0 }
            return max(220_000, ar.arch.researchCostUSD * 0.34)
        case .coreTech:
            guard let tr = state.activeTechResearch else { return 0 }
            return max(180_000, tr.tech.costUSD * 0.34)
        case .multimodal:
            guard let mr = state.activeMultimodalResearch else { return 0 }
            return max(220_000, multimodalResearchCost(for: mr.capability) * 0.34)
        case .hardware:
            guard let hr = state.activeHardwareResearch else { return 0 }
            return max(380_000, hardwareResearchCost(for: hr.hw) * 0.32)
        case .dataCenter:
            guard let dc = state.activeDCConstruction else { return 0 }
            return max(420_000, dc.site.buildCostUSD * 0.25)
        }
    }

    func rushRDProject(_ track: RDTrackType) {
        let cost = rushRDCost(for: track)
        guard cost > 0 else { return }
        guard state.cash >= cost else {
            showToast("现金不足，紧急加急攻关需 \(Formatters.currency(cost))")
            return
        }

        switch track {
        case .architecture:
            guard var ar = state.activeArchResearch else { return }
            state.cash -= cost
            ar.monthsRemaining -= 1
            if ar.monthsRemaining <= 0 {
                completeArchResearch(ar.arch)
                showToast("⚡️ 紧急攻关成功：已立即攻克【\(ar.arch.rawValue)】！")
            } else {
                state.activeArchResearch = ar
                showToast("⚡️ 架构攻关加速成功：剩余 \(ar.monthsRemaining) 个月")
            }
        case .coreTech:
            guard var tr = state.activeTechResearch else { return }
            state.cash -= cost
            tr.monthsRemaining -= 1
            if tr.monthsRemaining <= 0 {
                completeTechResearch(tr.tech)
                showToast("⚡️ 紧急攻关成功：已立即落地【\(tr.tech.rawValue)】！")
            } else {
                state.activeTechResearch = tr
                showToast("⚡️ 底层技术加速成功：剩余 \(tr.monthsRemaining) 个月")
            }
        case .multimodal:
            guard var mr = state.activeMultimodalResearch else { return }
            state.cash -= cost
            mr.monthsRemaining -= 1
            if mr.monthsRemaining <= 0 {
                completeMultimodalResearch(mr.capability)
                showToast("⚡️ 紧急攻关成功：已立即解锁【\(mr.capability.rawValue)】！")
            } else {
                state.activeMultimodalResearch = mr
                showToast("⚡️ 多模态专项加速成功：剩余 \(mr.monthsRemaining) 个月")
            }
        case .hardware:
            guard var hr = state.activeHardwareResearch else { return }
            state.cash -= cost
            hr.monthsRemaining -= 1
            if hr.monthsRemaining <= 0 {
                completeHardwareResearch(hr.hw)
                showToast("⚡️ 硬件流片加急成功：已立即量产【\(hr.hw.rawValue)】！")
            } else {
                state.activeHardwareResearch = hr
                showToast("⚡️ 硬件研发加速成功：剩余 \(hr.monthsRemaining) 个月")
            }
        case .dataCenter:
            guard var dc = state.activeDCConstruction else { return }
            state.cash -= cost
            dc.monthsRemaining -= 1
            if dc.monthsRemaining <= 0 {
                completeDCConstruction(dc.site)
                showToast("⚡️ 算力中心赶工成功：【\(dc.site.rawValue)】已正式并网点亮！")
            } else {
                state.activeDCConstruction = dc
                showToast("⚡️ 算力中心赶工加速：剩余 \(dc.monthsRemaining) 个月")
            }
        }
        save()
    }

    func cancelRDProject(_ track: RDTrackType) {
        var refund: Double = 0
        var title: String = ""
        switch track {
        case .architecture:
            guard let ar = state.activeArchResearch else { return }
            refund = ar.arch.researchCostUSD * 0.50
            title = ar.arch.rawValue
            state.activeArchResearch = nil
        case .coreTech:
            guard let tr = state.activeTechResearch else { return }
            refund = tr.tech.costUSD * 0.50
            title = tr.tech.rawValue
            state.activeTechResearch = nil
        case .multimodal:
            guard let mr = state.activeMultimodalResearch else { return }
            refund = multimodalResearchCost(for: mr.capability) * 0.50
            title = mr.capability.rawValue
            state.activeMultimodalResearch = nil
        case .hardware:
            guard let hr = state.activeHardwareResearch else { return }
            refund = hardwareResearchCost(for: hr.hw) * 0.50
            title = hr.hw.rawValue
            state.activeHardwareResearch = nil
        case .dataCenter:
            guard let dc = state.activeDCConstruction else { return }
            refund = dc.site.buildCostUSD * 0.50
            title = dc.site.rawValue
            state.activeDCConstruction = nil
        }
        state.cash += refund
        save()
        showToast("已中止【\(title)】，回收 50% 预算 \(Formatters.currency(refund))")
    }

    var ablationSprintCost: Double {
        max(260_000, min(2_200_000, 320_000 + Double(state.researchers) * 14_000))
    }

    func runAblationBreakthrough() {
        guard state.ablationCooldownMonths == 0 else {
            showToast("消融实验与论文冲刺冷却中，还需 \(state.ablationCooldownMonths) 个月")
            return
        }
        guard state.researchers >= 5 else {
            showToast("至少需要 5 名算法研究员才能开展大规模消融实验")
            return
        }
        guard state.ablationBreakthroughBonusElo == 0 else {
            showToast("当前已有 +\(state.ablationBreakthroughBonusElo) Elo 科研突破待注入下次训练！")
            return
        }
        let cost = ablationSprintCost
        guard state.cash >= cost else {
            showToast("现金不足，消融实验算力预算需 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        state.ablationCooldownMonths = 3
        let scientistBoost = min(10, state.starScientists * 2 + (state.hiredLegends.isEmpty ? 0 : 4))
        let gain = Int.random(in: 18...26) + scientistBoost
        state.ablationBreakthroughBonusElo = gain
        state.reputation = min(100, state.reputation + 4)
        state.githubStars += Int.random(in: 2800...5200)
        addUniqueNews(
            key: "ablation_paper_\(state.totalMonthsPlayed)",
            tag: "科研论文",
            headline: "\(state.companyName) 发布 Scaling Law 消融实验重磅论文，引爆 arXiv 热榜！",
            detail: "团队发现了更优学习率与数据配比规律，下一代模型训练将直接获得 +\(gain) Elo 底层科研加成！",
            isBreaking: false
        )
        postSocial(
            platform: .x,
            handle: "@ak_papers",
            content: "刚读完 \(state.companyName) 新发的技术报告，超参消融做得太扎实了！看来他们下一代旗舰 Elo 要起飞 📈🔥",
            likes: Int.random(in: 3400...14500),
            tag: "#技术报告"
        )
        save()
        showToast("🔬 消融突破成功！下一次模型训练自动叠加 +\(gain) Elo！")
    }

    func hasAffordableRDItem(section: Int) -> Bool {
        switch section {
        case 0:
            guard state.activeArchResearch == nil else { return false }
            return ModelArchitecture.allCases.contains {
                !state.unlockedArchitectures.contains($0) && state.researchers >= $0.minResearchers && state.cash >= $0.researchCostUSD
            }
        case 1:
            guard state.activeTechResearch == nil else { return false }
            let staff = state.researchers + state.infraEngineers
            return CoreTechItem.allCases.contains {
                !state.unlockedTechs.contains($0) && staff >= $0.minStaff && state.cash >= $0.costUSD
            }
        case 2:
            guard state.activeMultimodalResearch == nil else { return false }
            return MultimodalCapability.allCases.contains {
                !state.unlockedMultimodal.contains($0) && state.researchers >= $0.minResearchers && state.cash >= multimodalResearchCost(for: $0)
            }
        case 3:
            let dcReady = state.activeDCConstruction == nil && DataCenterSite.allCases.contains {
                !state.builtDataCenters.contains($0) && state.cash >= $0.buildCostUSD
            }
            let hwReady = state.activeHardwareResearch == nil && HardwareTechItem.allCases.contains {
                !state.unlockedHardwareTechs.contains($0) && state.infraEngineers >= $0.minInfraEngineers && state.cash >= hardwareResearchCost(for: $0)
            }
            return dcReady || hwReady
        default:
            let launchReady = AIProductType.allCases.contains {
                !state.launchedProducts.contains($0) && state.bestPlayerElo >= $0.minEloRequired && state.cash >= $0.launchCostUSD
            }
            let upgradeReady = state.launchedProducts.contains {
                state.productLevel(for: $0) < 4 && state.cash >= productUpgradeCost(for: $0)
            }
            return launchReady || upgradeReady
        }
    }

    private func completeArchResearch(_ arch: ModelArchitecture) {
        if !state.unlockedArchitectures.contains(arch) {
            state.unlockedArchitectures.append(arch)
        }
        state.reputation = min(100, state.reputation + 7)
        state.githubStars += 6_500
        addUniqueNews(
            key: "arch_unlock_\(arch.id)",
            tag: "架构突破",
            headline: "\(state.companyName) 研发中心攻克全新架构【\(arch.rawValue)】！",
            detail: "论文登上 arXiv 与 NeurIPS 头条，现可在【训练】实验室直接选用该架构！",
            isBreaking: true
        )
        postSocial(
            platform: .x,
            handle: "@arxiv_daily_ai",
            content: "重磅论文！\(state.companyName) 公开了 \(arch.rawValue) 架构细节，\(arch.description)",
            likes: Int.random(in: 4200...18000),
            tag: "#新架构"
        )
        state.activeArchResearch = nil
    }

    private func completeTechResearch(_ tech: CoreTechItem) {
        if !state.unlockedTechs.contains(tech) {
            state.unlockedTechs.append(tech)
            if tech.tpsBonus > 0 {
                for idx in state.releasedModels.indices {
                    state.releasedModels[idx].tokensPerSec += tech.tpsBonus
                }
            }
        }
        state.reputation = min(100, state.reputation + 5)
        state.githubStars += 4_500
        addUniqueNews(
            key: "tech_unlock_\(tech.id)",
            tag: "核心技术",
            headline: "\(state.companyName) 成功自研底层技术【\(tech.rawValue)】！",
            detail: tech.benefitSummary,
            isBreaking: true
        )
        state.activeTechResearch = nil
    }

    private func completeMultimodalResearch(_ capability: MultimodalCapability) {
        if !state.unlockedMultimodal.contains(capability) {
            state.unlockedMultimodal.append(capability)
        }
        state.reputation = min(100, state.reputation + 5)
        addUniqueNews(
            key: "mm_unlock_\(capability.id)",
            tag: "多模态突破",
            headline: "\(state.companyName) 研发中心攻克【\(capability.rawValue)】！",
            detail: "现可在【训练】模型配置页直接挂载该多模态能力：\(capability.summary)",
            isBreaking: true
        )
        postSocial(
            platform: .x,
            handle: "@multimodal_ai",
            content: "炸裂！\(state.companyName) 刚刚解锁了 \(capability.rawValue) 专项能力，下一代模型直接原地起飞！🎬🎙️",
            likes: Int.random(in: 3200...14500),
            tag: "#多模态"
        )
        state.activeMultimodalResearch = nil
    }

    private func completeHardwareResearch(_ hw: HardwareTechItem) {
        if !state.unlockedHardwareTechs.contains(hw) {
            state.unlockedHardwareTechs.append(hw)
            if hw.tpsBonus > 0 {
                for idx in state.releasedModels.indices {
                    state.releasedModels[idx].tokensPerSec += hw.tpsBonus
                }
            }
        }
        state.reputation = min(100, state.reputation + 6)
        addUniqueNews(
            key: "hw_unlock_\(hw.id)",
            tag: "硬件突破",
            headline: "\(state.companyName) 攻克核心硬件【\(hw.rawValue)】！",
            detail: hw.summary,
            isBreaking: true
        )
        postSocial(
            platform: .hackerNews,
            handle: "silicon_architect",
            content: "硬核！\(state.companyName) 刚刚量产部署了 \(hw.rawValue)，\(hw.summary)",
            likes: Int.random(in: 2400...11000),
            tag: "#硬件自研"
        )
        state.activeHardwareResearch = nil
    }

    private func completeDCConstruction(_ site: DataCenterSite) {
        if !state.builtDataCenters.contains(site) {
            state.builtDataCenters.append(site)
            state.powerCapacityMW += site.addedMW
            if site == .icelandGeothermal { state.reputation = min(100, state.reputation + 6) }
            if site == .memphisColossus { state.regulatoryPressure = min(100, state.regulatoryPressure + 10) }
            if site == .stargateGigawatt { state.reputation = 100 }
        }
        addUniqueNews(
            key: "dc_built_\(site.id)",
            tag: "算力中心",
            headline: "\(state.companyName)【\(site.rawValue)】正式并网点亮！",
            detail: site.perkSummary,
            isBreaking: true
        )
        postSocial(
            platform: .x,
            handle: "@datacenter_watch",
            content: "航拍直击！\(state.companyName) 的 \(site.rawValue) 刚刚正式通电点亮，算力军备竞赛进入新纪元 ⚡️🏭",
            likes: Int.random(in: 3800...17500),
            tag: "#超级算力中心"
        )
        state.activeDCConstruction = nil
    }

    private func progressRDCenter() {
        if var ar = state.activeArchResearch {
            ar.monthsRemaining -= 1
            if ar.monthsRemaining <= 0 {
                completeArchResearch(ar.arch)
            } else {
                state.activeArchResearch = ar
            }
        }

        if var tr = state.activeTechResearch {
            tr.monthsRemaining -= 1
            if tr.monthsRemaining <= 0 {
                completeTechResearch(tr.tech)
            } else {
                state.activeTechResearch = tr
            }
        }

        if var mr = state.activeMultimodalResearch {
            mr.monthsRemaining -= 1
            if mr.monthsRemaining <= 0 {
                completeMultimodalResearch(mr.capability)
            } else {
                state.activeMultimodalResearch = mr
            }
        }

        if var hr = state.activeHardwareResearch {
            hr.monthsRemaining -= 1
            if hr.monthsRemaining <= 0 {
                completeHardwareResearch(hr.hw)
            } else {
                state.activeHardwareResearch = hr
            }
        }

        if var dc = state.activeDCConstruction {
            dc.monthsRemaining -= 1
            if dc.monthsRemaining <= 0 {
                completeDCConstruction(dc.site)
            } else {
                state.activeDCConstruction = dc
            }
        }
    }

    // MARK: - Artificial Analysis (AA) Multi-Dimension Leaderboard (22 Labs · Multi-Model Matrix)
    private func parseContextTokensK(_ window: String) -> Int {
        let s = window.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if s.hasSuffix("M"), let val = Double(s.dropLast()) {
            return max(1, Int((val * 1000.0).rounded()))
        }
        if s.hasSuffix("K"), let val = Double(s.dropLast()) {
            return max(1, Int(val.rounded()))
        }
        if let val = Int(s) {
            return max(1, val)
        }
        return 128
    }

    private func computePlayerTTFTSeconds(for model: ReleasedModel, isReasoning: Bool) -> Double {
        var ttft = max(0.18, 52.0 / max(25.0, model.tokensPerSec))
        switch model.scale {
        case .p1T: ttft *= 1.30
        case .p405B: ttft *= 1.18
        case .p175B: ttft *= 1.08
        case .p70B: ttft *= 1.00
        case .p7B, .p1B, .p100M: ttft *= 0.85
        }
        if state.unlockedTechs.contains(.flashDecoding) { ttft *= 0.65 }
        if state.unlockedTechs.contains(.prefixCaching) { ttft *= 0.78 }
        if state.unlockedTechs.contains(.sramWaferServing) { ttft *= 0.60 }
        ttft *= max(0.70, 1.0 - Double(state.inferenceStackLevel) * 0.05)
        if isReasoning {
            let deepCoT = (model.architecture == .reasoningRL || model.postTrainingUsed == .reasoningGRPO || model.postTrainingUsed == .hybridReasoningSafety)
            ttft += deepCoT ? 1.85 : 0.75
        }
        return max(0.12, min(18.0, (ttft * 100.0).rounded() / 100.0))
    }

    private var shortPlayerBrandName: String {
        let trimmed = state.companyName.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.count <= 10 { return trimmed }
        if let first = trimmed.split(separator: " ").first, first.count >= 2 {
            return String(first.prefix(12))
        }
        return String(trimmed.prefix(10))
    }

    func aaLeaderboard(sortBy metric: AASortMetric, ascending: Bool = false) -> [AALeaderboardEntry] {
        var entries: [AALeaderboardEntry] = []
        entries.reserveCapacity(64)

        for c in state.competitors where c.isActive {
            let lineup = c.aaLineup(year: state.year, month: state.month)
            for spec in lineup {
                let modelElo = max(650, c.arenaElo + spec.eloOffset)
                let intel = min(98, max(12, Int(((Double(modelElo) - state.aaBenchmarkBaseElo) / 9.2).rounded())))
                let coding = min(98, max(10, intel + spec.codingDelta))
                let math = min(98, max(10, intel + spec.mathDelta))
                entries.append(
                    AALeaderboardEntry(
                        id: spec.id,
                        companyId: c.id,
                        companyName: c.name,
                        shortCompanyName: c.shortBrandName,
                        providerColorHex: c.providerColorHex,
                        modelName: spec.modelName,
                        tierLabel: spec.tierLabel,
                        intelligenceIndex: intel,
                        codingIndex: coding,
                        mathIndex: math,
                        tokensPerSec: spec.tokensPerSec,
                        ttftSeconds: spec.ttftSeconds,
                        inputPricePer1M: spec.inputPricePer1M,
                        outputPricePer1M: spec.outputPricePer1M,
                        pricePerMillion: spec.blendedPricePer1M,
                        contextWindow: spec.contextWindow,
                        contextTokensK: parseContextTokensK(spec.contextWindow),
                        elo: modelElo,
                        isPlayer: false,
                        isOpenSource: spec.isOpenSource,
                        isReasoning: spec.isReasoning,
                        isAcquiredLab: c.acquired
                    )
                )
            }
        }

        // Include top 6 player released models sorted by Elo so Flagship + Mini + Coder appear together on AA!
        let topPlayerModels = state.releasedModels
            .sorted { $0.eloScore > $1.eloScore }
            .prefix(6)
        let codingBonus = state.unlockedTechs.contains(.mcpSandbox) ? 5 : 0
        let mathBonus = state.unlockedTechs.contains(.grpoFramework) ? 4 : 0
        let playerShort = shortPlayerBrandName

        for (idx, model) in topPlayerModels.enumerated() {
            let practicalElo = model.eloScore + state.harnessEloBonus
            let intel = min(98, max(12, Int(((Double(practicalElo) - state.aaBenchmarkBaseElo) / 9.2).rounded())))
            let codingSpec = Int(((model.benchmarks.sweBench - 74.0) * 0.35).rounded())
            let mathSpec = Int(((model.benchmarks.mathScore - 74.0) * 0.35).rounded())
            let coding = min(98, max(10, intel + codingSpec + codingBonus + model.architecture.aaCodingBonus))
            let math = min(98, max(10, intel + mathSpec + mathBonus + model.architecture.aaMathBonus))
            let basePrice = model.license == .closedAPI ? model.effectiveApiPricePer1M : 0.45
            let price = max(0.15, basePrice * (model.customApiPricePer1M == nil ? state.inferenceCostMultiplier : 1.0))
            let inputPrice = max(0.05, price * 0.55)
            let outputPrice = max(0.15, price * 2.35)
            let isReasoning = model.architecture == .reasoningRL
                || model.architecture == .recursiveLooped
                || model.postTrainingUsed == .reasoningGRPO
                || model.postTrainingUsed == .hybridReasoningSafety
                || model.benchmarks.mathScore >= 82
            let ttft = computePlayerTTFTSeconds(for: model, isReasoning: isReasoning)
            let tierLabel: String = {
                if idx == 0 { return "旗舰" }
                if model.architecture == .diffusionLLM { return "扩散" }
                if isReasoning { return "推理" }
                if model.tokensPerSec >= 180 || model.scale == .p100M || model.scale == .p1B || model.scale == .p7B {
                    return "极速"
                }
                if model.license != .closedAPI { return "开源" }
                if model.benchmarks.sweBench >= model.benchmarks.mathScore { return "编程" }
                return "主力"
            }()

            entries.append(
                AALeaderboardEntry(
                    id: model.id.uuidString,
                    companyId: "player",
                    companyName: state.companyName,
                    shortCompanyName: playerShort,
                    providerColorHex: "#22D3EE",
                    modelName: model.name,
                    tierLabel: tierLabel,
                    intelligenceIndex: intel,
                    codingIndex: coding,
                    mathIndex: math,
                    tokensPerSec: model.tokensPerSec,
                    ttftSeconds: ttft,
                    inputPricePer1M: inputPrice,
                    outputPricePer1M: outputPrice,
                    pricePerMillion: price,
                    contextWindow: model.contextWindow,
                    contextTokensK: parseContextTokensK(model.contextWindow),
                    elo: practicalElo,
                    isPlayer: true,
                    isOpenSource: model.license != .closedAPI,
                    isReasoning: isReasoning,
                    isAcquiredLab: false
                )
            )
        }

        return entries.sorted { lhs, rhs in
            switch metric {
            case .intelligence:
                if lhs.intelligenceIndex != rhs.intelligenceIndex {
                    return ascending ? (lhs.intelligenceIndex < rhs.intelligenceIndex) : (lhs.intelligenceIndex > rhs.intelligenceIndex)
                }
                if lhs.elo != rhs.elo {
                    return ascending ? (lhs.elo < rhs.elo) : (lhs.elo > rhs.elo)
                }
            case .coding:
                if lhs.codingIndex != rhs.codingIndex {
                    return ascending ? (lhs.codingIndex < rhs.codingIndex) : (lhs.codingIndex > rhs.codingIndex)
                }
                if lhs.intelligenceIndex != rhs.intelligenceIndex {
                    return lhs.intelligenceIndex > rhs.intelligenceIndex
                }
            case .math:
                if lhs.mathIndex != rhs.mathIndex {
                    return ascending ? (lhs.mathIndex < rhs.mathIndex) : (lhs.mathIndex > rhs.mathIndex)
                }
                if lhs.intelligenceIndex != rhs.intelligenceIndex {
                    return lhs.intelligenceIndex > rhs.intelligenceIndex
                }
            case .speed:
                if lhs.tokensPerSec != rhs.tokensPerSec {
                    return ascending ? (lhs.tokensPerSec < rhs.tokensPerSec) : (lhs.tokensPerSec > rhs.tokensPerSec)
                }
                if lhs.intelligenceIndex != rhs.intelligenceIndex {
                    return lhs.intelligenceIndex > rhs.intelligenceIndex
                }
            case .latency:
                if lhs.ttftSeconds != rhs.ttftSeconds {
                    return ascending ? (lhs.ttftSeconds > rhs.ttftSeconds) : (lhs.ttftSeconds < rhs.ttftSeconds)
                }
                if lhs.tokensPerSec != rhs.tokensPerSec {
                    return lhs.tokensPerSec > rhs.tokensPerSec
                }
            case .price:
                if lhs.pricePerMillion != rhs.pricePerMillion {
                    return ascending ? (lhs.pricePerMillion > rhs.pricePerMillion) : (lhs.pricePerMillion < rhs.pricePerMillion)
                }
                if lhs.intelligenceIndex != rhs.intelligenceIndex {
                    return lhs.intelligenceIndex > rhs.intelligenceIndex
                }
            case .context:
                if lhs.contextTokensK != rhs.contextTokensK {
                    return ascending ? (lhs.contextTokensK < rhs.contextTokensK) : (lhs.contextTokensK > rhs.contextTokensK)
                }
                if lhs.intelligenceIndex != rhs.intelligenceIndex {
                    return lhs.intelligenceIndex > rhs.intelligenceIndex
                }
            }
            return lhs.id < rhs.id
        }
    }

    // MARK: - Model Vault (Train under Codename -> Store in Vault -> Name & Launch Anytime!)
    private func finalizeJobToVaultAndPrompt(_ job: ActiveTrainingJob) {
        let focusBonus = state.focus.eloBonus
        let midStrategy = job.midTrainingChoice ?? .skip
        let sftStrategy = job.sftChoice ?? .distilledSFT
        let postStrategy = job.postTrainingChoice ?? .standardRLHF
        let redStrategy = job.redTeamChoice ?? .shipImmediately
        let redTeamPassed = (redStrategy != .shipImmediately)

        var rawElo = job.scale.baseEloPotential * job.architecture.qualityMultiplier
        rawElo += job.dataStrategy.eloBonus + job.dataMix.eloDelta + job.precision.eloBonus + job.tokenBudget.eloBonus
        rawElo += Double(midStrategy.eloDelta + sftStrategy.eloDelta + postStrategy.eloDelta)
        if state.unlockedTechs.contains(.syntheticVerifier) { rawElo += 35 }
        if state.acquiredStartupIds.contains("acq_data_foundry") { rawElo += 25 }
        rawElo += min(95.0, job.qualityAccumulation * 9.5)
        rawElo += Double(state.legendEloBonus + job.extraEloBonus)
        rawElo += Double(job.multimodalModules.reduce(0) { $0 + $1.eloBonus })
        if job.domain == .ai4Science && state.hiredLegends.contains(where: { $0.id == "hassabis" }) {
            rawElo += 24
        }
        if job.lrStabilized { rawElo += 8 }
        if state.talents.contains(.archIntuition) { rawElo *= 1.05 }
        if job.hadLossSpike && !job.spikeMitigated { rawElo -= 22 }
        let completionRatio = min(1.0, job.completedCompute / max(1.0, job.totalComputeNeeded))
        if completionRatio < 0.99 {
            rawElo -= (1.0 - completionRatio) * 140.0
        }
        rawElo += Double(focusBonus)
        let finalElo = Int(rawElo.rounded())

        let baseRatio = min(0.96, max(0.32, Double(finalElo - 760) / 860.0))
        let isReasoningPost = (postStrategy == .reasoningGRPO || postStrategy == .hybridReasoningSafety)
        let reasoningBoost = (job.architecture == .reasoningRL || isReasoningPost || state.focus == .reasoningMath) ? 0.11 : 0.0
        let codeBoost = (state.focus == .codingAgent || job.dataStrategy == .curatedCode ? 0.08 : 0.0)
            + job.dataMix.sweBoost
            + (sftStrategy == .agenticTrajectorySFT ? 0.065 : 0.0)
        let harnessCodeBoost = Double(state.harnessLevel) * 0.032
        let guiBoost = job.multimodalModules.contains(.computerUseGUI) ? 0.06 : 0.0

        let mmluPro = min(96.5, max(24.0, baseRatio * 88.0 + Double.random(in: -2.0...2.5)))
        let sweBench = min(96.0, max(8.0, (baseRatio + codeBoost + harnessCodeBoost + guiBoost) * 76.0 + Double.random(in: -2.5...3.0)))
        let mathScore = min(98.5, max(15.0, (baseRatio + reasoningBoost + job.dataMix.mathBoost) * 90.0 + Double.random(in: -2.0...3.0)))
        let gpqa = min(94.0, max(18.0, (baseRatio + reasoningBoost * 0.7 + job.dataMix.gpqaBoost) * 84.0 + Double.random(in: -2.0...2.5)))
        let strawberryPassed = postStrategy != .skipBase && (finalElo >= 1220 || isReasoningPost)

        var speed = job.scale.baseTokPerSec + job.architecture.speedBonusTokSec
        speed += state.totalRDTPSBonus
        if state.acquiredStartupIds.contains("acq_compiler_team") { speed += 65.0 }
        if state.hasCustomASIC { speed *= 1.32 }
        speed *= redStrategy.speedMultiplier

        let isLongCtxMid = (midStrategy == .longContextExt || midStrategy == .hybridAnnealAndCtx)
        let hasLongTech = state.unlockedTechs.contains(.ropeYaRN) || job.architecture == .mambaSSM || job.architecture == .hybridSSM
        let hasLongData = (job.dataMix == .longCtxMultilingual || job.tokenBudget == .ultraLongContext)
        let ctxWindow: String = {
            if hasLongTech {
                return (isLongCtxMid || hasLongData) ? "2M" : "1M"
            }
            if isLongCtxMid && hasLongData { return "1M" }
            if isLongCtxMid || hasLongData { return "256K" }
            return "128K"
        }()

        let vaulted = VaultedModel(
            id: UUID(),
            codename: job.name,
            domain: job.domain,
            multimodalModules: job.multimodalModules,
            architecture: job.architecture,
            scale: job.scale,
            eloScore: finalElo,
            benchmarks: ModelBenchmarks(mmluPro: mmluPro, sweBench: sweBench, mathScore: mathScore, gpqaDiamond: gpqa, strawberryPassed: strawberryPassed),
            postTrainingUsed: postStrategy,
            redTeamPassed: redTeamPassed,
            tokensPerSec: speed,
            contextWindow: ctxWindow,
            completedYear: state.year,
            completedMonth: state.month,
            dataMix: job.dataMix,
            distilledFrom: job.distilledFromModelName
        )

        state.totalModelsTrained += 1
        state.modelVault.insert(vaulted, at: 0)
        activeReleaseVaultModel = vaulted
        showReleaseSheet = true
        save()
    }

    func openReleaseForVaultedModel(_ model: VaultedModel) {
        activeReleaseVaultModel = model
        showReleaseSheet = true
    }

    func keepInVaultAndClose() {
        activeReleaseVaultModel = nil
        showReleaseSheet = false
        save()
        showToast("已存入内部模型冷库，可随时在【训练】页择机命名并发布！")
    }

    func discardVaultedModel(id: UUID) {
        state.modelVault.removeAll { $0.id == id }
        save()
        showToast("已归档清理该内部模型权重")
    }

    func releaseVaultedModelWithPressConference(
        vaulted: VaultedModel,
        publicName: String,
        license: ReleaseLicense,
        pricing: PricingTier,
        customApiPricePer1M: Double? = nil,
        conferenceScale: ConferenceScale,
        demoStyle: ConferenceDemoStyle
    ) {
        let confCost = conferenceScale.costUSD
        let actualScale: ConferenceScale = state.cash >= confCost ? conferenceScale : .blogPost
        state.cash -= actualScale.costUSD

        let trimmed = publicName.trimmingCharacters(in: .whitespacesAndNewlines)
        let officialName = trimmed.isEmpty ? vaulted.codename : trimmed
        let finalElo = vaulted.eloScore

        var demoOutcomeText = ""
        var demoRepDelta = 0.0
        var demoStarMult = 1.0
        var demoUserMult = 1.0

        switch demoStyle {
        case .liveCoding:
            let crashChance = vaulted.redTeamPassed ? 0.12 : 0.28
            if Double.random(in: 0...1) < crashChance {
                demoOutcomeText = "现场 Live Coding 翻车出现幻觉，全网截图玩梗！"
                demoRepDelta = -6.0
                demoUserMult = 0.78
                postSocial(platform: .x, handle: "@live_demo_fails", content: "笑死，\(state.companyName) 发布会现场 Live Coding 翻车了，\(officialName) 直接卡死在报错循环 😅", likes: Int.random(in: 4000...16000), tag: "#发布会翻车")
            } else {
                demoOutcomeText = "现场实时盲测一次跑通复杂架构，全场起立鼓掌，刷爆 X 和 Hacker News！"
                demoRepDelta = 9.0
                demoUserMult = 1.32
                postSocial(platform: .x, handle: "@dev_live_watch", content: "刚刚在 \(state.companyName) 发布会看到 \(officialName)（内部代号 \(vaulted.codename)）盲测过题，SWE-bench \(String(format: "%.1f%%", vaulted.benchmarks.sweBench))，太离谱了！", likes: Int.random(in: 4500...19000), tag: "#全球发布会")
            }
        case .benchmarkRoast:
            demoOutcomeText = "大屏跑分图表正面硬刚头部巨头，引爆全网争议流量！"
            demoRepDelta = 3.0
            demoUserMult = 1.36
            for idx in state.competitors.indices where state.competitors[idx].isActive {
                state.competitors[idx].arenaElo += 10
            }
        case .openSourceBomb:
            demoOutcomeText = "当场开源权重与评测脚本，GitHub 服务器一度被挤爆！"
            demoRepDelta = 7.0
            demoStarMult = 2.0
        }

        // Fulfill DevDay Teaser Promise if active!
        var teaserFulfilledBonus = 1.0
        if state.teaserDeadlineMonths > 0 {
            state.teaserDeadlineMonths = 0
            teaserFulfilledBonus = 1.25
            state.reputation = min(100, state.reputation + 10)
            postSocial(
                platform: .x,
                handle: "@silicon_media",
                content: "真交货了！\(state.companyName) 如期交付 DevDay 预告的新旗舰 \(officialName)，全网直接狂欢：We are so back! 🚀🔥",
                likes: Int.random(in: 9000...36000),
                tag: "#超预期兑现"
            )
            demoOutcomeText += " DevDay 预告承诺如期兑现，声望再涨 +10！"
        }

        let pitcherMult = state.talents.contains(.visionaryPitcher) ? 1.25 : 1.0
        let prMult = 1.0 + state.nextLaunchHypeBonus
        state.nextLaunchHypeBonus = 0.0
        let totalHype = actualScale.hypeMultiplier * pitcherMult * prMult * teaserFulfilledBonus

        let osTalentMult = state.talents.contains(.openSourceEvangelist) ? 1.40 : 1.0
        let osBgMult = state.background == .openSourceLegend ? 1.35 : 1.0

        var initialStars = 0
        var initialUsers = 2.6 * totalHype * demoUserMult
        if license == .openSourceApache {
            initialStars = Int(Double(max(600, (finalElo - 780) * 28)) * totalHype * demoStarMult * state.legendStarMultiplier * osTalentMult * osBgMult)
            state.reputation = min(100, state.reputation + 9 + demoRepDelta)
        } else if license == .openWeights {
            initialStars = Int(Double(max(300, (finalElo - 780) * 14)) * totalHype * demoStarMult * osTalentMult)
            state.reputation = min(100, state.reputation + 6 + demoRepDelta)
        } else {
            initialUsers *= 1.45
            state.reputation = min(100, state.reputation + 5 + demoRepDelta)
        }

        state.githubStars += initialStars
        if vaulted.domain == .ai4Science {
            state.regulatoryPressure = max(0, state.regulatoryPressure - 10)
            state.reputation = min(100, state.reputation + 6)
        }

        let released = ReleasedModel(
            id: UUID(),
            name: officialName,
            domain: vaulted.domain,
            multimodalModules: vaulted.multimodalModules,
            architecture: vaulted.architecture,
            scale: vaulted.scale,
            license: license,
            pricing: pricing,
            customApiPricePer1M: license == .closedAPI ? (customApiPricePer1M ?? pricing.blendedPricePer1M) : nil,
            eloScore: finalElo,
            benchmarks: vaulted.benchmarks,
            releaseYear: state.year,
            releaseMonth: state.month,
            githubStars: initialStars,
            monthlyRevenue: 0,
            activeUsersK: initialUsers,
            postTrainingUsed: vaulted.postTrainingUsed,
            redTeamPassed: vaulted.redTeamPassed,
            tokensPerSec: vaulted.tokensPerSec,
            contextWindow: vaulted.contextWindow
        )

        state.releasedModels.insert(released, at: 0)
        state.modelVault.removeAll { $0.id == vaulted.id }
        if state.bestPlayerElo > state.peakElo { state.peakElo = state.bestPlayerElo }
        checkAndRefreshAABenchmarks()
        activeReleaseVaultModel = nil
        showReleaseSheet = false

        let topCompetitorElo = state.competitors.filter { $0.isActive }.map { $0.arenaElo }.max() ?? 900
        let practicalElo = finalElo + state.harnessEloBonus
        if practicalElo > topCompetitorElo {
            state.reputation = min(100, state.reputation + 10)
            state.vcHypeIndex = min(3.20, state.vcHypeIndex + 0.12)
            addUniqueNews(
                key: "release_sota_\(released.id.uuidString)",
                tag: "登顶榜首",
                headline: "\(state.companyName) 正式命名发布 \(officialName)（原代号 \(vaulted.codename)）登顶全球 #1！",
                detail: "赛道：\(vaulted.domain.shortBadge) · 实战 Elo \(practicalElo) · \(Int(vaulted.tokensPerSec)) tok/s。\(demoOutcomeText)",
                isBreaking: true
            )
            postSocial(
                platform: .x,
                handle: "@ArtificialAnlys",
                content: "👑 震撼刷屏！\(state.companyName) 刚刚发布 \(officialName)（\(Int(vaulted.tokensPerSec)) tok/s，\(vaulted.contextWindow) 上下文），直接登顶 AA 全球智力榜 #1！🔥",
                likes: Int.random(in: 18000...58000),
                tag: "#登顶AA第一",
                replies: [
                    "@ai_dev_live: 刚跑完横向对比，SWE-bench \(String(format: "%.1f%%", vaulted.benchmarks.sweBench))，实打实的代差！",
                    "@vc_alert: 这波发布直接改写全球 AI 格局，竞品全员通宵加急了 🚀",
                    "@indie_builder: API 已切过去，速度跟智商双双拉满！"
                ],
                sentiment: "爆火"
            )
            wasPlayerAAKingLastTick = true
        } else {
            addUniqueNews(
                key: "release_\(released.id.uuidString)",
                tag: "全球发布会",
                headline: "\(state.companyName) 召开发布会推出 \(officialName)（原代号 \(vaulted.codename)）",
                detail: "赛道：\(vaulted.domain.shortBadge) · 实战 Elo \(practicalElo) · \(Int(vaulted.tokensPerSec)) tok/s。\(demoOutcomeText)",
                isBreaking: actualScale != .blogPost
            )
            wasPlayerAAKingLastTick = computeIsPlayerAAKing()
        }

        // Viral community reactions across Bilibili / Discord / Xiaohongshu upon every new launch!
        let licenseBlurbs = license == .closedAPI
            ? "商业 API 定价 \(String(format: "$%.2f", released.effectiveApiPricePer1M))/1M"
            : "直接放出开源权重，社区狂欢"
        postSocial(
            platform: .bilibili,
            handle: "大模型实测社",
            content: "【首发横评】\(state.companyName) 新模型 \(officialName) 上手实测！\(Int(vaulted.tokensPerSec)) tok/s 输出飞快，\(licenseBlurbs)，到底值不值得主力切过去？",
            likes: Int.random(in: 5200...24000),
            tag: "#新品实测",
            replies: [
                "弹幕第一排: 三连支持！实测写代码和长文本确实稳，速度很顶！",
                "本地党路过: 刚在 AA 横向表跟其他 20 家拉了 PK，性价比非常能打 👍"
            ],
            sentiment: "爆火"
        )
        postSocial(
            platform: license == .closedAPI ? .xiaohongshu : .discord,
            handle: license == .closedAPI ? "AI效率研究所" : "open-weights-lab",
            content: license == .closedAPI
                ? "姐妹们冲！\(state.companyName) 新出的 \(officialName) 刚刚上线，上下文给到 \(vaulted.contextWindow)，实测写方案和代码效率直接起飞 ✨"
                : "#releases \(state.companyName) just dropped \(officialName) (\(vaulted.scale.rawValue), \(vaulted.contextWindow))! \(license.shortLabel) — vLLM & llama.cpp PRs already spinning up 🔥",
            likes: Int.random(in: 3400...16500),
            tag: license == .closedAPI ? "#新品首发" : "#开源狂欢",
            sentiment: "热议"
        )

        // Companies immediately take notice of strong new releases and send B2B inquiries!
        maybeSpawnB2BClientInquiry(forceOnNewRelease: true)
        checkMilestones()
        save()
    }

    // MARK: - PR Campaigns, Standalone Press Conferences & Media Interviews
    func prCampaignCost(for campaign: PRCampaignType) -> Double {
        campaign.costUSD * (state.talents.contains(.viralMarketer) ? 0.70 : 1.0)
    }

    func pressConferenceCost(for topic: PressConferenceTopic) -> Double {
        topic.costUSD * (state.talents.contains(.viralMarketer) ? 0.70 : 1.0)
    }

    func runPRCampaign(_ campaign: PRCampaignType) {
        guard state.prCooldownMonths == 0 else {
            showToast("宣发公关冷却中，还需 \(state.prCooldownMonths) 个月")
            return
        }
        let prCost = prCampaignCost(for: campaign)
        guard state.cash >= prCost else {
            showToast("现金不足，宣发造势需 \(Formatters.currency(prCost))")
            return
        }
        state.cash -= prCost
        state.prCooldownMonths = 2
        let viralMult = state.talents.contains(.viralMarketer) ? 1.40 : 1.0
        let prBoost = campaign.hypeBonus * viralMult
        state.nextLaunchHypeBonus = min(2.2, state.nextLaunchHypeBonus + prBoost)

        switch campaign {
        case .arenaStealthTest:
            state.githubStars += Int(3_500 * viralMult)
            postSocial(platform: .reddit, handle: "u/arena_detective", content: "快看！LMSYS Arena 刚冒出一个神秘匿名模型，写代码强得离谱，全网都在猜是不是 \(state.companyName) 的秘密新模型！🕵️‍♂️🔥", likes: Int.random(in: 5000...22000), tag: "#神秘盲测")
        case .mediaBriefing:
            state.reputation = min(100, state.reputation + 5)
            state.vcHypeIndex = min(3.20, state.vcHypeIndex + 0.08 * viralMult)
            addUniqueNews(key: "pr_brief_\(state.totalMonthsPlayed)", tag: "宣发预热", headline: "\(state.companyName) 召开媒体吹风会，暗示下一代旗舰即将登场", detail: "下一次模型发布会热度额外 +\(Int(prBoost * 100))%，投资圈关注度飙升。", isBreaking: false)
        case .counterLaunchBlitz:
            state.reputation = min(100, state.reputation + 7)
            for idx in state.competitors.indices where state.competitors[idx].isActive {
                state.competitors[idx].reputation = max(15, state.competitors[idx].reputation - 3)
            }
            addUniqueNews(key: "pr_blitz_\(state.totalMonthsPlayed)", tag: "狙击宣发", headline: "\(state.companyName) 发动全网声量攻势，强势抢占巨头发布日头条！", detail: "下一次模型发布会热度暴涨 +\(Int(prBoost * 100))%，直接分流竞品关注度。", isBreaking: true)
        }
        save()
        showToast("宣发造势成功！下次发布热度加成达 +\(Int(state.nextLaunchHypeBonus * 100))%")
    }

    func hostStandalonePressConference(_ topic: PressConferenceTopic) {
        guard state.prCooldownMonths == 0 else {
            showToast("公关活动冷却中，还需 \(state.prCooldownMonths) 个月")
            return
        }
        if topic == .vaultTeaser && state.modelVault.isEmpty {
            showToast("内部模型冷库为空！请先训练并暂存至少 1 款模型再来展示 Demo")
            return
        }
        let cost = pressConferenceCost(for: topic)
        guard state.cash >= cost else {
            showToast("现金不足，新闻发布会需 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        state.prCooldownMonths = 3
        let viralMult = state.talents.contains(.viralMarketer) ? 1.40 : 1.0

        switch topic {
        case .vaultTeaser:
            let topVault = state.modelVault.max(by: { $0.eloScore < $1.eloScore })
            let boost = 0.45 * viralMult
            state.nextLaunchHypeBonus = min(2.2, state.nextLaunchHypeBonus + boost)
            state.vcHypeIndex = min(3.20, state.vcHypeIndex + 0.09)
            state.reputation = min(100, state.reputation + 5)
            addUniqueNews(key: "pc_teaser_\(state.totalMonthsPlayed)", tag: "新闻发布会", headline: "\(state.companyName) 召开发布会放出秘密项目 \(topVault?.codename ?? "Next") 震撼实机 Demo！", detail: "虽然尚未正式上市，但惊艳演示引爆全网期待，下一次正式发布热度 +\(Int(boost * 100))%！", isBreaking: true)
        case .infraFlex:
            state.reputation = min(100, state.reputation + 6)
            state.vcHypeIndex = min(3.20, state.vcHypeIndex + 0.10 * viralMult)
            applyStockShock(ticker: "NVDA", pctChange: 0.04)
            addUniqueNews(key: "pc_infra_\(state.totalMonthsPlayed)", tag: "新闻发布会", headline: "\(state.companyName) 召开算力与硬件战略发布会，晒出 \(String(format: "%.1f", state.powerCapacityMW)) MW 算力版图！", detail: "华尔街分析师集体上调评级，科技板块受提振。", isBreaking: true)
        case .safetyManifesto:
            state.regulatoryPressure = max(0, state.regulatoryPressure - 16)
            state.safetyAlignment = min(100, state.safetyAlignment + 8)
            state.reputation = min(100, state.reputation + 5)
            addUniqueNews(key: "pc_safety_\(state.totalMonthsPlayed)", tag: "新闻发布会", headline: "\(state.companyName) 召开 AI 安全治理发布会，公开红队评测框架", detail: "政府监管压力大幅下降 (-16)，企业客户信任度显著增强。", isBreaking: false)
        }
        checkMilestones()
        save()
        showToast("新闻发布会圆满成功！")
    }

    func conductInterview(outlet: InterviewOutlet, stance: InterviewStance) {
        guard state.interviewCooldownMonths == 0 else {
            showToast("媒体专访冷却中，还需 \(state.interviewCooldownMonths) 个月")
            return
        }
        state.interviewCooldownMonths = 3
        let viralMult = state.talents.contains(.viralMarketer) ? 1.40 : 1.0

        switch stance {
        case .visionaryHype:
            state.vcHypeIndex = min(3.20, state.vcHypeIndex + 0.12 * viralMult)
            state.regulatoryPressure = min(100, state.regulatoryPressure + 5)
            state.reputation = min(100, state.reputation + 4)
            applyStockShock(ticker: "NVDA", pctChange: 0.03)
            postSocial(platform: .x, handle: "@tech_podcasts", content: "\(state.founderName) 在 \(outlet.rawValue) 放话“通用 AGI 就在眼前，算力就是新石油”，金句已经刷屏硅谷投资圈！🎙️", likes: Int.random(in: 4200...18000), tag: "#重磅专访")
        case .humbleEngineering:
            state.reputation = min(100, state.reputation + 6)
            state.githubStars += Int(3_500 * viralMult)
            state.teamMorale = min(100, state.teamMorale + 5)
            postSocial(platform: .hackerNews, handle: "pragmatic_eng", content: "刚看完 \(state.founderName) 在 \(outlet.rawValue) 的访谈，不画大饼全讲工程细节，这才是值得尊敬的 AI 实验室。", likes: Int.random(in: 2400...9500), tag: "#深度对话")
        case .aggressiveRival:
            state.githubStars += Int(6_500 * viralMult)
            state.nextLaunchHypeBonus = min(2.2, state.nextLaunchHypeBonus + 0.25 * viralMult)
            state.reputation = min(100, state.reputation + 3)
            postSocial(platform: .cnCommunity, handle: "脉脉 · 吃瓜群众", content: "火药味拉满！\(state.founderName) 在 \(outlet.rawValue) 直接点名暗讽闭源巨头傲慢守旧，热搜第一预定 🍿🔥", likes: Int.random(in: 5500...25000), tag: "#行业交锋")
        }

        addUniqueNews(
            key: "interview_\(state.totalMonthsPlayed)",
            tag: "深度专访",
            headline: "\(state.founderName) 做客【\(outlet.rawValue)】引爆行业热议",
            detail: "面对尖锐提问，创始人表态：\(stance.rawValue)",
            isBreaking: false
        )
        checkMilestones()
        save()
        showToast("专访播出引发热议！")
    }


    // MARK: - Artificial Analysis (AA) Dynamic Benchmark Refresh (Anti-Saturation)
    func checkAndRefreshAABenchmarks() {
        var compMax = 900
        for c in state.competitors where c.isActive {
            if c.arenaElo > compMax { compMax = c.arenaElo }
            for spec in c.aaLineup(year: state.year, month: state.month) {
                let modelElo = c.arenaElo + spec.eloOffset
                if modelElo > compMax { compMax = modelElo }
            }
        }
        let topElo = max(compMax, state.bestPlayerElo)
        var upgraded = false

        while ((Double(topElo) - state.aaBenchmarkBaseElo) / 9.2) >= 93.0 {
            state.aaBenchmarkVersion += 1
            state.aaBenchmarkBaseElo += 185.0
            upgraded = true
        }

        if upgraded {
            addUniqueNews(
                key: "aa_refresh_v\(state.aaBenchmarkVersion)",
                tag: "AA 换题",
                headline: "Artificial Analysis 宣布旧题库饱和，正式启用【\(state.aaBenchmarkSuiteName)】！",
                detail: "由于头部大模型在旧基准上集体突破 93 分天花板，AA 榜单紧急上线全新超高难题库，全球模型排名与智力指数已重新标定洗牌！",
                isBreaking: true
            )
            postSocial(
                platform: .x,
                handle: "@ArtificialAnlys",
                content: "🚨 榜单公告：旧题库已经彻底被刷爆！我们正式上线全新高难基准 \(state.aaBenchmarkSuiteName)，所有模型得分已重新标定，真正拉开代差的时候到了！📊🔥",
                likes: Int.random(in: 6500...28000),
                tag: "#AA换题",
                sentiment: "爆火"
            )
        }
    }

    // MARK: - IPO & Public Company Capital Market Engine
    var canGoIPO: Bool {
        !state.isPublicCompany && state.valuation >= 500_000_000 && state.reputation >= 55 && state.founderEquity >= 0.16
    }

    func executeIPO(exchange: StockExchange, ticker: String, offerEquityPct: Double) {
        guard !state.isPublicCompany else {
            showToast("公司已完成上市！")
            return
        }
        guard state.valuation >= 500_000_000 else {
            showToast("估值未达标！IPO 上市需公司估值 ≥ $500M")
            return
        }
        guard state.reputation >= 55 else {
            showToast("声望不足！IPO 上市需行业声望 ≥ 55")
            return
        }
        guard state.founderEquity > offerEquityPct + 0.05 else {
            showToast("创始人持股不足，无法发行该比例新股")
            return
        }

        let cleanTicker = ticker.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let finalTicker = cleanTicker.isEmpty ? String(state.companyName.prefix(4)).uppercased() : String(cleanTicker.prefix(5))
        let sharkBonus = state.talents.contains(.wallStreetShark) ? 1.22 : 1.0
        let ipoValuation = state.valuation * exchange.valuationMultiplier * sharkBonus
        let proceeds = ipoValuation * offerEquityPct

        state.cash += proceeds
        state.founderEquity = max(0.05, state.founderEquity - offerEquityPct)
        state.fundingStage = .ipo
        state.isPublicCompany = true
        state.ipoTicker = finalTicker
        state.ipoExchange = exchange
        state.valuation = ipoValuation * 1.18
        if state.valuation > state.peakValuation { state.peakValuation = state.valuation }
        state.companySharePrice = max(12.0, (state.valuation / 100_000_000.0) * 1.15)
        state.companyLastShareChangePct = Double.random(in: 18.0...42.0)
        state.reputation = min(100, state.reputation + 12)
        if exchange == .hkex {
            state.regulatoryPressure = max(0, state.regulatoryPressure - 8)
        }

        addUniqueNews(
            key: "ipo_bell_\(finalTicker)",
            tag: "敲钟上市",
            headline: "历史时刻！\(state.companyName) 正式在 \(exchange.rawValue) 挂牌上市（股票代码：\(finalTicker)）！",
            detail: "本次 IPO 募资 \(Formatters.currency(proceeds))，首日开盘暴涨 +\(String(format: "%.1f%%", state.companyLastShareChangePct))，市值跃升至 \(Formatters.currency(state.valuation))！",
            isBreaking: true
        )
        postSocial(
            platform: .x,
            handle: "@wallstreet_ai",
            content: "🔔 $\(finalTicker) 刚刚在 \(exchange.shortCode) 敲钟上市！\(state.companyName) 首日狂飙 +\(String(format: "%.1f%%", state.companyLastShareChangePct))，AI 资本狂潮再创纪录！📈🚀",
            likes: Int.random(in: 12000...48000),
            tag: "#IPO上市"
        )
        checkMilestones()
        save()
        showToast("恭喜敲钟上市！募资 \(Formatters.currency(proceeds))")
    }

    func followOnOffering() {
        guard state.isPublicCompany else { return }
        guard state.ipoActionCooldownMonths == 0 else {
            showToast("资本运作冷却中，还需 \(state.ipoActionCooldownMonths) 个月")
            return
        }
        guard state.founderEquity >= 0.10 else {
            showToast("创始人持股已低于 10%，董事会否决继续增发稀释")
            return
        }
        let sharkBonus = state.talents.contains(.wallStreetShark) ? 1.15 : 1.0
        let raise = state.valuation * 0.05 * sharkBonus
        state.cash += raise
        state.founderEquity = max(0.05, state.founderEquity - 0.05)
        state.companySharePrice = max(2.0, state.companySharePrice * 0.93)
        state.companyLastShareChangePct = -7.0
        state.ipoActionCooldownMonths = 4
        addUniqueNews(
            key: "spo_\(state.totalMonthsPlayed)",
            tag: "二级增发",
            headline: "\(state.companyName) (\(state.ipoTicker)) 完成 5% 二级市场增发募资 \(Formatters.currency(raise))",
            detail: "巨额弹药已到账用于算力与研发扩张，短线股价承压小幅回调 -7.0%。",
            isBreaking: false
        )
        save()
        showToast("增发成功，到账 \(Formatters.currency(raise))")
    }

    func executeStockBuyback(amountUSD: Double) {
        guard state.isPublicCompany else { return }
        guard state.ipoActionCooldownMonths == 0 else {
            showToast("资本运作冷却中，还需 \(state.ipoActionCooldownMonths) 个月")
            return
        }
        guard state.cash >= amountUSD else {
            showToast("现金不足，回购需 \(Formatters.currency(amountUSD))")
            return
        }
        state.cash -= amountUSD
        let boostPct = min(0.18, max(0.06, (amountUSD / max(100_000_000, state.valuation)) * 1.4))
        state.companySharePrice *= (1.0 + boostPct)
        state.companyLastShareChangePct = boostPct * 100.0
        state.valuation *= (1.0 + boostPct * 0.75)
        if state.valuation > state.peakValuation { state.peakValuation = state.valuation }
        state.founderEquity = min(0.95, state.founderEquity + min(0.04, amountUSD / max(100_000_000, state.valuation)))
        state.reputation = min(100, state.reputation + 3)
        state.ipoActionCooldownMonths = 3
        addUniqueNews(
            key: "buyback_\(state.totalMonthsPlayed)",
            tag: "股票回购",
            headline: "\(state.companyName) 宣布斥资 \(Formatters.currency(amountUSD)) 回购注销自家股票！",
            detail: "华尔街强烈看多，\(state.ipoTicker) 股价大涨 +\(String(format: "%.1f%%", state.companyLastShareChangePct))，创始人持股比例回升。",
            isBreaking: false
        )
        save()
        showToast("回购完成！股价大涨 +\(String(format: "%.1f%%", state.companyLastShareChangePct))")
    }

    private func updatePublicCompanyStock() {
        guard state.isPublicCompany else { return }
        let targetPrice = max(5.0, state.valuation / 100_000_000.0)
        let prev = max(1.0, state.companySharePrice)
        let drift = (targetPrice - prev) / prev * 0.25
        let vol = state.ipoExchange == .nasdaq ? 0.08 : 0.045
        var change = drift + Double.random(in: -vol...vol)
        if state.talents.contains(.wallStreetShark) { change += 0.015 }

        if state.totalMonthsPlayed % 3 == 0 {
            let beat = state.lastMonthlyRevenue > state.estimatedMonthlyBurn * 0.85
            if beat {
                change += 0.09
                addUniqueNews(
                    key: "earnings_beat_\(state.year)_\(state.month)",
                    tag: "季度财报",
                    headline: "\(state.companyName) (\(state.ipoTicker)) 季度财报超预期，盘后股价飙升！",
                    detail: "强劲的 API 与产品月流水点燃华尔街信心，机构纷纷上调目标价。",
                    isBreaking: false
                )
            } else {
                change -= 0.05
            }
        }

        change = min(0.28, max(-0.22, change))
        state.companySharePrice = max(2.0, prev * (1.0 + change))
        state.companyLastShareChangePct = change * 100.0
    }

    // MARK: - Official Company Social Media Posting (Player Can Post & Spark Replies!)
    func publishOfficialSocialPost(platform: SocialPlatform, content: String, tag: String, styleIndex: Int) {
        guard state.socialPostCooldownDays == 0 else {
            showToast("官号发帖冷却中，还需 \(state.socialPostCooldownDays) 天")
            return
        }
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            showToast("请输入要发布的宣传或回应文案")
            return
        }

        state.socialPostCooldownDays = 15
        let viralMult = state.talents.contains(.viralMarketer) ? 1.4 : 1.0
        let baseLikes = Int(Double(Int.random(in: 2400...14500)) * viralMult)
        let compactBrand = state.companyName.replacingOccurrences(of: " ", with: "")
        let handle: String = {
            switch platform {
            case .x: return "@\(compactBrand)_AI"
            case .reddit: return "u/\(compactBrand)_Official"
            case .hackerNews: return "\(compactBrand)_team"
            case .github: return "\(compactBrand) [Maintainer]"
            case .cnCommunity: return "\(state.companyName) 官方"
            case .bilibili: return "\(state.companyName) 官方UP"
            case .xiaohongshu: return "\(state.companyName) 官方号"
            case .discord: return "\(state.companyName) [MOD]"
            }
        }()
        postSocial(platform: platform, handle: handle, content: trimmed, likes: baseLikes, tag: tag, sentiment: "爆火")

        switch styleIndex {
        case 0: // 神秘预告
            state.nextLaunchHypeBonus = min(2.2, state.nextLaunchHypeBonus + 0.14 * viralMult)
            postSocial(platform: platform, handle: "@ai_detective", content: "又开始打哑谜了！\(state.companyName) 这条动态绝对是在暗示冷库里的下一代模型，坐等发布会！🍓🔥", likes: Int.random(in: 1100...6500), tag: "#网友热评")
        case 1: // 晒跑分
            state.reputation = min(100, state.reputation + 2.5)
            state.githubStars += Int(1_200 * viralMult)
            postSocial(platform: platform, handle: "u/benchmark_nerd", content: "刚看到 \(state.companyName) 官方晒的实测数据，只要不是刷榜，这代差确实有点吓人！", likes: Int.random(in: 900...5200), tag: "#网友热评")
        case 2: // 开源干货
            state.githubStars += Int(2_800 * viralMult)
            state.reputation = min(100, state.reputation + 3.0)
            postSocial(platform: .github, handle: "oss_contributor", content: "Respect！\(state.companyName) 官号直接把工程细节和踩坑笔记发出来了，已一键三连 Star！", likes: Int.random(in: 1200...5800), tag: "#开源口碑")
        default: // 自由发言 / 硬刚回应
            state.reputation = min(100, state.reputation + 2.0)
            state.nextLaunchHypeBonus = min(2.2, state.nextLaunchHypeBonus + 0.10 * viralMult)
            postSocial(platform: platform, handle: "@silicon_gossip", content: "\(state.companyName) 官方亲自下场发声了！转发区已经彻底吵翻，流量直接拉满 🍿", likes: Int.random(in: 1500...8200), tag: "#吃瓜热议")
        }

        checkMilestones()
        save()
        showToast("官号动态已全网发布，引发网友热议！")
    }

    // MARK: - 20 Milestones & Career Rating Engine
    func checkMilestones() {
        let unlocked = Set(state.unlockedMilestones.map { $0.milestone })
        let topCompElo = state.competitors.filter { $0.isActive }.map { $0.arenaElo }.max() ?? 900

        let checks: [(GameMilestone, Bool)] = [
            (.firstModel, !state.releasedModels.isEmpty),
            (.firstB2BDeal, state.totalB2BDealsSigned >= 1),
            (.techGiantPartner, state.activeClientContracts.count >= 3),
            (.millionSubClub, state.subscription.lastMonthlySubRevenue >= 2_000_000),
            (.fiveNinesSLA, !state.activeClientContracts.isEmpty && state.liveSLAStatus.uptimePct >= 99.90),
            (.firstAcquisition, !state.acquiredStartupIds.isEmpty || !state.acquiredCompetitorIds.isEmpty),
            (.rivalSwallower, !state.acquiredCompetitorIds.isEmpty),
            (.ethicsSurvivor, state.resolvedInvestigationsCount >= 2),
            (.esopGenerous, state.totalESOPExpansions >= 1 || state.totalReferralsHired >= 2),
            (.openSource100k, state.githubStars >= 100_000),
            (.arenaKing, state.bestPlayerElo > 0 && state.bestPlayerElo > topCompElo),
            (.unicorn1B, state.valuation >= 1_000_000_000),
            (.decacorn10B, state.valuation >= 10_000_000_000),
            (.ipoBell, state.isPublicCompany),
            (.customASIC, state.hasCustomASIC),
            (.stargateGW, state.builtDataCenters.contains(.stargateGigawatt)),
            (.dreamTeam3, state.hiredLegends.count >= 3),
            (.speedDemon300, state.releasedModels.contains { $0.tokensPerSec >= 300 }),
            (.multimodalEmpire, state.unlockedMultimodal.count >= 4),
            (.millionMRR, state.lastMonthlyRevenue >= 1_000_000),
            (.scienceBreakthrough, state.releasedModels.contains { $0.domain == .ai4Science }),
            (.surviveChipBan, state.chipBanActive && state.hq.affectedByUSChipBan && state.bestPlayerElo >= 1300),
            (.safetyExemplar, state.bestPlayerElo >= 1250 && state.safetyAlignment >= 85),
            (.agiSingularity, state.achievedAGI)
        ]

        var newlyUnlocked: [GameMilestone] = []
        for (m, cond) in checks where cond && !unlocked.contains(m) {
            state.unlockedMilestones.append(UnlockedMilestone(milestone: m, year: state.year, month: state.month))
            state.reputation = min(100, state.reputation + m.reputationReward)
            newlyUnlocked.append(m)
        }

        if let first = newlyUnlocked.first {
            let suffix = newlyUnlocked.count > 1 ? " 等 \(newlyUnlocked.count) 项里程碑" : ""
            showToast("🏆 解锁成就：\(first.title)\(suffix)（声望 +\(Int(first.reputationReward))）")
        }
    }

    func calculateFounderRank() -> FounderRank {
        var score = 0
        if state.achievedAGI { score += 40 }
        if state.peakValuation >= 50_000_000_000 { score += 25 }
        else if state.peakValuation >= 10_000_000_000 { score += 18 }
        else if state.peakValuation >= 1_000_000_000 { score += 12 }
        else if state.peakValuation >= 100_000_000 { score += 6 }

        if state.peakElo >= 1550 { score += 20 }
        else if state.peakElo >= 1350 { score += 14 }
        else if state.peakElo >= 1150 { score += 8 }

        score += min(25, state.unlockedMilestones.count * 2)
        if state.isPublicCompany { score += 8 }
        if state.hasCustomASIC { score += 8 }
        if state.totalB2BDealsSigned >= 3 { score += 6 }
        if !state.acquiredCompetitorIds.isEmpty { score += 8 }

        if score >= 95 { return .sPlus }
        if score >= 70 { return .s }
        if score >= 45 { return .a }
        if score >= 22 { return .b }
        return .c
    }

    // MARK: - Real-World Consumer Subscription Pricing (Free / Plus $8-$40 / Pro $60-$300)
    func setFreeTierEnabled(_ enabled: Bool) {
        guard state.subscription.freeTierEnabled != enabled else { return }
        state.subscription.freeTierEnabled = enabled
        if enabled {
            state.reputation = min(100, state.reputation + 2.0)
            postSocial(
                platform: .x,
                handle: "@ai_free_hunter",
                content: "良心！\(state.companyName) 宣布开放免费体验层，学生党和独立开发者直接涌入，服务器顶住啊！🔥",
                likes: Int.random(in: 2400...11000),
                tag: "#免费体验"
            )
            showToast("已开启免费体验层（病毒获客大增，但会消耗推理成本）")
        } else {
            state.reputation = max(0, state.reputation - 2.5)
            postSocial(
                platform: .reddit,
                handle: "u/paywall_rage",
                content: "不是吧 \(state.companyName)？连免费额度都关了，逼着所有用户交 $\(state.subscription.plusMonthlyPriceUSD)/月 才能体验？😤",
                likes: Int.random(in: 1900...9200),
                tag: "#取消免费层"
            )
            showToast("已关闭免费体验层（大幅节省推理开销，但减缓自然增长）")
        }
        save()
    }

    func setPlusSubscriptionPrice(_ priceUSD: Int) {
        let clamped = SubscriptionPricingConfig.plusPriceOptions.contains(priceUSD) ? priceUSD : 20
        let oldPrice = state.subscription.plusMonthlyPriceUSD
        guard oldPrice != clamped else { return }
        state.subscription.plusMonthlyPriceUSD = clamped

        if clamped < oldPrice {
            state.reputation = min(100, state.reputation + 2.0)
            postSocial(
                platform: .x,
                handle: "@tech_deals_ai",
                content: "突发！\(state.companyName) 将 Plus 会员月费从 $\(oldPrice) 下调至 $\(clamped)/月，评论区全在晒退订 ChatGPT Plus 截图！📉🔥",
                likes: Int.random(in: 3500...16500),
                tag: "#会员降价"
            )
            addUniqueNews(
                key: "plus_cut_\(state.totalMonthsPlayed)_\(clamped)",
                tag: "订阅价格战",
                headline: "\(state.companyName) 将 Plus 订阅费降至 $\(clamped)/月，引爆 C 端抢订潮！",
                detail: "激进定价正在快速扩大付费基数，闭源竞争对手的消费级会员续费率承压。",
                isBreaking: false
            )
        } else {
            if clamped >= 30 {
                state.reputation = max(0, state.reputation - 2.5)
                postSocial(
                    platform: .cnCommunity,
                    handle: "知乎 · 订阅用户",
                    content: "\(state.companyName) 把 Plus 涨到 $\(clamped)/月 了？如果不是全网断层第一，这波涨价怕是要劝退一大批轻度用户 💸",
                    likes: Int.random(in: 2200...11500),
                    tag: "#会员涨价"
                )
            } else {
                postSocial(
                    platform: .x,
                    handle: "@saas_pricing",
                    content: "\(state.companyName) 将 Plus 月费调整至 $\(clamped)/月，看齐主流旗舰订阅区间。",
                    likes: Int.random(in: 900...4200),
                    tag: "#订阅定价"
                )
            }
        }
        save()
        showToast("Plus 会员月费已调整为 $\(clamped)/月")
    }

    func setProSubscriptionPrice(_ priceUSD: Int) {
        let clamped = SubscriptionPricingConfig.proPriceOptions.contains(priceUSD) ? priceUSD : 200
        guard state.subscription.proMonthlyPriceUSD != clamped else { return }
        state.subscription.proMonthlyPriceUSD = clamped

        if clamped == 0 {
            state.subscription.paidProUsersK *= 0.25
            showToast("已下线 Pro 旗舰重度会员档")
        } else {
            let tagText = clamped >= 200 ? "#天价Pro" : "#重度会员"
            let reaction = clamped >= 200
                ? "\(state.companyName) 推出 $\(clamped)/月 的 Pro 无限思考链会员！普通人直呼太贵，华尔街投行和全职程序员已经刷公司卡冲了 💳"
                : "\(state.companyName) 推出 $\(clamped)/月 Pro 极客会员，比对手 $200/月 便宜一大截，开发者狂喜！"
            postSocial(
                platform: .x,
                handle: "@power_user_ai",
                content: reaction,
                likes: Int.random(in: 2800...14000),
                tag: tagText
            )
            showToast("Pro 重度会员已设为 $\(clamped)/月")
        }
        save()
    }

    private func simulateMonthlySubscriptions(topMarketElo: Int) -> Double {
        guard !state.releasedModels.isEmpty else {
            state.subscription.freeActiveUsersK = 0
            state.subscription.paidPlusUsersK = 0
            state.subscription.paidProUsersK = 0
            state.subscription.lastMonthlySubRevenue = 0
            state.subscription.lastMonthlySubInferenceCost = 0
            return 0
        }

        if state.apiSuspensionMonths > 0 {
            state.subscription.freeActiveUsersK *= 0.65
            state.subscription.paidPlusUsersK *= 0.72
            state.subscription.paidProUsersK *= 0.70
            state.subscription.lastMonthlySubRevenue = 0
            state.subscription.lastMonthlySubInferenceCost = 0
            return 0
        }

        let bestElo = state.bestPlayerElo
        let eloGap = topMarketElo - bestElo
        let qualityScore = max(0.12, min(1.65, 1.05 - Double(eloGap) / 140.0))
        let repFactor = 0.45 + (state.reputation / 100.0) * 1.15
        let productBoost: Double = (state.launchedProducts.contains(.consumerChatApp) ? 1.55 : 1.0)
            * (state.launchedProducts.contains(.codingAgentIDE) ? 1.25 : 1.0)
            * (state.launchedProducts.contains(.videoOmniStudio) ? 1.20 : 1.0)
            * (state.talents.contains(.productGod) ? 1.25 : 1.0)
            * (state.focus == .multimodalWorld ? 1.25 : 1.0)
            * (state.acquiredStartupIds.contains("acq_voice_lab") ? 1.25 : 1.0)
        let slaFactor: Double = {
            switch state.liveSLAStatus.level {
            case .operational: return 1.05
            case .degraded: return 0.85
            case .outage: return 0.58
            }
        }()
        let hype = max(0.7, min(2.0, state.vcHypeIndex))

        // 1. Free Tier MAU (K)
        if state.subscription.freeTierEnabled {
            let targetFreeK = 18.0 * qualityScore * repFactor * productBoost * hype * slaFactor
            state.subscription.freeActiveUsersK = max(0.5, state.subscription.freeActiveUsersK * 0.70 + targetFreeK * 0.30)
            if state.subscription.freeActiveUsersK > 25 {
                state.reputation = min(100, state.reputation + 0.35)
            }
        } else {
            state.subscription.freeActiveUsersK *= 0.35
            if state.subscription.freeActiveUsersK < 0.2 { state.subscription.freeActiveUsersK = 0 }
        }

        // 2. Plus Paid Subscribers (K) — strong real-world price elasticity around $20/mo!
        let plusPrice = Double(max(8, state.subscription.plusMonthlyPriceUSD))
        let plusElasticity = pow(20.0 / plusPrice, 1.55)
        let freeFunnelBonus = state.subscription.freeTierEnabled ? 1.32 : 0.82
        let targetPlusK = 6.5 * qualityScore * repFactor * productBoost * plusElasticity * freeFunnelBonus * slaFactor * hype
        state.subscription.paidPlusUsersK = max(0.1, state.subscription.paidPlusUsersK * 0.68 + targetPlusK * 0.32)

        // 3. Pro Power-User Subscribers (K) — whales pay for top Elo / Reasoning / Coding!
        let proPrice = Double(state.subscription.proMonthlyPriceUSD)
        if proPrice > 0 && bestElo >= 1020 {
            let proElasticity = pow(200.0 / proPrice, 1.30)
            let frontierBonus = bestElo >= topMarketElo - 25 ? 1.45 : 0.65
            let harnessBoost = 1.0 + Double(state.harnessLevel) * 0.14
            let targetProK = 0.55 * qualityScore * repFactor * productBoost * proElasticity * frontierBonus * harnessBoost * slaFactor
            state.subscription.paidProUsersK = max(0.02, state.subscription.paidProUsersK * 0.65 + targetProK * 0.35)
        } else {
            state.subscription.paidProUsersK = 0
        }

        // Revenue = (K * 1000) * monthly fee (scaled realistically for startup cashflow balance)
        let plusRev = state.subscription.paidPlusUsersK * 1000.0 * plusPrice * 0.88 // ~12% App Store/Stripe payment fee
        let proRev = state.subscription.paidProUsersK * 1000.0 * proPrice * 0.92
        let subRev = plusRev + proRev

        // Inference GPU cost of serving Free, Plus, and Pro users!
        let freeCost = state.subscription.freeActiveUsersK * 2_600.0
        let plusCost = state.subscription.paidPlusUsersK * 5_800.0
        let proCost = state.subscription.paidProUsersK * 48_000.0
        let totalSubCost = (freeCost + plusCost + proCost) * state.inferenceCostMultiplier * state.computeCostDiscountMultiplier

        state.subscription.lastMonthlySubRevenue = subRev
        state.subscription.lastMonthlySubInferenceCost = totalSubCost
        return subRev
    }

    // MARK: - Inbound B2B Model Licensing & Enterprise Client System
    private func progressB2BClientsAndInquiries() {
        // 1. Tick pending inquiry deadlines
        for idx in state.pendingClientInquiries.indices {
            state.pendingClientInquiries[idx].expiresInMonths -= 1
        }
        state.pendingClientInquiries.removeAll { $0.expiresInMonths <= 0 }

        // 2. Tick active contracts, evaluate SLA satisfaction, handle renewals or churn
        let sla = state.liveSLAStatus
        var remaining: [ActiveClientContract] = []
        for var contract in state.activeClientContracts {
            if state.apiSuspensionMonths > 0 {
                contract.satisfaction = max(0, contract.satisfaction - 28)
            } else if sla.level == .outage {
                contract.satisfaction = max(0, contract.satisfaction - 16)
            } else if sla.level == .degraded {
                contract.satisfaction = max(0, contract.satisfaction - 6)
            } else {
                contract.satisfaction = min(100, contract.satisfaction + 3.5)
            }

            contract.monthsRemaining -= 1

            // Severe SLA breach -> early cancellation!
            if contract.satisfaction < 35 {
                state.reputation = max(0, state.reputation - 5)
                addUniqueNews(
                    key: "b2b_churn_\(contract.clientId)_\(state.totalMonthsPlayed)",
                    tag: "客户解约",
                    headline: "SLA 违约风波：\(contract.companyName) 宣布提前终止与 \(state.companyName) 的模型合作！",
                    detail: "因线上频繁 429 限流/停服导致体验恶化，对方已将业务切回竞争对手，公司声望 -5。",
                    isBreaking: true
                )
                postSocial(
                    platform: .x,
                    handle: "@enterprise_saas_news",
                    content: "大新闻：听说 \(contract.companyName) 忍受不了 \(state.companyName) 的接口限流，连夜把生产流量切走了 😬",
                    likes: Int.random(in: 2400...11500),
                    tag: "#SLA翻车"
                )
                continue
            }

            // Contract natural expiry -> high satisfaction auto-renews with +15% expansion!
            if contract.monthsRemaining <= 0 {
                if contract.satisfaction >= 72 && state.bestPlayerElo >= 950 {
                    contract.monthlyFeeUSD = (contract.monthlyFeeUSD * 1.15).rounded()
                    contract.monthsRemaining = contract.totalMonths
                    contract.renewalCount += 1
                    state.reputation = min(100, state.reputation + 2.5)
                    addUniqueNews(
                        key: "b2b_renew_\(contract.clientId)_\(contract.renewalCount)",
                        tag: "大单续约",
                        headline: "\(contract.companyName) 对 \(contract.modelName) 高度满意，扩容续约 +15%！",
                        detail: "新月费升至 \(Formatters.currency(contract.monthlyFeeUSD))/月（第 \(contract.renewalCount) 次续签），印证极高 B 端留存率。",
                        isBreaking: false
                    )
                    remaining.append(contract)
                } else {
                    addUniqueNews(
                        key: "b2b_end_\(contract.clientId)_\(state.totalMonthsPlayed)",
                        tag: "合同到期",
                        headline: "\(contract.companyName) 的模型授权协议自然到期结束",
                        detail: "本次合作圆满结束，释放 \(Int(contract.computeLoadK))K 线上推理并发带宽。",
                        isBreaking: false
                    )
                }
            } else {
                remaining.append(contract)
            }
        }
        state.activeClientContracts = remaining

        // 3. Spawn fresh inbound B2B inquiries from real-world companies
        maybeSpawnB2BClientInquiry(forceOnNewRelease: false)
    }

    func maybeSpawnB2BClientInquiry(forceOnNewRelease: Bool) {
        guard !state.releasedModels.isEmpty else { return }
        guard state.pendingClientInquiries.count < 4 else { return }

        let chance = forceOnNewRelease ? 0.92 : min(0.72, 0.28 + state.reputation * 0.0045)
        guard Double.random(in: 0...1) < chance else { return }

        let activeClientIds = Set(state.activeClientContracts.map { $0.clientId })
        let pendingClientIds = Set(state.pendingClientInquiries.map { $0.clientId })
        let practicalBestElo = state.bestPlayerElo

        let eligible = B2BClientProfile.roster.filter { profile in
            !activeClientIds.contains(profile.id)
            && !pendingClientIds.contains(profile.id)
            && practicalBestElo >= profile.minElo
            && state.safetyAlignment >= profile.minSafety - 10
        }

        guard let picked = eligible.randomElement() else { return }

        // Match the player's best released model (preferring matching domain if available)
        let domainMatched = state.releasedModels.filter { picked.preferredDomains.contains($0.domain) }
        guard let targetModel = (domainMatched.max(by: { $0.eloScore < $1.eloScore }) ?? state.releasedModels.max(by: { $0.eloScore < $1.eloScore })) else {
            return
        }

        // Scale offer realistically by Elo strength, Harness level, and Reputation
        let eloBonusMult = 1.0 + max(0.0, Double(practicalBestElo - picked.minElo) / 360.0)
        let harnessMult = 1.0 + Double(state.harnessLevel) * 0.08
        let repMult = 0.85 + (state.reputation / 100.0) * 0.35
        let domainFitMult = picked.preferredDomains.contains(targetModel.domain) ? 1.15 : 0.95
        let totalMult = eloBonusMult * harnessMult * repMult * domainFitMult

        let inquiry = ModelClientInquiry(
            id: UUID(),
            clientId: picked.id,
            companyName: picked.companyName,
            industry: picked.industry,
            icon: picked.icon,
            useCaseTitle: picked.useCaseTitle,
            pitchText: picked.pitchBuilder(targetModel.name),
            requestedModelId: targetModel.id,
            requestedModelName: targetModel.name,
            upfrontFeeUSD: (picked.upfrontFeeUSD * totalMult).rounded(),
            monthlyFeeUSD: (picked.baseMonthlyFeeUSD * totalMult).rounded(),
            contractMonths: picked.contractMonths,
            computeLoadK: picked.computeLoadK,
            reputationBonus: picked.reputationBonus,
            regulatoryRelief: picked.regulatoryRelief,
            expiresInMonths: 3
        )

        state.pendingClientInquiries.insert(inquiry, at: 0)
        addUniqueNews(
            key: "b2b_inq_\(picked.id)_\(state.totalMonthsPlayed)",
            tag: "商业邀约",
            headline: "合作敲门：\(picked.companyName) 联系商务团队，希望接入 \(targetModel.name)！",
            detail: "初步报价：月费 \(Formatters.currency(inquiry.monthlyFeeUSD))/月（\(inquiry.contractMonths) 个月）+ 预付款 \(Formatters.currency(inquiry.upfrontFeeUSD))。前往【商业合作】审批或抬价谈判！",
            isBreaking: inquiry.monthlyFeeUSD >= 750_000
        )
    }

    func b2bCounterOfferChance(for inquiry: ModelClientInquiry) -> Double {
        let topComp = state.competitors.filter { $0.isActive }.map { $0.arenaElo }.max() ?? 900
        let eloEdge = Double(state.bestPlayerElo - topComp) / 140.0
        var chance = 0.42 + (state.reputation / 100.0) * 0.25 + eloEdge * 0.22
        if state.talents.contains(.visionaryPitcher) { chance += 0.14 }
        if state.talents.contains(.wallStreetShark) { chance += 0.12 }
        return min(0.90, max(0.18, chance))
    }

    func acceptClientInquiry(_ inquiry: ModelClientInquiry, counterOfferHigherPrice: Bool) {
        guard let idx = state.pendingClientInquiries.firstIndex(where: { $0.id == inquiry.id }) else { return }
        state.pendingClientInquiries.remove(at: idx)

        var finalMonthly = inquiry.monthlyFeeUSD
        var finalUpfront = inquiry.upfrontFeeUSD

        if counterOfferHigherPrice {
            let chance = b2bCounterOfferChance(for: inquiry)
            if Double.random(in: 0...1) < chance {
                finalMonthly = (inquiry.monthlyFeeUSD * 1.35).rounded()
                finalUpfront = (inquiry.upfrontFeeUSD * 1.25).rounded()
            } else {
                state.reputation = max(0, state.reputation - 1.5)
                postSocial(
                    platform: .x,
                    handle: "@saas_procurement",
                    content: "听说 \(inquiry.companyName) 原本想签 \(state.companyName) 的 \(inquiry.requestedModelName)，结果对方临时坐地起价 +35%，直接谈崩转头找竞争对手了 💸",
                    likes: Int.random(in: 1800...8800),
                    tag: "#商务谈崩"
                )
                save()
                showToast("抬价 +35% 遭到 \(inquiry.companyName) 拒绝，对方转身离开！")
                return
            }
        }

        let contract = ActiveClientContract(
            id: UUID(),
            clientId: inquiry.clientId,
            companyName: inquiry.companyName,
            industry: inquiry.industry,
            icon: inquiry.icon,
            useCaseTitle: inquiry.useCaseTitle,
            modelName: inquiry.requestedModelName,
            monthlyFeeUSD: finalMonthly,
            monthsRemaining: inquiry.contractMonths,
            totalMonths: inquiry.contractMonths,
            computeLoadK: inquiry.computeLoadK,
            satisfaction: 86,
            renewalCount: 0
        )

        state.activeClientContracts.insert(contract, at: 0)
        state.cash += finalUpfront
        state.totalB2BDealsSigned += 1
        state.reputation = min(100, state.reputation + inquiry.reputationBonus)
        if inquiry.regulatoryRelief > 0 {
            state.regulatoryPressure = max(0, state.regulatoryPressure - inquiry.regulatoryRelief)
        }

        let tagPrefix = counterOfferHigherPrice ? "溢价签下" : "重磅签约"
        addUniqueNews(
            key: "b2b_signed_\(inquiry.clientId)_\(state.totalMonthsPlayed)",
            tag: tagPrefix,
            headline: "\(inquiry.companyName) 官宣全面接入 \(state.companyName) 旗下 \(inquiry.requestedModelName)！",
            detail: "签约场景：\(inquiry.useCaseTitle)。首付款到账 \(Formatters.currency(finalUpfront))，月费 \(Formatters.currency(finalMonthly))/月（\(inquiry.contractMonths) 个月）。",
            isBreaking: true
        )
        postSocial(
            platform: .x,
            handle: "@techcrunch_breaking",
            content: "BREAKING: \(inquiry.companyName) 正式宣布将 \(state.companyName) 的 \(inquiry.requestedModelName) 接入其核心业务（\(inquiry.useCaseTitle)）！商业化落地再下一城 🚀",
            likes: Int.random(in: 4500...24000),
            tag: "#巨头合作"
        )
        postSocial(
            platform: .cnCommunity,
            handle: "脉脉 · 科技行业观察",
            content: "卧槽！\(inquiry.companyName) 真签了 \(state.companyName) 的模型授权？这波既有真金白银月费又有背书，估值又要起飞了 📈",
            likes: Int.random(in: 2800...14500),
            tag: "#B端大单"
        )

        checkMilestones()
        save()
        showToast("成功签约 \(inquiry.companyName)！预付款 +\(Formatters.currency(finalUpfront)) · 月费 +\(Formatters.currency(finalMonthly))")
    }

    func declineClientInquiry(_ inquiry: ModelClientInquiry) {
        state.pendingClientInquiries.removeAll { $0.id == inquiry.id }
        save()
        showToast("已婉拒 \(inquiry.companyName) 的模型合作邀约")
    }

    func terminateClientContract(id: UUID) {
        guard let idx = state.activeClientContracts.firstIndex(where: { $0.id == id }) else { return }
        let c = state.activeClientContracts.remove(at: idx)
        state.reputation = max(0, state.reputation - 3)
        save()
        showToast("已提前解约 \(c.companyName)（释放 \(Int(c.computeLoadK))K 推理负载，声望 -3）")
    }

    func triggerEmergencyScaleOut() {
        let cost = 180_000.0
        guard state.cash >= cost else {
            showToast("现金不足，紧急多云弹性扩容需 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        state.emergencyScaleOutMonths = max(state.emergencyScaleOutMonths, 3)
        postSocial(
            platform: .x,
            handle: "@\(state.companyName.replacingOccurrences(of: " ", with: ""))_Status",
            content: "运维通告：我们已紧急拉起多云弹性推理节点（吞吐上限 +55%），当前全线 API 延迟与 429 报错已迅速恢复正常 🟢",
            likes: Int.random(in: 1400...6200),
            tag: "#SLA保障"
        )
        checkMilestones()
        save()
        showToast("已启动 3 个月多云弹性推理扩容（线上吞吐上限 +55%）！")
    }

    // MARK: - Contextual Reactive Social Buzz (Reacts Directly to Your Live Prices, Clients & SLA!)
    private func generateReactiveSocialBuzz() {
        guard !state.releasedModels.isEmpty else { return }
        let bestModel = state.releasedModels.max(by: { $0.eloScore < $1.eloScore })?.name ?? "\(state.companyName) 旗舰版"
        let sla = state.liveSLAStatus

        // Priority 1: SLA Outage complaints!
        if sla.level == .outage {
            let outagePosts: [(SocialPlatform, String, String)] = [
                (.x, "@angry_plus_sub", "Status Page 又全红了（可用率 \(String(format: "%.1f%%", sla.uptimePct))）！我每月交着 $\(state.subscription.plusMonthlyPriceUSD) 订阅费结果晚高峰全是 429 和转圈圈 😡"),
                (.discord, "prod-ops-dev", "#status-alerts \(state.companyName) API is throwing 429s again (\(String(format: "%.1f%%", sla.uptimePct)) uptime). Our agent pipelines are completely stalled! 🫠")
            ]
            if let pick = outagePosts.randomElement() {
                postSocial(
                    platform: pick.0,
                    handle: pick.1,
                    content: pick.2,
                    likes: Int.random(in: 3600...18000),
                    tag: "#API宕机",
                    sentiment: "吐槽"
                )
            }
            return
        }

        // Priority 2: Active B2B client real-world sightings!
        if let client = state.activeClientContracts.randomElement(), Double.random(in: 0...1) < 0.45 {
            let templates: [(SocialPlatform, String, String, String)] = [
                (.x, "@product_teardown", "刚更新了 \(client.companyName) 客户端，抓包发现底层接口已经切到 \(state.companyName) 的 \(client.modelName) 了，速度快了一倍！🔥", "#生态落地"),
                (.hackerNews, "b2b_observer", "听说 \(client.companyName) 在 \(client.useCaseTitle) 上全面换装了 \(client.modelName)，看来 \(state.companyName) 的企业级 SLA 确实经受住了考验。", "#企业案例"),
                (.cnCommunity, "知乎 · 产品体验师", "实测 \(client.companyName) 新版 AI 功能：背后调用的居然是 \(state.companyName) 的 \(client.modelName)！体验丝滑，大厂选型眼光真毒。", "#合作实测"),
                (.bilibili, "数码AI拆解君", "实测扒皮：\(client.companyName) 新上线的智能功能居然全量接入了 \(state.companyName) 的 \(client.modelName)，响应速度肉眼可见起飞！", "#合作实测"),
                (.xiaohongshu, "职场效率薯", "打工人狂喜！\(client.companyName) 接入 \(state.companyName) 模型后出活快了一倍，今天终于准点下班啦 ✨", "#生态落地")
            ]
            if let pick = templates.randomElement() {
                postSocial(platform: pick.0, handle: pick.1, content: pick.2, likes: Int.random(in: 2200...14000), tag: pick.3, sentiment: "热议")
                return
            }
        }

        // Priority 3: Consumer subscription fee debates ($8-$40 Plus / $60-$300 Pro)!
        let plusP = state.subscription.plusMonthlyPriceUSD
        let proP = state.subscription.proMonthlyPriceUSD
        if Double.random(in: 0...1) < 0.58 {
            if plusP <= 12 {
                let useXhs = Bool.random()
                postSocial(
                    platform: useXhs ? .xiaohongshu : .reddit,
                    handle: useXhs ? "省钱AI女孩" : "u/budget_dev",
                    content: useXhs
                        ? "宝藏订阅分享！\(state.companyName) Plus 一个月才 $\(plusP)，直接省下一大半会员费，\(bestModel) 写文案写代码都超稳 💸✨"
                        : "\(state.companyName) Plus 只收 $\(plusP)/月，简直是 AI 界的拼多多价格屠夫！我已经把 $20 的竞品全退了 💸",
                    likes: Int.random(in: 2600...13500),
                    tag: "#性价比之王",
                    sentiment: "爆火"
                )
            } else if plusP >= 30 {
                postSocial(
                    platform: .x,
                    handle: "@sub_critic",
                    content: "\(state.companyName) Plus 月费敢收 $\(plusP)/月？虽然 \(bestModel) 确实强，但普通用户钱包真扛不住啊 😭",
                    likes: Int.random(in: 2400...12000),
                    tag: "#订阅太贵",
                    sentiment: "吐槽"
                )
            } else if proP >= 200 && state.subscription.paidProUsersK > 0.05 {
                postSocial(
                    platform: .hackerNews,
                    handle: "staff_quant",
                    content: "花 $\(proP)/月 订了 \(state.companyName) Pro 会员，每天让 \(bestModel) 帮我跑全天候代码与论文推理，老板已经同意全组报销！",
                    likes: Int.random(in: 1900...9400),
                    tag: "#Pro值回票价",
                    sentiment: "硬核"
                )
            } else if let closed = state.releasedModels.first(where: { $0.license == .closedAPI }) {
                let pStr = String(format: "$%.2f", closed.effectiveApiPricePer1M)
                let useDiscord = Bool.random()
                postSocial(
                    platform: useDiscord ? .discord : .x,
                    handle: useDiscord ? "router-ops" : "@api_bench_bot",
                    content: useDiscord
                        ? "#benchmarks Just logged \(closed.name) at \(pStr)/1M blended & \(Int(closed.tokensPerSec)) tok/s on our production router. AA Pareto chart looks wild today 🔥"
                        : "实时对比：\(closed.name) 商业 API 报价 \(pStr)/1M Token，吞吐 \(Int(closed.tokensPerSec)) tok/s，今天开发者社区讨论度飙升！",
                    likes: Int.random(in: 1800...9600),
                    tag: "#API行情",
                    sentiment: "硬核"
                )
            }
        }
    }

    // MARK: - M&A Strategic Acquisitions (Competitors + 8 AI Ecosystem Startups)
    func competitorAcquisitionQuote(for comp: Competitor) -> (
        totalPriceUSD: Double,
        cashOnlyPrice: Double,
        stockSwapCash: Double,
        equityDilution: Double,
        canCash: Bool,
        canStockSwap: Bool,
        lockReason: String?
    ) {
        let targetVal = max(120_000_000.0, comp.valuationBillions * 1_000_000_000.0)
        let sharkDiscount = state.talents.contains(.wallStreetShark) ? 0.85 : 1.0
        let totalPrice = (targetVal * 1.25 * sharkDiscount).rounded()
        let swapCash = (totalPrice * 0.35).rounded()
        let rawDilution = (totalPrice * 0.65) / max(1.0, state.valuation) * state.founderEquity
        let dilution = min(0.20, max(0.04, rawDilution))

        if comp.acquired {
            return (totalPrice, totalPrice, swapCash, dilution, false, false, "已完成收购")
        }
        let minRequiredVal = targetVal * 1.30
        if state.valuation < minRequiredVal {
            return (totalPrice, totalPrice, swapCash, dilution, false, false, "需我方估值 ≥ \(Formatters.currency(minRequiredVal))")
        }
        let canCash = state.cash >= totalPrice
        let canSwap = state.cash >= swapCash && state.founderEquity - dilution >= 0.14
        let reason: String? = (!canCash && !canSwap) ? "现金不足或股权不足以换股" : nil
        return (totalPrice, totalPrice, swapCash, dilution, canCash, canSwap, reason)
    }

    func acquireCompetitor(_ comp: Competitor, useStockSwap: Bool) {
        guard let idx = state.competitors.firstIndex(where: { $0.id == comp.id }) else { return }
        guard !state.competitors[idx].acquired else {
            showToast("\(comp.name) 已被你收购整合")
            return
        }
        let quote = competitorAcquisitionQuote(for: state.competitors[idx])
        if useStockSwap {
            guard quote.canStockSwap else {
                showToast(quote.lockReason ?? "暂不满足现金+换股并购条件")
                return
            }
            state.cash -= quote.stockSwapCash
            state.founderEquity = max(0.10, state.founderEquity - quote.equityDilution)
        } else {
            guard quote.canCash else {
                showToast(quote.lockReason ?? "现金不足，需 \(Formatters.currency(quote.cashOnlyPrice))")
                return
            }
            state.cash -= quote.cashOnlyPrice
        }

        let target = state.competitors[idx]
        state.competitors[idx].isActive = false
        state.competitors[idx].isAcquired = true
        if !state.acquiredCompetitorIds.contains(target.id) {
            state.acquiredCompetitorIds.append(target.id)
        }

        // Absorb talent, compute, stars, enterprise contracts & trigger Antitrust heat!
        let gainResearchers = max(6, min(28, Int(target.valuationBillions * 2.4)))
        let gainInfra = max(4, min(18, Int(target.valuationBillions * 1.4)))
        let gainCloud = max(80.0, min(600.0, target.valuationBillions * 45.0))
        let gainStars = Int(max(4_000, target.reputation * 280.0))
        let gainEnterprise = max(250_000.0, min(3_200_000.0, target.valuationBillions * 180_000.0))
        let antitrustHeat = min(26.0, 11.0 + target.valuationBillions * 0.7)

        state.researchers += gainResearchers
        state.infraEngineers += gainInfra
        state.starScientists += 2
        state.freeCloudCreditsUnits += gainCloud
        state.githubStars += gainStars
        state.enterpriseContractMonthly += gainEnterprise
        state.reputation = min(100, state.reputation + 10)
        state.vcHypeIndex = min(3.20, state.vcHypeIndex + 0.14)
        state.regulatoryPressure = min(100, state.regulatoryPressure + antitrustHeat)

        if target.arenaElo > state.bestPlayerElo && state.harnessLevel < 5 {
            state.harnessLevel += 1
        }

        let dealType = useStockSwap ? "现金+换股" : "全现金"
        addUniqueNews(
            key: "ma_comp_\(target.id)_\(state.totalMonthsPlayed)",
            tag: "世纪并购",
            headline: "震撼硅谷！\(state.companyName) 斥资 \(Formatters.currency(quote.totalPriceUSD))（\(dealType)）正式收购 \(target.name)！",
            detail: "全面整合 \(target.flagshipModel) 核心团队（+\(gainResearchers) 研究员、+\(gainInfra) 系统工程师、+\(Int(gainCloud))U 算力）；反垄断监管压力骤升 +\(Int(antitrustHeat))%！",
            isBreaking: true
        )
        postSocial(
            platform: .x,
            handle: "@bloomberg_tech",
            content: "BREAKING: \(state.companyName) 宣布以 \(Formatters.currency(quote.totalPriceUSD)) 收购竞争对手 \(target.name)！全球大模型格局迎来巨震，FTC 官员已高度关注 🚨💼",
            likes: Int.random(in: 9500...42000),
            tag: "#世纪并购"
        )
        postSocial(
            platform: .cnCommunity,
            handle: "脉脉 · 前\(target.name)员工",
            content: "刚开完 All-Hands！我们正式并入 \(state.companyName) 了，老期权按溢价兑现，顺便还能白嫖大集群算力，这波不亏 🎉",
            likes: Int.random(in: 4200...19500),
            tag: "#并购大瓜"
        )
        applyStockShock(ticker: "MSFT", pctChange: -0.04)
        applyStockShock(ticker: "GOOGL", pctChange: -0.03)
        recalculateValuation()
        checkMilestones()
        save()
        showToast("成功收购 \(target.name)！吸收 \(gainResearchers + gainInfra + 2) 名核心人才与 \(Int(gainCloud))U 算力！")
    }

    func startupAcquisitionQuote(for target: StrategicStartupTarget) -> (
        cashPrice: Double,
        swapCash: Double,
        equityDilution: Double,
        canCash: Bool,
        canStockSwap: Bool,
        isAcquired: Bool,
        lockReason: String?
    ) {
        let sharkDiscount = state.talents.contains(.wallStreetShark) ? 0.85 : 1.0
        let cashPrice = (target.priceUSD * sharkDiscount).rounded()
        let swapCash = (cashPrice * 0.45).rounded()
        let rawDilution = (cashPrice * 0.55) / max(1.0, state.valuation) * state.founderEquity
        let dilution = min(0.12, max(0.02, rawDilution))
        let isAcquired = state.acquiredStartupIds.contains(target.id)
        if isAcquired {
            return (cashPrice, swapCash, dilution, false, false, true, "已并购")
        }
        if state.valuation < target.minValuationUSD {
            return (cashPrice, swapCash, dilution, false, false, false, "需估值 ≥ \(Formatters.currency(target.minValuationUSD))")
        }
        let canCash = state.cash >= cashPrice
        let canSwap = state.cash >= swapCash && state.founderEquity - dilution >= 0.14
        let reason: String? = (!canCash && !canSwap) ? "现金不足" : nil
        return (cashPrice, swapCash, dilution, canCash, canSwap, false, reason)
    }

    func acquireStrategicStartup(_ target: StrategicStartupTarget, useStockSwap: Bool) {
        let quote = startupAcquisitionQuote(for: target)
        guard !quote.isAcquired else {
            showToast("已完成对 \(target.name) 的战略并购")
            return
        }
        if useStockSwap {
            guard quote.canStockSwap else {
                showToast(quote.lockReason ?? "暂不满足换股并购条件")
                return
            }
            state.cash -= quote.swapCash
            state.founderEquity = max(0.10, state.founderEquity - quote.equityDilution)
        } else {
            guard quote.canCash else {
                showToast(quote.lockReason ?? "现金不足，需要 \(Formatters.currency(quote.cashPrice))")
                return
            }
            state.cash -= quote.cashPrice
        }

        state.acquiredStartupIds.append(target.id)
        state.regulatoryPressure = min(100, state.regulatoryPressure + target.antitrustHeat)
        state.reputation = min(100, state.reputation + 5)

        switch target.id {
        case "acq_safety_lab":
            state.safetyAlignment = min(100, state.safetyAlignment + 20)
            state.regulatoryPressure = max(0, state.regulatoryPressure - 18)
        case "acq_voice_lab":
            if !state.unlockedMultimodal.contains(.realtimeVoice) {
                state.unlockedMultimodal.append(.realtimeVoice)
            }
        case "acq_code_ide":
            state.researchers += 6
            state.productEngineers += 4
        case "acq_compiler_team":
            for idx in state.releasedModels.indices {
                state.releasedModels[idx].tokensPerSec += 65.0
            }
        case "acq_power_dev":
            state.powerCapacityMW += 35.0
        case "acq_robot_hardware":
            state.researchers += 4
            state.infraEngineers += 4
        default:
            break
        }

        addUniqueNews(
            key: "ma_startup_\(target.id)",
            tag: "生态并购",
            headline: "\(state.companyName) 斥资 \(Formatters.currency(quote.cashPrice)) 战略收购 \(target.name)（\(target.sector)）！",
            detail: target.perkSummary,
            isBreaking: true
        )
        postSocial(
            platform: .hackerNews,
            handle: "ma_insider",
            content: "干得漂亮！\(state.companyName) 刚刚把 \(target.name) 收入囊中：\(target.perkSummary)",
            likes: Int.random(in: 2400...11500),
            tag: "#生态并购"
        )
        checkMilestones()
        save()
        showToast("战略收购 \(target.name) 完成！永久增益已生效")
    }

    // MARK: - AI Safety & Ethics Crisis Investigations
    private func progressSafetyInvestigation() {
        // 1. Tick active investigation deadline
        if var inv = state.activeInvestigation {
            inv.monthsRemaining -= 1
            if inv.monthsRemaining <= 0 {
                // Deadline missed -> Default regulatory enforcement sanction!
                let fine = max(550_000.0, state.cash * 0.12)
                state.cash -= fine
                state.reputation = max(0, state.reputation - 14)
                state.regulatoryPressure = min(100, state.regulatoryPressure + 20)
                state.apiSuspensionMonths = max(state.apiSuspensionMonths, 1)
                state.activeInvestigation = nil
                addUniqueNews(
                    key: "inv_default_\(state.totalMonthsPlayed)",
                    tag: "伦理重罚",
                    headline: "逾期未回应！\(inv.authority) 对 \(state.companyName) 作出缺席重罚裁决！",
                    detail: "因未能按期处理【\(inv.kind.rawValue)】，被处以 \(Formatters.currency(fine)) 罚金、商业 API 停服 1 个月、声望暴跌 -14！",
                    isBreaking: true
                )
                postSocial(
                    platform: .x,
                    handle: "@ai_ethics_watch",
                    content: "大翻车！\(state.companyName) 竟然无视 \(inv.authority) 的限期质询，刚刚被开出 \(Formatters.currency(fine)) 天价罚单并勒令停服整改 🚨",
                    likes: Int.random(in: 5200...24000),
                    tag: "#伦理危机"
                )
                showToast("安全伦理调查逾期未处理！遭重罚 \(Formatters.currency(fine))")
                return
            } else {
                state.activeInvestigation = inv
                return
            }
        }

        // 2. Otherwise check realistic trigger chance for a new investigation
        guard !state.releasedModels.isEmpty, state.totalMonthsPlayed >= 6 else { return }
        var baseChance = 0.06
        if state.safetyAlignment < 55 { baseChance += 0.12 }
        if state.bestPlayerElo >= 1220 { baseChance += 0.06 }
        if state.regulatoryPressure >= 45 { baseChance += 0.07 }
        if state.acquiredStartupIds.contains("acq_safety_lab") { baseChance *= 0.45 }
        if state.transparencyAuditCooldownMonths > 0 { baseChance *= 0.40 }
        if state.talents.contains(.alignmentSage) { baseChance *= 0.65 }

        guard Double.random(in: 0...1) < baseChance else { return }

        // Select contextually appropriate investigation kind!
        var candidates: [SafetyInvestigationKind] = [.copyrightClassAction]
        if state.safetyAlignment < 65 || state.culture == .hardcore996 {
            candidates.append(.whistleblowerLetter)
        }
        if state.bestPlayerElo >= 1180 {
            candidates.append(.autonomousCapability)
        }
        if state.releasedModels.contains(where: { $0.domain == .videoGen || $0.domain == .imageGen || !$0.multimodalModules.isEmpty }) {
            candidates.append(.deepfakeElection)
        }
        if state.subscription.freeActiveUsersK + state.subscription.totalPaidSubscribersK >= 10 {
            candidates.append(.youthMentalHealth)
        }
        if state.releasedModels.contains(where: { $0.license != .closedAPI }) && state.githubStars >= 15_000 {
            candidates.append(.openWeightMisuse)
        }

        guard let kind = candidates.randomElement() else { return }
        let bestModel = state.releasedModels.max(by: { $0.eloScore < $1.eloScore })?.name ?? "\(state.companyName) 旗舰模型"
        let severity = state.bestPlayerElo >= 1320 ? 3 : (state.bestPlayerElo >= 1140 ? 2 : 1)
        let scaleBase = max(280_000.0, min(6_000_000.0, state.valuation * 0.0055 * Double(severity)))
        let diplomatDisc = state.talents.contains(.policyDiplomat) ? 0.72 : 1.0

        let inv = SafetyInvestigation(
            id: UUID(),
            kind: kind,
            authority: kind.authority,
            summary: kind.summary(company: state.companyName, model: bestModel),
            auditCostUSD: (scaleBase * 1.35 * diplomatDisc).rounded(),
            patchCostUSD: (scaleBase * 0.72).rounded(),
            lobbyCostUSD: (scaleBase * 0.35 * diplomatDisc).rounded(),
            monthsRemaining: 3,
            severity: severity
        )

        state.activeInvestigation = inv
        addUniqueNews(
            key: "inv_start_\(kind.rawValue)_\(state.totalMonthsPlayed)",
            tag: "伦理调查",
            headline: "危机立案：\(kind.authority) 就【\(kind.rawValue)】对 \(state.companyName) 发起正式调查！",
            detail: "\(inv.summary) 请在 3 个月内前往危机处置台响应，逾期将遭强制停服与重罚！",
            isBreaking: true
        )
        postSocial(
            platform: .x,
            handle: "@tech_policy_alert",
            content: "突发：\(kind.authority) 宣布对 \(state.companyName) 启动【\(kind.rawValue)】专项调查，全球媒体高度关注创始人如何回应！⚖️",
            likes: Int.random(in: 3800...19500),
            tag: "#AI安全调查"
        )
    }

    func investigationLobbySuccessChance() -> Double {
        var chance = 0.38
        if state.talents.contains(.policyDiplomat) { chance += 0.28 }
        if state.talents.contains(.viralMarketer) { chance += 0.14 }
        if state.reputation >= 70 { chance += 0.10 }
        return min(0.85, chance)
    }

    func resolveSafetyInvestigation(strategy: InvestigationResolutionStrategy) {
        guard let inv = state.activeInvestigation else { return }

        switch strategy {
        case .fullTransparency:
            guard state.cash >= inv.auditCostUSD else {
                showToast("现金不足，全面独立审计需要 \(Formatters.currency(inv.auditCostUSD))")
                return
            }
            state.cash -= inv.auditCostUSD
            state.safetyAlignment = min(100, state.safetyAlignment + 16)
            state.regulatoryPressure = max(0, state.regulatoryPressure - 20)
            state.reputation = min(100, state.reputation + 6)
            state.resolvedInvestigationsCount += 1
            state.activeInvestigation = nil
            addUniqueNews(
                key: "inv_resolved_audit_\(state.totalMonthsPlayed)",
                tag: "危机化解",
                headline: "\(state.companyName) 全面配合第三方审计，【\(inv.kind.rawValue)】圆满结案！",
                detail: "透明公开的治理姿态赢得机构与企业大客户高度认可：安全 +16、监管 -20、声望 +6。",
                isBreaking: false
            )
            postSocial(
                platform: .hackerNews,
                handle: "governance_pro",
                content: "Respect！\(state.companyName) 面对【\(inv.kind.rawValue)】没有甩锅，直接放开第三方红队审计并公开整改报告，行业清流。",
                likes: Int.random(in: 2200...9800),
                tag: "#负责任AI"
            )
            showToast("危机圆满结案！安全 +16 · 监管 -20 · 声望 +6")

        case .technicalMitigation:
            guard state.cash >= inv.patchCostUSD else {
                showToast("现金不足，紧急安全补丁需 \(Formatters.currency(inv.patchCostUSD))")
                return
            }
            state.cash -= inv.patchCostUSD
            state.safetyAlignment = min(100, state.safetyAlignment + 10)
            state.regulatoryPressure = max(0, state.regulatoryPressure - 12)
            state.githubStars += 3_500
            state.reputation = min(100, state.reputation + 3)
            state.teamMorale = max(20, state.teamMorale - 4)
            state.resolvedInvestigationsCount += 1
            state.activeInvestigation = nil
            addUniqueNews(
                key: "inv_resolved_patch_\(state.totalMonthsPlayed)",
                tag: "技术止损",
                headline: "\(state.companyName) 连夜发布安全缓解补丁与技术白皮书，化解【\(inv.kind.rawValue)】！",
                detail: "开源安全过滤工具收获 +3.5K Stars，安全对齐 +10、监管 -12（团队连夜加班士气 -4%）。",
                isBreaking: false
            )
            showToast("技术补丁顺利结案！安全 +10 · 监管 -12 · Stars +3.5K")

        case .aggressiveLobbying:
            guard state.cash >= inv.lobbyCostUSD else {
                showToast("现金不足，公关与法务游说需 \(Formatters.currency(inv.lobbyCostUSD))")
                return
            }
            state.cash -= inv.lobbyCostUSD
            let chance = investigationLobbySuccessChance()
            if Double.random(in: 0...1) < chance {
                state.vcHypeIndex = min(3.20, state.vcHypeIndex + 0.10)
                state.githubStars += 5_000
                state.regulatoryPressure = max(0, state.regulatoryPressure - 6)
                state.resolvedInvestigationsCount += 1
                state.activeInvestigation = nil
                postSocial(
                    platform: .x,
                    handle: "@eacc_silicon",
                    content: "\(state.companyName) 强硬回击过度官僚调查，成功拿下行业豁免！硅谷加速派集体叫好：Don't slow down! 🚀",
                    likes: Int.random(in: 4200...19000),
                    tag: "#硬刚胜诉"
                )
                showToast("公关游说大获全胜！危机解除、VC 热度 +0.10、Stars +5K")
            } else {
                let penalty = max(350_000.0, inv.auditCostUSD * 0.85)
                state.cash -= penalty
                state.reputation = max(0, state.reputation - 10)
                state.regulatoryPressure = min(100, state.regulatoryPressure + 18)
                state.activeInvestigation = nil
                addUniqueNews(
                    key: "inv_lobby_fail_\(state.totalMonthsPlayed)",
                    tag: "公关翻车",
                    headline: "硬刚反噬！\(state.companyName) 在【\(inv.kind.rawValue)】中游说失败遭追加处罚！",
                    detail: "被责令缴纳 \(Formatters.currency(penalty)) 罚款，舆论哗然（声望 -10、监管 +18）。",
                    isBreaking: true
                )
                showToast("游说失败反噬！罚款 \(Formatters.currency(penalty)) · 声望 -10 · 监管 +18")
            }
        }

        checkMilestones()
        save()
    }

    var transparencyReportCost: Double {
        let base = max(240_000.0, min(1_600_000.0, state.valuation * 0.0025))
        return (base * (state.talents.contains(.policyDiplomat) ? 0.70 : 1.0)).rounded()
    }

    func publishSafetyTransparencyReport() {
        guard state.transparencyAuditCooldownMonths == 0 else {
            showToast("透明度报告冷却中，还需 \(state.transparencyAuditCooldownMonths) 个月")
            return
        }
        let cost = transparencyReportCost
        guard state.cash >= cost else {
            showToast("现金不足，发布安全白帽计划需 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        state.transparencyAuditCooldownMonths = 4
        state.safetyAlignment = min(100, state.safetyAlignment + 10)
        state.regulatoryPressure = max(0, state.regulatoryPressure - 14)
        state.reputation = min(100, state.reputation + 4)
        postSocial(
            platform: .github,
            handle: "whitehat_sec",
            content: "\(state.companyName) 刚刚发布季度 AI 安全透明度报告并启动高额红队白帽赏金计划，大企业法务团队狂喜 🛡️",
            likes: Int.random(in: 1600...7400),
            tag: "#安全透明"
        )
        checkMilestones()
        save()
        showToast("已发布安全透明度报告与白帽赏金！安全 +10 · 监管 -14 · 4个月内调查风险大幅降低")
    }

    // MARK: - ESOP Employee Option Pool & Referral Program
    func expandESOPPool(addPct: Double) {
        guard state.esopPoolPct < 0.24 else {
            showToast("ESOP 员工期权池已达上限 25%")
            return
        }
        let actualAdd = min(addPct, 0.25 - state.esopPoolPct)
        let newFounder = state.founderEquity * (1.0 - actualAdd)
        guard newFounder >= 0.12 else {
            showToast("创始人持股过低（<12%），无法继续稀释增发期权池！")
            return
        }
        state.founderEquity = newFounder
        state.esopPoolPct = min(0.25, state.esopPoolPct + actualAdd)
        state.totalESOPExpansions += 1
        let moraleGain = actualAdd >= 0.045 ? 22.0 : 15.0
        state.teamMorale = min(100, state.teamMorale + moraleGain)
        state.reputation = min(100, state.reputation + 3)

        addUniqueNews(
            key: "esop_expand_\(state.totalESOPExpansions)_\(state.totalMonthsPlayed)",
            tag: "期权激励",
            headline: "\(state.companyName) 宣布稀释股权扩容 \(Int((actualAdd * 100).rounded()))% ESOP 员工期权池！",
            detail: "团队士气暴涨 +\(Int(moraleGain))%，当前期权池达 \(String(format: "%.1f%%", state.esopPoolPct * 100))，招聘成本降低且核心人才流失率锐减。",
            isBreaking: false
        )
        postSocial(
            platform: .cnCommunity,
            handle: "脉脉 · \(state.companyName)全员群",
            content: "真格局！创始人 \(state.founderName) 刚刚自掏股份扩容了 \(Int((actualAdd * 100).rounded()))% ESOP 期权池给兄弟们发包，今晚不摸鱼了！🚀💰",
            likes: Int.random(in: 3200...15500),
            tag: "#神仙老板"
        )
        refreshMonthlyTalentPool()
        checkMilestones()
        save()
        showToast("ESOP 期权池已扩容至 \(String(format: "%.1f%%", state.esopPoolPct * 100))！团队士气 +\(Int(moraleGain))%")
    }

    var employeeReferralCost: Double {
        let base = max(65_000.0, Double(state.totalTeamCount) * 4_500.0 * state.hq.salaryMultiplier)
        return (base * (state.talents.contains(.talentMagnet) ? 0.80 : 1.0)).rounded()
    }

    func runEmployeeReferralDrive() {
        guard state.referralCooldownMonths == 0 else {
            showToast("员工内推悬赏冷却中，还需 \(state.referralCooldownMonths) 个月")
            return
        }
        guard state.teamMorale >= 45 else {
            showToast("团队士气过低（<45%），员工不愿向朋友推荐入职！请先提振士气或扩容期权池")
            return
        }
        let cost = employeeReferralCost
        guard state.cash >= cost else {
            showToast("现金不足，发放内推悬赏需 \(Formatters.currency(cost))")
            return
        }

        state.cash -= cost
        state.referralCooldownMonths = 2

        let strongPoolBonus = state.esopPoolPct >= 0.08 ? 1 : 0
        let legendBonus = state.hiredLegends.isEmpty ? 0 : 1
        let moraleBonus = state.teamMorale >= 80 ? 1 : 0
        let totalJoined = min(5, 2 + strongPoolBonus + (Double.random(in: 0...1) < 0.65 ? legendBonus : 0) + (Double.random(in: 0...1) < 0.5 ? moraleBonus : 0))

        var addRes = 0
        var addInfra = 0
        var addProd = 0
        for i in 0..<totalJoined {
            switch i % 3 {
            case 0: addRes += 1
            case 1: addInfra += 1
            default: addProd += 1
            }
        }
        state.researchers += addRes
        state.infraEngineers += addInfra
        state.productEngineers += addProd
        state.totalReferralsHired += totalJoined
        state.esopPoolPct = max(0, state.esopPoolPct - Double(totalJoined) * 0.0012)
        state.teamMorale = min(100, state.teamMorale + 5)

        postSocial(
            platform: .cnCommunity,
            handle: "脉脉 · \(state.companyName)工程师",
            content: "刚刚成功内推了前大厂同事入职 \(state.companyName)，一笔丰厚内推奖金秒到账！这波一口气进了 \(totalJoined) 位硬核大佬 🔥",
            likes: Int.random(in: 1800...8600),
            tag: "#员工内推"
        )
        checkMilestones()
        save()
        showToast("内推大丰收！跳过市场配额直招 \(totalJoined) 人（算法+\(addRes) 算力+\(addInfra) 产品+\(addProd)）")
    }
}



