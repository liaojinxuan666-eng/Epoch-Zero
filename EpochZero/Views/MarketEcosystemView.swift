import SwiftUI

struct MarketEcosystemView: View {
    @EnvironmentObject var engine: GameEngine
    @State private var selectedSection: Int = 0
    @State private var selectedMetric: AASortMetric = .intelligence
    @State private var selectedPlatform: SocialPlatform? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                Picker("榜单与社区", selection: $selectedSection) {
                    Text("AA 综合榜单 & 跑分").tag(0)
                    Text("全网热议 (\(engine.state.socialFeed.count))").tag(1)
                }
                .pickerStyle(.segmented)

                if selectedSection == 0 {
                    aaLeaderboardCard
                    myReleasedModelsCard
                    competitorIntelCard
                } else {
                    socialFeedSection
                }
            }
            .padding(14)
        }
        .background(TerminalTheme.background)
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

                            HStack {
                                Text("月流水 \(Formatters.currency(model.monthlyRevenue)) · 活跃 \(String(format: "%.1f", model.activeUsersK))K")
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundColor(TerminalTheme.accentGreen)
                                Spacer()
                            }

                            if model.license == .closedAPI {
                                HStack(spacing: 6) {
                                    ForEach(PricingTier.allCases) { tier in
                                        Button {
                                            engine.updateModelPricing(id: model.id, tier: tier)
                                        } label: {
                                            Text(tier == .aggressive ? "低价" : (tier == .balanced ? "标准" : "溢价"))
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundColor(model.pricing == tier ? .black : .white)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 5)
                                                .background(model.pricing == tier ? TerminalTheme.accentCyan : TerminalTheme.surfaceElevated)
                                                .clipShape(RoundedRectangle(cornerRadius: 6))
                                        }
                                    }
                                    Spacer()
                                    Button {
                                        engine.openSourceExistingModel(id: model.id)
                                    } label: {
                                        Text("转为开源")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(.black)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 5)
                                            .background(TerminalTheme.accentGreen)
                                            .clipShape(RoundedRectangle(cornerRadius: 6))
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
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("全球竞品情报与定向挖角")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if engine.state.openAICrisisWindowMonths > 0 {
                        TagPill(text: "OpenAI 宫斗窗口!", color: TerminalTheme.accentRed)
                    }
                }

                ForEach(engine.state.competitors.filter { $0.isActive }) { comp in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(comp.name)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                            Text("\(comp.flagshipModel) · 估值 $\(String(format: "%.1f", comp.valuationBillions))B")
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                        Spacer()
                        Button {
                            engine.poachStarScientist(from: comp)
                        } label: {
                            Text("定向挖角")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.black)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .background(comp.id == "openai" && engine.state.openAICrisisWindowMonths > 0 ? TerminalTheme.accentRed : TerminalTheme.accentAmber)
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
