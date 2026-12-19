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
    private let saveKey = "epoch_zero_save_v1"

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
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) { [weak self] in
            if self?.toastMessage == message {
                self?.toastMessage = nil
            }
        }
    }

    // MARK: - Start New Campaign
    func startNewGame(
        companyName: String,
        founderName: String,
        origin: FounderOrigin,
        background: FounderBackground,
        hq: HQLocation,
        talents: [FounderTalent]
    ) {
        var fresh = GameState()
        fresh.isStarted = true
        fresh.companyName = companyName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Apex Intelligence" : companyName
        fresh.founderName = founderName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Founder" : founderName
        fresh.origin = origin
        fresh.background = background
        fresh.hq = hq
        fresh.talents = Array(talents.prefix(2))

        fresh.cash = background.startingCash
        fresh.reputation = background.startingReputation
        fresh.githubStars = background.startingStars
        fresh.valuation = max(3_000_000, background.startingCash * 4.5)
        fresh.valuationHistory = [fresh.valuation]
        fresh.gpuInventory = [GPUType.gtx1080Ti.rawValue: 4]

        if background == .bigTechResearcher {
            fresh.researchers = 3
        } else if background == .openSourceLegend {
            fresh.infraEngineers = 2
        }

        state = fresh
        checkAndTriggerHistoricalEvents()
        save()
    }

    // MARK: - Turn Progression (1 Month)
    func advanceMonth() {
        guard !state.isBankrupt else { return }

        // Advance calendar
        state.totalMonthsPlayed += 1
        if state.month == 12 {
            state.month = 1
            state.year += 1
        } else {
            state.month += 1
        }

        if state.openAICrisisWindowMonths > 0 {
            state.openAICrisisWindowMonths -= 1
        }

        // 1. Activate era-appropriate competitors
        activateCompetitorsIfDue()

        // 2. Progress active model training
        progressTrainingJob()

        // 3. Calculate revenue & expenses
        let monthlyRev = calculateMonthlyRevenue()
        let monthlyExp = state.estimatedMonthlyBurn
        state.lastMonthlyRevenue = monthlyRev
        state.lastMonthlyExpense = monthlyExp
        state.cash += (monthlyRev - monthlyExp)

        // 4. Competitor dynamic evolution
        updateCompetitors()

        // 5. Recalculate company valuation
        recalculateValuation()

        // 6. Trigger real historical news events
        checkAndTriggerHistoricalEvents()

        // 7. Check Bankruptcy or AGI Milestone
        if state.cash < -250_000 {
            state.isBankrupt = true
        }
        if state.bestPlayerElo >= 1450 && state.valuation >= 50_000_000_000 {
            state.achievedAGI = true
        }

        save()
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

        let computeDone = state.effectiveComputePerMonth * job.architecture.computeEfficiency * state.hq.engineeringSpeedMultiplier
        job.completedCompute += computeDone

        // Loss decay curve
        let progress = job.progress
        let baseLoss = max(0.85, 4.2 * exp(-2.3 * progress))

        // Risk of loss spike (mitigated by infra engineers and archIntuition)
        let spikeChance = max(0.02, 0.14 - Double(state.infraEngineers) * 0.012 - (state.talents.contains(.archIntuition) ? 0.05 : 0.0))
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
        } else {
            job.currentLoss = baseLoss
        }

        // Accumulate research quality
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
        var totalRev: Double = 0

        for idx in state.releasedModels.indices {
            var model = state.releasedModels[idx]
            let competitiveness = max(0.15, 1.0 - Double(topMarketElo - model.eloScore) / 260.0)
            let productBonus = (1.0 + Double(state.productEngineers) * 0.05) * (state.talents.contains(.productGod) ? 1.30 : 1.0)
            let hypeFactor = max(0.7, state.vcHypeIndex)

            switch model.license {
            case .closedAPI:
                // High MRR from API tokens & SaaS subscriptions
                let growth = (competitiveness * 14.0 * model.pricing.growthMultiplier * hypeFactor) - 3.5
                model.activeUsersK = max(0.5, model.activeUsersK + growth)
                let rev = model.activeUsersK * 1_650.0 * model.pricing.revenueMultiplier * productBonus * competitiveness
                model.monthlyRevenue = max(0, rev)
                totalRev += model.monthlyRevenue

            case .openWeights:
                // Balanced enterprise licensing + moderate stars
                let starGain = Int(max(10, competitiveness * 900 * hypeFactor))
                model.githubStars += starGain
                state.githubStars += starGain
                model.activeUsersK = max(1.0, model.activeUsersK + competitiveness * 9.0)
                let rev = model.activeUsersK * 720.0 * productBonus * competitiveness
                model.monthlyRevenue = max(0, rev)
                totalRev += model.monthlyRevenue

            case .openSourceApache:
                // Massive GitHub Stars + Enterprise Support & Private Cloud Contracts
                let osBonus = state.talents.contains(.openSourceEvangelist) ? 1.40 : 1.0
                let bgBonus = state.background == .openSourceLegend ? 1.30 : 1.0
                let starGain = Int(max(50, competitiveness * 2_400 * hypeFactor * osBonus * bgBonus))
                model.githubStars += starGain
                state.githubStars += starGain
                model.activeUsersK = max(2.0, model.activeUsersK + competitiveness * 18.0)
                // Monetize via enterprise private deployment & consulting
                let rev = model.activeUsersK * 380.0 * productBonus * (state.hq == .tokyo ? 1.25 : 1.0)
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

            // Natural progression capped gently by era
            let eraCap = eraEloCeiling()
            if c.arenaElo < eraCap {
                let step = Int(Double.random(in: 1.5...c.monthlyGrowthRate))
                c.arenaElo = min(eraCap + 25, c.arenaElo + step)
            }

            // Dynamic reaction if player surpasses a major competitor
            if playerBest > c.arenaElo + 10 && Double.random(in: 0...1) < 0.12 {
                c.arenaElo += Int.random(in: 8...18)
                addNews(
                    tag: "竞争动态",
                    headline: "\(c.name) 宣布紧急迭代新版本以回应 \(state.companyName)",
                    detail: "你的旗舰模型在 Arena 榜单上形成压制，迫使 \(c.name) 加速算力投入。",
                    isBreaking: false
                )
            }

            // Update competitor valuation with hype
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
        case 2021: return 1170
        case 2022: return 1245
        case 2023: return 1320
        case 2024: return 1395
        case 2025: return 1455
        default: return 1520
        }
    }

    private func recalculateValuation() {
        let arr = state.lastMonthlyRevenue * 12.0
        let arrMultiple = 14.0 * state.vcHypeIndex
        let techValue = Double(max(0, state.bestPlayerElo - 800)) * 280_000.0 * state.vcHypeIndex
        let communityValue = Double(state.githubStars) * 650.0
        let talentMultiplier = state.talents.contains(.visionaryPitcher) ? 1.35 : 1.0
        let bgMultiplier = state.background == .serialFounder ? 1.20 : 1.0

        let computed = (arr * arrMultiple + techValue + communityValue + state.totalOwnedCompute * 8_000.0)
            * state.hq.vcMultiplier
            * state.origin.fundingMultiplier
            * talentMultiplier
            * bgMultiplier

        // Smooth valuation changes
        let target = max(2_500_000, computed)
        state.valuation = state.valuation * 0.65 + target * 0.35
        state.valuationHistory.append(state.valuation)
        if state.valuationHistory.count > 24 {
            state.valuationHistory.removeFirst()
        }
    }

    private func checkAndTriggerHistoricalEvents() {
        for event in events {
            if event.year == state.year && event.month == state.month && !state.triggeredEventIds.contains(event.id) {
                state.triggeredEventIds.append(event.id)
                applyHistoricalEvent(event)
                break
            }
        }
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
        if event.triggerChipBan == true && state.hq.affectedByUSChipBan {
            state.chipBanActive = true
        }
        if event.id == "evt_2023_11_openai_drama" {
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

        addNews(tag: event.source, headline: event.headline, detail: event.summary, isBreaking: true)
        activeEventPopup = event
    }

    func resolveEventChoice(_ choice: EventChoice) {
        state.cash += choice.cashDelta
        state.reputation = min(100, max(0, state.reputation + choice.reputationDelta))
        state.githubStars += choice.starsDelta
        state.researchers += choice.researchersDelta
        state.vcHypeIndex += choice.hypeBonus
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
        if state.newsFeed.count > 40 {
            state.newsFeed.removeLast()
        }
    }

    // MARK: - Hardware Actions
    func isGPUUnlocked(_ gpu: GPUType) -> Bool {
        (state.year > gpu.unlockYear) || (state.year == gpu.unlockYear && state.month >= gpu.unlockMonth)
    }

    func currentGPUPrice(_ gpu: GPUType) -> Double {
        var price = gpu.basePriceUSD * state.gpuMarketPriceMultiplier
        if state.chipBanActive && gpu.subjectToExportBan {
            price *= 1.85 // Gray market / overseas cluster surcharge
        }
        if state.talents.contains(.computeAlchemist) {
            price *= 0.85
        }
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

    // MARK: - Model Training & Release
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

    func releasePendingModel(license: ReleaseLicense, pricing: PricingTier) {
        guard let job = state.pendingReleaseJob else { return }

        // Compute final Arena Elo score
        let archBoost = (job.architecture.qualityMultiplier - 1.0) * 185.0
        let researcherBonus = min(95.0, Double(state.researchers) * 3.2 + Double(state.starScientists) * 14.0)
        let talentBonus = state.talents.contains(.archIntuition) ? 32.0 : 0.0
        let spikePenalty = job.hadLossSpike ? -12.0 : 8.0
        let randomVariance = Double.random(in: -14.0...22.0)

        let finalElo = Int(max(780, job.scale.baseEloPotential + archBoost + job.dataStrategy.eloBonus + researcherBonus + talentBonus + spikePenalty + randomVariance))

        var initialStars = 0
        var initialUsers = 2.0
        if license == .openSourceApache {
            let mult = state.talents.contains(.openSourceEvangelist) ? 1.5 : 1.0
            initialStars = Int(Double(max(100, finalElo - 760)) * 38.0 * mult)
            initialUsers = 8.0
            state.reputation = min(100, state.reputation + 10)
            // Disrupt closed-source rivals slightly
            for idx in state.competitors.indices where !state.competitors[idx].prefersOpenSource {
                state.competitors[idx].reputation = max(10, state.competitors[idx].reputation - 2)
            }
        } else if license == .openWeights {
            initialStars = Int(Double(max(80, finalElo - 780)) * 18.0)
            initialUsers = 5.0
            state.reputation = min(100, state.reputation + 6)
        } else {
            initialUsers = state.talents.contains(.visionaryPitcher) ? 10.0 : 5.0
            state.reputation = min(100, state.reputation + 5)
        }

        let released = ReleasedModel(
            id: UUID(),
            name: job.name,
            architecture: job.architecture,
            scale: job.scale,
            license: license,
            pricing: pricing,
            eloScore: finalElo,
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
            tag: "新品发布",
            headline: "\(state.companyName) 正式发布 \(released.name)（\(license.shortLabel)）",
            detail: "规模 \(released.scale.rawValue) · \(released.architecture.rawValue) · 首发 LMSYS Arena 评分达到 \(released.eloScore)！",
            isBreaking: true
        )

        recalculateValuation()
        save()
        showToast("\(released.name) 发布成功！Arena 评分 \(released.eloScore)")
    }

    // MARK: - Team & Poaching
    func hiringCost(for role: StaffRole) -> Double {
        let discount = state.talents.contains(.talentMagnet) ? 0.75 : 1.0
        return role.hiringCost * state.hq.salaryMultiplier * discount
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

    // MARK: - Funding
    func nextFundingOffer() -> (stage: FundingStage, raiseAmount: Double, dilution: Double, eligible: Bool)? {
        guard let next = state.fundingStage.nextStage else { return nil }
        let eligible = state.reputation >= next.minReputation
        let dilution = next.equityDilution
        let preMoney = max(state.valuation, 4_000_000 * pow(3.2, Double(next.rawValue - 1)))
        let raiseAmount = preMoney * (dilution / (1.0 - dilution))
        return (next, raiseAmount, dilution, eligible)
    }

    func executeFundingRound() {
        guard let offer = nextFundingOffer(), offer.eligible else {
            showToast("声望未达本轮投资人门槛")
            return
        }
        state.fundingStage = offer.stage
        state.cash += offer.raiseAmount
        state.founderEquity = max(0.05, state.founderEquity * (1.0 - offer.dilution))
        state.valuation = state.valuation + offer.raiseAmount
        state.reputation = min(100, state.reputation + 5)

        addNews(
            tag: "资本快讯",
            headline: "\(state.companyName) 完成 \(offer.stage.title)，融资 \(Formatters.currency(offer.raiseAmount))",
            detail: "最新投后估值达 \(Formatters.currency(state.valuation))，弹药充足！",
            isBreaking: true
        )
        save()
        showToast("融资成功！到账 \(Formatters.currency(offer.raiseAmount))")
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
