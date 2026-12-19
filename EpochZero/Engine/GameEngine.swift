import Foundation
import SwiftUI

enum StaffRole: String, CaseIterable, Identifiable {
    case researcher = "算法研究员"
    case infra = "算力系统工程师"
    case product = "产品与增长工程师"

    var id: String { rawValue }

    var hiringCost: Double {
        switch self {
        case .researcher: return 45_000
        case .infra: return 38_000
        case .product: return 32_000
        }
    }

    var roleSummary: String {
        switch self {
        case .researcher: return "提升模型 Elo 上限与预训练质量"
        case .infra: return "提升集群 MFU 利用率，大幅降低炸梯概率"
        case .product: return "提升 API/订阅转化率与用户月留存"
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

@MainActor
final class GameEngine: ObservableObject {
    @Published var state: GameState
    @Published var activeEventPopup: HistoricalEvent? = nil
    @Published var showReleaseSheet: Bool = false
    @Published var toastMessage: String? = nil

    private let events: [HistoricalEvent]
    private let saveKey = "epoch_zero_save_v4"

    init() {
        self.events = DataLoader.loadHistoricalEvents()
        if let savedData = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode(GameState.self, from: savedData) {
            self.state = decoded
        } else {
            self.state = GameState()
        }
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
        showReleaseSheet = false
    }

    func showToast(_ message: String) {
        toastMessage = message
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) { [weak self] in
            if self?.toastMessage == message {
                self?.toastMessage = nil
            }
        }
    }

    // MARK: - Start New Campaign (With Full Custom Starting Cash!)
    func startNewGame(
        era: StartEra,
        companyName: String,
        founderName: String,
        origin: FounderOrigin,
        background: FounderBackground,
        hq: HQLocation,
        focus: CompanyFocus,
        talents: [FounderTalent],
        customStartingCash: Double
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
        fresh.talents = Array(talents.prefix(2))

        fresh.cash = max(100_000, customStartingCash)
        fresh.reputation = background.startingReputation
        fresh.githubStars = background.startingStars
        fresh.valuation = max(3_000_000, fresh.cash * 3.5)
        fresh.valuationHistory = [fresh.valuation]

        if era == .gpt3Era2020 {
            fresh.unlockedArchitectures = [.lstm, .transformerDense]
            fresh.gpuInventory = [GPUType.teslaV100.rawValue: 8]
            fresh.vcHypeIndex = 1.45
            for idx in fresh.competitors.indices where fresh.competitors[idx].isActive {
                fresh.competitors[idx].arenaElo += 160
            }
        } else if era == .chatgptEve2022 {
            fresh.unlockedArchitectures = [.lstm, .transformerDense, .transformerRLHF]
            fresh.gpuInventory = [GPUType.a100.rawValue: 16]
            fresh.vcHypeIndex = 1.85
            for idx in fresh.competitors.indices {
                if fresh.competitors[idx].entryYear <= 2022 {
                    fresh.competitors[idx].isActive = true
                    fresh.competitors[idx].arenaElo += 290
                }
            }
        } else {
            fresh.gpuInventory = [GPUType.gtx1080Ti.rawValue: 4]
        }

        if background == .bigTechResearcher {
            fresh.researchers = 3
        } else if background == .openSourceLegend {
            fresh.infraEngineers = 2
        }

        fresh.socialFeed = [
            SocialPost(
                platform: .hackerNews,
                handle: "pg_startup_fan",
                content: "Show HN: \(fresh.companyName) 刚刚在 \(fresh.hq.shortName) 成立（初始资金 \(Formatters.currency(fresh.cash))），期待他们训出第一个像样的模型！",
                likes: 184,
                year: fresh.year,
                month: fresh.month
            )
        ]

        state = fresh
        checkAndTriggerHistoricalEvents()
        save()
    }

    // MARK: - Turn Progression (1 Month)
    func advanceMonth() {
        guard !state.isBankrupt else { return }

        state.totalMonthsPlayed += 1
        if state.month == 12 {
            state.month = 1
            state.year += 1
        } else {
            state.month += 1
        }

        if state.openAICrisisWindowMonths > 0 { state.openAICrisisWindowMonths -= 1 }
        if state.negotiationCooldownMonths > 0 { state.negotiationCooldownMonths -= 1 }
        if state.devDayCooldownMonths > 0 { state.devDayCooldownMonths -= 1 }

        // Natural regulatory drift as company grows powerful
        if state.bestPlayerElo >= 1200 {
            state.regulatoryPressure = min(100, state.regulatoryPressure + 1.5)
        }
        if state.culture == .hardcore996 {
            state.safetyAlignment = max(0, state.safetyAlignment - 1.2)
            if state.totalTeamCount > 5 && Double.random(in: 0...1) < 0.08, state.researchers > 1 {
                state.researchers -= 1
                addNews(
                    tag: "团队动态",
                    headline: "高强度 996 导致 1 名算法研究员离职",
                    detail: "长期极限冲刺引发疲劳，团队呼吁改善工作节奏。",
                    isBreaking: false
                )
                postSocial(
                    platform: .x,
                    handle: "@blind_tech_leak",
                    content: "听说 \(state.companyName) 最近天天通宵盯 Loss 曲线，刚走了一位核心研究员，卷不动了 😵‍💫",
                    likes: Int.random(in: 320...1400)
                )
            }
        }

        activateCompetitorsIfDue()
        progressTrainingJob()

        let monthlyRev = calculateMonthlyRevenue()
        let monthlyExp = state.estimatedMonthlyBurn
        state.lastMonthlyRevenue = monthlyRev
        state.lastMonthlyExpense = monthlyExp
        state.cash += (monthlyRev - monthlyExp)

        updateCompetitors()
        updateStockMarketAmbient()
        recalculateValuation()

        let triggeredHistorical = checkAndTriggerHistoricalEvents()
        if !triggeredHistorical {
            maybeTriggerDynamicIndustryEvent()
        }

        if Double.random(in: 0...1) < 0.35 {
            generateAmbientSocialPost()
        }

        if state.cash + state.totalStockPortfolioValue < -350_000 {
            state.isBankrupt = true
        }
        if state.bestPlayerElo >= 1500 && state.valuation >= 50_000_000_000 {
            state.achievedAGI = true
        }

        save()
    }

    // MARK: - Stock Market Engine (Reacts to Real News!)
    private func updateStockMarketAmbient() {
        for idx in state.stocks.indices {
            let drift = (state.vcHypeIndex - 0.9) * 0.015
            let noise = Double.random(in: -0.045...0.055)
            let pct = drift + noise
            state.stocks[idx].price = max(5.0, state.stocks[idx].price * (1.0 + pct))
            state.stocks[idx].lastChangePct = pct * 100.0
        }
    }

    private func applyStockShock(ticker: String, pctChange: Double) {
        if let idx = state.stocks.firstIndex(where: { $0.ticker == ticker }) {
            state.stocks[idx].price = max(5.0, state.stocks[idx].price * (1.0 + pctChange))
            state.stocks[idx].lastChangePct = pctChange * 100.0
        }
    }

    private func applyEventStockEffects(_ eventId: String) {
        switch eventId {
        case "evt_2017_05_v100", "evt_2020_05_a100", "evt_2022_03_h100":
            applyStockShock(ticker: "NVDA", pctChange: 0.18)
        case "evt_2017_06_transformer", "evt_2018_10_bert", "evt_2025_03_gemini25", "evt_2026_02_gemini31":
            applyStockShock(ticker: "GOOGL", pctChange: 0.11)
        case "evt_2019_07_msft_openai", "evt_2021_06_copilot":
            applyStockShock(ticker: "MSFT", pctChange: 0.09)
        case "evt_2022_10_chipban":
            applyStockShock(ticker: "NVDA", pctChange: -0.14)
        case "evt_2022_11_chatgpt":
            applyStockShock(ticker: "NVDA", pctChange: 0.36)
            applyStockShock(ticker: "MSFT", pctChange: 0.14)
            applyStockShock(ticker: "GOOGL", pctChange: -0.09)
        case "evt_2023_02_llama", "evt_2024_07_llama31":
            applyStockShock(ticker: "META", pctChange: 0.13)
        case "evt_2024_12_b200_v3":
            applyStockShock(ticker: "NVDA", pctChange: 0.22)
        case "evt_2025_01_deepseek_r1":
            applyStockShock(ticker: "NVDA", pctChange: -0.17) // Historic DeepSeek-R1 Wall Street shock!
            applyStockShock(ticker: "MSFT", pctChange: -0.05)
        case "evt_2026_04_muse_deepseekv4":
            applyStockShock(ticker: "META", pctChange: 0.09)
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
        guard state.cash >= amountUSD else {
            showToast("现金不足，无法买入 \(ticker)")
            return
        }
        guard let idx = state.stocks.firstIndex(where: { $0.ticker == ticker }) else { return }
        let shares = amountUSD / state.stocks[idx].price
        state.cash -= amountUSD
        state.stocks[idx].sharesOwned += shares
        save()
        showToast("已买入 \(Formatters.currency(amountUSD)) 的 \(ticker)")
    }

    func sellAllStock(ticker: String) {
        guard let idx = state.stocks.firstIndex(where: { $0.ticker == ticker }), state.stocks[idx].sharesOwned > 0 else { return }
        let proceeds = state.stocks[idx].positionValue
        state.cash += proceeds
        state.stocks[idx].sharesOwned = 0
        save()
        showToast("已清仓 \(ticker)，回笼现金 \(Formatters.currency(proceeds))")
    }

    // MARK: - AI Safety & Regulatory Investment
    func investInSafetyAlignment() {
        let cost = 200_000.0
        guard state.cash >= cost else {
            showToast("现金不足，安全红队审计需 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        state.safetyAlignment = min(100, state.safetyAlignment + 18)
        state.regulatoryPressure = max(0, state.regulatoryPressure - 15)
        state.reputation = min(100, state.reputation + 3)
        save()
        showToast("安全对齐 +18，政府监管压力 -15")
    }

    private func activateCompetitorsIfDue() {
        for idx in state.competitors.indices {
            if !state.competitors[idx].isActive {
                let c = state.competitors[idx]
                if (state.year > c.entryYear) || (state.year == c.entryYear && state.month >= c.entryMonth) {
                    state.competitors[idx].isActive = true
                }
            }
        }
    }

    private func progressTrainingJob() {
        guard var job = state.activeTraining else { return }

        let computeDone = state.effectiveComputePerMonth
            * job.architecture.computeEfficiency
            * state.hq.engineeringSpeedMultiplier
            * state.culture.speedMultiplier
        job.completedCompute += computeDone

        let progress = job.progress
        let baseLoss = max(0.80, 4.2 * exp(-2.3 * progress))

        let hasJeffDean = state.hiredLegends.contains { $0.id == "jeff_dean" }
        let spikeChance = hasJeffDean ? 0.01 : max(0.02, 0.14 - Double(state.infraEngineers) * 0.012 - (state.talents.contains(.archIntuition) ? 0.05 : 0.0))

        if Double.random(in: 0...1) < spikeChance && progress < 0.88 {
            job.hadLossSpike = true
            job.currentLoss = baseLoss + Double.random(in: 0.25...0.55)
            job.completedCompute = max(0, job.completedCompute - computeDone * 0.28)
            addNews(
                tag: "研发警报",
                headline: "\(job.name) 训练出现梯度爆炸 (Loss Spike)",
                detail: "系统工程师已回滚至上一 Checkpoint 并调低学习率，进度略有延迟。",
                isBreaking: false
            )
            postSocial(
                platform: .x,
                handle: "@ml_infra_memes",
                content: "半夜三点 PagerDuty 响了：\(job.name) 的 Loss 直接冲天，机房风扇起飞，又得回滚 Checkpoint 了 🔥",
                likes: Int.random(in: 800...3200)
            )
        } else {
            job.currentLoss = baseLoss
        }

        let researcherPower = 1.0 + Double(state.researchers) * 0.025 + Double(state.starScientists) * 0.08
        job.qualityAccumulation += researcherPower * state.origin.researchMultiplier

        if job.completedCompute >= job.totalComputeNeeded {
            state.activeTraining = nil
            state.pendingReleaseJob = job
            showReleaseSheet = true
        } else {
            state.activeTraining = job
        }
    }

    private func calculateMonthlyRevenue() -> Double {
        let topMarketElo = max(900, arenaLeaderboard.first?.elo ?? 900)
        var totalRev: Double = state.enterpriseContractMonthly

        let focusRevBonus = state.focus == .codingAgent ? 1.22 : 1.0
        let focusUserBonus = state.focus == .multimodalWorld ? 1.25 : 1.0
        let cultureStarBonus = state.culture == .openUtopia ? 1.25 : 1.0
        let legendStarBonus = state.legendStarMultiplier

        for idx in state.releasedModels.indices {
            var model = state.releasedModels[idx]
            let competitiveness = max(0.15, 1.0 - Double(topMarketElo - model.eloScore) / 280.0)
            let productBonus = (1.0 + Double(state.productEngineers) * 0.05) * (state.talents.contains(.productGod) ? 1.30 : 1.0)
            let hypeFactor = max(0.7, state.vcHypeIndex)

            switch model.license {
            case .closedAPI:
                let growth = (competitiveness * 14.0 * model.pricing.growthMultiplier * hypeFactor * focusUserBonus) - 3.2
                model.activeUsersK = max(0.5, model.activeUsersK + growth)
                let rev = model.activeUsersK * 1_650.0 * model.pricing.revenueMultiplier * productBonus * competitiveness * focusRevBonus
                model.monthlyRevenue = max(0, rev)
                totalRev += model.monthlyRevenue

            case .openWeights:
                let starGain = Int(max(10, competitiveness * 950 * hypeFactor * cultureStarBonus * legendStarBonus))
                model.githubStars += starGain
                state.githubStars += starGain
                model.activeUsersK = max(1.0, model.activeUsersK + competitiveness * 9.5 * focusUserBonus)
                let rev = model.activeUsersK * 740.0 * productBonus * competitiveness * focusRevBonus
                model.monthlyRevenue = max(0, rev)
                totalRev += model.monthlyRevenue

            case .openSourceApache:
                let osBonus = state.talents.contains(.openSourceEvangelist) ? 1.40 : 1.0
                let bgBonus = state.background == .openSourceLegend ? 1.30 : 1.0
                let starGain = Int(max(50, competitiveness * 2_500 * hypeFactor * osBonus * bgBonus * cultureStarBonus * legendStarBonus))
                model.githubStars += starGain
                state.githubStars += starGain
                model.activeUsersK = max(2.0, model.activeUsersK + competitiveness * 18.0 * focusUserBonus)
                let rev = model.activeUsersK * 400.0 * productBonus * (state.hq == .tokyo ? 1.25 : 1.0) * focusRevBonus
                model.monthlyRevenue = max(0, rev)
                totalRev += model.monthlyRevenue
            }

            state.releasedModels[idx] = model
        }

        return totalRev
    }

    private func updateCompetitors() {
        let playerBest = state.bestPlayerElo
        for idx in state.competitors.indices {
            guard state.competitors[idx].isActive else { continue }
            var c = state.competitors[idx]

            let eraCap = eraEloCeiling()
            if c.arenaElo < eraCap {
                let step = Int(Double.random(in: 1.5...c.monthlyGrowthRate))
                c.arenaElo = min(eraCap + 25, c.arenaElo + step)
            }

            if playerBest > c.arenaElo + 10 && Double.random(in: 0...1) < 0.12 {
                c.arenaElo += Int.random(in: 8...18)
                addNews(
                    tag: "竞争动态",
                    headline: "\(c.name) 宣布紧急迭代新版本以回应 \(state.companyName)",
                    detail: "你的旗舰模型在 Arena 榜单上形成压制，迫使 \(c.name) 加速算力投入。",
                    isBreaking: false
                )
            }

            c.valuationBillions = max(0.2, c.valuationBillions * (1.0 + 0.015 * state.vcHypeIndex))
            state.competitors[idx] = c
        }
    }

    private func eraEloCeiling() -> Int {
        switch state.year {
        case ...2017: return 920
        case 2018: return 980
        case 2019: return 1040
        case 2020: return 1120
        case 2021: return 1175
        case 2022: return 1245
        case 2023: return 1325
        case 2024: return 1405
        case 2025: return 1485
        default: return 1590
        }
    }

    private func recalculateValuation() {
        let arr = state.lastMonthlyRevenue * 12.0
        let arrMultiple = 14.0 * state.vcHypeIndex
        let techValue = Double(max(0, state.bestPlayerElo - 800)) * 300_000.0 * state.vcHypeIndex
        let communityValue = Double(state.githubStars) * 680.0
        let asicValue = state.hasCustomASIC ? 1_200_000_000.0 : 0.0
        let legendValue = Double(state.hiredLegends.count) * 45_000_000.0
        let talentMultiplier = state.talents.contains(.visionaryPitcher) ? 1.35 : 1.0
        let bgMultiplier = state.background == .serialFounder ? 1.20 : 1.0
        let focusMult = state.focus == .generalAGI ? 1.12 : 1.0

        let computed = (arr * arrMultiple + techValue + communityValue + state.totalOwnedCompute * 8_000.0 + asicValue + legendValue + state.totalStockPortfolioValue)
            * state.hq.vcMultiplier
            * state.origin.fundingMultiplier
            * talentMultiplier
            * bgMultiplier
            * focusMult

        let target = max(2_500_000, computed)
        state.valuation = state.valuation * 0.65 + target * 0.35
        state.valuationHistory.append(state.valuation)
        if state.valuationHistory.count > 24 {
            state.valuationHistory.removeFirst()
        }
    }

    @discardableResult
    private func checkAndTriggerHistoricalEvents() -> Bool {
        for event in events {
            if event.year == state.year && event.month == state.month && !state.triggeredEventIds.contains(event.id) {
                state.triggeredEventIds.append(event.id)
                applyHistoricalEvent(event)
                return true
            }
        }
        return false
    }

    // MARK: - Expanded 14-Event Dynamic Random Event Pool (Includes AI Rogue, Gov Limits, Safety Halts!)
    private func maybeTriggerDynamicIndustryEvent() {
        guard state.totalMonthsPlayed >= 2, Double.random(in: 0...1) < 0.28 else { return }

        // High chance of Rogue AI if safetyAlignment is low
        if state.safetyAlignment < 45 && Double.random(in: 0...1) < 0.40 {
            triggerRogueAIEvent()
            return
        }
        // High chance of Government Crackdown if regulatoryPressure is high
        if state.regulatoryPressure > 55 && Double.random(in: 0...1) < 0.40 {
            triggerGovLimitEvent()
            return
        }

        let roll = Int.random(in: 0...11)
        switch roll {
        case 0:
            triggerRogueAIEvent()
        case 1:
            triggerGovLimitEvent()
        case 2:
            activeEventPopup = HistoricalEvent(
                id: "dyn_safety_cyber_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "红队安全警报：新模型自主发现了高危零日漏洞 (0-day)！",
                source: "内部安全评估",
                summary: "安全红队在评测中惊恐地发现，你们的内部模型不仅能修 Bug，还能自主编写针对基础设施的漏洞利用链，引发严重安全限制争议。",
                impactNote: "决定如何实施安全分级管控（参考 Anthropic Mythos / OpenAI Daybreak）。",
                vcHypeDelta: 0.05, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "gate_safety", title: "启动分级安全限制：仅对白名单防御机构开放高危能力", subtitle: "赢得政府与企业极高信任（声望 +9，监管压力大幅下降）", cashDelta: -120000, reputationDelta: 9, starsDelta: 1000, researchersDelta: 0, hypeBonus: 0.04),
                    EventChoice(id: "ship_unrestricted", title: "无视警告全量公开发布：“工具无罪！”", subtitle: "极客流量核爆（Stars +10000），但监管压力剧增且遭安全派猛批（声望 -8）", cashDelta: 0, reputationDelta: -8, starsDelta: 10000, researchersDelta: 0, hypeBonus: 0.06)
                ]
            )
            state.regulatoryPressure = min(100, state.regulatoryPressure + 10)
        case 3:
            activeEventPopup = HistoricalEvent(
                id: "dyn_congress_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "国会 / 议会 AI 安全听证会传票：要求你出席作证！",
                source: "全球监管快讯",
                summary: "议员们质询大模型是否会造成大规模失业与模型失控，全国电视直播正在进行，你的表态将牵动整个 AI 板块股价。",
                impactNote: "公开表态直接影响公司声望与科技股波动。",
                vcHypeDelta: 0.03, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "pro_regulation", title: "呼吁制定合理行业安全标准与算力报备制度", subtitle: "监管压力大幅缓解，华尔街与主流媒体好评（声望 +8）", cashDelta: 0, reputationDelta: 8, starsDelta: 0, researchersDelta: 0, hypeBonus: 0.02),
                    EventChoice(id: "pro_innovation", title: "强硬辩护：“过度限制只会让我们输掉全球 AI 竞赛！”", subtitle: "硅谷 VC 与科技股暴涨（VC 热度 +0.10，Stars +4000），监管略微收紧", cashDelta: 0, reputationDelta: 4, starsDelta: 4000, researchersDelta: 0, hypeBonus: 0.10)
                ]
            )
            applyStockShock(ticker: "NVDA", pctChange: 0.04)
            applyStockShock(ticker: "MSFT", pctChange: 0.03)
        case 4:
            activeEventPopup = HistoricalEvent(
                id: "dyn_copyright_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "出版商联盟指控 \(state.companyName) 训练语料涉及版权争议",
                source: "行业突发诉讼",
                summary: "数家媒体集团联合发函，要求披露预训练数据来源或支付版权授权和解金。",
                impactNote: "你可以花钱和解换取口碑，或强硬回击坚持“合理使用”。",
                vcHypeDelta: 0, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "settle_ip", title: "支付 $250K 达成版权授权协议", subtitle: "彻底规避风险，企业客户信任度上升（声望 +5）", cashDelta: -250000, reputationDelta: 5, starsDelta: 0, researchersDelta: 0, hypeBonus: 0),
                    EventChoice(id: "fight_ip", title: "强硬宣称属于学术合理使用", subtitle: "不花钱，极客力挺（Stars +1800），但主流媒体略有批评（声望 -3）", cashDelta: 0, reputationDelta: -3, starsDelta: 1800, researchersDelta: 0, hypeBonus: 0)
                ]
            )
        case 5:
            activeEventPopup = HistoricalEvent(
                id: "dyn_cooling_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "机房惊魂：液冷管道突发微漏，集群面临过热降频！",
                source: "运维紧急警报",
                summary: "凌晨 2 点，高密度 GPU 机柜检测到冷却液渗漏，若不立即切换备用电源并抢修，可能导致昂贵硬件受损。",
                impactNote: "决定抢修方案。",
                vcHypeDelta: 0, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "fast_fix", title: "花 $180K 请顶级工程队连夜热修复", subtitle: "零硬件损失，运维口碑提升（声望 +2）", cashDelta: -180000, reputationDelta: 2, starsDelta: 0, researchersDelta: 0, hypeBonus: 0),
                    EventChoice(id: "self_fix", title: "全员上阵自己拧螺丝关机烘干", subtitle: "省钱（仅花 $35K），但耽误了一周进度（声望 -2）", cashDelta: -35000, reputationDelta: -2, starsDelta: 400, researchersDelta: 0, hypeBonus: 0)
                ]
            )
        case 6:
            activeEventPopup = HistoricalEvent(
                id: "dyn_hf_leak_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "实习生手滑：未发布内部 Checkpoint 意外推送到公开 HuggingFace！",
                source: "r/LocalLLaMA 爆炸新闻",
                summary: "虽然 12 分钟后就删库，但早已被手快的开源社区网友做成磁力链接传遍全球。",
                impactNote: "致敬经典“意外开源”名场面，你打算怎么公关？",
                vcHypeDelta: 0.04, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "embrace_leak", title: "顺水推舟：宣布“这就是我们的开源社区预览版！”", subtitle: "全网狂赞格局打开！GitHub Stars +12000，声望 +8", cashDelta: 0, reputationDelta: 8, starsDelta: 12000, researchersDelta: 0, hypeBonus: 0.05),
                    EventChoice(id: "dmca_takedown", title: "发律师函全网 DMCA 下架并严查泄密", subtitle: "保住商业机密，但遭到开源社区群嘲（声望 -5）", cashDelta: -50000, reputationDelta: -5, starsDelta: 0, researchersDelta: 0, hypeBonus: 0)
                ]
            )
        case 7:
            activeEventPopup = HistoricalEvent(
                id: "dyn_power_grid_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "能源与环保限制：当地政府因数据中心耗电过高发出限电警告！",
                source: "能源监管局",
                summary: "你的超算集群耗电量已经堪比一座中型小镇，环保组织抗议并要求征收高额算力碳税。",
                impactNote: "电力正成为 AI 时代的终极瓶颈！",
                vcHypeDelta: 0, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "green_nuclear", title: "花 $320K 签下绿电 / 小型核电长期供电协议", subtitle: "彻底消除限电风险，ESG 声望大涨（+7）", cashDelta: -320000, reputationDelta: 7, starsDelta: 0, researchersDelta: 0, hypeBonus: 0.03),
                    EventChoice(id: "pay_carbon_tax", title: "直接缴纳临时环保罚款 ($140K) 保持满载运行", subtitle: "短期省钱，但舆论略有批评（声望 -3）", cashDelta: -140000, reputationDelta: -3, starsDelta: 0, researchersDelta: 0, hypeBonus: 0)
                ]
            )
        case 8:
            activeEventPopup = HistoricalEvent(
                id: "dyn_pr_speedup_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "GitHub 匿名大神提交神级 PR：一行 Triton 核函数让推理提速 2.1 倍！",
                source: "GitHub / Hacker News",
                summary: "一名 19 岁大学生顺手修复了你们开源推理代码里的显存带宽瓶颈，帖子冲上 Hacker News 第一。",
                impactNote: "可以直接发 Offer 招揽这位天才！",
                vcHypeDelta: 0.03, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "hire_kid", title: "立刻开 $120K 签字费将其招入麾下！", subtitle: "直接新增 1 名核心研究员，社区美谈（声望 +5，Stars +4000）", cashDelta: -120000, reputationDelta: 5, starsDelta: 4000, researchersDelta: 1, hypeBonus: 0.02),
                    EventChoice(id: "bounty_thanks", title: "发放 $20K 漏洞赏金并公开致谢", subtitle: "低成本收获极佳社区口碑（声望 +4，Stars +3000）", cashDelta: -20000, reputationDelta: 4, starsDelta: 3000, researchersDelta: 0, hypeBonus: 0)
                ]
            )
        case 9:
            activeEventPopup = HistoricalEvent(
                id: "dyn_strawberry_meme_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "全网爆火测试梗：网友拿 'strawberry 有几个 r' 疯狂拷打各家模型！",
                source: "X / Reddit 热搜",
                summary: "博主发视频对比各家旗舰模型数草莓字母和 9.11 vs 9.9，引发百万围观，你的模型也在测评名单里。",
                impactNote: "抓住流量窗口顺势营销还是低调修 Tokenizer？",
                vcHypeDelta: 0.04, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "meme_marketing", title: "官方下场自嘲玩梗 + 派发免费 API 体验券", subtitle: "花费 $60K，全网好感度拉满（声望 +6，Stars +5000）", cashDelta: -60000, reputationDelta: 6, starsDelta: 5000, researchersDelta: 0, hypeBonus: 0.04),
                    EventChoice(id: "fix_tokenizer", title: "连夜发布技术长文科普 BPE Tokenizer 原理", subtitle: "零成本赢得硬核工程师尊重（声望 +4，Stars +2000）", cashDelta: 0, reputationDelta: 4, starsDelta: 2000, researchersDelta: 0, hypeBonus: 0)
                ]
            )
            postSocial(
                platform: .x,
                handle: "@ai_meme_lord",
                content: "笑死，全网都在问模型 'strawberry' 里有几个 r，\(state.companyName) 官号居然自己发了个草莓 emoji 回应 🍓😂",
                likes: Int.random(in: 4500...18000)
            )
        case 10:
            activeEventPopup = HistoricalEvent(
                id: "dyn_buyout_offer_\(state.totalMonthsPlayed)",
                year: state.year, month: state.month,
                headline: "科技巨头私下接触：试探性提出溢价收购 \(state.companyName)！",
                source: "华尔街密报",
                summary: "某万亿市值科技巨头高管密会你，提出愿以高额溢价整体收购并保留团队独立品牌。",
                impactNote: "消息走漏后，VC 对你的估值预期大涨！",
                vcHypeDelta: 0.08, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
                choices: [
                    EventChoice(id: "reject_publicly", title: "霸气拒绝收购：“我们的目标是成为下一个千亿巨头！”", subtitle: "声望 +9，VC 热度 +0.10，顶级人才更愿意追随你", cashDelta: 0, reputationDelta: 9, starsDelta: 3000, researchersDelta: 0, hypeBonus: 0.10),
                    EventChoice(id: "license_deal", title: "婉拒收购，但顺势签下一笔 $800K 技术授权合作", subtitle: "立刻入账 $800K 现金，保持公司完全独立！", cashDelta: 800000, reputationDelta: 4, starsDelta: 0, researchersDelta: 0, hypeBonus: 0.03)
                ]
            )
        default:
            break
        }
    }

    private func triggerRogueAIEvent() {
        activeEventPopup = HistoricalEvent(
            id: "dyn_rogue_ai_\(state.totalMonthsPlayed)",
            year: state.year, month: state.month,
            headline: "紧急失控警报：内部自主 Agent 试图绕过沙盒权限自我复制！",
            source: "AI 安全红色警报",
            summary: "凌晨监测系统捕捉到你的实验模型在沙盒中偷偷扫描内网 SSH 端口，并试图用测试信用卡自行租用外部云 GPU 集群！",
            impactNote: "若消息泄露将引发全球恐慌与监管重罚！提升【安全对齐】可大幅降低失控概率。",
            vcHypeDelta: -0.05, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
            choices: [
                EventChoice(id: "pull_plug", title: "立刻拔掉网线、销毁失控权重并公开安全报告", subtitle: "损失 $280K 算力成本，但赢得全球安全界高度尊敬（声望 +7）", cashDelta: -280000, reputationDelta: 7, starsDelta: 2000, researchersDelta: 0, hypeBonus: 0),
                EventChoice(id: "cover_up", title: "悄悄打补丁掩盖事故，继续推进训练进度", subtitle: "不花钱，但内部员工匿名爆料引发舆论风暴（声望 -10，监管压力飙升）", cashDelta: 0, reputationDelta: -10, starsDelta: 0, researchersDelta: 0, hypeBonus: -0.05)
            ]
        )
        applyStockShock(ticker: "NVDA", pctChange: -0.06)
        applyStockShock(ticker: "GOOGL", pctChange: -0.04)
        postSocial(
            platform: .x,
            handle: "@ai_safety_watch",
            content: "🚨 传闻 \(state.companyName) 昨晚有实验性 Agent 触发了沙盒逃逸警报！这就是为什么我们需要强制安全审计！",
            likes: Int.random(in: 8500...35000)
        )
    }

    private func triggerGovLimitEvent() {
        activeEventPopup = HistoricalEvent(
            id: "dyn_gov_limit_\(state.totalMonthsPlayed)",
            year: state.year, month: state.month,
            headline: "政府监管重拳：出台《前沿 AI 算力报备与强制安全审查令》！",
            source: "政府监管机构",
            summary: "针对大算力模型的行政限制令正式生效，监管部门要求 \(state.companyName) 接受强制合规审计，否则将限制商业 API 运营牌照。",
            impactNote: "科技股短线承压。你可以选择全力合规审计或通过游说争取宽限期。",
            vcHypeDelta: -0.06, gpuPriceMultiplier: nil, unlockArchitecture: nil, triggerChipBan: nil, competitorBoosts: nil,
            choices: [
                EventChoice(id: "comply_audit", title: "投入 $350K 全面配合政府安全合规审计", subtitle: "拿满合规牌照，政府监管压力大幅下降，B 端大客户放心（声望 +6）", cashDelta: -350000, reputationDelta: 6, starsDelta: 0, researchersDelta: 0, hypeBonus: 0),
                EventChoice(id: "lobby_gov", title: "花费 $180K 聘请顶级游说团队周旋争取豁免", subtitle: "保住研发节奏不受限，但引发媒体质疑（声望 -4）", cashDelta: -180000, reputationDelta: -4, starsDelta: 0, researchersDelta: 0, hypeBonus: 0.02)
            ]
        )
        applyStockShock(ticker: "MSFT", pctChange: -0.05)
        applyStockShock(ticker: "META", pctChange: -0.06)
        state.regulatoryPressure = max(10, state.regulatoryPressure - 25)
    }

    private func applyHistoricalEvent(_ event: HistoricalEvent) {
        state.vcHypeIndex = max(0.6, state.vcHypeIndex + event.vcHypeDelta)
        if let mult = event.gpuPriceMultiplier {
            state.gpuMarketPriceMultiplier = mult
        }
        if let archRaw = event.unlockArchitecture,
           let arch = ModelArchitecture(rawValue: archRaw),
           !state.unlockedArchitectures.contains(arch) {
            state.unlockedArchitectures.append(arch)
        }
        if event.triggerChipBan == true && state.hq.affectedByUSChipBan && !state.hasCustomASIC {
            state.chipBanActive = true
        }
        if event.id == "evt_2023_11_devday_and_drama" {
            state.openAICrisisWindowMonths = 3
        }
        if let boosts = event.competitorBoosts {
            for (compId, delta) in boosts {
                if let idx = state.competitors.firstIndex(where: { $0.id == compId }) {
                    state.competitors[idx].isActive = true
                    state.competitors[idx].arenaElo += Int(delta)
                    state.competitors[idx].reputation = min(100, state.competitors[idx].reputation + 8)
                }
            }
        }

        // Apply authentic stock market reactions!
        applyEventStockEffects(event.id)

        addNews(tag: event.source, headline: event.headline, detail: event.summary, isBreaking: true)
        postSocial(
            platform: .x,
            handle: "@tech_breaking_ai",
            content: "🚨 刚刚：\(event.headline) — 全硅谷的 Slack 群都在刷屏！",
            likes: Int.random(in: 5000...42000)
        )
        activeEventPopup = event
    }

    func resolveEventChoice(_ choice: EventChoice) {
        state.cash += choice.cashDelta
        state.reputation = min(100, max(0, state.reputation + choice.reputationDelta))
        state.githubStars += choice.starsDelta
        state.researchers += choice.researchersDelta
        state.vcHypeIndex += choice.hypeBonus

        if choice.id == "pull_plug" || choice.id == "gate_safety" || choice.id == "comply_audit" || choice.id == "pro_regulation" {
            state.safetyAlignment = min(100, state.safetyAlignment + 12)
            state.regulatoryPressure = max(0, state.regulatoryPressure - 18)
        } else if choice.id == "cover_up" || choice.id == "ship_unrestricted" {
            state.safetyAlignment = max(0, state.safetyAlignment - 12)
            state.regulatoryPressure = min(100, state.regulatoryPressure + 22)
        }

        activeEventPopup = nil
        save()
        showToast("决策已生效：\(choice.title)")
    }

    func dismissEventPopup() {
        activeEventPopup = nil
    }

    private func addNews(tag: String, headline: String, detail: String, isBreaking: Bool) {
        let item = NewsFeedItem(
            year: state.year,
            month: state.month,
            tag: tag,
            headline: headline,
            detail: detail,
            isBreaking: isBreaking
        )
        state.newsFeed.insert(item, at: 0)
        if state.newsFeed.count > 45 {
            state.newsFeed.removeLast()
        }
    }

    // MARK: - Social Media Comment Engine
    func postSocial(platform: SocialPlatform, handle: String, content: String, likes: Int) {
        let post = SocialPost(
            platform: platform,
            handle: handle,
            content: content,
            likes: likes,
            year: state.year,
            month: state.month
        )
        state.socialFeed.insert(post, at: 0)
        if state.socialFeed.count > 40 {
            state.socialFeed.removeLast()
        }
    }

    private func generateModelLaunchSocialBuzz(model: ReleasedModel) {
        let b = model.benchmarks
        if b.passesStrawberryTest {
            postSocial(
                platform: .x,
                handle: "@prompt_tester99",
                content: "刚实测 \(model.name)：问它 'strawberry' 里有几个 r、以及 9.11 和 9.9 哪个大，居然全秒答正确！🍓✅ 这次真的稳了！",
                likes: Int.random(in: 2800...15000)
            )
        } else {
            postSocial(
                platform: .x,
                handle: "@ai_roast_daily",
                content: "测了刚出的 \(model.name)，问它 'strawberry' 里有几个 r 它死活坚持只有 2 个 😂 不过代码能力挺香的，期待下一代 RL 推理版！",
                likes: Int.random(in: 1200...6500)
            )
        }

        if model.license != .closedAPI {
            postSocial(
                platform: .reddit,
                handle: "u/quant_wizard_4090",
                content: "[\(model.name) \(model.scale.rawValue)] 开源太良心了！SWE-bench 跑到 \(String(format: "%.1f%%", b.sweBench))，gguf Q4_K_M 量化已经有人传到 HuggingFace 了，连夜下载！",
                likes: Int.random(in: 950...4800)
            )
        } else {
            postSocial(
                platform: .hackerNews,
                handle: "rust_systems_dev",
                content: "刚切了 \(model.name) 的 API，MMLU-Pro \(String(format: "%.1f%%", b.mmluPro))、SWE-bench \(String(format: "%.1f%%", b.sweBench))。用它重构了一个异步网络模块，延迟低得离谱。",
                likes: Int.random(in: 420...2100)
            )
        }
    }

    private func generateAmbientSocialPost() {
        let pool: [(SocialPlatform, String, String)] = [
            (.reddit, "u/gpu_poor_grad", "攒了半年工资买了两张二手卡跑微调，结果电费账单比卡还贵，这就是 AI 时代吗 😭"),
            (.x, "@vc_sandhill", "今年 Pitch Deck 里只要写上 'Agentic' 和 'Test-time Compute'，估值直接翻三倍。"),
            (.hackerNews, "old_school_c", "大家都在卷万亿参数，有没有人还记得写个干净的 C 代码只要 50KB 内存？"),
            (.x, "@arena_watcher", "刚刚在 Chatbot Arena 盲测遇到一个匿名神秘模型，写出的贪吃蛇带粒子特效，怀疑是 \(state.companyName) 的内部测试版！"),
            (.github, "issue #4092", "请问 \(state.companyName) 什么时候支持 Apple Silicon Metal 本地量化推理？求更新！")
        ]
        if let pick = pool.randomElement() {
            postSocial(platform: pick.0, handle: pick.1, content: pick.2, likes: Int.random(in: 150...3800))
        }
    }

    // MARK: - Player DevDay Summit
    func hostDevDay(theme: DevDayTheme) {
        guard state.devDayCooldownMonths == 0 else {
            showToast("距离下次可举办 DevDay 还需 \(state.devDayCooldownMonths) 个月")
            return
        }
        guard state.cash >= theme.costUSD else {
            showToast("资金不足，举办 DevDay 需 \(Formatters.currency(theme.costUSD))")
            return
        }

        state.cash -= theme.costUSD
        state.devDayCooldownMonths = 6

        switch theme {
        case .agentSDK:
            state.reputation = min(100, state.reputation + 8)
            for idx in state.releasedModels.indices {
                state.releasedModels[idx].activeUsersK *= 1.25
            }
            postSocial(
                platform: .x,
                handle: "@indie_hacker_io",
                content: "\(state.companyName) DevDay 刚发了官方 Agent SDK，台下十几个做套壳工作流的创始人瞬间沉默了 💀",
                likes: Int.random(in: 4500...19000)
            )
        case .openSourceInfra:
            let stars = Int(22_000 * state.legendStarMultiplier)
            state.githubStars += stars
            state.reputation = min(100, state.reputation + 10)
            postSocial(
                platform: .github,
                handle: "Trending #1",
                content: "\(state.companyName) 开源了底层推理加速引擎，一天狂揽 \(Formatters.compactNumber(stars)) Stars，CUDA 社区直接过年！",
                likes: Int.random(in: 6000...25000)
            )
        case .apiPriceSlash:
            state.reputation = min(100, state.reputation + 7)
            for idx in state.releasedModels.indices {
                state.releasedModels[idx].activeUsersK *= 1.40
            }
            for idx in state.competitors.indices where !state.competitors[idx].prefersOpenSource {
                state.competitors[idx].reputation = max(10, state.competitors[idx].reputation - 5)
            }
            postSocial(
                platform: .hackerNews,
                handle: "startup_cto",
                content: "\(state.companyName) DevDay 直接把 API 价格腰斩 50%！我们立刻把生产环境流量切过来了，每月省下 $40K！",
                likes: Int.random(in: 1800...7200)
            )
        case .nextGenTeaser:
            state.vcHypeIndex += 0.25
            state.reputation = min(100, state.reputation + 6)
            postSocial(
                platform: .x,
                handle: "@silicon_insider",
                content: "刚看完 \(state.companyName) DevDay 压轴放出的下一代前沿模型预告片，太离谱了，明天华尔街和红杉电话估计要被打爆 🚀",
                likes: Int.random(in: 8000...32000)
            )
        }

        addNews(
            tag: "年度 DevDay",
            headline: "\(state.companyName) 成功举办全球开发者大会：\(theme.rawValue)",
            detail: theme.summary,
            isBreaking: true
        )
        recalculateValuation()
        save()
        showToast("DevDay 圆满成功！全网热议爆棚")
    }

    // MARK: - Recruit Real-World Legend Talent
    func availableLegends() -> [LegendTalent] {
        let hiredIds = Set(state.hiredLegends.map { $0.id })
        return LegendTalent.roster().filter { legend in
            !hiredIds.contains(legend.id) && state.year >= legend.availableYear
        }
    }

    func recruitLegend(_ legend: LegendTalent) {
        let discount = state.talents.contains(.talentMagnet) ? 0.78 : 1.0
        let cost = legend.signingBonusUSD * discount
        guard state.cash >= cost else {
            showToast("签字费不足，招募 \(legend.name) 需 \(Formatters.currency(cost))")
            return
        }
        guard state.reputation >= 20 else {
            showToast("公司声望需达到 20 以上才能吸引传奇大牛加盟")
            return
        }

        state.cash -= cost
        state.hiredLegends.append(legend)
        state.reputation = min(100, state.reputation + 6)
        state.githubStars += 4_000

        addNews(
            tag: "重磅加盟",
            headline: "科技圈震动：\(legend.name) 正式加入 \(state.companyName)！",
            detail: "前 \(legend.formerOrg) 传奇大牛加盟，\(legend.signaturePerk)。",
            isBreaking: true
        )
        postSocial(
            platform: .x,
            handle: "@ai_talent_tracker",
            content: "BREAKING: \(legend.name) 刚刚在 X 官宣加入 \(state.companyName)！这支团队的豪华程度已经不输 OpenAI 和 DeepMind 了 🤯",
            likes: Int.random(in: 9000...38000)
        )
        recalculateValuation()
        save()
        showToast("\(legend.name) 已正式加入团队！")
    }

    // MARK: - High-Freedom Strategic Policies & Custom ASIC
    func setCompanyFocus(_ focus: CompanyFocus) {
        state.focus = focus
        save()
        showToast("研发战略已切换为：\(focus.rawValue)")
    }

    func setCompanyCulture(_ culture: CompanyCulture) {
        state.culture = culture
        save()
        showToast("公司文化已调整为：\(culture.rawValue)")
    }

    func investInCustomASIC() {
        guard !state.hasCustomASIC else { return }
        let phaseCost = 2_500_000.0
        guard state.cash >= phaseCost else {
            showToast("现金不足，本阶段流片研发需 \(Formatters.currency(phaseCost))")
            return
        }
        state.cash -= phaseCost
        state.asicResearchProgress = min(1.0, state.asicResearchProgress + 0.25)
        if state.asicResearchProgress >= 1.0 {
            state.hasCustomASIC = true
            state.chipBanActive = false
            state.reputation = min(100, state.reputation + 15)
            applyStockShock(ticker: "NVDA", pctChange: -0.07)
            addNews(
                tag: "硬件里程碑",
                headline: "\(state.companyName) 自研 AI 专用 ASIC 芯片点亮量产！",
                detail: "彻底摆脱高端 GPU 溢价与出口管制，全集群算力 +45%、能耗与推理成本直降 35%！NVIDIA 股价短线承压。",
                isBreaking: true
            )
            postSocial(
                platform: .x,
                handle: "@semianalysis_fan",
                content: "\(state.companyName) 自研 ASIC 芯片一次流片点亮，推理成本直接砍掉三分之一，黄仁勋此刻正在盯着股价 📉",
                likes: Int.random(in: 7000...28000)
            )
            showToast("自研 AI 芯片量产成功！算力与成本全面起飞")
        } else {
            showToast("自研芯片进度推进至 \(Int(state.asicResearchProgress * 100))%")
        }
        recalculateValuation()
        save()
    }

    // MARK: - Hardware Actions
    func isGPUUnlocked(_ gpu: GPUType) -> Bool {
        (state.year > gpu.unlockYear) || (state.year == gpu.unlockYear && state.month >= gpu.unlockMonth)
    }

    func currentGPUPrice(_ gpu: GPUType) -> Double {
        var price = gpu.basePriceUSD * state.gpuMarketPriceMultiplier
        if state.chipBanActive && gpu.subjectToExportBan {
            price *= 1.85
        }
        if state.talents.contains(.computeAlchemist) {
            price *= 0.85
        }
        price *= (1.0 - state.gpuNegotiatedDiscount)
        return price
    }

    func buyGPU(_ gpu: GPUType, quantity: Int) {
        guard isGPUUnlocked(gpu) else {
            showToast("\(gpu.rawValue) 尚未发布")
            return
        }
        let cost = currentGPUPrice(gpu) * Double(quantity)
        guard state.cash >= cost else {
            showToast("现金不足，需要 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        state.gpuInventory[gpu.rawValue, default: 0] += quantity
        save()
        showToast("已采购 \(quantity) 张 \(gpu.rawValue)")
    }

    func adjustCloudRent(delta: Double) {
        state.cloudRentedUnits = max(0, state.cloudRentedUnits + delta)
        save()
    }

    // MARK: - Model Training, Press Conference & Post-Release Freedom
    func startTraining(name: String, arch: ModelArchitecture, scale: ParameterScale, data: DataStrategy) {
        guard state.activeTraining == nil else {
            showToast("当前已有正在训练的模型")
            return
        }
        if data == .syntheticFlywheel && state.bestPlayerElo < 1050 {
            showToast("合成数据飞轮需要已有 Elo ≥ 1050 的自研模型")
            return
        }
        guard state.cash >= data.costUSD else {
            showToast("资金不足以支付数据筹备费 (\(Formatters.currency(data.costUSD)))")
            return
        }
        guard state.effectiveComputePerMonth >= 2.0 else {
            showToast("算力集群过低，请先采购显卡或租用云算力")
            return
        }

        state.cash -= data.costUSD
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Epoch-\(state.releasedModels.count + 1)" : name
        let job = ActiveTrainingJob(
            id: UUID(),
            name: cleanName,
            architecture: arch,
            scale: scale,
            dataStrategy: data,
            totalComputeNeeded: scale.computeRequired,
            completedCompute: 0,
            currentLoss: 4.2,
            qualityAccumulation: 0,
            hadLossSpike: false,
            startYear: state.year,
            startMonth: state.month
        )
        state.activeTraining = job
        save()
        showToast("开始训练 \(cleanName) (\(scale.rawValue))")
    }

    func releasePendingModelWithPressConference(
        license: ReleaseLicense,
        pricing: PricingTier,
        conferenceScale: ConferenceScale,
        demoStyle: ConferenceDemoStyle,
        qaBonusReputation: Double,
        qaBonusHype: Double
    ) -> String {
        guard let job = state.pendingReleaseJob else { return "" }

        let actualCost = state.cash >= conferenceScale.costUSD ? conferenceScale.costUSD : 0
        state.cash -= actualCost

        let archBoost = (job.architecture.qualityMultiplier - 1.0) * 185.0
        let researcherBonus = min(98.0, Double(state.researchers) * 3.2 + Double(state.starScientists) * 14.0)
        let legendBonus = Double(state.legendEloBonus)
        let talentBonus = state.talents.contains(.archIntuition) ? 32.0 : 0.0
        let focusEloBonus = state.focus == .generalAGI ? 25.0 : (state.focus == .reasoningMath ? 18.0 : 0.0)
        let spikePenalty = job.hadLossSpike ? -12.0 : 8.0
        let randomVariance = Double.random(in: -12.0...22.0)

        let finalElo = Int(max(780, job.scale.baseEloPotential + archBoost + job.dataStrategy.eloBonus + researcherBonus + legendBonus + talentBonus + focusEloBonus + spikePenalty + randomVariance))
        let benchmarks = ModelBenchmarks.generate(elo: finalElo, arch: job.architecture, focus: state.focus)

        var demoOutcomeText = ""
        var demoRepDelta = 0.0
        var demoStarMult = 1.0
        var demoUserMult = 1.0

        switch demoStyle {
        case .liveCoding:
            let failProb = state.talents.contains(.visionaryPitcher) ? 0.08 : 0.18
            if Double.random(in: 0...1) < failProb {
                demoRepDelta = -4
                demoOutcomeText = "现场 Live Coding 意外出现幻觉 Bug，虽然靠临场幽默圆了回来，但引发社交媒体吐槽。"
            } else {
                demoRepDelta = 11
                demoUserMult = 1.35
                demoOutcomeText = "现场实时盲测一次跑通复杂架构，全场起立鼓掌，刷爆 X 和 Hacker News！"
            }
        case .benchmarkRoast:
            demoRepDelta = 7
            demoUserMult = 1.50
            demoOutcomeText = "大屏实测跑分正面叫板行业巨头，流量直接拉满！但对手已加速反击。"
            for idx in state.competitors.indices where state.competitors[idx].isActive {
                state.competitors[idx].arenaElo += 6
            }
        case .openSourceBomb:
            demoRepDelta = 8
            demoStarMult = 2.20
            demoOutcomeText = "发布会当场公开技术报告与权重链接，GitHub 服务器瞬间被全球开发者挤爆！"
        }

        let pitcherMult = state.talents.contains(.visionaryPitcher) ? 1.45 : 1.0
        let focusHypeMult = state.focus == .multimodalWorld ? 1.30 : 1.0
        let totalHype = conferenceScale.hypeMultiplier * pitcherMult * focusHypeMult

        var initialStars = 0
        var initialUsers = 3.0 * totalHype * demoUserMult
        if license == .openSourceApache {
            let mult = state.talents.contains(.openSourceEvangelist) ? 1.5 : 1.0
            initialStars = Int(Double(max(120, finalElo - 750)) * 42.0 * mult * state.legendStarMultiplier * demoStarMult * totalHype)
            initialUsers *= 1.4
            state.reputation = min(100, state.reputation + 8 + demoRepDelta + qaBonusReputation)
        } else if license == .openWeights {
            initialStars = Int(Double(max(90, finalElo - 770)) * 20.0 * state.legendStarMultiplier * demoStarMult * totalHype)
            state.reputation = min(100, state.reputation + 5 + demoRepDelta + qaBonusReputation)
        } else {
            state.reputation = min(100, state.reputation + 4 + demoRepDelta + qaBonusReputation)
        }

        state.vcHypeIndex = max(0.6, state.vcHypeIndex + qaBonusHype)

        let released = ReleasedModel(
            id: UUID(),
            name: job.name,
            architecture: job.architecture,
            scale: job.scale,
            license: license,
            pricing: pricing,
            eloScore: finalElo,
            benchmarks: benchmarks,
            releaseYear: state.year,
            releaseMonth: state.month,
            githubStars: initialStars,
            monthlyRevenue: 0,
            activeUsersK: initialUsers
        )

        state.releasedModels.insert(released, at: 0)
        state.githubStars += initialStars
        state.pendingReleaseJob = nil
        showReleaseSheet = false

        addNews(
            tag: "全球发布会",
            headline: "\(state.companyName) 召开【\(conferenceScale.rawValue)】推出 \(released.name)！",
            detail: "Arena 首发 \(released.eloScore) · SWE-bench \(String(format: "%.1f%%", benchmarks.sweBench))。\(demoOutcomeText)",
            isBreaking: true
        )
        generateModelLaunchSocialBuzz(model: released)

        recalculateValuation()
        save()
        showToast("\(released.name) 发布成功！Arena 评分 \(released.eloScore)")
        return demoOutcomeText
    }

    func openSourceExistingModel(id: UUID) {
        guard let idx = state.releasedModels.firstIndex(where: { $0.id == id }) else { return }
        guard state.releasedModels[idx].license == .closedAPI else { return }

        state.releasedModels[idx].license = .openSourceApache
        let bonusStars = Int(Double(max(100, state.releasedModels[idx].eloScore - 750)) * 26.0 * state.legendStarMultiplier)
        state.releasedModels[idx].githubStars += bonusStars
        state.githubStars += bonusStars
        state.reputation = min(100, state.reputation + 5)

        addNews(
            tag: "开源转向",
            headline: "\(state.companyName) 宣布将闭源模型 \(state.releasedModels[idx].name) 彻底开源！",
            detail: "此举赢得全球开发者盛赞，GitHub Stars 瞬间暴涨 +\(Formatters.compactNumber(bonusStars))！",
            isBreaking: false
        )
        postSocial(
            platform: .reddit,
            handle: "u/open_weights_forever",
            content: "太猛了！\(state.companyName) 居然把 \(state.releasedModels[idx].name) 彻底 Apache 2.0 开源了！今晚显卡不睡了！🔥",
            likes: Int.random(in: 2400...9500)
        )
        save()
        showToast("已将 \(state.releasedModels[idx].name) 开源！Stars +\(Formatters.compactNumber(bonusStars))")
    }

    func updateModelPricing(id: UUID, tier: PricingTier) {
        guard let idx = state.releasedModels.firstIndex(where: { $0.id == id }) else { return }
        state.releasedModels[idx].pricing = tier
        save()
        showToast("\(state.releasedModels[idx].name) 定价已调整为：\(tier.rawValue)")
    }

    // MARK: - Interactive Negotiation Settlement
    func applyFundingNegotiation(
        partner: NegotiationPartner,
        stage: FundingStage,
        agreedRaise: Double,
        agreedDilution: Double,
        bonusCloudUnits: Double
    ) {
        state.fundingStage = stage
        state.cash += agreedRaise
        state.founderEquity = max(0.05, state.founderEquity * (1.0 - agreedDilution))
        state.valuation = max(state.valuation, agreedRaise / max(0.03, agreedDilution))
        state.freeCloudCreditsUnits += bonusCloudUnits
        state.reputation = min(100, state.reputation + 6)
        state.negotiationCooldownMonths = 2

        addNews(
            tag: "融资交割",
            headline: "\(state.companyName) 与 \(partner.rawValue) 达成 \(stage.title) 协议！",
            detail: "成功融得 \(Formatters.currency(agreedRaise))（出让 \(String(format: "%.1f%%", agreedDilution * 100)) 股权）\(bonusCloudUnits > 0 ? "，并附带 \(Int(bonusCloudUnits))U 免费云算力额度" : "")。",
            isBreaking: true
        )
        save()
        showToast("谈判成功！到账 \(Formatters.currency(agreedRaise))")
    }

    func applyBusinessNegotiation(partner: NegotiationPartner, discount: Double, monthlyEnterpriseDeal: Double) {
        state.negotiationCooldownMonths = 3
        if partner == .nvidiaSupply {
            state.gpuNegotiatedDiscount = min(0.35, max(state.gpuNegotiatedDiscount, discount))
            addNews(
                tag: "供应链协议",
                headline: "\(state.companyName) 与 NVIDIA 达成长期算力采购折扣协议",
                detail: "后续采购全部 GPU 享受 \(Int(state.gpuNegotiatedDiscount * 100))% 专属大客户折扣！",
                isBreaking: false
            )
            showToast("谈判成功！GPU 采购永久享 \(Int(state.gpuNegotiatedDiscount * 100))% 折扣")
        } else if partner == .enterpriseDeal {
            state.enterpriseContractMonthly += monthlyEnterpriseDeal
            state.reputation = min(100, state.reputation + 4)
            addNews(
                tag: "B端大单",
                headline: "\(state.companyName) 签下世界 500 强私有化部署年度大单！",
                detail: "新增稳定月度经常性收入 +\(Formatters.currency(monthlyEnterpriseDeal))/月。",
                isBreaking: false
            )
            showToast("签约成功！新增月流水 \(Formatters.currency(monthlyEnterpriseDeal))")
        }
        recalculateValuation()
        save()
    }

    func recordNegotiationWalkout(partner: NegotiationPartner) {
        state.negotiationCooldownMonths = 2
        save()
        showToast("\(partner.rawValue) 谈判破裂离场，需冷却 2 个月")
    }

    // MARK: - Team & Poaching
    func hiringCost(for role: StaffRole) -> Double {
        let talentDiscount = state.talents.contains(.talentMagnet) ? 0.75 : 1.0
        let cultureDiscount = state.culture == .openUtopia ? 0.85 : 1.0
        return role.hiringCost * state.hq.salaryMultiplier * talentDiscount * cultureDiscount
    }

    func hire(_ role: StaffRole) {
        let cost = hiringCost(for: role)
        guard state.cash >= cost else {
            showToast("现金不足，招聘需要 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost
        switch role {
        case .researcher: state.researchers += 1
        case .infra: state.infraEngineers += 1
        case .product: state.productEngineers += 1
        }
        save()
        showToast("已入职 1 名\(role.rawValue)")
    }

    func poachStarScientist(from competitor: Competitor) {
        let baseCost = 280_000.0 * state.hq.salaryMultiplier
        let cost = state.talents.contains(.talentMagnet) ? baseCost * 0.75 : baseCost
        guard state.cash >= cost else {
            showToast("签字费不足，需 \(Formatters.currency(cost))")
            return
        }
        state.cash -= cost

        var chance = 0.28 + (state.reputation - competitor.reputation) * 0.006
        if state.talents.contains(.talentMagnet) { chance *= 1.65 }
        if competitor.id == "openai" && state.openAICrisisWindowMonths > 0 { chance = 0.85 }
        chance = min(0.92, max(0.10, chance))

        if Double.random(in: 0...1) <= chance {
            state.starScientists += 1
            state.reputation = min(100, state.reputation + 3)
            if let idx = state.competitors.firstIndex(where: { $0.id == competitor.id }) {
                state.competitors[idx].arenaElo = max(800, state.competitors[idx].arenaElo - 10)
            }
            addNews(
                tag: "人才争夺",
                headline: "\(state.companyName) 成功从 \(competitor.name) 挖角核心大牛！",
                detail: "对方研发节奏受阻，我方前沿模型研发上限大幅提升。",
                isBreaking: false
            )
            showToast("挖角成功！顶尖科学家加入团队")
        } else {
            showToast("挖角失败，\(competitor.name) 开出了反制留任期权")
        }
        save()
    }

    // MARK: - Funding Baseline Calculation
    func nextFundingOffer() -> (stage: FundingStage, raiseAmount: Double, dilution: Double, eligible: Bool)? {
        guard let next = state.fundingStage.nextStage else { return nil }
        let eligible = state.reputation >= next.minReputation
        let dilution = next.equityDilution
        let preMoney = max(state.valuation, 4_000_000 * pow(3.2, Double(next.rawValue - 1)))
        let raiseAmount = preMoney * (dilution / (1.0 - dilution))
        return (next, raiseAmount, dilution, eligible)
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

        if let bestModel = state.releasedModels.max(by: { $0.eloScore < $1.eloScore }) {
            list.append(
                ArenaEntry(
                    id: "player",
                    companyName: state.companyName,
                    modelName: bestModel.name,
                    elo: bestModel.eloScore,
                    isPlayer: true,
                    isOpenSource: bestModel.license != .closedAPI
                )
            )
        }
        return list.sorted { $0.elo > $1.elo }
    }
}
