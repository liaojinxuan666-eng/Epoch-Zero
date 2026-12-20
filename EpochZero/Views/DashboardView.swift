import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var engine: GameEngine
    @State private var showReportSheet = false
    @State private var showCommercialSheet = false
    @State private var showEmpireSheet = false
    @State private var empireSheetTab: Int = 0
    @State private var newsFilter: Int = 0
    @State private var showAllNews: Bool = false
    @State private var tradeSizeUSD: Double = 250_000

    private let tradeSizes: [(label: String, value: Double)] = [
        ("$50K", 50_000),
        ("$250K", 250_000),
        ("$1M", 1_000_000),
        ("$5M", 5_000_000)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                urgentAlertsSection
                commercialQuickBar
                reportQuickBar
                kpiGrid
                activeTrainingCard
                stockTickerCard
                valuationSparklineCard
                newsFeedSection
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .background(TerminalTheme.background)
        .sheet(isPresented: $showReportSheet) {
            CompanyReportSheet()
                .environmentObject(engine)
        }
        .sheet(isPresented: $showCommercialSheet) {
            CommercialHubSheet()
                .environmentObject(engine)
        }
        .sheet(isPresented: $showEmpireSheet) {
            EmpireMASheet(initialTab: empireSheetTab)
                .environmentObject(engine)
        }
    }

    // MARK: - Actionable Urgent Alerts Banner
    @ViewBuilder
    private var urgentAlertsSection: some View {
        if let inv = engine.state.activeInvestigation {
            Button {
                Haptics.warning()
                empireSheetTab = 1
                showEmpireSheet = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "exclamationmark.shield.fill")
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("伦理安全危机调查（限期剩 \(inv.monthsRemaining) 月）：\(inv.kind.rawValue)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Text("\(inv.authority) · 点击立即选择审计 / 补丁 / 公关应对")
                            .font(.system(size: 10))
                            .foregroundColor(.white.opacity(0.9))
                            .lineLimit(1)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundColor(.white)
                }
                .padding(12)
                .background(TerminalTheme.accentRed)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }

        if engine.state.esopPoolPct < 0.03 {
            Button {
                Haptics.light()
                empireSheetTab = 2
                showEmpireSheet = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "chart.pie.fill")
                        .foregroundColor(.black)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("ESOP 员工期权池告急（仅剩 \(String(format: "%.1f%%", engine.state.esopPoolPct * 100))）！")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.black)
                        Text("招聘成本已飙升 +25% 且士气持续下滑 · 点击扩容期权池")
                            .font(.system(size: 10))
                            .foregroundColor(.black.opacity(0.8))
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundColor(.black)
                }
                .padding(12)
                .background(TerminalTheme.accentAmber)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }

        if let firstInquiry = engine.state.pendingClientInquiries.first {
            Button {
                Haptics.light()
                showCommercialSheet = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "envelope.badge.fill")
                        .foregroundColor(.black)
                        .font(.system(size: 16))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("收到 \(engine.state.pendingClientInquiries.count) 家企业模型合作邀约（\(firstInquiry.companyName) 等）")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.black)
                            .lineLimit(1)
                        Text("报价 \(Formatters.currency(firstInquiry.monthlyFeeUSD))/月 + 预付 \(Formatters.currency(firstInquiry.upfrontFeeUSD)) · 点击洽谈签约")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(.black.opacity(0.82))
                            .lineLimit(1)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundColor(.black)
                }
                .padding(12)
                .background(TerminalTheme.accentGreen)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }

        if engine.state.liveSLAStatus.level == .outage && !engine.state.releasedModels.isEmpty {
            Button {
                Haptics.warning()
                showCommercialSheet = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.white)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("线上服务过载告警：SLA 跌至 \(String(format: "%.1f%%", engine.state.liveSLAStatus.uptimePct))！")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                        Text("大客户满意度与订阅转化正在受损，点击立即启动多云弹性扩容")
                            .font(.system(size: 10))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundColor(.white)
                }
                .padding(12)
                .background(TerminalTheme.accentRed)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }

        if let runway = engine.state.estimatedRunwayMonths, runway < 3.5 {
            GlassCard(accentBorder: TerminalTheme.accentRed) {
                HStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(TerminalTheme.accentRed)
                        .font(.system(size: 18))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(String(format: "资金链预警：剩余安全跑道仅 %.1f 个月！", runway))
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(TerminalTheme.accentRed)
                        Text("建议立刻推进融资谈判、清仓科技股、退租云算力、出清旧卡或退役低效模型。")
                            .font(.system(size: 11))
                            .foregroundColor(TerminalTheme.textSecondary)
                    }
                    Spacer()
                }
            }
        }

        if let job = engine.state.activeTraining,
           (job.stage == .awaitingMidTraining || job.stage == .awaitingSFT || job.stage == .awaitingPostTraining || job.stage == .awaitingRedTeam) {
            Button {
                Haptics.light()
                engine.showPipelineSheet = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "bell.badge.fill")
                        .foregroundColor(.black)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(job.name) 等待管线决策：\(job.stage.rawValue)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.black)
                        Text("点击立即配置下一阶段训练策略")
                            .font(.system(size: 10))
                            .foregroundColor(.black.opacity(0.8))
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundColor(.black)
                }
                .padding(12)
                .background(TerminalTheme.accentAmber)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }

        if engine.state.teaserDeadlineMonths > 0 {
            GlassCard(accentBorder: TerminalTheme.accentPurple) {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles.tv.fill")
                        .foregroundColor(TerminalTheme.accentPurple)
                    Text("DevDay 预告承诺倒计时：剩余 \(engine.state.teaserDeadlineMonths) 个月内发布新模型即可超预期兑现，逾期将遭反噬！")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                }
            }
        }

        if engine.state.openAICrisisWindowMonths > 0 {
            GlassCard(accentBorder: TerminalTheme.accentRed) {
                HStack(spacing: 8) {
                    Image(systemName: "person.badge.plus")
                        .foregroundColor(TerminalTheme.accentRed)
                    Text("OpenAI 董事会动荡窗口（剩 \(engine.state.openAICrisisWindowMonths) 月）：前往【榜单】定向挖角 OpenAI 成功率飙升至 80%！")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(TerminalTheme.accentAmber)
                    Spacer()
                }
            }
        }
    }

    // MARK: - Live Commercial Ecosystem & SLA Status Quick Bar
    private var commercialQuickBar: some View {
        let sla = engine.state.liveSLAStatus
        let slaColor: Color = sla.level == .operational ? TerminalTheme.accentGreen : (sla.level == .degraded ? TerminalTheme.accentAmber : TerminalTheme.accentRed)
        let sub = engine.state.subscription
        let proText = sub.proMonthlyPriceUSD > 0 ? "Pro $\(sub.proMonthlyPriceUSD)" : "Pro 关"

        return Button {
            Haptics.light()
            showCommercialSheet = true
        } label: {
            GlassCard(accentBorder: engine.state.pendingClientInquiries.isEmpty ? nil : TerminalTheme.accentGreen) {
                HStack(spacing: 10) {
                    Circle()
                        .fill(slaColor)
                        .frame(width: 9, height: 9)
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text("商业生态 · B2B 与订阅定价")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                            TagPill(text: "SLA \(String(format: "%.1f%%", sla.uptimePct))", color: slaColor)
                        }
                        Text("Plus $\(sub.plusMonthlyPriceUSD) · \(proText) · 企业大客户 \(engine.state.activeClientContracts.count) 家 · 订阅 \(Formatters.currency(sub.lastMonthlySubRevenue))/月")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(TerminalTheme.textSecondary)
                            .lineLimit(1)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(TerminalTheme.accentAmber)
                }
            }
        }
    }

    // MARK: - Financial P&L & Milestones Entry Bar
    private var reportQuickBar: some View {
        Button {
            Haptics.light()
            showReportSheet = true
        } label: {
            GlassCard(accentBorder: TerminalTheme.accentCyan) {
                HStack(spacing: 10) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .foregroundColor(TerminalTheme.accentCyan)
                        .font(.system(size: 16))
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text("经营财报 & 成就里程碑")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                            TagPill(text: "🏆 \(engine.state.unlockedMilestones.count)/\(GameMilestone.allCases.count)", color: TerminalTheme.accentAmber)
                        }
                        Text("\(engine.calculateFounderRank().rawValue) · 点击查看完整收支拆解与成就墙")
                            .font(.system(size: 10))
                            .foregroundColor(TerminalTheme.textSecondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(TerminalTheme.accentCyan)
                }
            }
        }
    }

    private var kpiGrid: some View {
        let rankText: String = {
            if let r = engine.playerArenaRank { return "全球 #\(r) · 已发 \(engine.state.releasedModels.count) 款" }
            return "已发模型 \(engine.state.releasedModels.count) 款"
        }()

        return LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            kpiTile(
                title: "全球 Arena 最佳",
                value: engine.state.bestPlayerElo > 0 ? "\(engine.state.bestPlayerElo)" : "未上榜",
                sub: rankText,
                color: TerminalTheme.accentCyan
            )
            kpiTile(
                title: "有效算力 / 月",
                value: String(format: "%.1f U", engine.state.effectiveComputePerMonth),
                sub: "电力 \(String(format: "%.2f/%.2f", engine.state.usedPowerMW, engine.state.powerCapacityMW))MW",
                color: TerminalTheme.accentPurple
            )
            kpiTile(
                title: "行业声望 · Stars",
                value: String(format: "%.0f / 100", engine.state.reputation),
                sub: "★ \(Formatters.compactNumber(engine.state.githubStars)) GitHub",
                color: TerminalTheme.accentAmber
            )
            kpiTile(
                title: "VC 狂热指数",
                value: String(format: "%.2fx", engine.state.vcHypeIndex),
                sub: "月收入 \(Formatters.currency(engine.state.lastMonthlyRevenue))",
                color: TerminalTheme.accentGreen
            )
        }
    }

    private func kpiTile(title: String, value: String, sub: String, color: Color) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(TerminalTheme.textSecondary)
                Text(value)
                    .font(.system(size: 19, weight: .bold, design: .monospaced))
                    .foregroundColor(color)
                Text(sub)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(TerminalTheme.textSecondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var activeTrainingCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label("当前五阶段研发管线", systemImage: "flame.fill")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if let job = engine.state.activeTraining {
                        TagPill(text: job.scale.rawValue, color: TerminalTheme.accentCyan)
                    } else if !engine.state.modelVault.isEmpty {
                        TagPill(text: "冷库待发 \(engine.state.modelVault.count)", color: TerminalTheme.accentAmber)
                    } else {
                        TagPill(text: "空闲", color: TerminalTheme.textSecondary)
                    }
                }

                if let job = engine.state.activeTraining {
                    PipelineStageDots(stage: job.stage)

                    HStack {
                        Text("\(job.name) · \(job.architecture.rawValue)")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Spacer()
                        Text(String(format: "Loss %.2f", job.currentLoss))
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(job.hadLossSpike ? TerminalTheme.accentAmber : TerminalTheme.accentGreen)
                    }

                    if job.stage == .pretraining {
                        ProgressView(value: job.progress)
                            .tint(TerminalTheme.accentCyan)
                        HStack {
                            Text(String(format: "预训练 %.0f%%", job.progress * 100))
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(TerminalTheme.textSecondary)
                            Spacer()
                            let bgSpeed = engine.state.background == .bigTechResearcher ? 1.15 : 1.0
                            let monthlyRate = max(1, engine.state.effectiveComputePerMonth * job.architecture.computeEfficiency * engine.state.hq.engineeringSpeedMultiplier * engine.state.culture.speedMultiplier * bgSpeed)
                            let remaining = max(0, job.totalComputeNeeded - job.completedCompute)
                            let monthsLeft = max(1, Int(ceil(remaining / monthlyRate)))
                            Text("预计剩余约 \(monthsLeft) 个月")
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                    } else if job.stage == .awaitingMidTraining || job.stage == .awaitingSFT || job.stage == .awaitingPostTraining || job.stage == .awaitingRedTeam {
                        Text("状态：\(job.stage.rawValue)（点击上方黄色横幅或前往【训练】决策）")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(TerminalTheme.accentAmber)
                    } else {
                        HStack {
                            Text(job.stage.rawValue)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(TerminalTheme.accentGreen)
                            Spacer()
                            Text("剩余 \(job.stageMonthsRemaining) 个月")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(TerminalTheme.accentCyan)
                        }
                    }
                } else {
                    Text("集群当前处于闲置状态。前往【训练】标签启动新模型预训练，或从内部冷库择机发布模型。")
                        .font(.system(size: 12))
                        .foregroundColor(TerminalTheme.textSecondary)
                }
            }
        }
    }

    // MARK: - Live AI Tech Stock Ticker (With Selectable Trade Sizes & Unrealized P&L!)
    private var stockTickerCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Label("AI 科技股行情（受新闻影响）", systemImage: "chart.bar.xaxis")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if engine.state.totalStockPortfolioValue > 0 {
                        TagPill(text: "持仓 \(Formatters.currency(engine.state.totalStockPortfolioValue))", color: TerminalTheme.accentGreen)
                    }
                }

                // Trade size selector for smooth early-to-late-game investing
                HStack(spacing: 6) {
                    Text("单笔买入:")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(TerminalTheme.textSecondary)
                    ForEach(tradeSizes, id: \.label) { size in
                        Button {
                            Haptics.light()
                            tradeSizeUSD = size.value
                        } label: {
                            Text(size.label)
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(tradeSizeUSD == size.value ? .black : .white)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 4)
                                .background(tradeSizeUSD == size.value ? TerminalTheme.accentCyan : TerminalTheme.background)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                    }
                    Spacer()
                }

                if engine.state.isPublicCompany {
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 5) {
                                Text(engine.state.ipoTicker)
                                    .font(.system(size: 13, weight: .black, design: .monospaced))
                                    .foregroundColor(TerminalTheme.accentAmber)
                                TagPill(text: "自家上市", color: TerminalTheme.accentAmber)
                            }
                            Text("\(engine.state.ipoExchange.shortCode) · \(engine.state.companyName)")
                                .font(.system(size: 10))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 1) {
                            Text(String(format: "$%.2f", engine.state.companySharePrice))
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundColor(TerminalTheme.accentAmber)
                            let up = engine.state.companyLastShareChangePct >= 0
                            Text(String(format: "%@%.1f%%", up ? "+" : "", engine.state.companyLastShareChangePct))
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(up ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
                        }
                    }
                    .padding(8)
                    .background(TerminalTheme.accentAmber.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                ForEach(engine.state.stocks) { stock in
                    HStack(spacing: 6) {
                        VStack(alignment: .leading, spacing: 1) {
                            HStack(spacing: 5) {
                                Text(stock.ticker)
                                    .font(.system(size: 13, weight: .black, design: .monospaced))
                                    .foregroundColor(.white)
                                if stock.sharesOwned > 0 {
                                    let pnlUp = stock.unrealizedProfitPct >= 0
                                    Text(String(format: "%@%.1f%%", pnlUp ? "+" : "", stock.unrealizedProfitPct))
                                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                                        .foregroundColor(pnlUp ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
                                }
                            }
                            Text(stock.sharesOwned > 0 ? "持仓 \(Formatters.currency(stock.positionValue))" : stock.name)
                                .font(.system(size: 10))
                                .foregroundColor(stock.sharesOwned > 0 ? TerminalTheme.accentCyan : TerminalTheme.textSecondary)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 1) {
                            Text(String(format: "$%.2f", stock.price))
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                            let up = stock.lastChangePct >= 0
                            Text(String(format: "%@%.1f%%", up ? "+" : "", stock.lastChangePct))
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(up ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
                        }

                        Button {
                            Haptics.light()
                            engine.buyStock(ticker: stock.ticker, amountUSD: tradeSizeUSD)
                        } label: {
                            Text("买入")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.black)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(TerminalTheme.accentGreen)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                        }

                        if stock.sharesOwned > 0 {
                            Button {
                                Haptics.light()
                                engine.sellAllStock(ticker: stock.ticker)
                            } label: {
                                Text("清仓")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 5)
                                    .background(TerminalTheme.accentRed)
                                    .clipShape(RoundedRectangle(cornerRadius: 6))
                            }
                        }
                    }
                    .padding(.vertical, 3)
                }
            }
        }
    }

    private var valuationSparklineCard: some View {
        let hist = engine.state.valuationHistory
        let momPct: Double? = hist.count >= 2 ? ((hist[hist.count - 1] - hist[hist.count - 2]) / max(1.0, hist[hist.count - 2]) * 100.0) : nil
        return GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("公司估值走势")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    if let pct = momPct {
                        TagPill(
                            text: String(format: "%@%.1f%%", pct >= 0 ? "+" : "", pct),
                            color: pct >= 0 ? TerminalTheme.accentGreen : TerminalTheme.accentRed
                        )
                    }
                    Spacer()
                    Text("\(engine.state.fundingStage.title) · 持股 \(Int(engine.state.founderEquity * 100))%")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(TerminalTheme.accentCyan)
                }

                SparklineChart(values: hist, color: TerminalTheme.accentGreen)
                    .frame(height: 58)
            }
        }
    }

    private var newsFeedSection: some View {
        let filtered: [NewsFeedItem] = engine.state.newsFeed.filter { item in
            switch newsFilter {
            case 1: return item.isBreaking
            case 2:
                return ["商业邀约", "重磅签约", "溢价签下", "大单续约", "订阅价格战", "客户解约", "融资交割", "新品发布", "登顶榜首", "全球发布会", "世纪并购", "生态并购", "伦理调查", "伦理重罚", "危机化解", "期权激励"].contains(item.tag)
            case 3:
                return !item.isBreaking
            default:
                return true
            }
        }
        let displayed = showAllNews ? Array(filtered.prefix(50)) : Array(filtered.prefix(16))

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("全球 AI 实时快讯 (\(filtered.count))")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                Spacer()
                if filtered.count > 16 {
                    Button {
                        Haptics.light()
                        showAllNews.toggle()
                    } label: {
                        Text(showAllNews ? "收起" : "展开全部")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(TerminalTheme.accentCyan)
                    }
                }
            }
            .padding(.top, 4)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    newsFilterPill("全部", idx: 0)
                    newsFilterPill("突发重磅", idx: 1)
                    newsFilterPill("商业与合作", idx: 2)
                    newsFilterPill("行业与算力", idx: 3)
                }
            }

            if displayed.isEmpty {
                GlassCard {
                    Text("该分类暂无快讯，点击上方切换其他频道。")
                        .font(.system(size: 12))
                        .foregroundColor(TerminalTheme.textSecondary)
                }
            } else {
                ForEach(displayed) { item in
                    GlassCard(accentBorder: item.isBreaking ? TerminalTheme.accentAmber.opacity(0.65) : nil) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                TagPill(text: item.tag, color: item.isBreaking ? TerminalTheme.accentAmber : TerminalTheme.accentCyan)
                                Spacer()
                                Text(String(format: "%d.%02d", item.year, item.month))
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundColor(TerminalTheme.textSecondary)
                            }
                            Text(item.headline)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                            Text(item.detail)
                                .font(.system(size: 12))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                    }
                }
            }
        }
    }

    private func newsFilterPill(_ title: String, idx: Int) -> some View {
        let selected = newsFilter == idx
        return Button {
            Haptics.light()
            newsFilter = idx
        } label: {
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(selected ? .black : .white)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(selected ? TerminalTheme.accentCyan : TerminalTheme.surface)
                .clipShape(Capsule())
        }
    }
}
