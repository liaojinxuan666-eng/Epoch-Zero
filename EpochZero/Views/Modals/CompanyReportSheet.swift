import SwiftUI

struct CompanyReportSheet: View {
    @EnvironmentObject var engine: GameEngine
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab: Int = 0

    var body: some View {
        NavigationStack {
            ZStack {
                TerminalTheme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Picker("报表类型", selection: $selectedTab) {
                            Text("财务 P&L 报表").tag(0)
                            Text("成就里程碑 (\(engine.state.unlockedMilestones.count)/\(GameMilestone.allCases.count))").tag(1)
                        }
                        .pickerStyle(.segmented)

                        if selectedTab == 0 {
                            financialSection
                        } else {
                            milestonesSection
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("经营财报与里程碑")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }

    private var financialSection: some View {
        let pnl = engine.state.financialBreakdown
        return VStack(alignment: .leading, spacing: 12) {
            GlassCard(accentBorder: pnl.netFlow >= 0 ? TerminalTheme.accentGreen : TerminalTheme.accentAmber) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("现金流与安全跑道 (Runway)")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        if let runway = engine.state.estimatedRunwayMonths {
                            TagPill(
                                text: String(format: "跑道 %.1f 个月", runway),
                                color: runway < 4 ? TerminalTheme.accentRed : TerminalTheme.accentAmber
                            )
                        } else {
                            TagPill(text: "现金流正向", color: TerminalTheme.accentGreen)
                        }
                    }

                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("月度净现金流")
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                            Text("\(pnl.netFlow >= 0 ? "+" : "")\(Formatters.currency(pnl.netFlow))/月")
                                .font(.system(size: 18, weight: .black, design: .monospaced))
                                .foregroundColor(pnl.netFlow >= 0 ? TerminalTheme.accentGreen : TerminalTheme.accentRed)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("当前评价")
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                            Text(engine.calculateFounderRank().rawValue)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(TerminalTheme.accentAmber)
                        }
                    }
                }
            }

            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("月度收入拆解")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(TerminalTheme.accentGreen)
                        Spacer()
                        Text(Formatters.currency(pnl.totalRevenue))
                            .font(.system(size: 13, weight: .black, design: .monospaced))
                            .foregroundColor(TerminalTheme.accentGreen)
                    }
                    pnlRow("闭源商业 API Token 调用", pnl.modelAPIRevenue, TerminalTheme.accentGreen)
                    pnlRow("C 端 Plus / Pro 会员订阅", pnl.subscriptionRevenue, TerminalTheme.accentCyan)
                    pnlRow("B2B 外部企业模型授权大单", pnl.b2bLicensingRevenue, TerminalTheme.accentAmber)
                    pnlRow("开源/开放权重商业化", pnl.modelOpenRevenue, TerminalTheme.accentCyan)
                    pnlRow("自研 AI 商业产品线", pnl.commercialProductRevenue, TerminalTheme.accentPurple)
                    pnlRow("商务谈判企业私有化大单", pnl.enterpriseContractRevenue, TerminalTheme.accentAmber)
                    pnlRow("端侧 NPU 硬件专利费", pnl.hardwareRoyaltyRevenue, TerminalTheme.accentGreen)
                }
            }

            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("月度成本拆解")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(TerminalTheme.accentRed)
                        Spacer()
                        Text(Formatters.currency(pnl.totalExpense))
                            .font(.system(size: 13, weight: .black, design: .monospaced))
                            .foregroundColor(TerminalTheme.accentRed)
                    }
                    pnlRow("全员薪资与传奇科学家", pnl.salariesExpense, TerminalTheme.accentAmber)
                    pnlRow("机房电力与 GPU 电费", pnl.powerAndDCExpense, TerminalTheme.accentRed)
                    pnlRow("云端算力按月租金", pnl.cloudRentExpense, TerminalTheme.accentPurple)
                    pnlRow("在线模型推理算力开销", pnl.inferenceComputeExpense, TerminalTheme.accentCyan)
                    pnlRow("办公行政与组织管理费", pnl.officeOverheadExpense, TerminalTheme.textSecondary)
                }
            }

            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("近 24 月营收趋势")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                        Spacer()
                        Text("累计创收 \(Formatters.currency(engine.state.totalRevenueEarned))")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(TerminalTheme.accentCyan)
                    }
                    SparklineChart(values: engine.state.revenueHistory, color: TerminalTheme.accentCyan)
                        .frame(height: 60)
                }
            }
        }
    }

    private var milestonesSection: some View {
        let unlockedMap = Dictionary(uniqueKeysWithValues: engine.state.unlockedMilestones.map { ($0.milestone, $0) })
        return VStack(alignment: .leading, spacing: 10) {
            GlassCard(accentBorder: TerminalTheme.accentAmber) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("创始人评级：\(engine.calculateFounderRank().rawValue)")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(TerminalTheme.accentAmber)
                        Text("已解锁 \(engine.state.unlockedMilestones.count) / \(GameMilestone.allCases.count) 项行业史诗成就 · 巅峰估值 \(Formatters.currency(engine.state.peakValuation))")
                            .font(.system(size: 11))
                            .foregroundColor(TerminalTheme.textSecondary)
                    }
                    Spacer()
                }
            }

            ForEach(GameMilestone.allCases) { milestone in
                let record = unlockedMap[milestone]
                let isUnlocked = record != nil
                GlassCard(accentBorder: isUnlocked ? TerminalTheme.accentGreen : nil) {
                    HStack(spacing: 12) {
                        Image(systemName: milestone.icon)
                            .font(.system(size: 18))
                            .foregroundColor(isUnlocked ? TerminalTheme.accentAmber : TerminalTheme.textSecondary.opacity(0.5))
                            .frame(width: 34, height: 34)
                            .background((isUnlocked ? TerminalTheme.accentAmber : TerminalTheme.textSecondary).opacity(0.14))
                            .clipShape(RoundedRectangle(cornerRadius: 9))

                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 6) {
                                Text(milestone.title)
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(isUnlocked ? .white : TerminalTheme.textSecondary)
                                if let r = record {
                                    TagPill(text: String(format: "%d.%02d", r.year, r.month), color: TerminalTheme.accentGreen)
                                } else {
                                    TagPill(text: "声望 +\(Int(milestone.reputationReward))", color: TerminalTheme.textSecondary)
                                }
                            }
                            Text(milestone.detail)
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                        Spacer()
                    }
                }
            }
        }
    }

    private func pnlRow(_ title: String, _ value: Double, _ color: Color) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(TerminalTheme.textSecondary)
            Spacer()
            Text(Formatters.currency(value))
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(value > 0 ? color : TerminalTheme.textSecondary)
        }
    }
}
