import SwiftUI

struct MarketEcosystemView: View {
    @EnvironmentObject var engine: GameEngine
    @State private var selectedSection: Int = 0
    @State private var selectedMetric: AASortMetric = .intelligence
    @State private var selectedPlatform: SocialPlatform? = nil
    @State private var composePlatform: SocialPlatform = .x
    @State private var composeStyleIndex: Int = 0
    @State private var composeText: String = ""
    @State private var modelToRetire: ReleasedModel? = nil
    @State private var showMASheet: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                Picker("榜单与社区", selection: $selectedSection) {
                    Text("AA 榜单").tag(0)
                    Text(engine.state.pendingClientInquiries.isEmpty
                         ? "商业 & 订阅"
                         : "商业邀约(\(engine.state.pendingClientInquiries.count))").tag(1)
                    Text("热议(\(engine.state.socialFeed.count))").tag(2)
                }
                .pickerStyle(.segmented)

                if selectedSection == 0 {
                    aaLeaderboardCard
                    myReleasedModelsCard
                    competitorIntelCard
                } else if selectedSection == 1 {
                    CommercialHubContentView()
                } else {
                    socialFeedSection
                }
            }
            .padding(14)
        }
        .background(TerminalTheme.background)
        .sheet(isPresented: $showMASheet) {
            EmpireMASheet(initialTab: 0)
                .environmentObject(engine)
        }
        .alert("确认下线该模型？", isPresented: Binding(
            get: { modelToRetire != nil },
            set: { if !$0 { modelToRetire = nil } }
        )) {
            Button("取消", role: .cancel) {
                modelToRetire = nil
            }
            Button("确认下线", role: .destructive) {
                if let m = modelToRetire {
                    Haptics.warning()
                    engine.retireModel(id: m.id)
                }
                modelToRetire = nil
            }
        } message: {
            if let m = modelToRetire {
                Text("下线 \(m.name) 后将立即停止其在线推理算力开销（当前约 \(Formatters.currency(engine.state.monthlyInferenceCost(for: m)))/月），同时该模型不再产生月流水。")
            }
        }
    }

    // MARK: - Artificial Analysis (AA) Multi-Dimension Leaderboard
    private var aaLeaderboardCard: some View {
        let rows = engine.aaLeaderboard(sortBy: selectedMetric)
        let maxBarVal = max(1.0, rows.map { metricValue(for: $0) }.max() ?? 100.0)

        return GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "chart.bar.xaxis")
                        .foregroundColor(TerminalTheme.accentCyan)
                    Text("Artificial Analysis 全球模型榜")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Text(engine.state.dateString)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(TerminalTheme.textSecondary)
                }

                HStack(spacing: 6) {
                    TagPill(text: "题库 \(engine.state.aaBenchmarkSuiteName)", color: TerminalTheme.accentPurple)
                    Spacer()
                    Text("头部破 93 分自动换更难新题")
                        .font(.system(size: 10))
                        .foregroundColor(TerminalTheme.textSecondary)
                }

                // AA Dimension Sort Tabs
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(AASortMetric.allCases) { metric in
                            Button {
                                selectedMetric = metric
                            } label: {
                                Text(metric.rawValue)
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(selectedMetric == metric ? .black : .white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(selectedMetric == metric ? TerminalTheme.accentCyan : TerminalTheme.background)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }

                ForEach(Array(rows.enumerated()), id: \.element.id) { index, entry in
                    aaRowView(rank: index + 1, entry: entry, maxBarVal: maxBarVal)
                }
            }
        }
    }

    private func metricValue(for entry: AALeaderboardEntry) -> Double {
        switch selectedMetric {
        case .intelligence: return Double(entry.intelligenceIndex)
        case .coding: return Double(entry.codingIndex)
        case .math: return Double(entry.mathIndex)
        case .speed: return entry.tokensPerSec
        case .price: return max(0.1, 15.0 - entry.pricePerMillion)
        }
    }

    private func formattedPrimaryMetric(for entry: AALeaderboardEntry) -> String {
        switch selectedMetric {
        case .intelligence: return "AA \(entry.intelligenceIndex)"
        case .coding: return "\(entry.codingIndex)%"
        case .math: return "\(entry.mathIndex)%"
        case .speed: return "\(Int(entry.tokensPerSec)) t/s"
        case .price: return String(format: "$%.2f/1M", entry.pricePerMillion)
        }
    }

    private func aaRowView(rank: Int, entry: AALeaderboardEntry, maxBarVal: Double) -> some View {
        let ratio = min(1.0, max(0.08, metricValue(for: entry) / maxBarVal))
        return VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 8) {
                Text("#\(rank)")
                    .font(.system(size: 12, weight: .black, design: .monospaced))
                    .foregroundColor(rank == 1 ? TerminalTheme.accentAmber : TerminalTheme.textSecondary)
                    .frame(width: 24, alignment: .leading)

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 5) {
                        Text(entry.modelName)
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(entry.isPlayer ? TerminalTheme.accentCyan : .white)
                            .lineLimit(1)
                        if entry.isOpenSource {
                            TagPill(text: "Open", color: TerminalTheme.accentGreen)
                        }
                        TagPill(text: entry.contextWindow, color: TerminalTheme.accentPurple)
                    }
                    Text("\(entry.companyName) · Code \(entry.codingIndex) · Math \(entry.mathIndex) · \(Int(entry.tokensPerSec))t/s · $\(String(format: "%.2f", entry.pricePerMillion))")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(TerminalTheme.textSecondary)
                        .lineLimit(1)
                }

                Spacer()

                Text(formattedPrimaryMetric(for: entry))
                    .font(.system(size: 13, weight: .black, design: .monospaced))
                    .foregroundColor(entry.isPlayer ? TerminalTheme.accentCyan : TerminalTheme.accentAmber)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(TerminalTheme.surfaceElevated)
                    Capsule()
                        .fill(entry.isPlayer ? TerminalTheme.accentCyan : (rank == 1 ? TerminalTheme.accentAmber : TerminalTheme.accentPurple.opacity(0.85)))
                        .frame(width: max(8, geo.size.width * ratio))
                }
            }
            .frame(height: 5)
        }
        .padding(.vertical, 7)
        .padding(.horizontal, 10)
        .background(entry.isPlayer ? TerminalTheme.accentCyan.opacity(0.11) : TerminalTheme.background)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(entry.isPlayer ? TerminalTheme.accentCyan.opacity(0.6) : TerminalTheme.border.opacity(0.5), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    // MARK: - Social Media Comments Feed (5 Platforms + Filter!)
    private var socialFeedSection: some View {
        let filtered = engine.state.socialFeed.filter { post in
            selectedPlatform == nil || post.platform == selectedPlatform
        }
        return VStack(spacing: 10) {
            officialPostComposerCard

            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("全网 AI 极客与职场实时热议")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        TagPill(text: "\(filtered.count) 条", color: TerminalTheme.accentCyan)
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            platformFilterPill(title: "全部", platform: nil)
                            ForEach(SocialPlatform.allCases) { p in
                                platformFilterPill(title: p.rawValue, platform: p)
                            }
                        }
                    }
                }
            }

            ForEach(filtered) { post in
                GlassCard {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            TagPill(text: post.platform.rawValue, color: platformColor(post.platform))
                            Text(post.handle)
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                                .lineLimit(1)
                            Spacer()
                            Text(String(format: "%d.%02d", post.year, post.month))
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }

                        Text(post.content)
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.92))
                            .fixedSize(horizontal: false, vertical: true)

                        HStack(spacing: 10) {
                            HStack(spacing: 4) {
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 10))
                                    .foregroundColor(TerminalTheme.accentRed)
                                Text(Formatters.compactNumber(post.likes))
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundColor(TerminalTheme.textSecondary)
                            }
                            if let tag = post.tag {
                                Text(tag)
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(TerminalTheme.accentCyan)
                            }
                            Spacer()
                        }
                    }
                }
            }
        }
    }


    private var officialPostComposerCard: some View {
        let plusP = engine.state.subscription.plusMonthlyPriceUSD
        let partnerSample = engine.state.activeClientContracts.first?.companyName ?? "多家全球头部科技企业"
        let templates: [(label: String, tag: String, body: String)] = [
            ("🍓 神秘预告", "#神秘预告", "今天在内部集群跑完了一个很有意思的新实验，懂的都懂 🍓👀"),
            ("📊 晒 AA 跑分", "#AA跑分", "刚把最新模型跑了一遍 Artificial Analysis 新题库，代码与数学表现超乎预期！"),
            ("🛠 开源干货", "#开源社区", "我们整理了最新分布式训练与推理优化的工程踩坑笔记，现已开源至 GitHub！"),
            ("💰 订阅性价比", "#订阅福利", "Plus 会员仅需 $\(plusP)/月 即可畅享旗舰思考链与高并发响应，欢迎对比实测！"),
            ("🏢 官宣大客户", "#生态合作", "很荣幸为 \(partnerSample) 等全球合作伙伴提供高可用 AI 模型底座，99.9%+ SLA 全力护航！"),
            ("🔥 硬刚回应", "#官号发声", "关于网上的各种节奏，我们只用下一代真实模型能力和推理速度说话！")
        ]
        let canPost = engine.state.socialPostCooldownDays == 0

        return GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "paperplane.fill")
                        .foregroundColor(TerminalTheme.accentCyan)
                    Text("官号发帖宣传 / 亲自下场回应")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if !canPost {
                        TagPill(text: "冷却 \(engine.state.socialPostCooldownDays)天", color: TerminalTheme.accentAmber)
                    } else {
                        TagPill(text: "可发布", color: TerminalTheme.accentGreen)
                    }
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(SocialPlatform.allCases) { p in
                            Button {
                                composePlatform = p
                            } label: {
                                Text(p.rawValue)
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(composePlatform == p ? .black : .white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 5)
                                    .background(composePlatform == p ? TerminalTheme.accentCyan : TerminalTheme.background)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(templates.indices, id: \.self) { idx in
                            Button {
                                composeStyleIndex = idx
                                composeText = templates[idx].body
                            } label: {
                                Text(templates[idx].label)
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(composeStyleIndex == idx ? .black : TerminalTheme.accentAmber)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 5)
                                    .background(composeStyleIndex == idx ? TerminalTheme.accentAmber : TerminalTheme.background)
                                    .clipShape(RoundedRectangle(cornerRadius: 7))
                            }
                        }
                    }
                }

                HStack(spacing: 8) {
                    TextField("输入官号宣传或回应文案…", text: $composeText)
                        .font(.system(size: 12))
                        .padding(9)
                        .background(TerminalTheme.background)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .foregroundColor(.white)

                    Button {
                        let tag = templates[min(composeStyleIndex, templates.count - 1)].tag
                        engine.publishOfficialSocialPost(
                            platform: composePlatform,
                            content: composeText,
                            tag: tag,
                            styleIndex: composeStyleIndex
                        )
                        composeText = ""
                    } label: {
                        Text("发帖")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(canPost ? .black : TerminalTheme.textSecondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9)
                            .background(canPost ? TerminalTheme.accentGreen : TerminalTheme.surfaceElevated)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .disabled(!canPost)
                }
            }
        }
    }

    private func platformFilterPill(title: String, platform: SocialPlatform?) -> some View {
        let isSelected = selectedPlatform == platform
        return Button {
            selectedPlatform = platform
        } label: {
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(isSelected ? .black : .white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(isSelected ? TerminalTheme.accentCyan : TerminalTheme.background)
                .clipShape(Capsule())
        }
    }

    private func platformColor(_ p: SocialPlatform) -> Color {
        switch p {
        case .x: return TerminalTheme.accentCyan
        case .reddit: return TerminalTheme.accentAmber
        case .hackerNews: return TerminalTheme.accentPurple
        case .github: return TerminalTheme.accentGreen
        case .cnCommunity: return TerminalTheme.accentRed
        }
    }

    // MARK: - Player Released Models & Pricing Control
    private var myReleasedModelsCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("我方已发布模型与商业策略")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)

                if engine.state.releasedModels.isEmpty {
                    Text("尚未发布任何模型，前往【训练】启动多阶段研发。")
                        .font(.system(size: 12))
                        .foregroundColor(TerminalTheme.textSecondary)
                } else {
                    ForEach(engine.state.releasedModels) { model in
                        let inferCost = engine.state.monthlyInferenceCost(for: model)
                        let netProfit = model.monthlyRevenue - inferCost
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(model.name)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                                TagPill(text: model.domain.shortBadge, color: TerminalTheme.accentCyan)
                                TagPill(text: model.scale.rawValue, color: TerminalTheme.accentPurple)
                                TagPill(text: model.license.shortLabel, color: model.license == .closedAPI ? TerminalTheme.accentAmber : TerminalTheme.accentGreen)
                                Spacer()
                                Text("\(Int(model.tokensPerSec)) t/s")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(TerminalTheme.accentCyan)
                            }

                            if !model.multimodalModules.isEmpty {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 5) {
                                        ForEach(model.multimodalModules) { cap in
                                            TagPill(text: cap.shortLabel, color: TerminalTheme.accentPurple)
                                        }
                                    }
                                }
                            }

                            HStack(spacing: 6) {
                                benchPill("MMLU", String(format: "%.1f%%", model.benchmarks.mmluPro))
                                benchPill("SWE", String(format: "%.1f%%", model.benchmarks.sweBench))
                                benchPill("MATH", String(format: "%.1f%%", model.benchmarks.mathScore))
                                benchPill("草莓", model.benchmarks.strawberryPassed ? "✓" : "✗")
                            }

                            HStack(spacing: 8) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("月流水 \(Formatters.currency(model.monthlyRevenue)) · 活跃 \(String(format: "%.1f", model.activeUsersK))K")
                                        .font(.system(size: 11, design: .monospaced))
                                        .foregroundColor(TerminalTheme.accentGreen)
                                    Text("推理成本 \(Formatters.currency(inferCost))/月 · 净利 \(netProfit >= 0 ? "+" : "")\(Formatters.currency(netProfit))")
                                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                        .foregroundColor(netProfit >= 0 ? TerminalTheme.accentCyan : TerminalTheme.accentRed)
                                }
                                Spacer()
                                Button {
                                    modelToRetire = model
                                } label: {
                                    Text("下线")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundColor(TerminalTheme.accentRed)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 5)
                                        .background(TerminalTheme.accentRed.opacity(0.14))
                                        .clipShape(RoundedRectangle(cornerRadius: 6))
                                }
                            }

                            if model.license == .closedAPI {
                                let currentPreset = APITokenPricePreset.nearest(to: model.effectiveApiPricePer1M)
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text("API 报价 (\(String(format: "$%.2f", model.effectiveApiPricePer1M))/1M Token)")
                                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                            .foregroundColor(TerminalTheme.accentAmber)
                                        Spacer()
                                        Button {
                                            Haptics.medium()
                                            engine.openSourceExistingModel(id: model.id)
                                        } label: {
                                            Text("转为开源")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundColor(.black)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(TerminalTheme.accentGreen)
                                                .clipShape(RoundedRectangle(cornerRadius: 6))
                                        }
                                    }
                                    HStack(spacing: 5) {
                                        ForEach(APITokenPricePreset.allCases) { preset in
                                            let selected = currentPreset == preset
                                            Button {
                                                Haptics.light()
                                                engine.setModelCustomApiPrice(id: model.id, preset: preset)
                                            } label: {
                                                Text(preset.shortLabel)
                                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                                    .foregroundColor(selected ? .black : .white)
                                                    .frame(maxWidth: .infinity)
                                                    .padding(.vertical, 5)
                                                    .background(selected ? TerminalTheme.accentCyan : TerminalTheme.surfaceElevated)
                                                    .clipShape(RoundedRectangle(cornerRadius: 6))
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(10)
                        .background(TerminalTheme.background)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
    }

    private func benchPill(_ label: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: 9))
                .foregroundColor(TerminalTheme.textSecondary)
            Text(value)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 5)
        .background(TerminalTheme.surfaceElevated)
        .clipShape(RoundedRectangle(cornerRadius: 7))
    }

    private var competitorIntelCard: some View {
        let activeRivals = engine.state.competitors.filter { $0.isActive && !$0.acquired }
        let acquiredRivals = engine.state.competitors.filter { $0.acquired }

        return GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("全球竞品情报 · 挖角与并购")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if engine.state.openAICrisisWindowMonths > 0 {
                        TagPill(text: "OpenAI 宫斗窗口!", color: TerminalTheme.accentRed)
                    } else {
                        Button {
                            Haptics.light()
                            showMASheet = true
                        } label: {
                            TagPill(text: "M&A 收购中心 ›", color: TerminalTheme.accentPurple)
                        }
                    }
                }

                if !acquiredRivals.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(acquiredRivals) { comp in
                                TagPill(text: "✓ 已并购 \(comp.name)", color: TerminalTheme.accentGreen)
                            }
                        }
                    }
                }

                ForEach(activeRivals) { comp in
                    let est = engine.poachEstimate(for: comp)
                    let isCrisisTarget = comp.id == "openai" && engine.state.openAICrisisWindowMonths > 0
                    let canAfford = engine.state.cash >= est.fee
                    HStack(spacing: 6) {
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(comp.name)
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.white)
                                TagPill(text: "挖角 \(Int((est.chance * 100).rounded()))%", color: est.chance >= 0.45 ? TerminalTheme.accentGreen : TerminalTheme.accentAmber)
                            }
                            Text("\(comp.flagshipModel) · 估值 $\(String(format: "%.1f", comp.valuationBillions))B")
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                        Spacer()
                        Button {
                            Haptics.light()
                            showMASheet = true
                        } label: {
                            Text("收购")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 9)
                                .background(TerminalTheme.accentPurple.opacity(0.85))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        Button {
                            Haptics.medium()
                            engine.poachStarScientist(from: comp)
                        } label: {
                            VStack(spacing: 1) {
                                Text(isCrisisTarget ? "趁乱挖角" : "定向挖角")
                                    .font(.system(size: 11, weight: .bold))
                                Text(Formatters.currency(est.fee))
                                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                            }
                            .foregroundColor(canAfford ? .black : TerminalTheme.textSecondary)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 6)
                            .background(canAfford ? (isCrisisTarget ? TerminalTheme.accentRed : TerminalTheme.accentAmber) : TerminalTheme.surfaceElevated)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                    .padding(10)
                    .background(TerminalTheme.background)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }
}
