import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var engine: GameEngine

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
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
    }

    private var kpiGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            kpiTile(
                title: "全球 Arena 最佳",
                value: engine.state.bestPlayerElo > 0 ? "\(engine.state.bestPlayerElo)" : "未上榜",
                sub: "已发模型 \(engine.state.releasedModels.count) 款",
                color: TerminalTheme.accentCyan
            )
            kpiTile(
                title: "有效算力 / 月",
                value: String(format: "%.1f U", engine.state.effectiveComputePerMonth),
                sub: "GPU 溢价 \(String(format: "%.2fx", engine.state.gpuMarketPriceMultiplier))",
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
                    Label("当前预训练任务", systemImage: "flame.fill")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if let job = engine.state.activeTraining {
                        TagPill(text: job.scale.rawValue, color: TerminalTheme.accentCyan)
                    } else {
                        TagPill(text: "空闲", color: TerminalTheme.textSecondary)
                    }
                }

                if let job = engine.state.activeTraining {
                    HStack {
                        Text("\(job.name) · \(job.architecture.rawValue)")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                        Spacer()
                        Text(String(format: "Loss %.2f", job.currentLoss))
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(job.hadLossSpike ? TerminalTheme.accentAmber : TerminalTheme.accentGreen)
                    }

                    ProgressView(value: job.progress)
                        .tint(TerminalTheme.accentCyan)

                    HStack {
                        Text(String(format: "进度 %.0f%%", job.progress * 100))
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(TerminalTheme.textSecondary)
                        Spacer()
                        let remaining = max(0, job.totalComputeNeeded - job.completedCompute)
                        let monthsLeft = max(1, Int(ceil(remaining / max(1, engine.state.effectiveComputePerMonth * job.architecture.computeEfficiency))))
                        Text("预计剩余约 \(monthsLeft) 个月")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(TerminalTheme.textSecondary)
                    }
                } else {
                    Text("集群当前处于闲置状态。前往【研发】标签启动新模型预训练，抢占行业窗口期。")
                        .font(.system(size: 12))
                        .foregroundColor(TerminalTheme.textSecondary)
                }
            }
        }
    }

    // MARK: - Live AI Tech Stock Ticker (Reacts to Real Historical News!)
    private var stockTickerCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Label("AI 科技股实时行情（受新闻影响）", systemImage: "chart.bar.xaxis")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if engine.state.totalStockPortfolioValue > 0 {
                        TagPill(text: "持仓 \(Formatters.currency(engine.state.totalStockPortfolioValue))", color: TerminalTheme.accentGreen)
                    }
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
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: 1) {
                            Text(stock.ticker)
                                .font(.system(size: 13, weight: .black, design: .monospaced))
                                .foregroundColor(.white)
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
                            engine.buyStock(ticker: stock.ticker, amountUSD: 250_000)
                        } label: {
                            Text("买$250K")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(.black)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 5)
                                .background(TerminalTheme.accentGreen)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                        }

                        if stock.sharesOwned > 0 {
                            Button {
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
                    .padding(.vertical, 4)
                }
            }
        }
    }

    private var valuationSparklineCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("公司估值走势")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Text("\(engine.state.fundingStage.title) · 持股 \(Int(engine.state.founderEquity * 100))%")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(TerminalTheme.accentCyan)
                }

                GeometryReader { geo in
                    let values = engine.state.valuationHistory
                    let maxVal = max(values.max() ?? 1, 1)
                    let minVal = min(values.min() ?? 0, maxVal * 0.8)
                    let range = max(maxVal - minVal, 1)

                    Path { path in
                        for (index, val) in values.enumerated() {
                            let x = values.count > 1 ? geo.size.width * CGFloat(index) / CGFloat(values.count - 1) : geo.size.width / 2
                            let normalized = (val - minVal) / range
                            let y = geo.size.height * (1.0 - CGFloat(normalized))
                            if index == 0 {
                                path.move(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                    .stroke(TerminalTheme.accentGreen, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
                }
                .frame(height: 54)
            }
        }
    }

    private var newsFeedSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("全球 AI 实时快讯")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
                .padding(.top, 4)

            ForEach(engine.state.newsFeed.prefix(15)) { item in
                GlassCard {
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
