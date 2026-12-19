import SwiftUI

struct MarketEcosystemView: View {
    @EnvironmentObject var engine: GameEngine
    @State private var segment: Int = 0

    var body: some View {
        VStack(spacing: 0) {
            Picker("视图切换", selection: $segment) {
                Text("天梯与跑分").tag(0)
                Text("全网热议 (X / Reddit)").tag(1)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(TerminalTheme.surface)

            ScrollView {
                VStack(spacing: 14) {
                    if segment == 0 {
                        arenaLeaderboardCard
                        myReleasedModelsCard
                        competitorIntelCard
                    } else {
                        socialFeedSection
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
            }
            .background(TerminalTheme.background)
        }
    }

    // MARK: - Social Media Comments Feed (X / Reddit / HN)
    private var socialFeedSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            GlassCard {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("全网 AI 极客实时热议")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                        Text("聚合 X (Twitter)、r/LocalLLaMA、Hacker News 真实梗测与评价")
                            .font(.system(size: 11))
                            .foregroundColor(TerminalTheme.textSecondary)
                    }
                    Spacer()
                    TagPill(text: "\(engine.state.socialFeed.count) 条", color: TerminalTheme.accentCyan)
                }
            }

            ForEach(engine.state.socialFeed) { post in
                GlassCard {
                    VStack(alignment: .leading, spacing: 7) {
                        HStack {
                            TagPill(text: post.platform.rawValue, color: platformColor(post.platform))
                            Text(post.handle)
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                            Spacer()
                            Text(String(format: "%d.%02d", post.year, post.month))
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                        Text(post.content)
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.92))
                            .lineSpacing(3)
                        HStack {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 10))
                                .foregroundColor(TerminalTheme.accentRed)
                            Text(Formatters.compactNumber(post.likes))
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(TerminalTheme.textSecondary)
                            Spacer()
                        }
                    }
                }
            }
        }
    }

    private func platformColor(_ p: SocialPlatform) -> Color {
        switch p {
        case .x: return TerminalTheme.accentCyan
        case .reddit: return TerminalTheme.accentAmber
        case .hackerNews: return TerminalTheme.accentPurple
        case .github: return TerminalTheme.accentGreen
        }
    }

    // MARK: - Arena Leaderboard
    private var arenaLeaderboardCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("LMSYS Chatbot Arena 实时天梯榜", systemImage: "trophy.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(TerminalTheme.accentAmber)
                    Spacer()
                    Text(engine.state.dateString)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(TerminalTheme.textSecondary)
                }

                let board = engine.arenaLeaderboard
                ForEach(Array(board.enumerated()), id: \.element.id) { index, entry in
                    HStack(spacing: 10) {
                        Text("#\(index + 1)")
                            .font(.system(size: 13, weight: .black, design: .monospaced))
                            .foregroundColor(index == 0 ? TerminalTheme.accentAmber : TerminalTheme.textSecondary)
                            .frame(width: 28, alignment: .leading)

                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(entry.companyName)
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(entry.isPlayer ? TerminalTheme.accentCyan : .white)
                                if entry.isOpenSource {
                                    TagPill(text: "开源", color: TerminalTheme.accentGreen)
                                }
                            }
                            Text(entry.modelName)
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }

                        Spacer()

                        Text("\(entry.elo)")
                            .font(.system(size: 15, weight: .bold, design: .monospaced))
                            .foregroundColor(entry.isPlayer ? TerminalTheme.accentCyan : .white)
                    }
                    .padding(10)
                    .background(entry.isPlayer ? TerminalTheme.accentCyan.opacity(0.14) : TerminalTheme.background)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(entry.isPlayer ? TerminalTheme.accentCyan.opacity(0.6) : Color.clear, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }

    // MARK: - Released Models & Online Benchmarks
    private var myReleasedModelsCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("我方模型网上跑分 & 商业策略")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)

                if engine.state.releasedModels.isEmpty {
                    Text("尚未发布任何模型。完成首轮预训练后即可召开新闻发布会并生成全网跑分。")
                        .font(.system(size: 12))
                        .foregroundColor(TerminalTheme.textSecondary)
                } else {
                    ForEach(engine.state.releasedModels) { model in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(model.name)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                                TagPill(text: model.scale.rawValue, color: TerminalTheme.accentPurple)
                                TagPill(text: model.license.shortLabel, color: model.license == .closedAPI ? TerminalTheme.accentAmber : TerminalTheme.accentGreen)
                                Spacer()
                                Text("Elo \(model.eloScore)")
                                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                                    .foregroundColor(TerminalTheme.accentCyan)
                            }

                            // 5-Metric Online Benchmark Bar
                            let b = model.benchmarks
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                                benchPill("MMLU-Pro", String(format: "%.1f%%", b.mmluPro))
                                benchPill("SWE-bench", String(format: "%.1f%%", b.sweBench))
                                benchPill("MATH", String(format: "%.1f%%", b.mathAime))
                                benchPill("GPQA", String(format: "%.1f%%", b.gpqaDiamond))
                                benchPill("🍓草莓测试", b.passesStrawberryTest ? "PASS ✅" : "FAIL ❌")
                                benchPill("月流水", Formatters.currency(model.monthlyRevenue))
                            }

                            HStack {
                                if model.githubStars > 0 {
                                    Text("★ \(Formatters.compactNumber(model.githubStars))")
                                        .font(.system(size: 11, design: .monospaced))
                                        .foregroundColor(TerminalTheme.accentAmber)
                                }
                                Text(String(format: "活跃 %.1fK", model.activeUsersK))
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundColor(TerminalTheme.textSecondary)
                                Spacer()
                                if model.license == .closedAPI {
                                    Menu {
                                        ForEach(PricingTier.allCases) { tier in
                                            Button(tier.rawValue) {
                                                engine.updateModelPricing(id: model.id, tier: tier)
                                            }
                                        }
                                    } label: {
                                        Text("调价")
                                            .font(.system(size: 11, weight: .semibold))
                                            .foregroundColor(TerminalTheme.accentAmber)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(TerminalTheme.accentAmber.opacity(0.14))
                                            .clipShape(RoundedRectangle(cornerRadius: 6))
                                    }

                                    Button {
                                        engine.openSourceExistingModel(id: model.id)
                                    } label: {
                                        Text("一键开源")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(TerminalTheme.accentGreen)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(TerminalTheme.accentGreen.opacity(0.14))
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
        VStack(alignment: .leading, spacing: 1) {
            Text(label)
                .font(.system(size: 9))
                .foregroundColor(TerminalTheme.textSecondary)
            Text(value)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 7)
        .padding(.vertical, 5)
        .background(TerminalTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 7))
    }

    // MARK: - Competitor Intel
    private var competitorIntelCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("竞争对手情报与人才挖角")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if engine.state.openAICrisisWindowMonths > 0 {
                        TagPill(text: "OpenAI 动荡窗口", color: TerminalTheme.accentRed)
                    }
                }

                ForEach(engine.state.competitors.filter { $0.isActive }) { comp in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(comp.name) · \(comp.hq)")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                            Text(String(format: "估值 $%.1fB · 路线：%@", comp.valuationBillions, comp.prefersOpenSource ? "开源生态" : "闭源 API"))
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                        Spacer()
                        Button {
                            engine.poachStarScientist(from: comp)
                        } label: {
                            Text("挖角大牛")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.black)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(TerminalTheme.accentAmber)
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
