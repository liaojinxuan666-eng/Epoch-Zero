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
    private let saveKey = "epoch_zero_save_v2"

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

    // MARK: - Start New Campaign
    func startNewGame(
        era: StartEra,
        companyName: String,
        founderName: String,
        origin: FounderOrigin,
        background: FounderBackground,
        hq: HQLocation,
        focus: CompanyFocus,
        talents: [FounderTalent]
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

        fresh.cash = background.startingCash
        fresh.reputation = background.startingReputation
        fresh.githubStars = background.startingStars
        fresh.valuation = max(3_000_000, background.startingCash * 4.5)
        fresh.valuationHistory = [fresh.valuation]

        // Adjust starting state if player chose later eras
        if era == .gpt3Era2020 {
            fresh.unlockedArchitectures = [.lstm, .transformerDense]
            fresh.gpuInventory = [GPUType.teslaV100.rawValue: 8]
            fresh.cash *= 3.0
            fresh.valuation = 15_000_000
            fresh.vcHypeIndex = 1.45
            for idx in fresh.competitors.indices where fresh.competitors[idx].isActive {
                fresh.competitors[idx].arenaElo += 160
            }
        } else if era == .chatgptEve2022 {
            fresh.unlockedArchitectures = [.lstm, .transformerDense, .transformerRLHF]
            fresh.gpuInventory = [GPUType.a100.rawValue: 16]
            fresh.cash *= 6.0
            fresh.valuation = 45_000_000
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

        if state.openAICrisisWindowMonths > 0 {
            state.openAICrisisWindowMonths -= 1
        }
        if state.negotiationCooldownMonths > 0 {
            state.negotiationCooldownMonths -= 1
        }

        // Culture burnout check (996)
        if state.culture == .hardcore996 && state.totalTeamCount > 5 && Double.random(in: 0...1) < 0.08 {
            if state.researchers > 1 {
                state.researchers -= 1
                addNews(
                    tag: "团队动态",
                    headline: "高强度 996 导致 1 名算法研究员离职",
                    detail: "长期极限冲刺引发疲劳，团队呼吁改善工作节奏。",
                    isBreaking: false
                )
            }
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

        // 6. Trigger real historical news events (or dynamic industry events)
        let triggeredHistorical = checkAndTriggerHistoricalEvents()
        if !triggeredHistorical {
            maybeTriggerDynamicIndustryEvent()
        }

        // 7. Check Bankruptcy or AGI Milestone
        if state.cash < -350_000 {
            state.isBankrupt = true
        }
        if state.bestPlayerElo >= 1500 && state.valuation >= 50_000_000_000 {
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

        let computeDone = state.effectiveComputePerMonth
            * job.architecture.computeEfficiency
            * state.hq.engineeringSpeedMultiplier
            * state.culture.speedMultiplier
        job.completedCompute += computeDone

        let progress = job.progress
        let baseLoss = max(0.80, 4.2 * exp(-2.3 * progress))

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
                let starGain = Int(max(10, competitiveness * 950 * hypeFactor * cultureStarBonus))
                model.githubStars += starGain
                state.githubStars += starGain
                model.activeUsersK = max(1.0, model.activeUsersK + competitiveness * 9.5 * focusUserBonus)
                let rev = model.activeUsersK * 740.0 * productBonus * competitiveness * focusRevBonus
                model.monthlyRevenue = max(0, rev)
                totalRev += model.monthlyRevenue

            case .openSourceApache:
                let osBonus = state.talents.contains(.openSourceEvangelist) ? 1.40 : 1.0
                let bgBonus = state.background == .openSourceLegend ? 1.30 : 1.0
                let starGain = Int(max(50, competitiveness * 2_500 * hypeFactor * osBonus * bgBonus * cultureStarBonus))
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
        default: return 1565
        }
    }

    private func recalculateValuation() {
        let arr = state.lastMonthlyRevenue * 12.0
        let arrMultiple = 14.0 * state.vcHypeIndex
        let techValue = Double(max(0, state.bestPlayerElo - 800)) * 300_000.0 * state.vcHypeIndex
        let communityValue = Double(state.githubStars) * 680.0
        let asicValue = state.hasCustomASIC ? 1_200_000_000.0 : 0.0
        let talentMultiplier = state.talents.contains(.visionaryPitcher) ? 1.35 : 1.0
        let bgMultiplier = state.background == .serialFounder ? 1.20 : 1.0
        let focusMult = state.focus == .generalAGI ? 1.12 : 1.0

        let computed = (arr * arrMultiple + techValue + communityValue + state.totalOwnedCompute * 8_000.0 + asicValue)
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

    private func maybeTriggerDynamicIndustryEvent() {
        guard state.totalMonthsPlayed >= 3, Double.random(in: 0...1) < 0.12 else { return }
        let roll = Int.random(in: 0...3)
        switch roll {
        case 0:
            let evt = HistoricalEvent(
                id: "dyn_copyright_\(state.totalMonthsPlayed)",
                year: state.year,
                month: state.month,
                headline: "出版商联盟指控 \(state.companyName) 训练语料涉及版权争议",
                source: "行业突发诉讼",
                summary: "数家媒体集团联合发函，要求披露预训练数据来源或支付版权授权和解金。",
                impactNote: "你可以花钱和解换取口碑，或强硬回击坚持“合理使用 (Fair Use)”。",
                vcHypeDelta: 0,
                gpuPriceMultiplier: nil,
                unlockArchitecture: nil,
                triggerChipBan: nil,
                competitorBoosts: nil,
                choices: [
                    EventChoice(id: "settle_ip", title: "支付 $250K 达成版权授权协议", subtitle: "彻底规避风险，企业客户信任度上升（声望 +5）", cashDelta: -250000, reputationDelta: 5, starsDelta: 0, researchersDelta: 0, hypeBonus: 0),
                    EventChoice(id: "fight_ip", title: "强硬宣称属于学术合理使用", subtitle: "不花钱，但可能招致部分负面报道（声望 -4，极客 Stars +1500）", cashDelta: 0, reputationDelta: -4, starsDelta: 1500, researchersDelta: 0, hypeBonus: 0)
                ]
            )
            activeEventPopup = evt
        case 1:
            let evt = HistoricalEvent(
                id: "dyn_viral_\(state.totalMonthsPlayed)",
                year: state.year,
                month: state.month,
                headline: "顶级黑客在 Hacker News 晒出 \(state.companyName) 实测对比！",
                source: "Hacker News 头条",
                summary: "一篇爆款评测帖将你的团队推上硅谷热榜，大批开发者涌入官网与 GitHub 仓库。",
                impactNote: "声望 +5，GitHub Stars +3500！",
                vcHypeDelta: 0.03,
                gpuPriceMultiplier: nil,
                unlockArchitecture: nil,
                triggerChipBan: nil,
                competitorBoosts: nil,
                choices: nil
            )
            state.reputation = min(100, state.reputation + 5)
            state.githubStars += 3500
            activeEventPopup = evt
        case 2:
            let evt = HistoricalEvent(
                id: "dyn_breakthrough_\(state.totalMonthsPlayed)",
                year: state.year,
                month: state.month,
                headline: "内部研究员在 ArXiv 发表高引用论文，引发学术圈热议",
                source: "arXiv / NeurIPS",
                summary: "团队在注意力稀疏化与显存通信优化上的新论文收获极高评价，多位高校博士主动投递简历。",
                impactNote: "可直接低成本吸纳一名优秀研究员，或顺势开源代码赚取声望。",
                vcHypeDelta: 0.02,
                gpuPriceMultiplier: nil,
                unlockArchitecture: nil,
                triggerChipBan: nil,
                competitorBoosts: nil,
                choices: [
                    EventChoice(id: "hire_phd", title: "免猎头费直接录用 1 名算法研究员", subtitle: "研发团队 +1，声望 +3", cashDelta: 0, reputationDelta: 3, starsDelta: 800, researchersDelta: 1, hypeBonus: 0),
                    EventChoice(id: "open_code", title: "将论文完整训练框架开源至 GitHub", subtitle: "GitHub Stars +5000，声望 +6", cashDelta: 0, reputationDelta: 6, starsDelta: 5000, researchersDelta: 0, hypeBonus: 0.02)
                ]
            )
            activeEventPopup = evt
        default:
            break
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
        if event.triggerChipBan == true && state.hq.affectedByUSChipBan && !state.hasCustomASIC {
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
        if state.newsFeed.count > 45 {
            state.newsFeed.removeLast()
        }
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
            addNews(
                tag: "硬件里程碑",
                headline: "\(state.companyName) 自研 AI 专用 ASIC 芯片点亮量产！",
                detail: "彻底摆脱高端 GPU 溢价与出口管制，全集群算力 +45%、能耗与推理成本直降 35%！",
                isBreaking: true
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

        // Pay conference budget if affordable (otherwise fallback cleanly)
        let actualCost = state.cash >= conferenceScale.costUSD ? conferenceScale.costUSD : 0
        state.cash -= actualCost

        let archBoost = (job.architecture.qualityMultiplier - 1.0) * 185.0
        let researcherBonus = min(98.0, Double(state.researchers) * 3.2 + Double(state.starScientists) * 14.0)
        let talentBonus = state.talents.contains(.archIntuition) ? 32.0 : 0.0
        let focusEloBonus = state.focus == .generalAGI ? 25.0 : (state.focus == .reasoningMath ? 18.0 : 0.0)
        let spikePenalty = job.hadLossSpike ? -12.0 : 8.0
        let randomVariance = Double.random(in: -12.0...22.0)

        let finalElo = Int(max(780, job.scale.baseEloPotential + archBoost + job.dataStrategy.eloBonus + researcherBonus + talentBonus + focusEloBonus + spikePenalty + randomVariance))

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
            initialStars = Int(Double(max(120, finalElo - 750)) * 42.0 * mult * demoStarMult * totalHype)
            initialUsers *= 1.4
            state.reputation = min(100, state.reputation + 8 + demoRepDelta + qaBonusReputation)
        } else if license == .openWeights {
            initialStars = Int(Double(max(90, finalElo - 770)) * 20.0 * demoStarMult * totalHype)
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
            detail: "Arena 首发 \(released.eloScore) · \(license.shortLabel)。\(demoOutcomeText)",
            isBreaking: true
        )

        recalculateValuation()
        save()
        showToast("\(released.name) 发布成功！Arena 评分 \(released.eloScore)")
        return demoOutcomeText
    }

    func openSourceExistingModel(id: UUID) {
        guard let idx = state.releasedModels.firstIndex(where: { $0.id == id }) else { return }
        guard state.releasedModels[idx].license == .closedAPI else { return }

        state.releasedModels[idx].license = .openSourceApache
        let bonusStars = Int(Double(max(100, state.releasedModels[idx].eloScore - 750)) * 26.0)
        state.releasedModels[idx].githubStars += bonusStars
        state.githubStars += bonusStars
        state.reputation = min(100, state.reputation + 5)

        addNews(
            tag: "开源转向",
            headline: "\(state.companyName) 宣布将闭源模型 \(state.releasedModels[idx].name) 彻底开源！",
            detail: "此举赢得全球开发者盛赞，GitHub Stars 瞬间暴涨 +\(Formatters.compactNumber(bonusStars))！",
            isBreaking: false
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
