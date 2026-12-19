import SwiftUI

struct CompanyHubView: View {
    @EnvironmentObject var engine: GameEngine
    @State private var showFundingSheet = false
    @State private var showResetConfirm = false

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                profileCard
                fundingCard
                teamCard
                settingsCard
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .background(TerminalTheme.background)
        .sheet(isPresented: $showFundingSheet) {
            FundingSheet()
                .environmentObject(engine)
        }
        .confirmationDialog("确定要重置当前存档并重新开局吗？", isPresented: $showResetConfirm, titleVisibility: .visible) {
            Button("确认重开", role: .destructive) {
                engine.resetGame()
            }
            Button("取消", role: .cancel) {}
        }
    }

    private var profileCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("\(engine.state.origin.flag) \(engine.state.founderName) · \(engine.state.background.rawValue)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    TagPill(text: engine.state.hq.rawValue, color: TerminalTheme.accentCyan)
                }

                HStack(spacing: 8) {
                    ForEach(engine.state.talents) { talent in
                        TagPill(text: "天赋：\(talent.rawValue)", color: TerminalTheme.accentPurple)
                    }
                }

                Divider().background(TerminalTheme.border)

                HStack {
                    statColumn(label: "月度薪资", value: Formatters.currency(engine.state.monthlySalaries), color: TerminalTheme.accentAmber)
                    Spacer()
                    statColumn(label: "月度算力/推理", value: Formatters.currency(engine.state.monthlyComputeOverhead), color: TerminalTheme.accentPurple)
                    Spacer()
                    statColumn(label: "创始人持股", value: "\(Int(engine.state.founderEquity * 100))%", color: TerminalTheme.accentGreen)
                }
            }
        }
    }

    private func statColumn(label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(TerminalTheme.textSecondary)
            Text(value)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundColor(color)
        }
    }

    private var fundingCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("资本融资与股权", systemImage: "banknote.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(TerminalTheme.accentGreen)
                    Spacer()
                    TagPill(text: engine.state.fundingStage.title, color: TerminalTheme.accentGreen)
                }

                if let offer = engine.nextFundingOffer() {
                    Text("下一轮目标：\(offer.stage.title)（预计融资 \(Formatters.currency(offer.raiseAmount))，稀释 \(Int(offer.dilution * 100))% 股权）")
                        .font(.system(size: 12))
                        .foregroundColor(TerminalTheme.textSecondary)

                    Button {
                        showFundingSheet = true
                    } label: {
                        Text(offer.eligible ? "接洽顶级 VC · 开启 \(offer.stage.title)" : "需行业声望 ≥ \(Int(offer.stage.minReputation))（当前 \(Int(engine.state.reputation))）")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(offer.eligible ? .black : TerminalTheme.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .background(offer.eligible ? TerminalTheme.accentGreen : TerminalTheme.background)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .disabled(!offer.eligible)
                } else {
                    Text("公司已完成 IPO 上市，资本弹药处于终局阶段。")
                        .font(.system(size: 12))
                        .foregroundColor(TerminalTheme.accentGreen)
                }
            }
        }
    }

    private var teamCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("研发与产品团队（共 \(engine.state.totalTeamCount) 人）")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    if engine.state.starScientists > 0 {
                        TagPill(text: "顶尖大牛 x\(engine.state.starScientists)", color: TerminalTheme.accentAmber)
                    }
                }

                ForEach(StaffRole.allCases) { role in
                    let count: Int = {
                        switch role {
                        case .researcher: return engine.state.researchers
                        case .infra: return engine.state.infraEngineers
                        case .product: return engine.state.productEngineers
                        }
                    }()

                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(role.rawValue)
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.white)
                                TagPill(text: "\(count) 人", color: TerminalTheme.accentCyan)
                            }
                            Text(role.roleSummary)
                                .font(.system(size: 11))
                                .foregroundColor(TerminalTheme.textSecondary)
                        }
                        Spacer()
                        Button {
                            engine.hire(role)
                        } label: {
                            VStack(spacing: 1) {
                                Text("招聘")
                                    .font(.system(size: 12, weight: .bold))
                                Text(Formatters.currency(engine.hiringCost(for: role)))
                                    .font(.system(size: 10, design: .monospaced))
                            }
                            .foregroundColor(.black)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(TerminalTheme.accentCyan)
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

    private var settingsCard: some View {
        GlassCard {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("存档管理")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                    Text("每回合自动保存至本机")
                        .font(.system(size: 11))
                        .foregroundColor(TerminalTheme.textSecondary)
                }
                Spacer()
                Button(role: .destructive) {
                    showResetConfirm = true
                } label: {
                    Text("重开新档")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(TerminalTheme.accentRed)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(TerminalTheme.accentRed.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
    }
}
